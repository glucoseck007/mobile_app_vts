import 'schedule_entry.dart';

class BusRoute {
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
  final List<ScheduleEntry> scheduleEntries;
  final int totalScheduleEntries;
  final int activeScheduleEntries;

  const BusRoute({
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
  });

  String get routeDisplay {
    return '$routeCode - $routeName';
  }

  String get distanceDisplay {
    return '${distance.toStringAsFixed(1)} km';
  }

  /// Extract route note from route code if it follows the pattern "Tuyến số X - LTY"
  String? get routeNote {
    // Pattern: "Tuyến số 02 - LT1" -> extract "LT1" and convert to "Lộ trình 1"
    final regex = RegExp(r'^Tuyến số \d+ - (LT\d+)$');
    final match = regex.firstMatch(routeCode);

    if (match != null) {
      final ltCode = match.group(1)!; // e.g., "LT1"
      final routeNumber = ltCode.substring(2); // Extract number after "LT"
      return 'Lộ trình $routeNumber';
    }

    return null;
  }

  /// Get the display route code (without the LT part for routes with notes)
  String get displayRouteCode {
    // For routes like "Tuyến số 02 - LT1", show just "Tuyến số 02"
    final regex = RegExp(r'^(Tuyến số \d+) - LT\d+$');
    final match = regex.firstMatch(routeCode);

    if (match != null) {
      return match.group(1)!; // Return just "Tuyến số 02"
    }

    return routeCode; // Return original code for other formats
  }

  String get durationDisplay {
    if (tripDurationMinutes == null) {
      return 'Không rõ';
    }
    final hours = tripDurationMinutes! ~/ 60;
    final minutes = tripDurationMinutes! % 60;
    if (hours > 0) {
      return '${hours}h ${minutes}m';
    }
    return '${minutes}m';
  }

  /// Get the asset path for route map image
  String? get routeMapAsset {
    // Extract route number from routeCode
    // Pattern: "Tuyến số XX" or "Tuyến số XX - LTY"
    final regex = RegExp(r'Tuyến số (\d+)(?:\s*-\s*LT(\d+))?');
    final match = regex.firstMatch(routeCode);

    if (match != null) {
      final routeNumber = match.group(1)!.padLeft(2, '0'); // e.g., "02"
      final lotrinh = match.group(2); // e.g., "1" or null

      String filename;
      if (lotrinh != null) {
        // Standard format with underscore (e.g., Tuyen02_lotrinh1.png)
        filename = 'assets/bus_maps/Tuyen${routeNumber}_lotrinh$lotrinh.png';
      } else {
        // Simple route without lotrinh (e.g., Tuyen01.png)
        filename = 'assets/bus_maps/Tuyen$routeNumber.png';
      }

      return filename;
    }

    return null;
  }
}
