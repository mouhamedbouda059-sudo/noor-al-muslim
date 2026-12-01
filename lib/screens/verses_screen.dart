import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:scrollable_positioned_list/scrollable_positioned_list.dart';
import 'package:share_plus/share_plus.dart';

import '../app_state.dart';
import '../quran.dart';
import '../theme.dart';

/// يمكن إيقاف التلاوة عند البناء: --dart-define=QURAN_AUDIO=false
const audioEnabled = bool.fromEnvironment('QURAN_AUDIO', defaultValue: true);

String recitationUrl(int surah) =>
    'https://cdn.islamic.network/quran/audio-surah/128/ar.alafasy/$surah.mp3';

/// يعرض سورة كاملة أو مقطعًا منها، ويحفظ موضع القراءة تحت [saveKey].
class VersesScreen extends StatefulWidget {
  const VersesScreen({
    super.key,
    required this.state,
    required this.surah,
    required this.title,
    required this.saveKey,
    this.from = 1,
    this.to,
    this.initialVerse,
    this.audio = false,
  });

  final AppState state;
  final Surah surah;
  final String title;
  final String saveKey;
  final int from;
  final int? to;
  final int? initialVerse;
  final bool audio;

  @override
  State<VersesScreen> createState() => _VersesScreenState();
}

class _VersesScreenState extends State<VersesScreen> {
  final _positions = ItemPositionsListener.create();
  late final int _last = widget.to ?? widget.surah.verses.length;
  late final int _start;

  int get _count => _last - widget.from + 1;

  @override
  void initState() {
    super.initState();
    final verse = widget.initialVerse ??
        widget.state.readingVerse(widget.saveKey) ??
        widget.from;
    _start = verse.clamp(widget.from, _last) - widget.from;
    widget.state.saveReading(widget.saveKey, widget.from + _start);
    _positions.itemPositions.addListener(_save);
  }

  void _save() {
    final visible = _positions.itemPositions.value
        .where((p) => p.itemTrailingEdge > 0)
        .map((p) => p.index);
    if (visible.isEmpty) return;
    final first = visible.reduce((a, b) => a < b ? a : b);
    widget.state.saveReading(widget.saveKey, widget.from + first);
  }

  @override
  void dispose() {
    _positions.itemPositions.removeListener(_save);
    super.dispose();
  }

  String _quote(int verse) =>
      '﴿${widget.surah.verses[verse - 1]}﴾\n[${widget.surah.name}: $verse]';

