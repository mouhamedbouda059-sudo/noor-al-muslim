// يلتقط صور الشاشات لمراجعة التصميم.
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:noor_al_muslim/app.dart';
import 'package:noor_al_muslim/app_state.dart';
import 'package:noor_al_muslim/book.dart';
import 'package:noor_al_muslim/quran.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<void> loadFont(String family, List<String> paths) async {
  final loader = FontLoader(family);
  for (final path in paths) {
    loader.addFont(
        Future.value(ByteData.sublistView(File(path).readAsBytesSync())));
  }
  await loader.load();
}

void main() {
  testWidgets('screenshots', (tester) async {
    await tester.runAsync(() async {
      const f = 'assets/fonts';
      await loadFont('Tajawal', [
        '$f/Tajawal-Regular.ttf',
        '$f/Tajawal-Medium.ttf',
        '$f/Tajawal-Bold.ttf',
      ]);
      await loadFont(
          'Amiri', ['$f/Amiri-Regular.ttf', '$f/Amiri-Bold.ttf']);
      await loadFont('AmiriQuran', ['$f/AmiriQuran-Regular.ttf']);
      await loadFont('MaterialIcons', [
        '${Platform.environment['FLUTTER_ROOT']}'
            '/bin/cache/artifacts/material_fonts/MaterialIcons-Regular.otf',
      ]);
    });
    tester.view.physicalSize = const Size(780, 1688);
    tester.view.devicePixelRatio = 2;
    addTearDown(tester.view.reset);
    // ignore: invalid_use_of_visible_for_testing_member
    SharedPreferences.setMockInitialValues({});
    final state = AppState(await SharedPreferences.getInstance());
    final book = Book.parse(File('assets/hisn.json').readAsStringSync());
    final quran = Quran.parse(File('assets/quran.json').readAsStringSync());
    await tester.pumpWidget(NoorApp(state: state, book: book, quran: quran));
    await tester.pumpAndSettle();

    Future<void> shot(String name) => expectLater(
        find.byType(MaterialApp), matchesGoldenFile('shots/$name.png'));

    Future<void> tap(Finder finder) async {
      await tester.ensureVisible(finder);
      await tester.pumpAndSettle();
      await tester.tap(finder);
      await tester.pumpAndSettle();
    }

    Future<void> screen(String title, String name) async {
      await tap(find.byKey(Key('open_$title')));
      await shot(name);
      await tester.tap(find.byType(BackButton));
      await tester.pumpAndSettle();
    }

    await shot('1_home');
    await screen('أذكار الصباح', '2_adhkar');
    await tap(find.byKey(const Key('open_القرآن الكريم')));
    await tester.enterText(find.byType(TextField), '112');
    await tester.pumpAndSettle();
    await tap(find.text('عدد الآيات: 4'));
    await shot('3_quran');
    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
    await screen('مواقيت الصلاة', '4_prayer');
    for (var i = 0; i < 12; i++) {
      state.increment();
    }
    await screen('السبحة الإلكترونية', '5_tasbih');
    state.setThemeMode(ThemeMode.dark);
    await tester.pumpAndSettle();
    await shot('6_home_dark');
  });
}
