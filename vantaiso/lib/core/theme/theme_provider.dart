import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'color_schemes.dart';
import 'typography.dart';

final themeProvider = StateProvider<ThemeMode>((ref) => ThemeMode.system);

ThemeData buildLightTheme(BuildContext context) => ThemeData(
  colorScheme: lightColorScheme,
  textTheme: buildAppTextTheme(context),
  useMaterial3: true,
  appBarTheme: const AppBarTheme(
    systemOverlayStyle: SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.dark,
      statusBarBrightness: Brightness.light,
      systemNavigationBarColor: Colors.transparent,
      systemNavigationBarIconBrightness: Brightness.dark,
    ),
  ),
);

ThemeData buildDarkTheme(BuildContext context) => ThemeData(
  colorScheme: darkColorScheme,
  textTheme: buildAppTextTheme(context),
  useMaterial3: true,
  appBarTheme: const AppBarTheme(
    systemOverlayStyle: SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.light,
      statusBarBrightness: Brightness.dark,
      systemNavigationBarColor: Colors.transparent,
      systemNavigationBarIconBrightness: Brightness.light,
    ),
  ),
);
