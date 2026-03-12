import 'dart:async';
import 'dart:developer' as dev;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:jwt_decoder/jwt_decoder.dart';
import '../../features/auth/data/repositories/token_repository.dart';
import '../../features/auth/domain/usecases/logout_usecase.dart';

/// Service that monitors JWT token expiry and automatically logs out users
class TokenExpiryMonitorService {
  final TokenRepository _tokenRepository;
  final LogoutUsecase _logoutUsecase;
  Timer? _monitorTimer;
  StreamController<bool>? _logoutController;

  TokenExpiryMonitorService(this._tokenRepository, this._logoutUsecase);

  /// Stream that emits when automatic logout occurs
  Stream<bool> get onAutoLogout =>
      _logoutController?.stream ?? const Stream.empty();

  /// Start monitoring token expiry
  void startMonitoring() {
    dev.log('Starting token expiry monitoring service');

    _logoutController = StreamController<bool>.broadcast();

    // Check every 30 seconds for token expiry
    _monitorTimer = Timer.periodic(const Duration(seconds: 30), (timer) {
      _checkTokenExpiry();
    });

    // Also do an immediate check
    _checkTokenExpiry();
  }

  /// Stop monitoring token expiry
  void stopMonitoring() {
    dev.log('Stopping token expiry monitoring service');

    _monitorTimer?.cancel();
    _monitorTimer = null;

    _logoutController?.close();
    _logoutController = null;
  }

  /// Check if token has expired and logout if necessary
  Future<void> _checkTokenExpiry() async {
    try {
      final accessToken = await _tokenRepository.getAccessToken();

      if (accessToken == null) {
        // No token means user is not logged in, stop monitoring
        dev.log('No access token found, stopping monitoring');
        stopMonitoring();
        return;
      }

      // Check if token is expired
      if (JwtDecoder.isExpired(accessToken)) {
        dev.log('Access token has expired, performing automatic logout');

        // Perform logout
        await _performAutoLogout();
      } else {
        // Check if token will expire soon (within 5 minutes)
        try {
          final expiryDate = JwtDecoder.getExpirationDate(accessToken);
          final timeUntilExpiry = expiryDate.difference(DateTime.now());

          if (timeUntilExpiry.inMinutes <= 5) {
            dev.log(
              'Access token will expire in ${timeUntilExpiry.inMinutes} minutes',
            );

            // If token expires in less than 1 minute, logout immediately
            if (timeUntilExpiry.inMinutes < 1) {
              dev.log(
                'Access token expires very soon, performing automatic logout',
              );
              await _performAutoLogout();
            }
          } else {
            // Log occasionally that monitoring is active
            dev.log(
              'Token monitoring active. Token expires in ${timeUntilExpiry.inMinutes} minutes',
            );
          }
        } catch (e) {
          dev.log('Error parsing token expiry date: $e');
          // If we can't parse the expiry date, logout for safety
          await _performAutoLogout();
        }
      }
    } catch (e) {
      dev.log('Error checking token expiry: $e');
      // On error, continue monitoring but don't logout
    }
  }

  /// Perform automatic logout
  Future<void> _performAutoLogout() async {
    try {
      // Execute logout usecase to clear session
      await _logoutUsecase.execute();

      // Notify listeners about auto logout
      _logoutController?.add(true);

      // Stop monitoring after logout
      stopMonitoring();
    } catch (e) {
      dev.log('Error during automatic logout: $e');
    }
  }

  void dispose() {
    stopMonitoring();
  }
}

/// Provider for TokenExpiryMonitorService
final tokenExpiryMonitorProvider = Provider<TokenExpiryMonitorService>((ref) {
  final tokenRepository = ref.watch(tokenRepoProvider);
  final logoutUsecase = ref.watch(logoutUsecaseProvider);

  return TokenExpiryMonitorService(tokenRepository, logoutUsecase);
});

/// Provider for auto logout stream
final autoLogoutStreamProvider = StreamProvider<bool>((ref) {
  final monitorService = ref.watch(tokenExpiryMonitorProvider);
  return monitorService.onAutoLogout;
});
