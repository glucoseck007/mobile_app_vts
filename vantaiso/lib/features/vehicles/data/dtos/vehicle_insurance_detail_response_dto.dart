import '../../domain/entities/vehicle_insurance_detail.dart';

class VehicleInsuranceDetailResponseDto {
  final int id;
  final int vehicleId;
  final String? issueDate;
  final String? expiryDate;
  final int? notifyDays; // Make nullable to match API response
  final String? frontImageUrl;
  final String? backImageUrl;
  final String? createdAt; // Make nullable to match API response
  final String? updatedAt; // Make nullable to match API response

  const VehicleInsuranceDetailResponseDto({
    required this.id,
    required this.vehicleId,
    required this.issueDate,
    required this.expiryDate,
    this.notifyDays, // Now optional
    this.frontImageUrl,
    this.backImageUrl,
    this.createdAt, // Now optional
    this.updatedAt, // Now optional
  });

  factory VehicleInsuranceDetailResponseDto.fromJson(
    Map<String, dynamic> json,
  ) {
    return VehicleInsuranceDetailResponseDto(
      id: json['id'] as int,
      vehicleId: json['vehicleId'] as int,
      issueDate: json['issueDate'] as String?,
      expiryDate: json['expiryDate'] as String?,
      notifyDays: json['notifyDays'] is List
          ? (json['notifyDays'] as List).isNotEmpty
                ? (json['notifyDays'] as List).first as int?
                : null
          : json['notifyDays'] as int?,
      frontImageUrl: json['insuranceImageFront'] as String?,
      backImageUrl: json['insuranceImageBack'] as String?,
      createdAt: json['createdAt'] as String?,
      updatedAt: json['updatedAt'] as String?,
    );
  }

  VehicleInsuranceDetail toEntity() {
    return VehicleInsuranceDetail(
      id: id,
      vehicleId: vehicleId,
      issueDate: issueDate != null ? DateTime.parse(issueDate!) : null,
      expiryDate: expiryDate != null ? DateTime.parse(expiryDate!) : null,
      notifyDays: notifyDays ?? 7, // Default to 7 days if null
      frontImageUrl: frontImageUrl,
      backImageUrl: backImageUrl,
      createdAt: createdAt != null
          ? DateTime.parse(createdAt!)
          : DateTime.now(),
      updatedAt: updatedAt != null
          ? DateTime.parse(updatedAt!)
          : DateTime.now(),
    );
  }
}
