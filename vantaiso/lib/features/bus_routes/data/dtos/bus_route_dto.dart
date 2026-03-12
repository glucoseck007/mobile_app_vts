import 'schedule_entry_dto.dart';
import 'bus_stop_dto.dart';

class BusRouteDto {
  final int id;
  final String routeCode;
  final String routeName;
  final String startPoint;
  final String endPoint;
  final double distance;
  final int dailyTrips;
  final String tripInterval;
  final String? journeyDescription;
  final String? operatingHours;
  final int? tripDurationMinutes;
  final bool? isActive;
  final List<ScheduleEntryDto> scheduleEntries;
  final int totalScheduleEntries;
  final int activeScheduleEntries;
  final List<BusStopDto> routeStops;

  const BusRouteDto({
    required this.id,
    required this.routeCode,
    required this.routeName,
    required this.startPoint,
    required this.endPoint,
    required this.distance,
    required this.dailyTrips,
    required this.tripInterval,
    this.journeyDescription,
    this.operatingHours,
    this.tripDurationMinutes,
    this.isActive,
    required this.scheduleEntries,
    required this.totalScheduleEntries,
    required this.activeScheduleEntries,
    required this.routeStops,
  });

  factory BusRouteDto.fromJson(Map<String, dynamic> json) {
    return BusRouteDto(
      id: json['id'] as int,
      routeCode: json['routeCode'] as String,
      routeName: json['routeName'] as String,
      startPoint: json['startPoint'] as String,
      endPoint: json['endPoint'] as String,
      distance: (json['distance'] as num).toDouble(),
      dailyTrips: json['dailyTrips'] as int,
      tripInterval: json['tripInterval'] as String,
      journeyDescription: json['journeyDescription'] as String?,
      operatingHours: json['operatingHours'] as String?,
      tripDurationMinutes: json['tripDurationMinutes'] as int?,
      isActive: json['isActive'] as bool?,
      scheduleEntries: (json['scheduleEntries'] as List<dynamic>? ?? [])
          .map(
            (entry) => ScheduleEntryDto.fromJson(entry as Map<String, dynamic>),
          )
          .toList(),
      totalScheduleEntries: json['totalScheduleEntries'] as int? ?? 0,
      activeScheduleEntries: json['activeScheduleEntries'] as int? ?? 0,
      routeStops: (json['routeStops'] as List<dynamic>? ?? [])
          .map((stop) => BusStopDto.fromJson(stop as Map<String, dynamic>))
          .toList(),
    );
  }
}
