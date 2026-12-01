import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:noor_al_muslim/app.dart';
import 'package:noor_al_muslim/app_state.dart';
import 'package:noor_al_muslim/book.dart';
import 'package:noor_al_muslim/quran.dart';
import 'package:noor_al_muslim/screens/prayer_screen.dart';
import 'package:noor_al_muslim/stories.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<AppState> makeState() async =>
    AppState(await SharedPreferences.getInstance());

final book = Book.parse(File('assets/hisn.json').readAsStringSync());

final quran = Quran.parse(File('assets/quran.json').readAsStringSync());

Future<void> openSection(WidgetTester tester, String title) async {
  final target = find.byKey(Key('open_$title'));
  await tester.scrollUntilVisible(target, 200,
      scrollable: find.byType(Scrollable).first);
  await tester.ensureVisible(target);
  await tester.pumpAndSettle();
  await tester.tap(target);
  await tester.pumpAndSettle();
}

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  testWidgets('الواجهة من اليمين إلى اليسار', (tester) async {
    await tester.pumpWidget(NoorApp(state: await makeState(), book: book, quran: quran));
    await tester.pumpAndSettle();
    final context = tester.element(find.text('نور المسلم'));
    expect(Directionality.of(context), TextDirection.rtl);
  });

  testWidgets('التنقل إلى السبحة والعد والتصفير', (tester) async {
    final state = await makeState();
    await tester.pumpWidget(NoorApp(state: state, book: book, quran: quran));
    await tester.pumpAndSettle();
    await openSection(tester, 'السبحة الإلكترونية');

    await tester.tap(find.byKey(const Key('tasbih_button')));
    await tester.tap(find.byKey(const Key('tasbih_button')));
    await tester.pump();
    expect(state.count, 2);

    await tester.ensureVisible(
        find.text('إعادة التصفير', skipOffstage: false));
    await tester.pumpAndSettle();
    await tester.tap(find.text('إعادة التصفير'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('تصفير'));
    await tester.pumpAndSettle();
    expect(state.count, 0);
  });

  test('حفظ العدد لكل ذكر والإعدادات', () async {
    final first = await makeState();
    first.increment();
    first.selectDhikr(1);
    first.increment();
    first.increment();
    first.setThemeMode(ThemeMode.dark);
    first.setFontScale(1.4);

    final second = await makeState();
    expect(second.selectedDhikr, 1);
    expect(second.count, 2);
    expect(second.countFor(0), 1);
    expect(second.themeMode, ThemeMode.dark);
    expect(second.fontScale, 1.4);
  });

  testWidgets('تفعيل الوضع الليلي من الإعدادات', (tester) async {
    final state = await makeState();
    await tester.pumpWidget(NoorApp(state: state, book: book, quran: quran));
    await tester.pumpAndSettle();
    await openSection(tester, 'الإعدادات');
    await tester.tap(find.text('ليلي'));
    await tester.pumpAndSettle();
    final context = tester.element(find.text('المظهر'));
    expect(Theme.of(context).brightness, Brightness.dark);
  });

  test('ملف الأذكار كامل وأبوابه صحيحة', () {
    expect(book.chapters.length, 133);
    String title(int i) => normalizeArabic(book.chapters[i].title);
    expect(title(Book.waking), contains('الاستيقاظ'));
    expect(title(Book.afterPrayer), contains('بعد السلام'));
    expect(title(Book.morning), contains('الصباح'));
    expect(title(Book.evening), contains('المساء'));
    expect(title(Book.sleep), contains('النوم'));
    for (final d in book.chapters.expand((c) => c.items)) {
      expect(d.text, isNotEmpty, reason: d.id);
      expect(d.reference, isNotEmpty, reason: d.id);
      expect(d.count, greaterThan(0), reason: d.id);
    }
  });

  test('حفظ التقدم والمفضلة، والتقدم يبدأ من جديد في اليوم التالي', () async {
    final prefs = await SharedPreferences.getInstance();
    var today = DateTime(2026, 1, 1);
    final chapter = book.chapters[Book.morning];
    final dhikr = chapter.items.first;

    final first = AppState(prefs, now: () => today);
    first.startChapter(chapter);
    for (var i = 0; i < dhikr.count + 2; i++) {
      first.countDhikr(dhikr);
    }
    first.savePosition(chapter.index, 3);
    first.toggleFavorite(dhikr.id);

    final second = AppState(prefs, now: () => today);
    second.startChapter(chapter);
    expect(second.doneFor(dhikr.id), dhikr.count);
    expect(second.positionFor(chapter.index), 3);
    expect(second.isFavorite(dhikr.id), isTrue);

    today = DateTime(2026, 1, 2);
    second.startChapter(chapter);
    expect(second.doneFor(dhikr.id), 0);
    expect(second.positionFor(chapter.index), 0);
    expect(second.isFavorite(dhikr.id), isTrue);
  });

  testWidgets('قارئ الأذكار: العداد والتالي والمفضلة', (tester) async {
    final state = await makeState();
    await tester.pumpWidget(NoorApp(state: state, book: book, quran: quran));
    await tester.pumpAndSettle();
    await openSection(tester, 'أذكار الصباح');
    final chapter = book.chapters[Book.morning];

    await tester.tap(find.byKey(const Key('count_button')));
    await tester.pump();
    expect(state.doneFor(chapter.items[0].id), 1);

    await tester.tap(find.byTooltip('إضافة إلى المفضلة'));
    await tester.pump();
    expect(state.isFavorite(chapter.items[0].id), isTrue);

    await tester.tap(find.text('التالي'));
    await tester.pumpAndSettle();
    expect(find.text('2 من ${chapter.items.length}'), findsOneWidget);
    expect(state.positionFor(chapter.index), 1);
  });

  testWidgets('البحث في الأدعية دون تشكيل', (tester) async {
    await tester.pumpWidget(NoorApp(state: await makeState(), book: book, quran: quran));
    await tester.pumpAndSettle();
    await openSection(tester, 'الأدعية النبوية');
    await tester.enterText(find.byType(TextField), 'السفر');
    await tester.pumpAndSettle();
    expect(find.byType(ListTile), findsWidgets);
    await tester.enterText(find.byType(TextField), 'زززز');
    await tester.pumpAndSettle();
    expect(find.text('لا توجد نتائج'), findsOneWidget);
  });

  test('المصحف كامل ومقاطع القصص داخل السور', () {
    expect(quran.surahs.length, 114);
    expect(quran.surahs.fold<int>(0, (n, s) => n + s.verses.length), 6236);
    for (final p in stories.expand((s) => s.chapters)) {
      expect(p.from, inInclusiveRange(1, p.to), reason: p.title);
      expect(p.to, lessThanOrEqualTo(quran.surahs[p.surah - 1].verses.length),
          reason: p.title);
    }
  });

  testWidgets('البحث عن سورة وفتحها وحفظ الموضع', (tester) async {
    final state = await makeState();
    await tester.pumpWidget(NoorApp(state: state, book: book, quran: quran));
    await tester.pumpAndSettle();
    await openSection(tester, 'القرآن الكريم');
    await tester.enterText(find.byType(TextField), '112');
    await tester.pumpAndSettle();
    await tester.tap(find.text('عدد الآيات: 4'));
    await tester.pumpAndSettle();
    expect(state.lastSurah, 112);
    expect(state.readingVerse('surah_112'), 1);
  });

  test('مواقيت نواكشوط مرتبة وتتغير مع المذهب', () {
    final date = DateTime(2026, 1, 15);
    final times = prayerTimes(18.0858, -15.9785, date, 'mwl', false);
    expect(times.length, 5);
    for (var i = 1; i < times.length; i++) {
      expect(times[i].$2.isAfter(times[i - 1].$2), isTrue);
    }
    // الظهر في نواكشوط قرابة 13:00 بتوقيت غرينتش.
    expect(times[1].$2.toUtc().hour, inInclusiveRange(12, 13));
    final hanafi = prayerTimes(18.0858, -15.9785, date, 'mwl', true);
    expect(hanafi[2].$2.isAfter(times[2].$2), isTrue);
  });

  testWidgets('الرئيسية على هاتف صغير بأكبر خط دون تجاوز', (tester) async {
    tester.view.physicalSize = const Size(320, 640);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final state = await makeState();
    state.setFontScale(AppState.maxScale);
    await tester.pumpWidget(NoorApp(state: state, book: book, quran: quran));
    await tester.pumpAndSettle();
    for (final title in ['أذكار الصباح', 'السبحة الإلكترونية']) {
      await openSection(tester, title);
      expect(tester.takeException(), isNull);
      await tester.tap(find.byType(BackButton));
      await tester.pumpAndSettle();
    }
  });

  test('مكافأة السبحة الذهبية تنتهي بعد يوم', () async {
    final prefs = await SharedPreferences.getInstance();
    var now = DateTime(2026, 1, 1);
    final state = AppState(prefs, now: () => now);
    expect(state.goldActive, isFalse);
    state.unlockGold();
    expect(state.goldActive, isTrue);
    now = now.add(const Duration(hours: 25));
    expect(state.goldActive, isFalse);
  });
}
