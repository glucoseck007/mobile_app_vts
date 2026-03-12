class VehicleResponseDto {
  final int id;
  final String plateNumber;
  final String
  vehicleType; // CAR, BUS, TRUCK, MOTORBIKE (LicenseType enum from backend)
  final int? manufactureYear;
  final String? color;
  final String? chassisNumber;
  final String? engineNumber;
  final DateTime createdAt;
  final String? message;

  // Related entity IDs from backend
  final int? registrationId;
  final int? insuranceId;
  final int? maintenanceId;

  // Optional detailed fields for full vehicle response (legacy fields)
  final DateTime? registrationIssueDate;
  final DateTime? registrationExpiryDate;
  final int? registrationNotifyDays;
  final String? registrationCenter;
  final DateTime? insuranceDate;
  final DateTime? insuranceExpiryDate;
  final int? insuranceNotifyDays;
  final DateTime? lastMaintenanceDate;
  final int? lastKilometerAtMaintenanceDate;

  VehicleResponseDto({
    required this.id,
    required this.plateNumber,
    required this.vehicleType,
    this.manufactureYear,
    this.color,
    this.chassisNumber,
    this.engineNumber,
    required this.createdAt,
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

  factory VehicleResponseDto.fromJson(Map<String, dynamic> json) {
    final registration =
        json['registration'] is Map<String, dynamic>
            ? json['registration'] as Map<String, dynamic>
            : <String, dynamic>{};

    return VehicleResponseDto(
      id: json['id'] as int,
      plateNumber: json['plateNumber'] as String,
      vehicleType: json['vehicleType'] as String,
      manufactureYear: json['manufactureYear'] as int?,
      color: json['color'] as String?, // Nullable
      chassisNumber:
          _readString(json, const [
            'chassisNumber',
            'vinNumber',
            'chassis_no',
            'chassis_number',
          ]) ??
          _readString(registration, const ['chassisNumber', 'vinNumber']),
      engineNumber:
          _readString(json, const [
            'engineNumber',
            'engineNo',
            'engine_no',
            'engine_number',
            'machineNumber',
            'motorNumber',
          ]) ??
          _readString(registration, const [
            'engineNumber',
            'engineNo',
            'engine_number',
          ]),
      createdAt: DateTime.parse(json['createdAt'] as String),
      message: json['message'] as String?, // Nullable
      // Related entity IDs from backend
      registrationId: json['registrationId'] as int?,
      insuranceId: json['insuranceId'] as int?,
      maintenanceId: json['maintenanceId'] as int?,

      // Legacy detailed fields (may not be present in basic list response)
      registrationIssueDate: json['registrationIssueDate'] != null
          ? DateTime.parse(json['registrationIssueDate'] as String)
          : null,
      registrationExpiryDate: json['registrationExpiryDate'] != null
          ? DateTime.parse(json['registrationExpiryDate'] as String)
          : null,
      registrationNotifyDays: json['registrationNotifyDays'] is List
          ? (json['registrationNotifyDays'] as List).isNotEmpty
                ? (json['registrationNotifyDays'] as List).first as int?
                : null
          : json['registrationNotifyDays'] as int?,
      registrationCenter: json['registrationCenter'] as String?,
      insuranceDate: json['insuranceDate'] != null
          ? DateTime.parse(json['insuranceDate'] as String)
          : null,
      insuranceExpiryDate: json['insuranceExpiryDate'] != null
          ? DateTime.parse(json['insuranceExpiryDate'] as String)
          : null,
      insuranceNotifyDays: json['insuranceNotifyDays'] is List
          ? (json['insuranceNotifyDays'] as List).isNotEmpty
                ? (json['insuranceNotifyDays'] as List).first as int?
                : null
          : json['insuranceNotifyDays'] as int?,
      lastMaintenanceDate: json['lastMaintenanceDate'] != null
          ? DateTime.parse(json['lastMaintenanceDate'] as String)
          : null,
      lastKilometerAtMaintenanceDate:
          json['lastKilometerAtMaintenanceDate'] as int?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'plateNumber': plateNumber,
      'vehicleType': vehicleType,
      'manufactureYear': manufactureYear,
      'color': color, // Can be null
      'chassisNumber': chassisNumber,
      'engineNumber': engineNumber,
      'createdAt': createdAt.toIso8601String(),
      'message': message, // Can be null
      // Related entity IDs
      if (registrationId != null) 'registrationId': registrationId,
      if (insuranceId != null) 'insuranceId': insuranceId,
      if (maintenanceId != null) 'maintenanceId': maintenanceId,

      // Legacy detailed fields
      if (registrationIssueDate != null)
        'registrationIssueDate': registrationIssueDate!.toIso8601String(),
      if (registrationExpiryDate != null)
        'registrationExpiryDate': registrationExpiryDate!.toIso8601String(),
      if (registrationNotifyDays != null)
        'registrationNotifyDays': registrationNotifyDays,
      if (registrationCenter != null) 'registrationCenter': registrationCenter,
      if (insuranceDate != null)
        'insuranceDate': insuranceDate!.toIso8601String(),
      if (insuranceExpiryDate != null)
        'insuranceExpiryDate': insuranceExpiryDate!.toIso8601String(),
      if (insuranceNotifyDays != null)
        'insuranceNotifyDays': insuranceNotifyDays,
      if (lastMaintenanceDate != null)
        'lastMaintenanceDate': lastMaintenanceDate!.toIso8601String(),
      if (lastKilometerAtMaintenanceDate != null)
        'lastKilometerAtMaintenanceDate': lastKilometerAtMaintenanceDate,
    };
  }
}

String? _readString(Map<String, dynamic> json, List<String> keys) {
  for (final key in keys) {
    final value = json[key];
    if (value == null) continue;
    final parsed = value.toString().trim();
    if (parsed.isNotEmpty && parsed.toLowerCase() != 'null') {
      return parsed;
    }
  }
  return null;
}
