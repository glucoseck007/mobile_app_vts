import '../../domain/entities/my_vehicle_registration.dart';

class MyVehicleRegistrationDto {
  final int id;
  final int? vehicleId;
  final String plateNumber;
  final String vinNumber;
  final String engineNumber;
  final String vehicleType;
  final String vehicleTypeDisplayName;
  final String brand;
  final String model;
  final String color;
  final int manufactureYear;
  final String manufactureCountry;
  final String registrationDate;
  final String registrationImageFront;
  final String registrationImageBack;
  final String notes;
  final String createdAt;
  final String updatedAt;
  final int userId;
  final String userName;
  final String userEmail;

  const MyVehicleRegistrationDto({
    required this.id,
    this.vehicleId,
    required this.plateNumber,
    required this.vinNumber,
    required this.engineNumber,
    required this.vehicleType,
    required this.vehicleTypeDisplayName,
    required this.brand,
    required this.model,
    required this.color,
    required this.manufactureYear,
    required this.manufactureCountry,
    required this.registrationDate,
    required this.registrationImageFront,
    required this.registrationImageBack,
    required this.notes,
    required this.createdAt,
    required this.updatedAt,
    required this.userId,
    required this.userName,
    required this.userEmail,
  });

  factory MyVehicleRegistrationDto.fromJson(Map<String, dynamic> json) {
    return MyVehicleRegistrationDto(
      id: json['id'] ?? 0,
      vehicleId: json['vehicleId'],
      plateNumber: json['plateNumber'] ?? '',
      vinNumber: json['vinNumber'] ?? '',
      engineNumber: json['engineNumber'] ?? '',
      vehicleType: json['vehicleType'] ?? '',
      vehicleTypeDisplayName: json['vehicleTypeDisplayName'] ?? '',
      brand: json['brand'] ?? '',
      model: json['model'] ?? '',
      color: json['color'] ?? '',
      manufactureYear: json['manufactureYear'] ?? 0,
      manufactureCountry: json['manufactureCountry'] ?? '',
      registrationDate: json['registrationDate'] ?? '',
      registrationImageFront: json['registrationImageFront'] ?? '',
      registrationImageBack: json['registrationImageBack'] ?? '',
      notes: json['notes'] ?? '',
      createdAt: json['createdAt'] ?? '',
      updatedAt: json['updatedAt'] ?? '',
      userId: json['userId'] ?? 0,
      userName: json['userName'] ?? '',
      userEmail: json['userEmail'] ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'vehicleId': vehicleId,
      'plateNumber': plateNumber,
      'vinNumber': vinNumber,
      'engineNumber': engineNumber,
      'vehicleType': vehicleType,
      'vehicleTypeDisplayName': vehicleTypeDisplayName,
      'brand': brand,
      'model': model,
      'color': color,
      'manufactureYear': manufactureYear,
      'manufactureCountry': manufactureCountry,
      'registrationDate': registrationDate,
      'registrationImageFront': registrationImageFront,
      'registrationImageBack': registrationImageBack,
      'notes': notes,
      'createdAt': createdAt,
      'updatedAt': updatedAt,
      'userId': userId,
      'userName': userName,
      'userEmail': userEmail,
    };
  }

  MyVehicleRegistration toEntity() {
    return MyVehicleRegistration(
      id: id,
      vehicleId: vehicleId,
      plateNumber: plateNumber,
      vinNumber: vinNumber,
      engineNumber: engineNumber,
      vehicleType: vehicleType,
      vehicleTypeDisplayName: vehicleTypeDisplayName,
      brand: brand,
      model: model,
      color: color,
      manufactureYear: manufactureYear,
      manufactureCountry: manufactureCountry,
      registrationDate: DateTime.tryParse(registrationDate) ?? DateTime.now(),
      registrationImageFront: registrationImageFront,
      registrationImageBack: registrationImageBack,
      notes: notes,
      createdAt: DateTime.tryParse(createdAt) ?? DateTime.now(),
      updatedAt: DateTime.tryParse(updatedAt) ?? DateTime.now(),
      userId: userId,
      userName: userName,
      userEmail: userEmail,
    );
  }
}
