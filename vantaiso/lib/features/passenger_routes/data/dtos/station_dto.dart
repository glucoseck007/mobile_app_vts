class StationDto {
  final int id;
  final String name;
  final String stationType;
  final String operator;
  final String address;
  final int totalRoutes;

  const StationDto({
    required this.id,
    required this.name,
    required this.stationType,
    required this.operator,
    required this.address,
    required this.totalRoutes,
  });

  factory StationDto.fromJson(Map<String, dynamic> json) {
    return StationDto(
      id: json['id'] as int,
      name: json['name'] as String,
      stationType: json['stationType'] as String,
      operator: json['operator'] as String,
      address: json['address'] as String,
      totalRoutes: (json['totalRoutes'] as int?) ?? 0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'stationType': stationType,
      'operator': operator,
      'address': address,
      'totalRoutes': totalRoutes,
    };
  }
}
