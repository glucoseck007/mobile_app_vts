enum VehicleType {
  car('CAR', 'Xe ô tô'),
  bus('BUS', 'Xe buýt'),
  truck('TRUCK', 'Xe tải'),
  motorbike('MOTORBIKE', 'Xe máy');

  const VehicleType(this.value, this.displayName);

  final String value;
  final String displayName;

  static VehicleType fromString(String value) {
    return VehicleType.values.firstWhere(
      (type) => type.value == value.toUpperCase(),
      orElse: () => VehicleType.car,
    );
  }
}

class Vehicle {
  final int id;
  final String plateNumber;
  final VehicleType vehicleType;
  final int? manufactureYear;
  final String? chassisNumber;
  final String? engineNumber;
  final String? color;
  final DateTime createdAt;
  final String? message;

  // Related entity IDs from backend
  final int? registrationId;
  final int? insuranceId;
  final int? maintenanceId;

  // Optional fields for detailed vehicle information (legacy)
  final DateTime? registrationIssueDate;
  final DateTime? registrationExpiryDate;
  final int? registrationNotifyDays;
  final String? registrationCenter;
  final DateTime? insuranceDate;
  final DateTime? insuranceExpiryDate;
  final int? insuranceNotifyDays;
  final DateTime? lastMaintenanceDate;
  final int? lastKilometerAtMaintenanceDate;

  const Vehicle({
    required this.id,
    required this.plateNumber,
    required this.vehicleType,
    this.manufactureYear,
    this.chassisNumber,
    this.engineNumber,
    required this.createdAt,
    this.color,
    this.message,
    this.registrationId,
    this.insuranceId,
    this.maintenanceId,
    this.registrationIssueDate,
    this.registrationExpiryDate,
    this.registrationNotifyDays,
    this.registrationCenter,
    this.insuranceDate,
    this.insuranceExpiryDate,
    this.insuranceNotifyDays,
    this.lastMaintenanceDate,
    this.lastKilometerAtMaintenanceDate,
  });

  Vehicle copyWith({
    int? id,
    String? plateNumber,
    VehicleType? vehicleType,
    int? manufactureYear,
    String? chassisNumber,
    String? engineNumber,
    String? color,
    DateTime? createdAt,
    String? message,
    int? registrationId,
    int? insuranceId,
    int? maintenanceId,
    DateTime? registrationIssueDate,
    DateTime? registrationExpiryDate,
    int? registrationNotifyDays,
    String? registrationCenter,
    DateTime? insuranceDate,
    DateTime? insuranceExpiryDate,
    int? insuranceNotifyDays,
    DateTime? lastMaintenanceDate,
    int? lastKilometerAtMaintenanceDate,
  }) {
    return Vehicle(
      id: id ?? this.id,
      plateNumber: plateNumber ?? this.plateNumber,
      vehicleType: vehicleType ?? this.vehicleType,
      manufactureYear: manufactureYear ?? this.manufactureYear,
      chassisNumber: chassisNumber ?? this.chassisNumber,
      engineNumber: engineNumber ?? this.engineNumber,
      color: color ?? this.color,
      createdAt: createdAt ?? this.createdAt,
      message: message ?? this.message,
      registrationId: registrationId ?? this.registrationId,
      insuranceId: insuranceId ?? this.insuranceId,
      maintenanceId: maintenanceId ?? this.maintenanceId,
      registrationIssueDate:
          registrationIssueDate ?? this.registrationIssueDate,
      registrationExpiryDate:
          registrationExpiryDate ?? this.registrationExpiryDate,
      registrationNotifyDays:
          registrationNotifyDays ?? this.registrationNotifyDays,
      registrationCenter: registrationCenter ?? this.registrationCenter,
      insuranceDate: insuranceDate ?? this.insuranceDate,
      insuranceExpiryDate: insuranceExpiryDate ?? this.insuranceExpiryDate,
      insuranceNotifyDays: insuranceNotifyDays ?? this.insuranceNotifyDays,
      lastMaintenanceDate: lastMaintenanceDate ?? this.lastMaintenanceDate,
      lastKilometerAtMaintenanceDate:
          lastKilometerAtMaintenanceDate ?? this.lastKilometerAtMaintenanceDate,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is Vehicle && other.id == id;
  }

  @override
  int get hashCode => id.hashCode;

  @override
  String toString() {
    return 'Vehicle(id: $id, plateNumber: $plateNumber, vehicleType: $vehicleType)';
  }
}
