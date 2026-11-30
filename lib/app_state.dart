import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'book.dart';

/// حالة التطبيق: الإعدادات والسبحة والأذكار والمفضلة، مع حفظها محليًا.
class AppState extends ChangeNotifier {
  AppState(this._prefs, {DateTime Function()? now})
      : _now = now ?? DateTime.now {
    favorites = {...?_prefs?.getStringList('favorites')};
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
  final DateTime Function() _now;
  final Map<String, int> _done = {};
  final Map<int, int> _positions = {};
  final Map<int, String> _dates = {};

  late final Set<String> favorites;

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

  /// يبدأ تقدم الباب من جديد في كل يوم.
  void startChapter(Chapter chapter) {
    final today = _now().toIso8601String().substring(0, 10);
    final key = 'date_${chapter.index}';
    final last = _dates[chapter.index] ?? _prefs?.getString(key);
    if (last != null && last != today) _clear(chapter);
    _dates[chapter.index] = today;
    _prefs?.setString(key, today);
  }

  void resetChapter(Chapter chapter) {
    _clear(chapter);
    notifyListeners();
  }

  void _clear(Chapter chapter) {
    for (final dhikr in chapter.items) {
      _done[dhikr.id] = 0;
      _prefs?.remove('done_${dhikr.id}');
    }
    _positions[chapter.index] = 0;
    _prefs?.remove('position_${chapter.index}');
  }

  int doneFor(String id) => _done[id] ?? _prefs?.getInt('done_$id') ?? 0;

  void countDhikr(Dhikr dhikr) {
    final value = doneFor(dhikr.id);
    if (value >= dhikr.count) return;
    _done[dhikr.id] = value + 1;
    _prefs?.setInt('done_${dhikr.id}', value + 1);
    notifyListeners();
  }

  int positionFor(int chapter) =>
      _positions[chapter] ?? _prefs?.getInt('position_$chapter') ?? 0;

  void savePosition(int chapter, int index) {
    _positions[chapter] = index;
    _prefs?.setInt('position_$chapter', index);
  }

  bool isFavorite(String id) => favorites.contains(id);

  void toggleFavorite(String id) {
    if (!favorites.remove(id)) favorites.add(id);
    _prefs?.setStringList('favorites', favorites.toList());
    notifyListeners();
  }
}