  void _notify(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _share(String text) async {
    try {
      await SharePlus.instance.share(ShareParams(text: text));
    } catch (_) {
      await Clipboard.setData(ClipboardData(text: text));
      if (mounted) _notify('تعذرت المشاركة، فنسخت النص');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.title),
        actions: [
          IconButton(
            tooltip: 'مشاركة المقطع',
            icon: const Icon(Icons.share),
            onPressed: () => _share([
              widget.title,
              for (var v = widget.from; v <= _last; v++) _quote(v),
            ].join('\n')),
          ),
        ],
      ),
      bottomNavigationBar: widget.audio && audioEnabled
          ? _Player(url: recitationUrl(widget.surah.number))
          : null,
      body: SafeArea(
        child: Column(
          children: [
            Container(
              width: double.infinity,
              margin: const EdgeInsets.fromLTRB(16, 12, 16, 4),
              padding: const EdgeInsets.all(4),
              decoration: BoxDecoration(
                color: darkGreen,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: lightGold, width: 2),
              ),
              child: Text(
                widget.title,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontFamily: 'Amiri',
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
            ),
            const Text('اضغط على الآية للنسخ أو المشاركة أو الحفظ',
                style: TextStyle(fontSize: 12)),
            Expanded(
              child: ScrollablePositionedList.builder(
                itemPositionsListener: _positions,
                initialScrollIndex: _start,
                padding: const EdgeInsets.symmetric(horizontal: 12),
                itemCount: _count,
                itemBuilder: (context, i) => _verse(widget.from + i),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _verse(int verse) {
    final id = 'q:${widget.surah.number}:$verse';
    final scheme = Theme.of(context).colorScheme;
    return ListenableBuilder(
      listenable: widget.state,
      builder: (context, _) => InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: () => _actions(verse, id),
        child: Container(
          decoration: BoxDecoration(
            color: widget.state.isFavorite(id)
                ? scheme.secondaryContainer
                : null,
            borderRadius: BorderRadius.circular(14),
          ),
          padding: const EdgeInsets.all(8),
          child: Text.rich(
            TextSpan(children: [
              TextSpan(text: widget.surah.verses[verse - 1]),
              TextSpan(
                text: ' ﴿$verse﴾',
                style: TextStyle(color: scheme.onSecondaryContainer),
              ),
            ]),
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontFamily: 'AmiriQuran',
              fontSize: 26,
              height: 2.3,
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _actions(int verse, String id) async {
    final favorite = widget.state.isFavorite(id);
    final action = await showModalBottomSheet<String>(
      context: context,
      builder: (sheet) {
        Widget item(String value, String label, IconData icon) => ListTile(
              leading: Icon(icon),
              title: Text(label),
              onTap: () => Navigator.pop(sheet, value),
            );
        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              item('copy', 'نسخ الآية', Icons.copy),
              item('share', 'مشاركة الآية', Icons.share),
              item(
                'favorite',
                favorite ? 'إزالة من المفضلة' : 'إضافة إلى المفضلة',
                favorite ? Icons.favorite : Icons.favorite_border,
              ),
            ],
          ),
        );
      },
    );
    if (!mounted) return;
    if (action == 'copy') {
      await Clipboard.setData(ClipboardData(text: _quote(verse)));
      if (mounted) _notify('تم النسخ');
    } else if (action == 'share') {
      await _share(_quote(verse));
    } else if (action == 'favorite') {
      widget.state.toggleFavorite(id);
    }
  }
}

/// تلاوة السورة (مشاري العفاسي) بثًا من الإنترنت.
class _Player extends StatefulWidget {
  const _Player({required this.url});

  final String url;

  @override
  State<_Player> createState() => _PlayerState();
}

class _PlayerState extends State<_Player> {
  AudioPlayer? _player;
  bool _playing = false;
  bool _busy = false;

  Future<void> _toggle() async {
    setState(() => _busy = true);
    try {
      var player = _player;
      if (player == null) {
        player = _player = AudioPlayer();
        player.onPlayerStateChanged.listen((s) {
          if (mounted) setState(() => _playing = s == PlayerState.playing);
        });
        await player.play(UrlSource(widget.url));
      } else if (_playing) {
        await player.pause();
      } else if (player.state == PlayerState.paused) {
        await player.resume();
      } else {
        await player.play(UrlSource(widget.url));
      }
    } catch (_) {
      _player?.dispose();
      _player = null;
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
          content: Text('تعذر تشغيل التلاوة. تحقق من الإنترنت.'),
        ));
      }
    }
    if (mounted) setState(() => _busy = false);
  }

  @override
  void dispose() {
    _player?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => SafeArea(
        child: Card(
          margin: const EdgeInsets.all(12),
          child: Padding(
            padding: const EdgeInsets.all(10),
            child: Row(
              spacing: 14,
              children: [
                IconButton.filled(
                  tooltip: _playing ? 'إيقاف مؤقت' : 'تشغيل التلاوة',
                  iconSize: 32,
                  style: IconButton.styleFrom(
                    backgroundColor: darkGreen,
                    foregroundColor: Colors.white,
                  ),
                  onPressed: _busy ? null : _toggle,
                  icon: Icon(_playing ? Icons.pause : Icons.play_arrow),
                ),
                const Expanded(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('مشاري العفاسي',
                          style: TextStyle(fontWeight: FontWeight.bold)),
                      Text('تلاوة السورة · تحتاج إنترنت',
                          style: TextStyle(fontSize: 12)),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      );
}
