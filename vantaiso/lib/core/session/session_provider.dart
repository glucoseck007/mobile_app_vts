import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:vantaiso/core/session/session.dart';
import 'package:vantaiso/core/session/session_controller.dart';
import 'package:vantaiso/core/storage/secure_storage.dart';

/// Global provider for session state.
final sessionProvider = StateNotifierProvider<SessionController, Session?>((
  ref,
) {
  final storage = ref.read(secureStorageProvider);
  return SessionController(storage);
});
