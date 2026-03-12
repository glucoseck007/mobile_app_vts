import 'package:flutter/material.dart';

const lightColorScheme = ColorScheme(
  brightness: Brightness.light,
  primary: Color(0xFF0066CC), // Main brand blue
  onPrimary: Colors.white,
  primaryContainer: Color(0xFFCCE5FF),
  onPrimaryContainer: Color(0xFF002D66),

  secondary: Color(0xFF4CAF50), // Accent green
  onSecondary: Colors.white,
  secondaryContainer: Color(0xFFC8E6C9),
  onSecondaryContainer: Color(0xFF1B5E20),

  tertiary: Color(0xFFFF9800), // Highlight orange
  onTertiary: Colors.white,
  tertiaryContainer: Color(0xFFFFE0B2),
  onTertiaryContainer: Color(0xFFE65100),

  error: Color(0xFFB00020),
  onError: Colors.white,

  surface: Colors.white,
  onSurface: Color(0xFF1C1C1C),
);

const darkColorScheme = ColorScheme(
  brightness: Brightness.dark,
  primary: Color(0xFF66B2FF),
  onPrimary: Color(0xFF003366),
  primaryContainer: Color(0xFF004C99),
  onPrimaryContainer: Color(0xFFCCE5FF),

  secondary: Color(0xFF80E27E),
  onSecondary: Color(0xFF003300),
  secondaryContainer: Color(0xFF2E7D32),
  onSecondaryContainer: Color(0xFFC8E6C9),

  tertiary: Color(0xFFFFB74D),
  onTertiary: Color(0xFF4A2600),
  tertiaryContainer: Color(0xFFEF6C00),
  onTertiaryContainer: Color(0xFFFFE0B2),

  error: Color(0xFFCF6679),
  onError: Color(0xFF1C1B1F),

  surface: Color(0xFF1E1E1E),
  onSurface: Color(0xFFEAEAEA),
);
