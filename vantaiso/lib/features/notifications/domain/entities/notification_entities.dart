enum NotificationType { vehicleInspection, insuranceExpiry, licenseExpiry }

enum NotificationStatus { scheduled, sent, cancelled }

class NotificationData {
  final String id;
  final NotificationType type;
  final String title;
  final String body;
  final DateTime scheduledDate;
  final NotificationStatus status;
  final Map<String, dynamic> payload;
  final DateTime createdAt;

  const NotificationData({
    required this.id,
    required this.type,
    required this.title,
    required this.body,
    required this.scheduledDate,
    required this.status,
    required this.payload,
    required this.createdAt,
  });

  NotificationData copyWith({
    String? id,
    NotificationType? type,
    String? title,
    String? body,
    DateTime? scheduledDate,
    NotificationStatus? status,
    Map<String, dynamic>? payload,
    DateTime? createdAt,
  }) {
    return NotificationData(
      id: id ?? this.id,
      type: type ?? this.type,
      title: title ?? this.title,
      body: body ?? this.body,
      scheduledDate: scheduledDate ?? this.scheduledDate,
      status: status ?? this.status,
      payload: payload ?? this.payload,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}

class VehicleInspectionNotification {
  final String vehicleId;
  final String plateNumber;
  final DateTime inspectionDueDate;
  final String? registrationCenterName;
  final String? registrationCenterAddress;
  final String? registrationCenterPhone;
  final int daysBefore;

  const VehicleInspectionNotification({
    required this.vehicleId,
    required this.plateNumber,
    required this.inspectionDueDate,
    this.registrationCenterName,
    this.registrationCenterAddress,
    this.registrationCenterPhone,
    required this.daysBefore,
  });
}

class InsuranceExpiryNotification {
  final String vehicleId;
  final String plateNumber;
  final DateTime insuranceExpiryDate;
  final int daysBefore;

  const InsuranceExpiryNotification({
    required this.vehicleId,
    required this.plateNumber,
    required this.insuranceExpiryDate,
    required this.daysBefore,
  });
}

class LicenseExpiryNotification {
  final String licenseId;
  final String licenseNumber;
  final DateTime licenseExpiryDate;
  final int daysBefore;

  const LicenseExpiryNotification({
    required this.licenseId,
    required this.licenseNumber,
    required this.licenseExpiryDate,
    required this.daysBefore,
  });
}
