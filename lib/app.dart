import 'package:flutter/material.dart';

import 'pages/splash_page.dart';

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'HabitTracker',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        scaffoldBackgroundColor: const Color(0xFFF0F0DE),
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF257B58)),
        fontFamily: 'OpenSans',
        textTheme: _italicTextTheme(ThemeData.light().textTheme),
      ),
      home: const SplashPage(),
    );
  }
}

TextTheme _italicTextTheme(TextTheme source) {
  TextStyle? italic(TextStyle? style) =>
      style?.copyWith(fontFamily: 'OpenSans', fontStyle: FontStyle.italic);

  return source.copyWith(
    displayLarge: italic(source.displayLarge),
    displayMedium: italic(source.displayMedium),
    displaySmall: italic(source.displaySmall),
    headlineLarge: italic(source.headlineLarge),
    headlineMedium: italic(source.headlineMedium),
    headlineSmall: italic(source.headlineSmall),
    titleLarge: italic(source.titleLarge),
    titleMedium: italic(source.titleMedium),
    titleSmall: italic(source.titleSmall),
    bodyLarge: italic(source.bodyLarge),
    bodyMedium: italic(source.bodyMedium),
    bodySmall: italic(source.bodySmall),
    labelLarge: italic(source.labelLarge),
    labelMedium: italic(source.labelMedium),
    labelSmall: italic(source.labelSmall),
  );
}
