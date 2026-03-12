import '../../domain/entities/vehicle_registration.dart';

class VehicleRegistrationResponseDto {
  final int id;
  final int vehicleId;
  final String? registrationDate;
  final String? expiryDate;
  final String? registrationCenter;
  final String? centerName;
  final int? notifyDays;
  final String? frontImageUrl;
  final String? backImageUrl;
  final String? createdAt;
  final String? updatedAt;

  const VehicleRegistrationResponseDto({
    required this.id,
    required this.vehicleId,
    required this.registrationDate,
    required this.expiryDate,
    this.registrationCenter,
    this.centerName,
    this.notifyDays,
    this.frontImageUrl,
    this.backImageUrl,
    this.createdAt,
    this.updatedAt,
  });

  factory VehicleRegistrationResponseDto.fromJson(Map<String, dynamic> json) {
    return VehicleRegistrationResponseDto(
      id: json['id'] as int,
      vehicleId: json['vehicleId'] as int,
      registrationDate: json['registrationDate'] as String?,
      expiryDate: json['expiryDate'] as String?,
      registrationCenter: json['centerId']?.toString(), // Get centerId from API
      centerName: json['centerName'] as String?,
      notifyDays: json['notifyDays'] is List
          ? (json['notifyDays'] as List).isNotEmpty
                ? (json['notifyDays'] as List).first as int?
                : null
          : json['notifyDays'] as int?,
      frontImageUrl: json['certificateImageFront'] as String?,
      backImageUrl: json['certificateImageBack'] as String?,
      createdAt: json['createdAt'] as String?,
      updatedAt: json['updatedAt'] as String?,
    );
  }

  VehicleRegistration toEntity() {
    return VehicleRegistration(
      id: id,
      vehicleId: vehicleId,
      registrationDate: registrationDate != null
          ? DateTime.parse(registrationDate!)
          : null,
      expiryDate: expiryDate != null ? DateTime.parse(expiryDate!) : null,
      registrationCenter: registrationCenter,
      centerName: centerName,
      notifyDays: notifyDays,
      frontImageUrl: frontImageUrl,
      backImageUrl: backImageUrl,
      createdAt: createdAt != null ? DateTime.parse(createdAt!) : null,
      updatedAt: updatedAt != null ? DateTime.parse(updatedAt!) : null,
    );
  }
}
