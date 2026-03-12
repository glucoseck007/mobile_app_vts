class BusStopDto {
  final int id;
  final String stopName;
  final int stopOrder;
  final String? description;
  final int busRouteId;
  final bool isOfficialStop;
  final bool isActive;

  const BusStopDto({
    required this.id,
    required this.stopName,
    required this.stopOrder,
    this.description,
    required this.busRouteId,
    required this.isOfficialStop,
    required this.isActive,
  });

  factory BusStopDto.fromJson(Map<String, dynamic> json) {
    return BusStopDto(
      id: json['id'] as int,
      stopName: json['stopName'] as String,
      stopOrder: json['stopOrder'] as int,
      description: json['description'] as String?,
      busRouteId: json['busRouteId'] as int,
      isOfficialStop: json['isOfficialStop'] as bool,
      isActive: json['isActive'] as bool,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'stopName': stopName,
      'stopOrder': stopOrder,
      'description': description,
      'busRouteId': busRouteId,
      'isOfficialStop': isOfficialStop,
      'isActive': isActive,
    };
  }
}
