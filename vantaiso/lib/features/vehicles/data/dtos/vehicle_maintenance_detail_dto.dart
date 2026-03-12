import '../../domain/entities/vehicle_maintenance_detail.dart';

class VehicleMaintenanceDetailDto {
  final int id;
  final int vehicleId;
  final String serviceDate;
  final int? odometerKm;
  final String? serviceType;
  final String? serviceNotes;
  final String? garageName;
  final String? garagePhone;
  final String? nextServiceDate;
  final int? nextServiceKm;

  VehicleMaintenanceDetailDto({
    required this.id,
    required this.vehicleId,
    required this.serviceDate,
    this.odometerKm,
    this.serviceType,
    this.serviceNotes,
    this.garageName,
    this.garagePhone,
    this.nextServiceDate,
    this.nextServiceKm,
  });

  factory VehicleMaintenanceDetailDto.fromJson(Map<String, dynamic> json) {
    return VehicleMaintenanceDetailDto(
      id: json['id'] as int,
      vehicleId: json['vehicleId'] as int,
      serviceDate: json['serviceDate'] as String,
      odometerKm: json['odometerKm'] as int?,
      serviceType: json['serviceType'] as String?,
      serviceNotes: json['serviceNotes'] as String?,
      garageName: json['garageName'] as String?,
      garagePhone: json['garagePhone'] as String?,
      nextServiceDate: json['nextServiceDate'] as String?,
      nextServiceKm: json['nextServiceKm'] as int?,
    );
  }

  VehicleMaintenanceDetail toEntity() {
    return VehicleMaintenanceDetail(
      id: id,
      vehicleId: vehicleId,
      serviceDate: DateTime.parse(serviceDate),
      odometerKm: odometerKm,
      serviceType: serviceType,
      serviceNotes: serviceNotes,
      garageName: garageName,
      garagePhone: garagePhone,
      nextServiceDate: nextServiceDate != null
          ? DateTime.parse(nextServiceDate!)
          : null,
      nextServiceKm: nextServiceKm,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'vehicleId': vehicleId,
      'serviceDate': serviceDate,
      'odometerKm': odometerKm,
      'serviceType': serviceType,
      'serviceNotes': serviceNotes,
      'garageName': garageName,
      'garagePhone': garagePhone,
      'nextServiceDate': nextServiceDate,
      'nextServiceKm': nextServiceKm,
    };
  }
}
