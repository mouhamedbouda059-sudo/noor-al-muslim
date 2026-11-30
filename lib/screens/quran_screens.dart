import 'package:flutter/material.dart';

import '../app_state.dart';
import '../book.dart' show normalizeArabic;
import '../quran.dart';
import '../stories.dart';
import 'verses_screen.dart';

void openSurah(BuildContext context, AppState state, Surah surah,
    [int? verse]) {
  state.saveLastSurah(surah.number);
  Navigator.of(context).push(MaterialPageRoute<void>(
    builder: (_) => VersesScreen(
      state: state,
      surah: surah,
      title: 'سورة ${surah.name}',
      saveKey: 'surah_${surah.number}',
      initialVerse: verse,
      audio: true,
    ),
  ));
}

class QuranScreen extends StatefulWidget {
  const QuranScreen({super.key, required this.state, required this.quran});

  final AppState state;
  final Quran quran;

  @override
  State<QuranScreen> createState() => _QuranScreenState();
}

class _QuranScreenState extends State<QuranScreen> {
  String query = '';

  @override
  Widget build(BuildContext context) {
    final q = normalizeArabic(query);
    final surahs = widget.quran.surahs
        .where((s) => '${s.number}' == q || normalizeArabic(s.name).contains(q))
        .toList();
    return Scaffold(
      appBar: AppBar(title: const Text('القرآن الكريم')),
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(12),
              child: TextField(
                decoration: const InputDecoration(
                  hintText: 'ابحث باسم السورة أو رقمها',
                  prefixIcon: Icon(Icons.search),
                  border: OutlineInputBorder(),
                ),
                onChanged: (v) => setState(() => query = v),
              ),
            ),
            ListenableBuilder(
              listenable: widget.state,
              builder: (context, _) {
                final last = widget.state.lastSurah;
                if (last == null || last > widget.quran.surahs.length) {
                  return const SizedBox.shrink();
                }
                final surah = widget.quran.surahs[last - 1];
                final verse =
                    widget.state.readingVerse('surah_$last') ?? 1;
                return TextButton.icon(
                  icon: const Icon(Icons.bookmark),
                  label: Text('متابعة القراءة: ${surah.name}، الآية $verse'),
                  onPressed: () => openSurah(context, widget.state, surah),
                );
              },
            ),
            Expanded(
              child: surahs.isEmpty
                  ? const Center(child: Text('لا توجد نتائج'))
                  : ListView.builder(
                      itemCount: surahs.length,
                      itemBuilder: (context, i) => ListTile(
                        leading: CircleAvatar(
                            child: Text('${surahs[i].number}')),
                        title: Text(surahs[i].name),
                        subtitle: Text(
                            'عدد الآيات: ${surahs[i].verses.length}'),
                        onTap: () =>
                            openSurah(context, widget.state, surahs[i]),
                      ),
                    ),
            ),
          ],
        ),
      ),
    );
  }
}

class StoriesScreen extends StatelessWidget {
  const StoriesScreen({super.key, required this.state, required this.quran});

  final AppState state;
  final Quran quran;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('قصص الأنبياء من القرآن')),
      body: SafeArea(
        child: quran.surahs.isEmpty
            ? const Center(child: Text('تعذر تحميل النص'))
            : ListView(
                padding: const EdgeInsets.all(8),
                children: [
                  for (var s = 0; s < stories.length; s++)
                    Card(
                      child: ExpansionTile(
                        title: Text(
                            'قصة ${stories[s].prophet} عليه السلام'),
                        children: [
                          for (var c = 0; c < stories[s].chapters.length; c++)
                            _chapter(context, s, c),
                        ],
                      ),
                    ),
                ],
              ),
      ),
    );
  }

  Widget _chapter(BuildContext context, int s, int c) {
    final p = stories[s].chapters[c];
    final surah = quran.surahs[p.surah - 1];
    return ListTile(
      title: Text(p.title),
      subtitle: Text('${surah.name}: ${p.from} – ${p.to}'),
      onTap: () => Navigator.of(context).push(MaterialPageRoute<void>(
        builder: (_) => VersesScreen(
          state: state,
          surah: surah,
          from: p.from,
          to: p.to,
          title: p.title,
          saveKey: 'story_${s}_$c',
        ),
      )),
    );
  }
}
