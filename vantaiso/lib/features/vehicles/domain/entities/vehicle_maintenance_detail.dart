class VehicleMaintenanceDetail {
  final int id;
  final int vehicleId;
  final DateTime serviceDate;
  final int? odometerKm;
  final String? serviceType;
  final String? serviceNotes;
  final String? garageName;
  final String? garagePhone;
  final DateTime? nextServiceDate;
  final int? nextServiceKm;

  const VehicleMaintenanceDetail({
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

  VehicleMaintenanceDetail copyWith({
    int? id,
    int? vehicleId,
    DateTime? serviceDate,
    int? odometerKm,
    String? serviceType,
    String? serviceNotes,
    String? garageName,
    String? garagePhone,
    DateTime? nextServiceDate,
    int? nextServiceKm,
  }) {
    return VehicleMaintenanceDetail(
      id: id ?? this.id,
      vehicleId: vehicleId ?? this.vehicleId,
      serviceDate: serviceDate ?? this.serviceDate,
      odometerKm: odometerKm ?? this.odometerKm,
      serviceType: serviceType ?? this.serviceType,
      serviceNotes: serviceNotes ?? this.serviceNotes,
      garageName: garageName ?? this.garageName,
      garagePhone: garagePhone ?? this.garagePhone,
      nextServiceDate: nextServiceDate ?? this.nextServiceDate,
      nextServiceKm: nextServiceKm ?? this.nextServiceKm,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is VehicleMaintenanceDetail && other.id == id;
  }

  @override
  int get hashCode => id.hashCode;
}
