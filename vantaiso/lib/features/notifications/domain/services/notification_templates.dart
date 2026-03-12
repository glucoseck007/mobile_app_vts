import '../entities/notification_entities.dart';

class NotificationTemplates {
  static const String _vehicleInspectionTitle = 'Nhắc nhở đăng kiểm xe';
  static const String _insuranceExpiryTitle = 'Nhắc nhở bảo hiểm TNDS';
  static const String _licenseExpiryTitle = 'Nhắc nhở gia hạn GPLX';

  /// Generate vehicle inspection notification message
  static String generateVehicleInspectionMessage({
    required String plateNumber,
    required DateTime expiryDate,
    String? centerName,
    String? centerAddress,
    String? centerPhone,
    bool isTestMode = false,
  }) {
    final formattedDate = _formatDate(expiryDate);
    final now = DateTime.now();
    final isExpired = expiryDate.isBefore(now);
    final daysRemaining = expiryDate.difference(now).inDays;

    // For test mode, check if vehicle is actually expired or expiring soon
    if (isTestMode) {
      if (isExpired) {
        final daysExpired = now.difference(expiryDate).inDays;
        return '⚠️ KHẨN CẤP: Xe biển số $plateNumber đã hết hạn đăng kiểm từ $daysExpired ngày trước (ngày $formattedDate). '
            'Vui lòng đưa xe đến Trung tâm đăng kiểm NGAY để tránh bị xử phạt!';
      } else if (daysRemaining <= 30) {
        return '⏰ Xe biển số $plateNumber sắp hết hạn đăng kiểm vào ngày $formattedDate (còn $daysRemaining ngày). '
            'Vui lòng sắp xếp đưa xe đi đăng kiểm sớm!';
      } else {
        // Skip notification for vehicles that are not expired or expiring soon
        return '';
      }
    }

    // Normal mode - standard notification
    // Format: Phương tiện sắp đến hết hạn đăng kiểm vào ngày DD/MM/YYYY.
    // Đề nghị đưa xe đến trung tâm đăng kiểm (TÊN TRUNG TÂM hoặc "trung tâm đăng kiểm gần nhất") để được thực hiện kiểm định
    final centerInfo = centerName != null && centerName.isNotEmpty
        ? centerName
        : 'trung tâm đăng kiểm gần nhất';

    return 'Phương tiện sắp đến hết hạn đăng kiểm vào ngày $formattedDate. '
        'Đề nghị đưa xe đến $centerInfo để được thực hiện kiểm định.';
  }

  /// Generate insurance expiry notification message
  static String generateInsuranceExpiryMessage() {
    return 'Bảo hiểm trách nhiệm dân sự của bạn sắp hết hạn. '
        'Vui lòng đến Trung tâm đăng kiểm hoặc đại lý bảo hiểm được ủy quyền để gia hạn bảo hiểm TNDS. '
        'Xin cảm ơn.';
  }

  /// Generate driver license expiry notification message
  static String generateLicenseExpiryMessage({required String licenseNumber}) {
    return 'Giấy phép lái xe (GPLX) số $licenseNumber của bạn sắp hết hạn. '
        'Vui lòng đến cơ quan có thẩm quyền để gia hạn giấy phép. '
        'Bạn cũng có thể gia hạn GPLX trực tuyến - mở ứng dụng để xem hướng dẫn chi tiết.';
  }

