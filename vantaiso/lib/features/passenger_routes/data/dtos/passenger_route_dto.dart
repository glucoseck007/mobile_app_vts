import 'station_dto.dart';
import 'schedule_dto.dart';

class PassengerRouteDto {
  final int id;
  final String routeName;
  final String departureStation;
  final String arrivalStation;
  final String province;
  final String? plateNumber; // Added
  final String? phoneNumber; // Added
  final String? departureSchedule; // Made nullable
  final int? distance; // Made nullable
  final String? routeDetails; // Made nullable
  final int? departureStationId; // Made nullable
  final int? arrivalStationId; // Made nullable
  final StationDto? departureStationObj; // Made nullable
  final StationDto? arrivalStationObj; // Made nullable
  final List<ScheduleDto> schedules;

  const PassengerRouteDto({
    required this.id,
    required this.routeName,
    required this.departureStation,
    required this.arrivalStation,
    required this.province,
    this.plateNumber, // Made optional
    this.phoneNumber, // Made optional
    this.departureSchedule, // Made optional
    this.distance, // Made optional
    this.routeDetails, // Made optional
    this.departureStationId, // Made optional
    this.arrivalStationId, // Made optional
    this.departureStationObj, // Made optional
    this.arrivalStationObj, // Made optional
    required this.schedules,
  });

  factory PassengerRouteDto.fromJson(Map<String, dynamic> json) {
    return PassengerRouteDto(
      id: json['id'] as int,
      routeName: json['routeName'] as String,
      departureStation: json['departureStation'] as String,
      arrivalStation: json['arrivalStation'] as String,
      province: json['province'] as String,
      plateNumber: json['plateNumber'] as String?, // Allow null
      phoneNumber: json['phoneNumber'] as String?, // Allow null
      departureSchedule: json['departureSchedule'] as String?, // Allow null
      distance: json['distance'] as int?, // Allow null
      routeDetails: json['routeDetails'] as String?, // Allow null
      departureStationId: json['departureStationId'] as int?, // Allow null
      arrivalStationId: json['arrivalStationId'] as int?, // Allow null
      departureStationObj: json['departureStationObj'] != null
          ? StationDto.fromJson(
              json['departureStationObj'] as Map<String, dynamic>,
            )
          : null, // Handle null case
      arrivalStationObj: json['arrivalStationObj'] != null
          ? StationDto.fromJson(
              json['arrivalStationObj'] as Map<String, dynamic>,
            )
          : null, // Handle null case
      schedules: json['schedules'] != null
          ? (json['schedules'] as List<dynamic>)
                .map(
                  (schedule) =>
                      ScheduleDto.fromJson(schedule as Map<String, dynamic>),
                )
                .toList()
          : [], // Default to empty list if schedules is null
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'routeName': routeName,
      'departureStation': departureStation,
      'arrivalStation': arrivalStation,
      'province': province,
      'departureSchedule': departureSchedule,
      'distance': distance,
      'routeDetails': routeDetails,
      'departureStationId': departureStationId,
      'arrivalStationId': arrivalStationId,
      'departureStationObj': departureStationObj
          ?.toJson(), // Use null-aware operator
      'arrivalStationObj': arrivalStationObj
          ?.toJson(), // Use null-aware operator
      'schedules': schedules.map((schedule) => schedule.toJson()).toList(),
    };
  }
}
