import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// حالة التطبيق: الإعدادات والسبحة، مع حفظها محليًا.
class AppState extends ChangeNotifier {
  AppState(this._prefs) {
    final mode = _prefs?.getString(_themeKey);
    themeMode = ThemeMode.values.firstWhere(
      (m) => m.name == mode,
      orElse: () => ThemeMode.system,
    );
    fontScale =
        (_prefs?.getDouble(_fontKey) ?? 1.0).clamp(minScale, maxScale);
    final saved = _prefs?.getInt(_dhikrKey) ?? 0;
    selectedDhikr = saved >= 0 && saved < adhkar.length ? saved : 0;
  }

  static const minScale = 0.9;
  static const maxScale = 1.6;
  static const adhkar = [
    'سبحان الله',
    'الحمد لله',
    'الله أكبر',
    'لا إله إلا الله',
    'أستغفر الله',
  ];

  static const _themeKey = 'theme_mode';
  static const _fontKey = 'font_scale';
  static const _dhikrKey = 'tasbih_selected';

  final SharedPreferences? _prefs;
  final Map<int, int> _counts = {};

  late ThemeMode themeMode;
  late double fontScale;
  late int selectedDhikr;

  int get count => countFor(selectedDhikr);

  int countFor(int i) =>
      _counts[i] ?? _prefs?.getInt('tasbih_count_$i') ?? 0;

  void setThemeMode(ThemeMode mode) {
    themeMode = mode;
    _prefs?.setString(_themeKey, mode.name);
    notifyListeners();
  }

  void setFontScale(double value) {
    fontScale = value.clamp(minScale, maxScale);
    _prefs?.setDouble(_fontKey, fontScale);
    notifyListeners();
  }

  void selectDhikr(int i) {
    if (i < 0 || i >= adhkar.length) return;
    selectedDhikr = i;
    _prefs?.setInt(_dhikrKey, i);
    notifyListeners();
  }

  void increment() => _setCount(count + 1);

  void reset() => _setCount(0);

  void _setCount(int value) {
    _counts[selectedDhikr] = value;
    _prefs?.setInt('tasbih_count_$selectedDhikr', value);
    notifyListeners();
  }
}