  /// Create notification data with proper template
  static NotificationData? createVehicleInspectionNotification({
    required VehicleInspectionNotification notification,
  }) {
    final isTestMode = notification.daysBefore == 0;

    final body = generateVehicleInspectionMessage(
      plateNumber: notification.plateNumber,
      expiryDate: notification.inspectionDueDate,
      centerName: notification.registrationCenterName,
      centerAddress: notification.registrationCenterAddress,
      centerPhone: notification.registrationCenterPhone,
      isTestMode: isTestMode,
    );

    // In test mode, skip notification if body is empty (vehicle not expired/expiring soon)
    if (isTestMode && body.isEmpty) {
      print(
        '   ⏭️  Skipping notification for ${notification.plateNumber} - not expired or expiring soon',
      );
      return null;
    }

    // Handle test mode: 0 days = 3 seconds for testing
    final scheduledDate = isTestMode
        ? DateTime.now().add(const Duration(seconds: 3))
        : notification.inspectionDueDate.subtract(
            Duration(days: notification.daysBefore),
          );

    final notificationId = _generateNotificationId(
      NotificationType.vehicleInspection,
      notification.vehicleId,
      notification.daysBefore,
    );

    print('🔔 Creating vehicle inspection notification:');
    print('   ID: $notificationId');
    print('   Plate: ${notification.plateNumber}');
    print('   Days before: ${notification.daysBefore}');
    print('   Scheduled for: $scheduledDate');
    print('   Test mode: $isTestMode');
    if (isTestMode) {
      final now = DateTime.now();
      final isExpired = notification.inspectionDueDate.isBefore(now);
      print('   Is Expired: $isExpired');
      if (isExpired) {
        final daysExpired = now
            .difference(notification.inspectionDueDate)
            .inDays;
        print('   Days Expired: $daysExpired');
      }
    }

    return NotificationData(
      id: notificationId,
      type: NotificationType.vehicleInspection,
      title: _vehicleInspectionTitle,
      body: body,
      scheduledDate: scheduledDate,
      status: NotificationStatus.scheduled,
      payload: {
        'vehicleId': notification.vehicleId,
        'plateNumber': notification.plateNumber,
        'inspectionDueDate': notification.inspectionDueDate.toIso8601String(),
        'daysBefore': notification.daysBefore,
        'type': 'vehicle_inspection',
      },
      createdAt: DateTime.now(),
    );
  }

  static NotificationData createInsuranceExpiryNotification({
    required InsuranceExpiryNotification notification,
  }) {
    final body = generateInsuranceExpiryMessage();

    // Handle test mode: 0 days = 3 seconds for testing
    final scheduledDate = notification.daysBefore == 0
        ? DateTime.now().add(const Duration(seconds: 3))
        : notification.insuranceExpiryDate.subtract(
            Duration(days: notification.daysBefore),
          );

    return NotificationData(
      id: _generateNotificationId(
        NotificationType.insuranceExpiry,
        notification.vehicleId,
        notification.daysBefore,
      ),
      type: NotificationType.insuranceExpiry,
      title: _insuranceExpiryTitle,
      body: body,
      scheduledDate: scheduledDate,
      status: NotificationStatus.scheduled,
      payload: {
        'vehicleId': notification.vehicleId,
        'plateNumber': notification.plateNumber,
        'insuranceExpiryDate': notification.insuranceExpiryDate
            .toIso8601String(),
        'daysBefore': notification.daysBefore,
        'type': 'insurance_expiry',
      },
      createdAt: DateTime.now(),
    );
  }

  static NotificationData createLicenseExpiryNotification({
    required LicenseExpiryNotification notification,
  }) {
    final body = generateLicenseExpiryMessage(
      licenseNumber: notification.licenseNumber,
    );

    // Handle test mode: 0 days = 3 seconds for testing
    final scheduledDate = notification.daysBefore == 0
        ? DateTime.now().add(const Duration(seconds: 3))
        : notification.licenseExpiryDate.subtract(
            Duration(days: notification.daysBefore),
          );

    return NotificationData(
      id: _generateNotificationId(
        NotificationType.licenseExpiry,
        notification.licenseId,
        notification.daysBefore,
      ),
      type: NotificationType.licenseExpiry,
      title: _licenseExpiryTitle,
      body: body,
      scheduledDate: scheduledDate,
      status: NotificationStatus.scheduled,
      payload: {
        'licenseId': notification.licenseId,
        'licenseNumber': notification.licenseNumber,
        'licenseExpiryDate': notification.licenseExpiryDate.toIso8601String(),
        'daysBefore': notification.daysBefore,
        'type': 'license_expiry',
      },
      createdAt: DateTime.now(),
    );
  }

  static String _generateNotificationId(
    NotificationType type,
    String entityId,
    int daysBefore,
  ) {
    final typePrefix = type.toString().split('.').last;
    return '${typePrefix}_${entityId}_${daysBefore}days_${DateTime.now().millisecondsSinceEpoch}';
  }

  static String _formatDate(DateTime date) {
    final day = date.day.toString().padLeft(2, '0');
    final month = date.month.toString().padLeft(2, '0');
    final year = date.year.toString();
    return '$day/$month/$year';
  }
}
