import 'dart:async';

import 'package:dartz/dartz.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:vantaiso/core/error/api_error.dart';
import 'package:vantaiso/core/services/firebase_messaging_service.dart';
import 'package:vantaiso/core/session/session_provider.dart';
import 'package:vantaiso/features/auth/data/dtos/request/login_request_dto.dart';

import '../../../../core/session/session_controller.dart';
import '../../data/repositories/auth_repository.dart';

class LoginUsecase {
  final AuthRepository repository;
  final SessionController sessionController;

  LoginUsecase(this.repository, this.sessionController);

  Future<Either<ApiError, void>> execute(LoginRequestDto dto) async {
    try {
      final session = await repository.login(dto);
      await sessionController.setSession(session);

      // Non-critical: run in background so login is never blocked.
      unawaited(_syncFcmTokenInBackground());

      return const Right(null);
    } catch (e) {
      if (e is ApiError) {
        return Left(e);
      }
      return Left(ApiError.unknownError(message: e.toString()));
    }
  }

  Future<void> _syncFcmTokenInBackground() async {
    try {
      print('[FCM] Post-login token sync started');
      final fcmService = FirebaseMessagingService();

      final fcmToken = await fcmService
          .getToken()
          .timeout(const Duration(seconds: 8));

      if (fcmToken == null || fcmToken.isEmpty) {
        print('[FCM] Token is null/empty, skip backend update');
        return;
      }

      await repository
          .updateFcmToken(fcmToken)
          .timeout(const Duration(seconds: 8));

      print('[FCM] Token synced to backend');

      fcmService.setOnTokenRefreshCallback((newToken) async {
        try {
          await repository
              .updateFcmToken(newToken)
              .timeout(const Duration(seconds: 8));
          print('[FCM] Refreshed token synced to backend');
        } catch (e) {
          print('[FCM] Failed to sync refreshed token: $e');
        }
      });
    } catch (e) {
      print('[FCM] Post-login token sync failed (non-critical): $e');
    }
  }
}

final loginUsecaseProvider = Provider<LoginUsecase>((ref) {
  final repo = ref.watch(authRepositoryProvider);
  final session = ref.watch(sessionProvider.notifier);
  return LoginUsecase(repo, session);
});
