import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

import 'app_state.dart';
import 'book.dart';
import 'quran.dart';
import 'screens/home_screen.dart';
import 'theme.dart';

class NoorApp extends StatelessWidget {
  const NoorApp({super.key, required this.state, required this.book,
      required this.quran});

  final AppState state;
  final Book book;
  final Quran quran;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: state,
      builder: (context, _) => MaterialApp(
        title: 'نور المسلم',
        debugShowCheckedModeBanner: false,
        locale: const Locale('ar'),
        supportedLocales: const [Locale('ar')],
        localizationsDelegates: GlobalMaterialLocalizations.delegates,
        theme: buildTheme(Brightness.light),
        darkTheme: buildTheme(Brightness.dark),
        themeMode: state.themeMode,
        builder: (context, child) {
          final media = MediaQuery.of(context);
          final system = media.textScaler.scale(1);
          return MediaQuery(
            data: media.copyWith(
              textScaler: TextScaler.linear(system * state.fontScale),
            ),
            child: child!,
          );
        },
        home: HomeScreen(state: state, book: book, quran: quran),
      ),
    );
  }
}
