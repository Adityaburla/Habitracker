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
        textTheme: ThemeData.light().textTheme.apply(
          fontFamily: 'OpenSans',
        ),
      ),
      home: const SplashPage(),
    );
  }
}
