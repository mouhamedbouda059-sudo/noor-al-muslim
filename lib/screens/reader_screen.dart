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

  Widget _step(String label, VoidCallback? onTap) => Flexible(
        child: TextButton(
          onPressed: onTap,
          child: FittedBox(fit: BoxFit.scaleDown, child: Text(label)),
        ),
      );

  Widget _action(
          String label, String tooltip, IconData icon, VoidCallback onTap) =>
      Expanded(
        child: Tooltip(
          message: tooltip,
          child: OutlinedButton(
            style: OutlinedButton.styleFrom(
              backgroundColor: Theme.of(context).colorScheme.surface,
              minimumSize: const Size(0, 52),
              padding: const EdgeInsets.symmetric(horizontal: 4),
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14)),
            ),
            onPressed: onTap,
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Row(
                spacing: 6,
                children: [Icon(icon, size: 18), Text(label)],
              ),
            ),
          ),
        ),
      );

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
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(28),
                          side: BorderSide(
                              color: Theme.of(context)
                                  .colorScheme
                                  .outlineVariant),
                        ),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 20, vertical: 32),
                          child: Text(
                            dhikr.text,
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                                fontFamily: 'Amiri',
                                fontSize: 25,
                                height: 2),
                          ),
                        ),
                      ),
                      const SizedBox(height: 8),
                      Row(
                        spacing: 8,
                        children: [
                          _action('نسخ', 'نسخ', Icons.copy,
                              () => _copy(dhikr)),
                          _action('مشاركة', 'مشاركة', Icons.share,
                              () => _share(dhikr)),
                          _action(
                            'المفضلة',
                            favorite
                                ? 'إزالة من المفضلة'
                                : 'إضافة إلى المفضلة',
                            favorite ? Icons.favorite : Icons.favorite_border,
                            () => state.toggleFavorite(dhikr.id),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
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
                      SizedBox.square(
                        dimension: 120,
                        child: FilledButton(
                          key: const Key('count_button'),
                          style: FilledButton.styleFrom(
                            backgroundColor: darkGreen,
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.all(14),
                            shape: const CircleBorder(
                              side: BorderSide(color: gold, width: 6),
                            ),
                          ),
                          onPressed: complete
                              ? null
                              : () {
                                  HapticFeedback.lightImpact();
                                  state.countDhikr(dhikr);
                                },
                          child: FittedBox(
                            child: Text(
                              complete ? 'اكتمل ✓' : '$done / ${dhikr.count}',
                              style: const TextStyle(
                                  fontSize: 24, fontWeight: FontWeight.bold),
                            ),
                          ),
                        ),
                      ),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          _step('السابق',
                              index == 0 ? null : () => _go(index - 1)),
                          _step(
                              'التالي',
                              index == items.length - 1
                                  ? null
                                  : () => _go(index + 1)),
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
