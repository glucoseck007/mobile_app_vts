class MyVehicleRegistration {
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
  final DateTime registrationDate;
  final String registrationImageFront;
  final String registrationImageBack;
  final String notes;
  final DateTime createdAt;
  final DateTime updatedAt;
  final int userId;
  final String userName;
  final String userEmail;

  const MyVehicleRegistration({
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

  MyVehicleRegistration copyWith({
    int? id,
    int? vehicleId,
    String? plateNumber,
    String? vinNumber,
    String? engineNumber,
    String? vehicleType,
    String? vehicleTypeDisplayName,
    String? brand,
    String? model,
    String? color,
    int? manufactureYear,
    String? manufactureCountry,
    DateTime? registrationDate,
    String? registrationImageFront,
    String? registrationImageBack,
    String? notes,
    DateTime? createdAt,
    DateTime? updatedAt,
    int? userId,
    String? userName,
    String? userEmail,
  }) {
    return MyVehicleRegistration(
      id: id ?? this.id,
      vehicleId: vehicleId ?? this.vehicleId,
      plateNumber: plateNumber ?? this.plateNumber,
      vinNumber: vinNumber ?? this.vinNumber,
      engineNumber: engineNumber ?? this.engineNumber,
      vehicleType: vehicleType ?? this.vehicleType,
      vehicleTypeDisplayName:
          vehicleTypeDisplayName ?? this.vehicleTypeDisplayName,
      brand: brand ?? this.brand,
      model: model ?? this.model,
      color: color ?? this.color,
      manufactureYear: manufactureYear ?? this.manufactureYear,
      manufactureCountry: manufactureCountry ?? this.manufactureCountry,
      registrationDate: registrationDate ?? this.registrationDate,
      registrationImageFront:
          registrationImageFront ?? this.registrationImageFront,
      registrationImageBack:
          registrationImageBack ?? this.registrationImageBack,
      notes: notes ?? this.notes,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      userId: userId ?? this.userId,
      userName: userName ?? this.userName,
      userEmail: userEmail ?? this.userEmail,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;

    return other is MyVehicleRegistration &&
        other.id == id &&
        other.vehicleId == vehicleId &&
        other.plateNumber == plateNumber &&
        other.vinNumber == vinNumber &&
        other.engineNumber == engineNumber &&
        other.vehicleType == vehicleType &&
        other.vehicleTypeDisplayName == vehicleTypeDisplayName &&
        other.brand == brand &&
        other.model == model &&
        other.color == color &&
        other.manufactureYear == manufactureYear &&
        other.manufactureCountry == manufactureCountry &&
        other.registrationDate == registrationDate &&
        other.registrationImageFront == registrationImageFront &&
        other.registrationImageBack == registrationImageBack &&
        other.notes == notes &&
        other.createdAt == createdAt &&
        other.updatedAt == updatedAt &&
        other.userId == userId &&
        other.userName == userName &&
        other.userEmail == userEmail;
  }

  @override
  int get hashCode {
    return Object.hashAll([
      id,
      vehicleId,
      plateNumber,
      vinNumber,
      engineNumber,
      vehicleType,
      vehicleTypeDisplayName,
      brand,
      model,
      color,
      manufactureYear,
      manufactureCountry,
      registrationDate,
      registrationImageFront,
      registrationImageBack,
      notes,
      createdAt,
      updatedAt,
      userId,
      userName,
      userEmail,
    ]);
  }

  @override
  String toString() {
    return 'MyVehicleRegistration(id: $id, plateNumber: $plateNumber, brand: $brand, model: $model, color: $color, vehicleType: $vehicleType)';
  }
}
