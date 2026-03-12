class Station {
  final int id;
  final String name;
  final String stationType;
  final String operator;
  final String address;
  final int totalRoutes;

  const Station({
    required this.id,
    required this.name,
    required this.stationType,
    required this.operator,
    required this.address,
    required this.totalRoutes,
  });

  String get typeDisplay {
    switch (stationType.toLowerCase()) {
      case 'bus':
        return 'Bến xe buýt';
      case 'coach':
        return 'Bến xe khách';
      case 'train':
        return 'Ga tàu';
      default:
        return stationType;
    }
  }
}
