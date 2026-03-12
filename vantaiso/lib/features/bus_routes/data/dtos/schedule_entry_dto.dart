class ScheduleEntryDto {
  final int id;
  final int busRouteId;
  final String routeCode;
  final String routeName;
  final int tripNumber;
  final bool isStartToEnd;
  final String directionName;
  final String departureTime; // Changed to String since API returns "05:00:00"
  final String arrivalTime; // Changed to String since API returns "06:30:00"
  final String applicableDays;
  final bool isActive;
  final String? note; // Made nullable since it could be null in some entries
  final String departureTimeFormatted;
  final String arrivalTimeFormatted;

  const ScheduleEntryDto({
    required this.id,
    required this.busRouteId,
    required this.routeCode,
    required this.routeName,
    required this.tripNumber,
    required this.isStartToEnd,
    required this.directionName,
    required this.departureTime,
    required this.arrivalTime,
    required this.applicableDays,
    required this.isActive,
    this.note, // Made optional since it could be null
    required this.departureTimeFormatted,
    required this.arrivalTimeFormatted,
  });

  factory ScheduleEntryDto.fromJson(Map<String, dynamic> json) {
    return ScheduleEntryDto(
      id: json['id'] as int,
      busRouteId: json['busRouteId'] as int,
      routeCode: json['routeCode'] as String,
      routeName: json['routeName'] as String,
      tripNumber: json['tripNumber'] as int,
      isStartToEnd: json['isStartToEnd'] as bool? ?? true,
      directionName: json['directionName'] as String,
      departureTime: json['departureTime'] as String,
      arrivalTime: json['arrivalTime'] as String,
      applicableDays: json['applicableDays'] as String,
      isActive: json['isActive'] as bool? ?? true,
      note: json['note'] as String?,
      departureTimeFormatted: json['departureTimeFormatted'] as String,
      arrivalTimeFormatted: json['arrivalTimeFormatted'] as String,
    );
  }
}
