import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'app.dart';
import 'app_state.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  SharedPreferences? prefs;
  try {
    prefs = await SharedPreferences.getInstance();
  } catch (e) {
    // يعمل التطبيق دون حفظ إذا تعذر الوصول إلى التخزين.
    debugPrint('تعذر فتح التخزين المحلي: $e');
  }
  runApp(NoorApp(state: AppState(prefs)));
}
