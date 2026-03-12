import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:vantaiso/core/session/session_provider.dart';
import 'package:vantaiso/core/session/session_controller.dart';
import 'package:vantaiso/core/services/firebase_messaging_service.dart';
import '../../data/repositories/auth_repository.dart';

class LogoutUsecase {
  final SessionController sessionController;
  final AuthRepository authRepository;

  LogoutUsecase(this.sessionController, this.authRepository);

  Future<void> execute() async {
    try {
      // Clear FCM token refresh callback
      FirebaseMessagingService().setOnTokenRefreshCallback(null);

      // Delete FCM token from backend to stop receiving notifications
      try {
        await authRepository.deleteFcmToken();
        print('✅ FCM token deleted from backend');
      } catch (e) {
        print('⚠️  Failed to delete FCM token from backend: $e');
      }

      // Call backend to invalidate JWT token
      await authRepository.logout();
    } catch (e) {
      // Even if backend call fails, we should still clear local session
      // Log the error but don't throw to prevent logout from failing
      print('Failed to logout from backend: $e');
    } finally {
      // Delete local FCM token
      try {
        await FirebaseMessagingService().deleteToken();
      } catch (e) {
        print('⚠️  Failed to delete local FCM token: $e');
      }

      // Always clear local session
      await sessionController.clearSession();
    }
  }
}

final logoutUsecaseProvider = Provider<LogoutUsecase>((ref) {
  final sessionController = ref.watch(sessionProvider.notifier);
  final authRepository = ref.watch(authRepositoryProvider);
  return LogoutUsecase(sessionController, authRepository);
});
