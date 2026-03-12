import 'vehicle.dart';

class VehicleDetail {
  final int id;
  final String plateNumber;
  final VehicleType vehicleType;
  final int? manufactureYear;
  final String? color;
  final String? chassisNumber;
  final String? engineNumber;
  final DateTime createdAt;
  final VehicleInspection? inspection;
  final VehicleMaintenance? maintenance;
  final VehicleInsurance? insurance;

  const VehicleDetail({
    required this.id,
    required this.plateNumber,
    required this.vehicleType,
    this.manufactureYear,
    this.color,
    this.chassisNumber,
    this.engineNumber,
    required this.createdAt,
    this.inspection,
    this.maintenance,
    this.insurance,
  });

  VehicleDetail copyWith({
    int? id,
    String? plateNumber,
    VehicleType? vehicleType,
    int? manufactureYear,
    String? color,
    String? chassisNumber,
    String? engineNumber,
    DateTime? createdAt,
    VehicleInspection? inspection,
    VehicleMaintenance? maintenance,
    VehicleInsurance? insurance,
  }) {
    return VehicleDetail(
      id: id ?? this.id,
      plateNumber: plateNumber ?? this.plateNumber,
      vehicleType: vehicleType ?? this.vehicleType,
      manufactureYear: manufactureYear ?? this.manufactureYear,
      color: color ?? this.color,
      chassisNumber: chassisNumber ?? this.chassisNumber,
      engineNumber: engineNumber ?? this.engineNumber,
      createdAt: createdAt ?? this.createdAt,
      inspection: inspection ?? this.inspection,
      maintenance: maintenance ?? this.maintenance,
      insurance: insurance ?? this.insurance,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is VehicleDetail && other.id == id;
  }

  @override
  int get hashCode => id.hashCode;
}

class VehicleInspection {
  final DateTime inspectionDate;
  final DateTime expiryDate;
  final String inspectionLocation;
  final List<String> certificateImageUrls;
  final int reminderDays;

  const VehicleInspection({
    required this.inspectionDate,
    required this.expiryDate,
    required this.inspectionLocation,
    required this.certificateImageUrls,
    required this.reminderDays,
  });

  VehicleInspection copyWith({
    DateTime? inspectionDate,
    DateTime? expiryDate,
    String? inspectionLocation,
    List<String>? certificateImageUrls,
    int? reminderDays,
  }) {
    return VehicleInspection(
      inspectionDate: inspectionDate ?? this.inspectionDate,
      expiryDate: expiryDate ?? this.expiryDate,
      inspectionLocation: inspectionLocation ?? this.inspectionLocation,
      certificateImageUrls: certificateImageUrls ?? this.certificateImageUrls,
      reminderDays: reminderDays ?? this.reminderDays,
    );
  }

  bool get isExpiringSoon {
    final now = DateTime.now();
    final reminderDate = expiryDate.subtract(Duration(days: reminderDays));
    return now.isAfter(reminderDate) && now.isBefore(expiryDate);
  }

  bool get isExpired {
    return DateTime.now().isAfter(expiryDate);
  }
}

class VehicleMaintenance {
  final int? id;
  final DateTime mostRecentMaintenanceDate;
  final int odometer;

  const VehicleMaintenance({
    this.id,
    required this.mostRecentMaintenanceDate,
    required this.odometer,
  });

  VehicleMaintenance copyWith({
    int? id,
    DateTime? mostRecentMaintenanceDate,
    int? odometer,
  }) {
    return VehicleMaintenance(
      id: id ?? this.id,
      mostRecentMaintenanceDate:
          mostRecentMaintenanceDate ?? this.mostRecentMaintenanceDate,
      odometer: odometer ?? this.odometer,
    );
  }
}

class VehicleInsurance {
  final DateTime purchaseDate;
  final DateTime expiryDate;
  final List<String> certificateImageUrls;
  final int reminderDays;

  const VehicleInsurance({
    required this.purchaseDate,
    required this.expiryDate,
    required this.certificateImageUrls,
    required this.reminderDays,
  });

  VehicleInsurance copyWith({
    DateTime? purchaseDate,
    DateTime? expiryDate,
    List<String>? certificateImageUrls,
    int? reminderDays,
  }) {
    return VehicleInsurance(
      purchaseDate: purchaseDate ?? this.purchaseDate,
      expiryDate: expiryDate ?? this.expiryDate,
      certificateImageUrls: certificateImageUrls ?? this.certificateImageUrls,
      reminderDays: reminderDays ?? this.reminderDays,
    );
  }

  bool get isExpiringSoon {
    final now = DateTime.now();
    final reminderDate = expiryDate.subtract(Duration(days: reminderDays));
    return now.isAfter(reminderDate) && now.isBefore(expiryDate);
  }

  bool get isExpired {
    return DateTime.now().isAfter(expiryDate);
  }
}
