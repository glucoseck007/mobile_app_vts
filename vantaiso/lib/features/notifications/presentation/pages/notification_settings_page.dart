import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/widgets/loading_overlay.dart';
import '../../../../core/utils/error_toast.dart';
import '../providers/notification_provider.dart';
import '../../domain/entities/notification_entities.dart';
import '../../data/services/notification_integration_service.dart';
import '../../data/services/notification_service.dart';
import '../../data/services/notification_boot_service.dart';
import '../../data/services/smart_notification_scheduler.dart';

class NotificationSettingsPage extends ConsumerStatefulWidget {
  const NotificationSettingsPage({super.key});

  @override
  ConsumerState<NotificationSettingsPage> createState() =>
      _NotificationSettingsPageState();
}

class _NotificationSettingsPageState
    extends ConsumerState<NotificationSettingsPage> {
  bool _enableVehicleInspection = true;
  bool _enableInsuranceExpiry = true;
  bool _enableLicenseExpiry = true;

  List<int> _vehicleInspectionDays = [7, 14];
  List<int> _insuranceDays = [7, 14];
  List<int> _licenseDays = [30, 60];

  bool _isInitialized = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(notificationControllerProvider.notifier).loadPreferences();
    });
  }

  void _loadPreferencesOnce(Map<String, dynamic> preferences) {
    if (!_isInitialized && preferences.isNotEmpty) {
      setState(() {
        _enableVehicleInspection =
            preferences['enableVehicleInspection'] ?? true;
        _enableInsuranceExpiry = preferences['enableInsuranceExpiry'] ?? true;
        _enableLicenseExpiry = preferences['enableLicenseExpiry'] ?? true;
        _vehicleInspectionDays = List<int>.from(
          preferences['vehicleInspectionDays'] ?? [7, 14],
        );
        _insuranceDays = List<int>.from(
          preferences['insuranceDays'] ?? [7, 14],
        );
        _licenseDays = List<int>.from(preferences['licenseDays'] ?? [30, 60]);
        _isInitialized = true;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final notificationState = ref.watch(notificationControllerProvider);

    // Load preferences only once when they become available
    _loadPreferencesOnce(notificationState.preferences);

    if (notificationState.errorMessage != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        ErrorToast.show(context, notificationState.errorMessage!);
        ref.read(notificationControllerProvider.notifier).clearError();
      });
    }

    return LoadingOverlay(
      isLoading: notificationState.isLoading,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Cài đặt thông báo'),
          centerTitle: true,
          actions: [
            TextButton(onPressed: _saveSettings, child: const Text('Lưu')),
          ],
        ),
        body: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Boot restoration status indicator
              FutureBuilder<bool>(
                future: NotificationBootService.needsRestore(),
                builder: (context, snapshot) {
                  if (snapshot.data == true) {
                    return Card(
                      color: Colors.amber.shade50,
                      child: Padding(
                        padding: const EdgeInsets.all(12),
                        child: Row(
                          children: [
                            Icon(
                              Icons.info_outline,
                              color: Colors.amber.shade700,
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Text(
                                'Phát hiện thiết bị vừa khởi động lại. Thông báo sẽ được tự động restore.',
                                style: Theme.of(context).textTheme.bodySmall,
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  }
                  return const SizedBox.shrink();
                },
              ),
              const SizedBox(height: 8),
              // Test notification button
              Card(
                color: Colors.orange.shade50,
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(Icons.bug_report, color: Colors.orange.shade700),
                          const SizedBox(width: 8),
                          Text(
                            'Kiểm tra thông báo',
                            style: Theme.of(context).textTheme.titleMedium
                                ?.copyWith(
                                  fontWeight: FontWeight.bold,
                                  color: Colors.orange.shade700,
                                ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Test nội dung thông báo mới được cập nhật với format chuẩn',
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                      const SizedBox(height: 12),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          ElevatedButton.icon(
                            onPressed: _showTestNotification,
                            icon: const Icon(Icons.notifications_active),
                            label: const Text('Gửi ngay'),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.orange.shade700,
                              foregroundColor: Colors.white,
                            ),
                          ),
                          ElevatedButton.icon(
                            onPressed: _schedule10SecondTest,
                            icon: const Icon(Icons.schedule),
                            label: const Text('Schedule 10s'),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.blue.shade700,
                              foregroundColor: Colors.white,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      // Smart scheduler test buttons
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          ElevatedButton.icon(
                            onPressed: _testSmartScheduler7Days,
                            icon: const Icon(Icons.calendar_today),
                            label: const Text('Test 7 ngày (3 slot)'),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.green.shade700,
                              foregroundColor: Colors.white,
                            ),
                          ),
                          ElevatedButton.icon(
                            onPressed: _testSmartScheduler14Days,
                            icon: const Icon(Icons.event),
                            label: const Text('Test 14 ngày (3 slot)'),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.purple.shade700,
                              foregroundColor: Colors.white,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 24),
              _buildVehicleInspectionSection(),
              const SizedBox(height: 24),
              _buildInsuranceExpirySection(),
              const SizedBox(height: 24),
              _buildLicenseExpirySection(),
              const SizedBox(height: 24),
              _buildScheduledNotificationsSection(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildVehicleInspectionSection() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  Icons.car_repair,
                  color: Theme.of(context).colorScheme.primary,
                ),
                const SizedBox(width: 8),
                Text(
                  'Thông báo đăng kiểm xe',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const Spacer(),
                Switch(
                  value: _enableVehicleInspection,
                  onChanged: (value) {
                    setState(() {
                      _enableVehicleInspection = value;
                    });
                  },
                ),
              ],
            ),
            if (_enableVehicleInspection) ...[
              const SizedBox(height: 16),
              Text(
                'Nhắc nhở trước hạn đăng kiểm:',
                style: Theme.of(context).textTheme.bodyMedium,
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                children: [
                  // Test chip - 3 seconds (represented as 0 days with special handling)
                  FilterChip(
                    label: const Text('3 giây (test)'),
                    selected: _vehicleInspectionDays.contains(0),
                    onSelected: (selected) {
                      setState(() {
                        if (selected) {
                          if (!_vehicleInspectionDays.contains(0)) {
                            _vehicleInspectionDays.add(0);
                          }
                        } else {
                          _vehicleInspectionDays.remove(0);
                        }
                      });
                    },
                  ),
                  ...[7, 14, 30].map((days) {
                    return FilterChip(
                      label: Text('$days ngày'),
                      selected: _vehicleInspectionDays.contains(days),
                      onSelected: (selected) {
                        setState(() {
                          if (selected) {
                            if (!_vehicleInspectionDays.contains(days)) {
                              _vehicleInspectionDays.add(days);
                            }
                          } else {
                            _vehicleInspectionDays.remove(days);
                          }
                        });
                      },
                    );
                  }),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildInsuranceExpirySection() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  Icons.security,
                  color: Theme.of(context).colorScheme.primary,
                ),
                const SizedBox(width: 8),
                Text(
                  'Thông báo bảo hiểm TNDS',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const Spacer(),
                Switch(
                  value: _enableInsuranceExpiry,
                  onChanged: (value) {
                    setState(() {
                      _enableInsuranceExpiry = value;
                    });
                  },
                ),
              ],
            ),
            if (_enableInsuranceExpiry) ...[
              const SizedBox(height: 16),
              Text(
                'Nhắc nhở trước khi hết hạn bảo hiểm:',
                style: Theme.of(context).textTheme.bodyMedium,
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                children: [
                  // Test chip - 3 seconds
                  FilterChip(
                    label: const Text('3 giây (test)'),
                    selected: _insuranceDays.contains(0),
                    onSelected: (selected) {
                      setState(() {
                        if (selected) {
                          if (!_insuranceDays.contains(0)) {
                            _insuranceDays.add(0);
                          }
                        } else {
                          _insuranceDays.remove(0);
                        }
                      });
                    },
                  ),
                  ...[7, 14, 30].map((days) {
                    return FilterChip(
                      label: Text('$days ngày'),
                      selected: _insuranceDays.contains(days),
                      onSelected: (selected) {
                        setState(() {
                          if (selected) {
                            if (!_insuranceDays.contains(days)) {
                              _insuranceDays.add(days);
                            }
                          } else {
                            _insuranceDays.remove(days);
                          }
                        });
                      },
                    );
                  }),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildLicenseExpirySection() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.badge, color: Theme.of(context).colorScheme.primary),
                const SizedBox(width: 8),
                Text(
                  'Thông báo giấy phép lái xe',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const Spacer(),
                Switch(
                  value: _enableLicenseExpiry,
                  onChanged: (value) {
                    setState(() {
                      _enableLicenseExpiry = value;
                    });
                  },
                ),
              ],
            ),
            if (_enableLicenseExpiry) ...[
              const SizedBox(height: 16),
              Text(
                'Nhắc nhở trước khi hết hạn GPLX:',
                style: Theme.of(context).textTheme.bodyMedium,
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                children: [
                  // Test chip - 3 seconds
                  FilterChip(
                    label: const Text('3 giây (test)'),
                    selected: _licenseDays.contains(0),
                    onSelected: (selected) {
                      setState(() {
                        if (selected) {
                          if (!_licenseDays.contains(0)) {
                            _licenseDays.add(0);
                          }
                        } else {
                          _licenseDays.remove(0);
                        }
                      });
                    },
                  ),
                  ...[30, 60, 90].map((days) {
                    return FilterChip(
                      label: Text('$days ngày'),
                      selected: _licenseDays.contains(days),
                      onSelected: (selected) {
                        setState(() {
                          if (selected) {
                            if (!_licenseDays.contains(days)) {
                              _licenseDays.add(days);
                            }
                          } else {
                            _licenseDays.remove(days);
                          }
                        });
                      },
                    );
                  }),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildScheduledNotificationsSection() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  Icons.schedule,
                  color: Theme.of(context).colorScheme.primary,
                ),
                const SizedBox(width: 8),
                Text(
                  'Thông báo đã lên lịch',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const Spacer(),
                TextButton(
                  onPressed: () {
                    ref
                        .read(notificationControllerProvider.notifier)
                        .loadScheduledNotifications();
                  },
                  child: const Text('Làm mới'),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Consumer(
              builder: (context, ref, child) {
                final scheduledNotifications = ref.watch(
                  scheduledNotificationsProvider,
                );

                if (scheduledNotifications.isEmpty) {
                  return Text(
                    'Không có thông báo nào được lên lịch',
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                    ),
                  );
                }

                return Column(
                  children: scheduledNotifications.take(5).map((notification) {
                    return ListTile(
                      contentPadding: EdgeInsets.zero,
                      leading: Icon(_getNotificationIcon(notification.type)),
                      title: Text(notification.title),
                      subtitle: Text(
                        'Lên lịch: ${_formatDate(notification.scheduledDate)}',
                      ),
                      trailing: IconButton(
                        icon: const Icon(Icons.cancel),
                        onPressed: () {
                          ref
                              .read(notificationControllerProvider.notifier)
                              .cancelNotification(notification.id);
                        },
                      ),
                    );
                  }).toList(),
                );
              },
            ),
            if (ref.watch(scheduledNotificationsProvider).length > 5)
              TextButton(
                onPressed: () {
                  // Navigate to full notifications list
                },
                child: const Text('Xem tất cả'),
              ),
          ],
        ),
      ),
    );
  }

  IconData _getNotificationIcon(NotificationType type) {
    switch (type) {
      case NotificationType.vehicleInspection:
        return Icons.car_repair;
      case NotificationType.insuranceExpiry:
        return Icons.security;
      case NotificationType.licenseExpiry:
        return Icons.badge;
    }
  }

  String _formatDate(DateTime date) {
    return '${date.day.toString().padLeft(2, '0')}/${date.month.toString().padLeft(2, '0')}/${date.year}';
  }

  Future<void> _showTestNotification() async {
    try {
      print('🧪 Testing updated notification content...');

      final notificationService = NotificationService();
      await notificationService.initialize();

      // Test with updated content format
      const testPlateNumber = '29A-12345';
      final testExpiryDate = DateTime.now().add(const Duration(days: 15));
      final formattedDate = _formatDate(testExpiryDate);

      // Show immediate notification with new format
      await notificationService.showImmediateNotification(
        id: 'test_${DateTime.now().millisecondsSinceEpoch}',
        title: 'Nhắc nhở đăng kiểm xe',
        body:
            'Phương tiện sắp đến hết hạn đăng kiểm vào ngày $formattedDate. '
            'Đề nghị đưa xe đến trung tâm đăng kiểm gần nhất để được thực hiện kiểm định.',
        payload: {
          'type': 'vehicle_inspection',
          'plateNumber': testPlateNumber,
          'test': true,
        },
      );

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              '✅ Đã gửi thông báo test với format mới! Kiểm tra thanh thông báo.',
            ),
            backgroundColor: Colors.green,
            duration: Duration(seconds: 3),
          ),
        );
      }
    } catch (e) {
      print('❌ Error showing test notification: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Lỗi: ${e.toString()}'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  Future<void> _schedule10SecondTest() async {
    try {
      print('⏰ Scheduling 10-second test notification...');

      final notificationService = NotificationService();
      await notificationService.initialize();

      // Test with scheduled notification
      const testPlateNumber = '29A-67890';
      final testExpiryDate = DateTime.now().add(const Duration(days: 15));
      final formattedDate = _formatDate(testExpiryDate);
      final scheduledTime = DateTime.now().add(const Duration(seconds: 10));

      // Schedule notification for 10 seconds from now
      await notificationService.scheduleNotification(
        id: 'test_schedule_${DateTime.now().millisecondsSinceEpoch}',
        title: '🔔 TEST SCHEDULE - Nhắc nhở đăng kiểm xe',
        body:
            'Phương tiện sắp đến hết hạn đăng kiểm vào ngày $formattedDate. '
            'Đề nghị đưa xe đến trung tâm đăng kiểm gần nhất để được thực hiện kiểm định.',
        scheduledDate: scheduledTime,
        payload: {
          'type': 'vehicle_inspection',
          'plateNumber': testPlateNumber,
          'test': true,
          'scheduled': true,
        },
      );

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              '⏰ Đã schedule thông báo sau 10 giây!\n'
              'Sẽ hiển thị lúc: ${scheduledTime.hour}:${scheduledTime.minute}:${scheduledTime.second}',
            ),
            backgroundColor: Colors.blue.shade700,
            duration: const Duration(seconds: 5),
          ),
        );
      }

      // Log pending notifications
      await notificationService.logPendingNotifications();
    } catch (e) {
      print('❌ Error scheduling test notification: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Lỗi: ${e.toString()}'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  Future<void> _saveSettings() async {
    // Validate that at least one day is selected for each enabled notification type
    if (_enableVehicleInspection && _vehicleInspectionDays.isEmpty) {
      ErrorToast.show(
        context,
        'Vui lòng chọn ít nhất một khoảng thời gian cho thông báo đăng kiểm',
      );
      return;
    }

    if (_enableInsuranceExpiry && _insuranceDays.isEmpty) {
      ErrorToast.show(
        context,
        'Vui lòng chọn ít nhất một khoảng thời gian cho thông báo bảo hiểm',
      );
      return;
    }

    if (_enableLicenseExpiry && _licenseDays.isEmpty) {
      ErrorToast.show(
        context,
        'Vui lòng chọn ít nhất một khoảng thời gian cho thông báo GPLX',
      );
      return;
    }

    await ref
        .read(notificationControllerProvider.notifier)
        .updatePreferences(
          enableVehicleInspection: _enableVehicleInspection,
          enableInsuranceExpiry: _enableInsuranceExpiry,
          enableLicenseExpiry: _enableLicenseExpiry,
          vehicleInspectionDays: _vehicleInspectionDays,
          insuranceDays: _insuranceDays,
          licenseDays: _licenseDays,
        );

    // Refresh all notifications with new preferences
    try {
      final integrationService = NotificationIntegrationService();
      await integrationService.onPreferencesChanged(ref);

      // Debug: Log pending notifications
      print('🔍 Checking pending notifications after save...');
      await NotificationService().logPendingNotifications();
    } catch (e) {
      print(
        'Warning: Failed to refresh notifications with new preferences: $e',
      );
    }

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Đã lưu cài đặt thông báo và cập nhật lịch thông báo'),
          backgroundColor: Colors.green,
        ),
      );
    }
  }

  /// Test smart scheduler with 7 days notice (3 time slots per day)
  Future<void> _testSmartScheduler7Days() async {
    try {
      print('🧪 Testing smart scheduler: 7 days, 3 time slots');

      // Import the smart scheduler
      final smartScheduler = SmartNotificationScheduler();

      // Test data - simulate a vehicle expiring in 8 days
      final testExpiryDate = DateTime.now().add(const Duration(days: 8));
      const testPlateNumber = '29A-TEST7';
      const testVehicleId = 99991;

      await smartScheduler.scheduleVehicleReminders(
        expiryDate: testExpiryDate,
        notifyDays: [7], // Notify 7 days before
        vehicleId: testVehicleId,
        plateNumber: testPlateNumber,
        type: 'inspection',
        centerName: 'TT Đăng Kiểm Hà Nội',
      );

      if (mounted) {
        final formattedExpiry =
            '${testExpiryDate.day}/${testExpiryDate.month}/${testExpiryDate.year}';
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              '✅ Đã schedule 3 thông báo test!\n'
              'Xe: $testPlateNumber\n'
              'Hết hạn: $formattedExpiry\n'
              'Thông báo: 7 ngày trước (8h, 15h, 20h)\n\n'
              '💡 Kiểm tra danh sách thông báo đã lên lịch bên dưới',
            ),
            backgroundColor: Colors.green.shade700,
            duration: const Duration(seconds: 8),
          ),
        );
      }

      // Log pending notifications
      await NotificationService().logPendingNotifications();
    } catch (e) {
      print('❌ Error testing smart scheduler: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Lỗi: ${e.toString()}'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  /// Test smart scheduler with 14 days notice (3 time slots per day)
  Future<void> _testSmartScheduler14Days() async {
    try {
      print('🧪 Testing smart scheduler: 14 days, 3 time slots');

      final smartScheduler = SmartNotificationScheduler();

      // Test data - simulate insurance expiring in 15 days
      final testExpiryDate = DateTime.now().add(const Duration(days: 15));
      const testPlateNumber = '30B-TEST14';
      const testVehicleId = 99992;

      await smartScheduler.scheduleVehicleReminders(
        expiryDate: testExpiryDate,
        notifyDays: [14], // Notify 14 days before
        vehicleId: testVehicleId,
        plateNumber: testPlateNumber,
        type: 'insurance',
      );

      if (mounted) {
        final formattedExpiry =
            '${testExpiryDate.day}/${testExpiryDate.month}/${testExpiryDate.year}';
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              '✅ Đã schedule 3 thông báo test!\n'
              'Xe: $testPlateNumber\n'
              'Bảo hiểm hết hạn: $formattedExpiry\n'
              'Thông báo: 14 ngày trước (8h, 15h, 20h)\n\n'
              '💡 Kiểm tra danh sách thông báo đã lên lịch bên dưới',
            ),
            backgroundColor: Colors.purple.shade700,
            duration: const Duration(seconds: 8),
          ),
        );
      }

      // Log pending notifications
      await NotificationService().logPendingNotifications();
    } catch (e) {
      print('❌ Error testing smart scheduler: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Lỗi: ${e.toString()}'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }
}
