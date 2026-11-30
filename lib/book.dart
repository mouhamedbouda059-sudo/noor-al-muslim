import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

class Dhikr {
  const Dhikr(this.id, this.text, this.count, this.reference);

  /// «رقم الباب:رقم الذكر»، ويستخدم لحفظ التقدم والمفضلة.
  final String id;
  final String text;
  final int count;
  final String reference;

  String get shareText => '$text\n\nالمصدر: $reference\n(حصن المسلم)';
}

class Chapter {
  const Chapter(this.index, this.title, this.items);

  final int index;
  final String title;
  final List<Dhikr> items;
}

/// كتاب «حصن المسلم» من الملف المرفق داخل التطبيق.
class Book {
  const Book(this.chapters);

  // أرقام الأبواب في assets/hisn.json، وتتحقق منها الاختبارات.
  static const waking = 0;
  static const afterPrayer = 24;
  static const morning = 26;
  static const evening = 27;
  static const sleep = 28;
  static const mainChapters = {waking, afterPrayer, morning, evening, sleep};

  final List<Chapter> chapters;

  static Book parse(String source) {
    final data = jsonDecode(source) as Map<String, dynamic>;
    final chapters = <Chapter>[];
    for (final entry in data.entries) {
      final c = chapters.length;
      final list = (entry.value as Map<String, dynamic>)['Adhkar'] as List;
      chapters.add(Chapter(c, entry.key, [
        for (var i = 0; i < list.length; i++)
          Dhikr(
            '$c:$i',
            (list[i]['Text'] as String).trim(),
            list[i]['Count'] as int,
            (list[i]['Reference'] as String).trim(),
          ),
      ]));
    }
    return Book(chapters);
  }

  static Future<Book> load() async {
    try {
      return parse(await rootBundle.loadString('assets/hisn.json'));
    } catch (e) {
      debugPrint('تعذر تحميل الأذكار: $e');
      return const Book([]);
    }
  }
}

/// يحذف التشكيل ويوحد الحروف المتشابهة لتسهيل البحث.
String normalizeArabic(String text) => text
    .replaceAll(RegExp('[ـً-ٰٟ]'), '')
    .replaceAll(RegExp('[أإآ]'), 'ا')
    .replaceAll('ى', 'ي')
    .replaceAll('ة', 'ه')
    .trim();
