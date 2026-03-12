class VehicleDetailResponseDto {
  final int id;
  final String plateNumber;
  final String vehicleType;
  final int? manufactureYear;
  final String? color;
  final String? chassisNumber;
  final String? engineNumber;
  final DateTime createdAt;
  final VehicleInspectionDto? inspection;
  final VehicleMaintenanceDto? maintenance;
  final VehicleInsuranceDto? insurance;

  VehicleDetailResponseDto({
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

  factory VehicleDetailResponseDto.fromJson(Map<String, dynamic> json) {
    final registration =
        json['registration'] is Map<String, dynamic>
            ? json['registration'] as Map<String, dynamic>
            : <String, dynamic>{};

    return VehicleDetailResponseDto(
      id: json['id'] as int,
      plateNumber: json['plateNumber'] as String,
      vehicleType: json['vehicleType'] as String,
      manufactureYear: json['manufactureYear'] as int?,
      color: json['color'] as String?,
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
      inspection: json['inspection'] != null
          ? VehicleInspectionDto.fromJson(
              json['inspection'] as Map<String, dynamic>,
            )
          : null,
      maintenance: json['maintenance'] != null
          ? VehicleMaintenanceDto.fromJson(
              json['maintenance'] as Map<String, dynamic>,
            )
          : null,
      insurance: json['insurance'] != null
          ? VehicleInsuranceDto.fromJson(
              json['insurance'] as Map<String, dynamic>,
            )
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'plateNumber': plateNumber,
      'vehicleType': vehicleType,
      'manufactureYear': manufactureYear,
      'color': color,
      'chassisNumber': chassisNumber,
      'engineNumber': engineNumber,
      'createdAt': createdAt.toIso8601String(),
      'inspection': inspection?.toJson(),
      'maintenance': maintenance?.toJson(),
      'insurance': insurance?.toJson(),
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

class VehicleInspectionDto {
  final DateTime inspectionDate;
  final DateTime expiryDate;
  final String inspectionLocation;
  final List<String> certificateImageUrls;
  final int reminderDays; // 7 or 14 days

  VehicleInspectionDto({
    required this.inspectionDate,
    required this.expiryDate,
    required this.inspectionLocation,
    required this.certificateImageUrls,
    required this.reminderDays,
  });

  factory VehicleInspectionDto.fromJson(Map<String, dynamic> json) {
    return VehicleInspectionDto(
      inspectionDate: DateTime.parse(json['inspectionDate']),
      expiryDate: DateTime.parse(json['expiryDate']),
      inspectionLocation: json['inspectionLocation'],
      certificateImageUrls: List<String>.from(
        json['certificateImageUrls'] ?? [],
      ),
      reminderDays: json['reminderDays'] ?? 7,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'inspectionDate': inspectionDate.toIso8601String(),
      'expiryDate': expiryDate.toIso8601String(),
      'inspectionLocation': inspectionLocation,
      'certificateImageUrls': certificateImageUrls,
      'reminderDays': reminderDays,
    };
  }
}

class VehicleMaintenanceDto {
  final int? id;
  final DateTime mostRecentMaintenanceDate;
  final int odometer;

  VehicleMaintenanceDto({
    this.id,
    required this.mostRecentMaintenanceDate,
    required this.odometer,
  });

  factory VehicleMaintenanceDto.fromJson(Map<String, dynamic> json) {
    return VehicleMaintenanceDto(
      id: json['id'],
      mostRecentMaintenanceDate: DateTime.parse(
        json['mostRecentMaintenanceDate'],
      ),
      odometer: json['odometer'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'mostRecentMaintenanceDate': mostRecentMaintenanceDate.toIso8601String(),
      'odometer': odometer,
    };
  }
}

class VehicleInsuranceDto {
  final DateTime purchaseDate;
  final DateTime expiryDate;
  final List<String> certificateImageUrls;
  final int reminderDays; // 7 or 14 days

  VehicleInsuranceDto({
    required this.purchaseDate,
    required this.expiryDate,
    required this.certificateImageUrls,
    required this.reminderDays,
  });

  factory VehicleInsuranceDto.fromJson(Map<String, dynamic> json) {
    return VehicleInsuranceDto(
      purchaseDate: DateTime.parse(json['purchaseDate']),
      expiryDate: DateTime.parse(json['expiryDate']),
      certificateImageUrls: List<String>.from(
        json['certificateImageUrls'] ?? [],
      ),
      reminderDays: json['reminderDays'] ?? 7,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'purchaseDate': purchaseDate.toIso8601String(),
      'expiryDate': expiryDate.toIso8601String(),
      'certificateImageUrls': certificateImageUrls,
      'reminderDays': reminderDays,
    };
  }
}
