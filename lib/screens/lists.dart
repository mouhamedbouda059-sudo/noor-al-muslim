import 'package:flutter/material.dart';

import '../app_state.dart';
import '../book.dart';
import '../quran.dart';
import 'quran_screens.dart';
import 'reader_screen.dart';

void _open(BuildContext context, AppState state, Chapter chapter,
    [int? index]) {
  Navigator.of(context).push(MaterialPageRoute<void>(
    builder: (_) => ReaderScreen(
      state: state,
      chapter: chapter,
      initialIndex: index,
    ),
  ));
}

/// قائمة أبواب، مع البحث عند تفعيله.
class ChaptersScreen extends StatefulWidget {
  const ChaptersScreen({
    super.key,
    required this.state,
    required this.title,
    required this.chapters,
    this.searchable = false,
  });

  final AppState state;
  final String title;
  final List<Chapter> chapters;
  final bool searchable;

  @override
  State<ChaptersScreen> createState() => _ChaptersScreenState();
}

class _ChaptersScreenState extends State<ChaptersScreen> {
  String query = '';

  @override
  Widget build(BuildContext context) {
    final q = normalizeArabic(query);
    final results = widget.chapters
        .where((c) => normalizeArabic(c.title).contains(q))
        .toList();
    return Scaffold(
      appBar: AppBar(title: Text(widget.title)),
      body: SafeArea(
        child: Column(
          children: [
            if (widget.searchable)
              Padding(
                padding: const EdgeInsets.all(12),
                child: TextField(
                  decoration: const InputDecoration(
                    hintText: 'ابحث في الأبواب',
                    prefixIcon: Icon(Icons.search),
                    border: OutlineInputBorder(),
                  ),
                  onChanged: (value) => setState(() => query = value),
                ),
              ),
            Expanded(
              child: results.isEmpty
                  ? const Center(child: Text('لا توجد نتائج'))
                  : ListView.builder(
                      padding: const EdgeInsets.all(8),
                      itemCount: results.length,
                      itemBuilder: (context, i) => Card(
                        child: ListTile(
                          title: Text(results[i].title),
                          subtitle: Text(
                              'عدد الأذكار: ${results[i].items.length}'),
                          onTap: () =>
                              _open(context, widget.state, results[i]),
                        ),
                      ),
                    ),
            ),
          ],
        ),
      ),
    );
  }
}

class FavoritesScreen extends StatelessWidget {
  const FavoritesScreen(
      {super.key,
      required this.state,
      required this.book,
      required this.quran});

  final AppState state;
  final Book book;
  final Quran quran;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('المفضلة')),
      body: SafeArea(
        child: ListenableBuilder(
          listenable: state,
          builder: (context, _) {
            final saved = [
              for (final chapter in book.chapters)
                for (var i = 0; i < chapter.items.length; i++)
                  if (state.isFavorite(chapter.items[i].id)) (chapter, i),
            ];
            final verses = [
              for (final surah in quran.surahs)
                for (var v = 1; v <= surah.verses.length; v++)
                  if (state.isFavorite('q:${surah.number}:$v')) (surah, v),
            ];
            if (saved.isEmpty && verses.isEmpty) {
              return const Center(child: Text('لم تضف شيئًا إلى المفضلة بعد'));
            }
            return ListView.builder(
              padding: const EdgeInsets.all(8),
              itemCount: saved.length + verses.length,
              itemBuilder: (context, i) {
                if (i >= saved.length) {
                  final (surah, verse) = verses[i - saved.length];
                  return Card(
                    child: ListTile(
                      title: Text(surah.verses[verse - 1],
                          maxLines: 2, overflow: TextOverflow.ellipsis),
                      subtitle: Text('${surah.name}: $verse'),
                      trailing: IconButton(
                        tooltip: 'إزالة من المفضلة',
                        icon: const Icon(Icons.delete_outline),
                        onPressed: () => state
                            .toggleFavorite('q:${surah.number}:$verse'),
                      ),
                      onTap: () => openSurah(context, state, surah, verse),
                    ),
                  );
                }
                final (chapter, index) = saved[i];
                final dhikr = chapter.items[index];
                return Card(
                  child: ListTile(
                    title: Text(dhikr.text,
                        maxLines: 2, overflow: TextOverflow.ellipsis),
                    subtitle: Text(chapter.title),
                    trailing: IconButton(
                      tooltip: 'إزالة من المفضلة',
                      icon: const Icon(Icons.delete_outline),
                      onPressed: () => state.toggleFavorite(dhikr.id),
                    ),
                    onTap: () => _open(context, state, chapter, index),
                  ),
                );
              },
            );
          },
        ),
      ),
    );
  }
}
