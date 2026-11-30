import 'package:flutter/material.dart';

import '../app_state.dart';
import '../theme.dart';
import 'settings_screen.dart';
import 'tasbih_screen.dart';

class Section {
  const Section(this.title, this.icon, [this.builder]);

  final String title;
  final IconData icon;

  /// فارغ يعني أن القسم لم يُبنَ بعد.
  final Widget Function(AppState state)? builder;
}

final sections = <Section>[
  Section('السبحة الإلكترونية', Icons.touch_app,
      (s) => TasbihScreen(state: s)),
  Section('الإعدادات', Icons.settings, (s) => SettingsScreen(state: s)),
  const Section('أذكار الصباح', Icons.wb_sunny),
  const Section('أذكار المساء', Icons.nights_stay),
  const Section('أذكار النوم والاستيقاظ', Icons.bedtime),
  const Section('أذكار بعد الصلاة', Icons.mosque),
  const Section('القرآن الكريم', Icons.menu_book),
  const Section('الأدعية النبوية', Icons.volunteer_activism),
  const Section('قصص الأنبياء', Icons.auto_stories),
  const Section('قصص الصحابة', Icons.groups),
  const Section('مواقيت الصلاة', Icons.access_time),
  const Section('المفضلة', Icons.favorite),
];

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key, required this.state});

  final AppState state;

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
          itemBuilder: (context, i) => _SectionCard(sections[i], state),
        ),
      ),
    );
  }
}

class _SectionCard extends StatelessWidget {
  const _SectionCard(this.section, this.state);

  final Section section;
  final AppState state;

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
            builder: (_) => section.builder!(state),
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
