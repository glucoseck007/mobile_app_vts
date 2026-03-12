class ScheduleDto {
  final int id;
  final String departureTime; // Changed to String since API returns "08:20:00"
  final String? note; // Made nullable since it can be null
  final int passengerRouteId;

  const ScheduleDto({
    required this.id,
    required this.departureTime,
    this.note, // Made optional
    required this.passengerRouteId,
  });

  factory ScheduleDto.fromJson(Map<String, dynamic> json) {
    return ScheduleDto(
      id: json['id'] as int,
      departureTime: json['departureTime'] as String, // Parse as string
      note: json['note'] as String?, // Allow null
      passengerRouteId: json['passengerRouteId'] as int,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'departureTime':
          departureTime, // No longer calling toJson() since it's a string
      'note': note,
      'passengerRouteId': passengerRouteId,
    };
  }
}
