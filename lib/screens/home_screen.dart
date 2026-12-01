import 'package:flutter/material.dart';

import '../ads.dart';
import '../app_state.dart';
import '../book.dart';
import '../quran.dart';
import '../theme.dart';
import 'lists.dart';
import 'prayer_screen.dart';
import 'quran_screens.dart';
import 'reader_screen.dart';
import 'settings_screen.dart';
import 'tasbih_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({
    super.key,
    required this.state,
    required this.book,
    required this.quran,
  });

  final AppState state;
  final Book book;
  final Quran quran;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  /// يحدث الصلاة القادمة عند العودة إلى التطبيق.
  late final AppLifecycleListener _lifecycle =
      AppLifecycleListener(onResume: () => setState(() {}));

  AppState get state => widget.state;
  Book get book => widget.book;
  Quran get quran => widget.quran;

  @override
  void initState() {
    super.initState();
    _lifecycle;
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    super.dispose();
  }

  Future<void> _push(Widget screen) async {
    await Navigator.of(context)
        .push(MaterialPageRoute<void>(builder: (_) => screen));
    if (mounted) setState(() {});
  }

  void _adhkar(int index) => _push(book.chapters.isEmpty
      ? const _LoadError()
      : ReaderScreen(state: state, chapter: book.chapters[index]));

  void _sleep() => _push(ChaptersScreen(
        state: state,
        title: 'أذكار النوم والاستيقاظ',
        chapters: [
          if (book.chapters.isNotEmpty) ...[
            book.chapters[Book.sleep],
            book.chapters[Book.waking],
          ],
        ],
      ));

  void _duas() => _push(ChaptersScreen(
        state: state,
        title: 'الأدعية النبوية',
        searchable: true,
        chapters: [
          for (final c in book.chapters)
            if (!Book.mainChapters.contains(c.index)) c,
        ],
      ));

  void _quran() => _push(QuranScreen(state: state, quran: quran));

  void _prayer() => _push(PrayerScreen(state: state));

  Future<void> _tasbih() async {
    await _push(TasbihScreen(state: state));
    ads?.showInterstitialIfDue();
  }

  String _progress(int index, String fallback) {
    if (book.chapters.isEmpty) return fallback;
    final position = state.todayPosition(index);
    if (position == null || position == 0) return fallback;
    return 'تابع: ${position + 1} من ${book.chapters[index].items.length}';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      bottomNavigationBar: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (ads != null) const BannerSlot(),
          _BottomBar(onQuran: _quran, onPrayer: _prayer, onTasbih: _tasbih),
        ],
      ),
      body: ListenableBuilder(
        listenable: state,
        builder: (context, _) => ListView(
          padding: const EdgeInsets.only(bottom: 16),
          children: [
            _header(context),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
              child: Column(
                spacing: 10,
                children: [
                  _row([
                    _tile('أذكار الصباح',
                        _progress(Book.morning, 'بعد الفجر'),
                        () => _adhkar(Book.morning),
                        primary: true),
                    _tile('أذكار المساء', _progress(Book.evening, 'بعد العصر'),
                        () => _adhkar(Book.evening)),
                  ]),
                  _row([
                    _tile('أذكار النوم والاستيقاظ', 'أذكار يومية', _sleep),
                    _tile(
                        'أذكار بعد الصلاة',
                        _progress(Book.afterPrayer, 'بعد السلام'),
                        () => _adhkar(Book.afterPrayer)),
                  ]),
                  _quranCard(context),
                  _row([
                    _small('الأدعية النبوية', _duas),
                    _small('السبحة الإلكترونية', _tasbih),
                  ]),
                  _row([
                    _small(
                        'قصص الأنبياء',
                        () => _push(
                            StoriesScreen(state: state, quran: quran))),
                    _small('قصص الصحابة', null),
                  ]),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _row(List<Widget> children) => IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 10,
          children: [for (final c in children) Expanded(child: c)],
        ),
      );

  Widget _header(BuildContext context) {
    final next = nextPrayer(state, DateTime.now());
    return Container(
      decoration: const BoxDecoration(
        color: darkGreen,
        borderRadius: BorderRadius.vertical(bottom: Radius.circular(32)),
      ),
      padding: EdgeInsets.fromLTRB(
          20, MediaQuery.paddingOf(context).top + 12, 20, 20),
      child: Column(
        children: [
          Row(
            children: [
              const Expanded(
                child: Text(
                  'نور المسلم',
                  style: TextStyle(
                    fontFamily: 'Amiri',
                    fontSize: 30,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
              ),
              IconButton(
                key: const Key('open_المفضلة'),
                tooltip: 'المفضلة',
                color: lightGold,
                icon: const Icon(Icons.favorite_border),
                onPressed: () => _push(FavoritesScreen(
                    state: state, book: book, quran: quran)),
              ),
              IconButton(
                key: const Key('open_الإعدادات'),
                tooltip: 'الإعدادات',
                color: lightGold,
                icon: const Icon(Icons.settings_outlined),
                onPressed: () => _push(SettingsScreen(state: state)),
              ),
            ],
          ),
          const SizedBox(height: 12),
          _Tap(
            key: const Key('open_مواقيت الصلاة'),
            onTap: _prayer,
            color: Theme.of(context).colorScheme.surface,
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('الصلاة القادمة · ${next.$3}',
                          style: Theme.of(context).textTheme.bodySmall),
                      Text(next.$1,
                          style: const TextStyle(
                              fontSize: 24, fontWeight: FontWeight.bold)),
                    ],
                  ),
                ),
                Flexible(
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      formatTime(context, next.$2),
                      style: TextStyle(
                        fontSize: 26,
                        fontWeight: FontWeight.bold,
                        color: Theme.of(context).colorScheme.primary,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _tile(String title, String subtitle, VoidCallback onTap,
      {bool primary = false}) {
    final scheme = Theme.of(context).colorScheme;
    return _Tap(
      key: Key('open_$title'),
      onTap: onTap,
      color: primary ? darkGreen : scheme.surface,
      border: primary ? darkGreen : scheme.outlineVariant,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(title,
              style: TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.bold,
                color: primary ? Colors.white : scheme.onSurface,
              )),
          Text(subtitle,
              style: TextStyle(
                fontSize: 13,
                color: primary ? lightGold : scheme.onSurfaceVariant,
              )),
        ],
      ),
    );
  }

  Widget _quranCard(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final last = state.lastSurah;
    var subtitle = 'تصفح السور وابحث';
    if (last != null && last <= quran.surahs.length) {
      final verse = state.readingVerse('surah_$last') ?? 1;
      subtitle =
          'متابعة القراءة: ${quran.surahs[last - 1].name}، الآية $verse';
    }
    return _Tap(
      key: const Key('open_القرآن الكريم'),
      onTap: _quran,
      color: scheme.secondaryContainer,
      border: lightGold,
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('القرآن الكريم',
                    style: TextStyle(
                        fontFamily: 'Amiri',
                        fontSize: 22,
                        fontWeight: FontWeight.bold)),
                Text(subtitle,
                    style: TextStyle(
                        fontSize: 13, color: scheme.onSecondaryContainer)),
              ],
            ),
          ),
          Icon(Icons.menu_book, color: scheme.onSecondaryContainer),
        ],
      ),
    );
  }

  /// فارغ onTap يعني أن القسم لم يُبنَ بعد.
  Widget _small(String title, VoidCallback? onTap) {
    final scheme = Theme.of(context).colorScheme;
    return _Tap(
      key: Key('open_$title'),
      onTap: onTap,
      color: onTap == null ? Colors.transparent : scheme.surface,
      border: scheme.outlineVariant,
      child: Center(
        child: Text(
          onTap == null ? '$title · قريبًا' : title,
          textAlign: TextAlign.center,
          style: TextStyle(
            fontWeight: FontWeight.w500,
            color: onTap == null ? scheme.onSurfaceVariant : scheme.onSurface,
          ),
        ),
      ),
    );
  }
}

