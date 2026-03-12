class Schedule {
  final int id;
  final String departureTime;
  final String? note; // Made nullable
  final int passengerRouteId;

  const Schedule({
    required this.id,
    required this.departureTime,
    this.note, // Made optional
    required this.passengerRouteId,
  });
}
