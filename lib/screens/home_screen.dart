import 'package:flutter/material.dart';

import '../app_state.dart';
import '../book.dart';
import '../theme.dart';
import 'lists.dart';
import 'reader_screen.dart';
import 'settings_screen.dart';
import 'tasbih_screen.dart';

class Section {
  const Section(this.title, this.icon, [this.builder]);

  final String title;
  final IconData icon;

  /// فارغ يعني أن القسم لم يُبنَ بعد.
  final Widget Function(AppState state, Book book)? builder;
}

Widget _reader(AppState state, Book book, int index) => book.chapters.isEmpty
    ? const _LoadError()
    : ReaderScreen(state: state, chapter: book.chapters[index]);

final sections = <Section>[
  Section('أذكار الصباح', Icons.wb_sunny,
      (s, b) => _reader(s, b, Book.morning)),
  Section('أذكار المساء', Icons.nights_stay,
      (s, b) => _reader(s, b, Book.evening)),
  Section(
      'أذكار النوم والاستيقاظ',
      Icons.bedtime,
      (s, b) => ChaptersScreen(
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
      (s, b) => _reader(s, b, Book.afterPrayer)),
  Section(
      'الأدعية النبوية',
      Icons.volunteer_activism,
      (s, b) => ChaptersScreen(
            state: s,
            title: 'الأدعية النبوية',
            searchable: true,
            chapters: [
              for (final c in b.chapters)
                if (!Book.mainChapters.contains(c.index)) c,
            ],
          )),
  const Section('القرآن الكريم', Icons.menu_book),
  const Section('قصص الأنبياء', Icons.auto_stories),
  const Section('قصص الصحابة', Icons.groups),
  Section('السبحة الإلكترونية', Icons.touch_app,
      (s, b) => TasbihScreen(state: s)),
  const Section('مواقيت الصلاة', Icons.access_time),
  Section('المفضلة', Icons.favorite,
      (s, b) => FavoritesScreen(state: s, book: b)),
  Section('الإعدادات', Icons.settings, (s, b) => SettingsScreen(state: s)),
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
  const HomeScreen({super.key, required this.state, required this.book});

  final AppState state;
  final Book book;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('نور المسلم')),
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
          itemBuilder: (context, i) => _SectionCard(sections[i], state, book),
        ),
      ),
    );
  }
}

class _SectionCard extends StatelessWidget {
  const _SectionCard(this.section, this.state, this.book);

  final Section section;
  final AppState state;
  final Book book;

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
          Navigator.of(context).push(MaterialPageRoute<void>(
            builder: (_) => section.builder!(state, book),
          ));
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
