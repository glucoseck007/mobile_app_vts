import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../services/token_expiry_monitor_service.dart';
import '../session/session_provider.dart';

/// Widget that manages token expiry monitoring and handles auto-logout
class TokenExpiryManager extends ConsumerStatefulWidget {
  final Widget child;

  const TokenExpiryManager({super.key, required this.child});

  @override
  ConsumerState<TokenExpiryManager> createState() => _TokenExpiryManagerState();
}

class _TokenExpiryManagerState extends ConsumerState<TokenExpiryManager> {
  @override
  void initState() {
    super.initState();

    // Listen to session changes and start/stop monitoring accordingly
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _handleSessionChange();
    });
  }

  void _handleSessionChange() {
    final session = ref.read(sessionProvider);
    final monitorService = ref.read(tokenExpiryMonitorProvider);

    if (session != null) {
      // User is logged in, start monitoring
      monitorService.startMonitoring();
    } else {
      // User is not logged in, stop monitoring
      monitorService.stopMonitoring();
    }
  }

  @override
  Widget build(BuildContext context) {
    // Listen to session changes
    ref.listen(sessionProvider, (previous, next) {
      _handleSessionChange();
    });

    // Listen to auto-logout events
    ref.listen(autoLogoutStreamProvider, (previous, next) {
      next.whenData((autoLoggedOut) {
        if (autoLoggedOut && context.mounted) {
          // Navigate to login page first
          context.go('/login');

          // Show notification about auto logout after navigation
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (context.mounted) {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text(
                    "Phiên đăng nhập đã hết hạn. Vui lòng đăng nhập lại.",
                  ),
                  backgroundColor: Colors.orange,
                  duration: Duration(seconds: 3),
                ),
              );
            }
          });
        }
      });
    });

    return widget.child;
  }

  @override
  void dispose() {
    // Clean up monitoring service when widget is disposed
    ref.read(tokenExpiryMonitorProvider).dispose();
    super.dispose();
  }
}

/// Provider that manages token expiry monitoring lifecycle
final tokenExpiryManagerProvider = Provider<void>((ref) {
  final session = ref.watch(sessionProvider);
  final monitorService = ref.read(tokenExpiryMonitorProvider);

  if (session != null) {
    // User is logged in, start monitoring
    monitorService.startMonitoring();
  } else {
    // User is not logged in, stop monitoring
    monitorService.stopMonitoring();
  }
});
