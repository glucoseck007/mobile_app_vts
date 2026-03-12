import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../features/notifications/data/services/notification_boot_service.dart';

/// Widget wrapper để check và restore notifications khi app khởi động
class NotificationRestoreWrapper extends ConsumerStatefulWidget {
  final Widget child;

  const NotificationRestoreWrapper({super.key, required this.child});

  @override
  ConsumerState<NotificationRestoreWrapper> createState() =>
      _NotificationRestoreWrapperState();
}

class _NotificationRestoreWrapperState
    extends ConsumerState<NotificationRestoreWrapper> {
  bool _hasCheckedRestore = false;

  @override
  void initState() {
    super.initState();
    // Check và restore notifications sau khi app khởi động
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _checkAndRestore();
    });
  }

  Future<void> _checkAndRestore() async {
    if (_hasCheckedRestore) return;
    _hasCheckedRestore = true;

    try {
      // Đợi một chút để đảm bảo app đã khởi động hoàn toàn
      await Future.delayed(const Duration(seconds: 2));

      // Kiểm tra widget vẫn còn mounted trước khi sử dụng ref
      if (!mounted) {
        print('⚠️  Widget disposed before restore check');
        return;
      }

      // Check và restore nếu cần
      await NotificationBootService.checkAndRestoreNotifications(ref);
    } catch (e) {
      print('❌ Error in notification restore wrapper: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return widget.child;
  }
}
