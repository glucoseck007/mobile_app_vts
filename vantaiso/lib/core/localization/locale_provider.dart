import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final localProvider = StateProvider<Locale>((ref) {
  return const Locale('vi', 'VN');
});
