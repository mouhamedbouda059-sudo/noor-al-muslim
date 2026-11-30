import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:share_plus/share_plus.dart';

import '../app_state.dart';
import '../book.dart';
import '../theme.dart';

/// يعرض أذكار باب واحد، ذكرًا ذكرًا، مع العداد.
class ReaderScreen extends StatefulWidget {
  const ReaderScreen({
    super.key,
    required this.state,
    required this.chapter,
    this.initialIndex,
  });

  final AppState state;
  final Chapter chapter;
  final int? initialIndex;

  @override
  State<ReaderScreen> createState() => _ReaderScreenState();
}

class _ReaderScreenState extends State<ReaderScreen> {
  late int index;

  AppState get state => widget.state;
  List<Dhikr> get items => widget.chapter.items;

  @override
  void initState() {
    super.initState();
    state.startChapter(widget.chapter);
    final start =
        widget.initialIndex ?? state.positionFor(widget.chapter.index);
    index = start.clamp(0, items.length - 1);
  }

  void _go(int i) {
    setState(() => index = i);
    state.savePosition(widget.chapter.index, i);
  }

  Future<void> _copy(Dhikr dhikr) async {
    await Clipboard.setData(ClipboardData(text: dhikr.shareText));
    if (!mounted) return;
    _notify('تم النسخ');
  }

  Future<void> _share(Dhikr dhikr) async {
    try {
      await SharePlus.instance.share(ShareParams(text: dhikr.shareText));
    } catch (_) {
      if (mounted) _notify('تعذرت المشاركة، استخدم النسخ');
    }
  }

  void _notify(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    final dhikr = items[index];
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.chapter.title),
        actions: [
          IconButton(
            tooltip: 'البدء من جديد',
            icon: const Icon(Icons.restart_alt),
            onPressed: () {
              state.resetChapter(widget.chapter);
              _go(0);
            },
          ),
        ],
      ),
      body: SafeArea(
        child: ListenableBuilder(
          listenable: state,
          builder: (context, _) {
            final done = state.doneFor(dhikr.id);
            final complete = done >= dhikr.count;
            final favorite = state.isFavorite(dhikr.id);
            return Column(
              children: [
                LinearProgressIndicator(
                  value: items
                          .where((d) => state.doneFor(d.id) >= d.count)
                          .length /
                      items.length,
                  color: gold,
                ),
                Expanded(
                  child: ListView(
                    key: ValueKey(dhikr.id),
                    padding: const EdgeInsets.all(16),
                    children: [
                      Text(
                        '${index + 1} من ${items.length}',
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 12),
                      Card(
                        child: Padding(
                          padding: const EdgeInsets.all(18),
                          child: Text(
                            dhikr.text,
                            textAlign: TextAlign.center,
                            style: const TextStyle(fontSize: 22, height: 1.9),
                          ),
                        ),
                      ),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          IconButton(
                            tooltip: 'نسخ',
                            icon: const Icon(Icons.copy),
                            onPressed: () => _copy(dhikr),
                          ),
                          IconButton(
                            tooltip: 'مشاركة',
                            icon: const Icon(Icons.share),
                            onPressed: () => _share(dhikr),
                          ),
                          IconButton(
                            tooltip: favorite
                                ? 'إزالة من المفضلة'
                                : 'إضافة إلى المفضلة',
                            icon: Icon(favorite
                                ? Icons.favorite
                                : Icons.favorite_border),
                            color: favorite ? gold : null,
                            onPressed: () => state.toggleFavorite(dhikr.id),
                          ),
                        ],
                      ),
                      Text(
                        'المصدر: ${dhikr.reference}',
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    ],
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.all(12),
                  child: Column(
                    children: [
                      SizedBox(
                        width: double.infinity,
                        child: FilledButton(
                          key: const Key('count_button'),
                          style: FilledButton.styleFrom(
                            minimumSize: const Size.fromHeight(60),
                          ),
                          onPressed: complete
                              ? null
                              : () {
                                  HapticFeedback.lightImpact();
                                  state.countDhikr(dhikr);
                                },
                          child: Text(complete
                              ? 'اكتمل ✓'
                              : 'التكرار: $done / ${dhikr.count}'),
                        ),
                      ),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          TextButton(
                            onPressed:
                                index == 0 ? null : () => _go(index - 1),
                            child: const Text('السابق'),
                          ),
                          TextButton(
                            onPressed: index == items.length - 1
                                ? null
                                : () => _go(index + 1),
                            child: const Text('التالي'),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}
