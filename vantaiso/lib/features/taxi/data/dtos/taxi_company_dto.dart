class TaxiCompanyDto {
  final int id;
  final String name;
  final int fleetSize;
  final String hotline;

  const TaxiCompanyDto({
    required this.id,
    required this.name,
    required this.fleetSize,
    required this.hotline,
  });

  factory TaxiCompanyDto.fromJson(Map<String, dynamic> json) {
    return TaxiCompanyDto(
      id: json['id'] as int,
      name: json['name'] as String,
      fleetSize: json['fleetSize'] as int,
      hotline: json['hotline'] as String,
    );
  }

  Map<String, dynamic> toJson() {
    return {'id': id, 'name': name, 'fleetSize': fleetSize, 'hotline': hotline};
  }
}