class _Tap extends StatelessWidget {
  const _Tap({
    super.key,
    required this.child,
    required this.color,
    this.border,
    this.onTap,
  });

  final Widget child;
  final Color color;
  final Color? border;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => Material(
        color: color,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
          side: BorderSide(color: border ?? color),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Padding(padding: const EdgeInsets.all(14), child: child),
        ),
      );
}

class _BottomBar extends StatelessWidget {
  const _BottomBar({
    required this.onQuran,
    required this.onPrayer,
    required this.onTasbih,
  });

  final VoidCallback onQuran;
  final VoidCallback onPrayer;
  final VoidCallback onTasbih;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    Widget item(String label, IconData icon, VoidCallback? onTap) {
      final selected = onTap == null;
      final color = selected ? scheme.primary : scheme.onSurfaceVariant;
      return Expanded(
        child: InkWell(
          onTap: onTap ?? () {},
          child: Container(
            constraints: const BoxConstraints(minHeight: 60),
            decoration: BoxDecoration(
              border: Border(
                top: BorderSide(
                    width: 3, color: selected ? gold : Colors.transparent),
              ),
            ),
            padding: const EdgeInsets.symmetric(vertical: 5),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(icon, color: color),
                FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(label,
                      style: TextStyle(fontSize: 12, color: color)),
                ),
              ],
            ),
          ),
        ),
      );
    }

    return Material(
      color: scheme.surface,
      child: SafeArea(
        top: false,
        child: Row(
          children: [
            item('الرئيسية', Icons.home, null),
            item('القرآن', Icons.menu_book_outlined, onQuran),
            item('المواقيت', Icons.access_time, onPrayer),
            item('السبحة', Icons.radio_button_checked, onTasbih),
          ],
        ),
      ),
    );
  }
}

class _LoadError extends StatelessWidget {
  const _LoadError();

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(),
        body: const Center(child: Text('تعذر تحميل الأذكار. أعد فتح التطبيق.')),
      );
}
