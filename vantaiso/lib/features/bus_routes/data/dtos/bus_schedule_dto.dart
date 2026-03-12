class BusScheduleDto {
  final int id;
  final int busRouteId;
  final String routeCode;
  final String routeName;
  final int tripNumber;
  final String departureTime;
  final String arrivalTime;
  final String applicableDays;
  final bool isActive;
  final String? note;
  final String departureTimeFormatted;
  final String arrivalTimeFormatted;
  final String startPoint;
  final String endPoint;

  const BusScheduleDto({
    required this.id,
    required this.busRouteId,
    required this.routeCode,
    required this.routeName,
    required this.tripNumber,
    required this.departureTime,
    required this.arrivalTime,
    required this.applicableDays,
    required this.isActive,
    this.note,
    required this.departureTimeFormatted,
    required this.arrivalTimeFormatted,
    required this.startPoint,
    required this.endPoint,
  });

  factory BusScheduleDto.fromJson(Map<String, dynamic> json) {
    return BusScheduleDto(
      id: json['id'] as int,
      busRouteId: json['busRouteId'] as int,
      routeCode: json['routeCode'] as String,
      routeName: json['routeName'] as String,
      tripNumber: json['tripNumber'] as int,
      departureTime: json['departureTime'] as String,
      arrivalTime: json['arrivalTime'] as String,
      applicableDays: json['applicableDays'] as String,
      isActive: json['isActive'] as bool,
      note: json['note'] as String?,
      departureTimeFormatted: json['departureTimeFormatted'] as String,
      arrivalTimeFormatted: json['arrivalTimeFormatted'] as String,
      startPoint: json['startPoint'] as String,
      endPoint: json['endPoint'] as String,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'busRouteId': busRouteId,
      'routeCode': routeCode,
      'routeName': routeName,
      'tripNumber': tripNumber,
      'departureTime': departureTime,
      'arrivalTime': arrivalTime,
      'applicableDays': applicableDays,
      'isActive': isActive,
      'note': note,
      'departureTimeFormatted': departureTimeFormatted,
      'arrivalTimeFormatted': arrivalTimeFormatted,
      'startPoint': startPoint,
      'endPoint': endPoint,
    };
  }
}
