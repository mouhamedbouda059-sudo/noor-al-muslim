import 'package:flutter/material.dart';

import '../ads.dart';
import '../app_state.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key, required this.state});

  final AppState state;

  static const _modes = {
    ThemeMode.system: 'تلقائي',
    ThemeMode.light: 'نهاري',
    ThemeMode.dark: 'ليلي',
  };

  void _notify(BuildContext context, String message) {
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    final titles = Theme.of(context).textTheme.titleMedium;
    return Scaffold(
      appBar: AppBar(title: const Text('الإعدادات')),
      body: SafeArea(
        child: ListenableBuilder(
          listenable: state,
          builder: (context, _) => ListView(
            padding: const EdgeInsets.all(20),
            children: [
              Text('المظهر', style: titles),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                children: [
                  for (final entry in _modes.entries)
                    ChoiceChip(
                      label: Text(entry.value),
                      selected: state.themeMode == entry.key,
                      onSelected: (_) => state.setThemeMode(entry.key),
                    ),
                ],
              ),
              const Divider(height: 40),
              Text('حجم الخط', style: titles),
              Slider(
                min: AppState.minScale,
                max: AppState.maxScale,
                divisions: 7,
                value: state.fontScale,
                label: state.fontScale.toStringAsFixed(1),
                onChanged: state.setFontScale,
              ),
              const Text('هذا مثال على حجم الخط المختار.'),
              if (ads != null) ...[
                const Divider(height: 40),
                ListTile(
                  leading: const Icon(Icons.card_giftcard),
                  title: const Text('سبحة ذهبية لمدة 24 ساعة'),
                  subtitle: Text(state.goldActive
                      ? 'مفعلة الآن'
                      : 'اختياري: شاهد إعلانًا لتفعيلها'),
                  enabled: !state.goldActive,
                  onTap: () {
                    if (!ads!.showRewarded(state.unlockGold)) {
                      _notify(context, 'لا يوجد إعلان جاهز، حاول لاحقًا');
                    }
                  },
                ),
                ListTile(
                  leading: const Icon(Icons.privacy_tip),
                  title: const Text('خيارات خصوصية الإعلانات'),
                  onTap: () async {
                    final shown = await ads!.showPrivacyOptions();
                    if (!shown && context.mounted) {
                      _notify(context, 'لا توجد خيارات مطلوبة في منطقتك');
                    }
                  },
                ),
              ],
              const Divider(height: 40),
              Text('المصادر', style: titles),
              const SizedBox(height: 8),
              const Text(
                'القرآن: مشروع تنزيل (tanzil.net)، حقوق النشر © 2007-2021، '
                'رخصة CC BY 3.0، منقول دون تعديل.\n'
                'الأذكار: حصن المسلم، من ملف asellam/HisnElMuslim.\n'
                'الخطوط: Tajawal وAmiri وAmiri Quran، رخصة OFL.\n'
                'التلاوة: مشاري العفاسي عبر Islamic Network.',
              ),
            ],
          ),
        ),
      ),
    );
  }
}
