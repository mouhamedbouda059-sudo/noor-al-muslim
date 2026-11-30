import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

class Surah {
  const Surah(this.number, this.name, this.verses);

  final int number;
  final String name;
  final List<String> verses;
}

/// نص «تنزيل» العثماني من assets/quran.json كما هو دون تعديل.
class Quran {
  const Quran(this.surahs, this.notice);

  final List<Surah> surahs;
  final String notice;

  static Quran parse(String source) {
    final data = jsonDecode(source) as Map<String, dynamic>;
    final list = data['surahs'] as List;
    return Quran([
      for (var i = 0; i < list.length; i++)
        Surah(i + 1, list[i]['name'] as String,
            List<String>.from(list[i]['verses'] as List)),
    ], data['notice'] as String);
  }

  static Future<Quran> load() async {
    try {
      return parse(await rootBundle.loadString('assets/quran.json'));
    } catch (e) {
      debugPrint('تعذر تحميل المصحف: $e');
      return const Quran([], '');
    }
  }
}
