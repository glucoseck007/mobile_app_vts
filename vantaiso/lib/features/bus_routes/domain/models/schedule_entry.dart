class ScheduleEntry {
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

  const ScheduleEntry({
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

  String get directionText {
    return isStartToEnd ? 'Lượt đi' : 'Lượt về';
  }
}
