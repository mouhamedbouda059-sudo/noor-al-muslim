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
        child: ScrollablePositionedList.builder(
          itemPositionsListener: _positions,
          initialScrollIndex: _start,
          padding: const EdgeInsets.all(12),
          itemCount: _count,
          itemBuilder: (context, i) {
            final verse = widget.from + i;
            final id = 'q:${widget.surah.number}:$verse';
            return Card(
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      '${widget.surah.verses[verse - 1]} ﴿$verse﴾',
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontFamily: 'AmiriQuran',
                        fontSize: 24,
                        height: 2.3,
                      ),
                    ),
                    ListenableBuilder(
                      listenable: widget.state,
                      builder: (context, _) => Row(
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          IconButton(
                            tooltip: 'نسخ',
                            icon: const Icon(Icons.copy, size: 20),
                            onPressed: () async {
                              await Clipboard.setData(
                                  ClipboardData(text: _quote(verse)));
                              if (mounted) _notify('تم النسخ');
                            },
                          ),
                          IconButton(
                            tooltip: 'مشاركة',
                            icon: const Icon(Icons.share, size: 20),
                            onPressed: () => _share(_quote(verse)),
                          ),
                          IconButton(
                            tooltip: widget.state.isFavorite(id)
                                ? 'إزالة من المفضلة'
                                : 'إضافة إلى المفضلة',
                            icon: Icon(
                              widget.state.isFavorite(id)
                                  ? Icons.favorite
                                  : Icons.favorite_border,
                              size: 20,
                              color: widget.state.isFavorite(id) ? gold : null,
                            ),
                            onPressed: () => widget.state.toggleFavorite(id),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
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
        child: Padding(
          padding: const EdgeInsets.all(8),
          child: FilledButton.icon(
            onPressed: _busy ? null : _toggle,
            icon: Icon(_playing ? Icons.pause : Icons.play_arrow),
            label: Text(_playing ? 'إيقاف مؤقت' : 'استماع: مشاري العفاسي'),
          ),
        ),
      );
}
