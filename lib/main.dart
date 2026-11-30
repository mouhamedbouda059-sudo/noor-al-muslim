import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'ads.dart';
import 'app.dart';
import 'app_state.dart';
import 'book.dart';
import 'quran.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  SharedPreferences? prefs;
  try {
    prefs = await SharedPreferences.getInstance();
  } catch (e) {
    // يعمل التطبيق دون حفظ إذا تعذر الوصول إلى التخزين.
    debugPrint('تعذر فتح التخزين المحلي: $e');
  }
  final book = await Book.load();
  final quran = await Quran.load();
  runApp(NoorApp(state: AppState(prefs), book: book, quran: quran));
  if (!kIsWeb && defaultTargetPlatform == TargetPlatform.android) {
    ads = AdsService()..init();
  }
}
