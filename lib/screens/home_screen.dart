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

class Section {
  const Section(this.title, this.icon, [this.builder, this.adOnExit = false]);

  final String title;
  final IconData icon;

  /// إعلان بيني محتمل عند الخروج من القسم.
  final bool adOnExit;

  /// فارغ يعني أن القسم لم يُبنَ بعد.
  final Widget Function(AppState state, Book book, Quran quran)? builder;
}

Widget _reader(AppState state, Book book, int index) => book.chapters.isEmpty
    ? const _LoadError()
    : ReaderScreen(state: state, chapter: book.chapters[index]);

final sections = <Section>[
  Section('أذكار الصباح', Icons.wb_sunny,
      (s, b, q) => _reader(s, b, Book.morning)),
  Section('أذكار المساء', Icons.nights_stay,
      (s, b, q) => _reader(s, b, Book.evening)),
  Section(
      'أذكار النوم والاستيقاظ',
      Icons.bedtime,
      (s, b, q) => ChaptersScreen(
            state: s,
            title: 'أذكار النوم والاستيقاظ',
            chapters: [
              if (b.chapters.isNotEmpty) ...[
                b.chapters[Book.sleep],
                b.chapters[Book.waking],
              ],
            ],
          )),
  Section('أذكار بعد الصلاة', Icons.mosque,
      (s, b, q) => _reader(s, b, Book.afterPrayer)),
  Section(
      'الأدعية النبوية',
      Icons.volunteer_activism,
      (s, b, q) => ChaptersScreen(
            state: s,
            title: 'الأدعية النبوية',
            searchable: true,
            chapters: [
              for (final c in b.chapters)
                if (!Book.mainChapters.contains(c.index)) c,
            ],
          )),
  Section('القرآن الكريم', Icons.menu_book,
      (s, b, q) => QuranScreen(state: s, quran: q)),
  Section('قصص الأنبياء', Icons.auto_stories,
      (s, b, q) => StoriesScreen(state: s, quran: q)),
  const Section('قصص الصحابة', Icons.groups),
  Section('السبحة الإلكترونية', Icons.touch_app,
      (s, b, q) => TasbihScreen(state: s), true),
  Section('مواقيت الصلاة', Icons.access_time,
      (s, b, q) => PrayerScreen(state: s)),
  Section('المفضلة', Icons.favorite,
      (s, b, q) => FavoritesScreen(state: s, book: b, quran: q)),
  Section('الإعدادات', Icons.settings, (s, b, q) => SettingsScreen(state: s)),
];

class _LoadError extends StatelessWidget {
  const _LoadError();

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(),
        body: const Center(child: Text('تعذر تحميل الأذكار. أعد فتح التطبيق.')),
      );
}

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key, required this.state, required this.book,
      required this.quran});

  final AppState state;
  final Book book;
  final Quran quran;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('نور المسلم')),
      bottomNavigationBar: ads == null ? null : const BannerSlot(),
      body: SafeArea(
        child: GridView.builder(
          padding: const EdgeInsets.all(16),
          gridDelegate: SliverGridDelegateWithMaxCrossAxisExtent(
            maxCrossAxisExtent: 220,
            mainAxisExtent:
                MediaQuery.textScalerOf(context).scale(60) + 80,
            crossAxisSpacing: 12,
            mainAxisSpacing: 12,
          ),
          itemCount: sections.length,
          itemBuilder: (context, i) => _SectionCard(sections[i], state, book, quran),
        ),
      ),
    );
  }
}

class _SectionCard extends StatelessWidget {
  const _SectionCard(this.section, this.state, this.book, this.quran);

  final Section section;
  final AppState state;
  final Book book;
  final Quran quran;

  @override
  Widget build(BuildContext context) {
    final ready = section.builder != null;
    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () {
          if (!ready) {
            ScaffoldMessenger.of(context)
              ..hideCurrentSnackBar()
              ..showSnackBar(SnackBar(
                content: Text('قسم «${section.title}» قيد الإعداد'),
              ));
            return;
          }
          Navigator.of(context)
              .push(MaterialPageRoute<void>(
            builder: (_) => section.builder!(state, book, quran),
          ))
              .then((_) {
            if (section.adOnExit) ads?.showInterstitialIfDue();
          });
        },
        child: Opacity(
          opacity: ready ? 1 : 0.55,
          child: Padding(
            padding: const EdgeInsets.all(10),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(section.icon, size: 40, color: gold),
                const SizedBox(height: 8),
                Text(
                  section.title,
                  textAlign: TextAlign.center,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                if (!ready)
                  Text('قريبًا',
                      style: Theme.of(context).textTheme.bodySmall),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
