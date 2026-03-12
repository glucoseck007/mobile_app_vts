import 'station.dart';
import 'schedule.dart';

class PassengerRoute {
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
  final Station? departureStationObj; // Made nullable
  final Station? arrivalStationObj; // Made nullable
  final List<Schedule> schedules;

  const PassengerRoute({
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

  String get routeDisplay {
    return '$departureStation → $arrivalStation';
  }

  String get distanceDisplay {
    return distance != null ? '$distance km' : 'N/A';
  }

  String get provinceDisplay {
    return 'Tỉnh $province';
  }

  String get schedulesCountDisplay {
    return '${schedules.length} chuyến/ngày';
  }
}
