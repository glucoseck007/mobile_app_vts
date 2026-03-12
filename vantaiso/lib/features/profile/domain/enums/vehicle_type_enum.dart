enum VehicleTypeEnum {
  other('OTHER', 'Khác'),
  car('CAR', 'Ô tô con'),
  motorbike('MOTORBIKE', 'Xe máy'),
  truck('TRUCK', 'Xe tải'),
  bus('BUS', 'Xe khách');

  const VehicleTypeEnum(this.apiValue, this.displayName);

  final String apiValue;
  final String displayName;

  static VehicleTypeEnum fromApiValue(String apiValue) {
    return VehicleTypeEnum.values.firstWhere(
      (type) => type.apiValue == apiValue,
      orElse: () => VehicleTypeEnum.other,
    );
  }

  static VehicleTypeEnum fromDisplayName(String displayName) {
    return VehicleTypeEnum.values.firstWhere(
      (type) => type.displayName == displayName,
      orElse: () => VehicleTypeEnum.other,
    );
  }

  static List<String> get displayNames {
    return VehicleTypeEnum.values.map((type) => type.displayName).toList();
  }
}

