import 'package:flutter/material.dart';

TextTheme italicTextTheme(TextTheme source) {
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
