class TaxiCompany {
  final int id;
  final String name;
  final int fleetSize;
  final String hotline;

  const TaxiCompany({
    required this.id,
    required this.name,
    required this.fleetSize,
    required this.hotline,
  });

  String get fleetSizeText {
    return '$fleetSize xe';
  }

  String get displayName {
    return name;
  }
}
