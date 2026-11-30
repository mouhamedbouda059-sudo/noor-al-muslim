import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:noor_al_muslim/app.dart';
import 'package:noor_al_muslim/app_state.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<AppState> makeState() async =>
    AppState(await SharedPreferences.getInstance());

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  testWidgets('الواجهة من اليمين إلى اليسار', (tester) async {
    await tester.pumpWidget(NoorApp(state: await makeState()));
    await tester.pumpAndSettle();
    final context = tester.element(find.text('نور المسلم'));
    expect(Directionality.of(context), TextDirection.rtl);
  });

  testWidgets('التنقل إلى السبحة والعد والتصفير', (tester) async {
    final state = await makeState();
    await tester.pumpWidget(NoorApp(state: state));
    await tester.pumpAndSettle();
    await tester.tap(find.text('السبحة الإلكترونية'));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('tasbih_button')));
    await tester.tap(find.byKey(const Key('tasbih_button')));
    await tester.pump();
    expect(state.count, 2);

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
    await tester.pumpWidget(NoorApp(state: state));
    await tester.pumpAndSettle();
    await tester.tap(find.text('الإعدادات'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('ليلي'));
    await tester.pumpAndSettle();
    final context = tester.element(find.text('المظهر'));
    expect(Theme.of(context).brightness, Brightness.dark);
  });
}
