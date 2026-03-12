import 'package:flutter/material.dart';

TextTheme buildAppTextTheme(BuildContext context) {
  // ignore: deprecated_member_use
  final scale = MediaQuery.of(context).textScaleFactor;

  return TextTheme(
    displayLarge: TextStyle(
      // H1
      fontSize: 32 * scale,
      fontWeight: FontWeight.bold,
      letterSpacing: -0.5,
    ),
    displayMedium: TextStyle(
      // H2
      fontSize: 28 * scale,
      fontWeight: FontWeight.bold,
    ),
    displaySmall: TextStyle(
      // H3
      fontSize: 24 * scale,
      fontWeight: FontWeight.w600,
    ),
    headlineMedium: TextStyle(
      // Title
      fontSize: 20 * scale,
      fontWeight: FontWeight.w600,
    ),
    headlineSmall: TextStyle(
      // Subtitle
      fontSize: 18 * scale,
      fontWeight: FontWeight.w500,
      // Color will be inherited from theme
    ),
    bodyLarge: TextStyle(
      // Body
      fontSize: 16 * scale,
      fontWeight: FontWeight.normal,
    ),
    bodyMedium: TextStyle(
      // Normal
      fontSize: 14 * scale,
      fontWeight: FontWeight.normal,
    ),
    bodySmall: TextStyle(
      // Small/secondary
      fontSize: 12 * scale,
      // Color will be inherited from theme
    ),
    labelLarge: TextStyle(
      // Bold
      fontSize: 16 * scale,
      fontWeight: FontWeight.bold,
    ),
    labelMedium: TextStyle(
      // Medium
      fontSize: 14 * scale,
      fontWeight: FontWeight.w500,
    ),
  );
}
