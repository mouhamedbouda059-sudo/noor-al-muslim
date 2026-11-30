import 'package:flutter/material.dart';

import '../app_state.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key, required this.state});

  final AppState state;

  static const _modes = {
    ThemeMode.system: 'تلقائي',
    ThemeMode.light: 'نهاري',
    ThemeMode.dark: 'ليلي',
  };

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
            ],
          ),
        ),
      ),
    );
  }
}
