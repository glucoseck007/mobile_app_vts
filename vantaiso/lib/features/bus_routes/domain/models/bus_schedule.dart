class BusSchedule {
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

  const BusSchedule({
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

  /// Get days of the week this schedule applies to (1=Monday, 7=Sunday)
  List<int> get applicableDaysList {
    return applicableDays
        .split('')
        .map((day) => int.tryParse(day))
        .where((day) => day != null)
        .cast<int>()
        .toList();
  }

  /// Check if schedule applies to a specific day (1=Monday, 7=Sunday)
  bool appliesToDay(int day) {
    return applicableDaysList.contains(day);
  }

  /// Get route display string
  String get routeDisplay {
    return '$routeCode - $routeName';
  }

  /// Get route direction display
  String get routeDirectionDisplay {
    return '$startPoint → $endPoint';
  }

  /// Get status display text
  String get statusDisplay {
    return isActive ? 'Hoạt động' : 'Tạm dừng';
  }

  /// Get formatted time range
  String get timeRangeDisplay {
    return '$departureTimeFormatted - $arrivalTimeFormatted';
  }

  /// Days of the week mapping
  static const Map<int, String> dayNames = {
    1: 'Thứ 2',
    2: 'Thứ 3',
    3: 'Thứ 4',
    4: 'Thứ 5',
    5: 'Thứ 6',
    6: 'Thứ 7',
    7: 'CN',
  };

  /// Get applicable days as display string
  String get applicableDaysDisplay {
    final days = applicableDaysList.map((day) => dayNames[day] ?? '').toList();
    return days.join(', ');
  }

  /// Parse time string to minutes since midnight for sorting
  int get departureMinutes {
    final parts = departureTime.split(':');
    if (parts.length >= 2) {
      final hours = int.tryParse(parts[0]) ?? 0;
      final minutes = int.tryParse(parts[1]) ?? 0;
      return hours * 60 + minutes;
    }
    return 0;
  }
}
