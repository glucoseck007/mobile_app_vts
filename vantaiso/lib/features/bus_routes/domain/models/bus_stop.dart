class BusStop {
  final int id;
  final String stopName;
  final int stopOrder;
  final String? description;
  final int busRouteId;
  final bool isOfficialStop;
  final bool isActive;

  const BusStop({
    required this.id,
    required this.stopName,
    required this.stopOrder,
    this.description,
    required this.busRouteId,
    required this.isOfficialStop,
    required this.isActive,
  });

  /// Display name with official stop indicator
  String displayNameForDirection(bool isForward, bool isFirst, bool isLast) {
    if (isOfficialStop) {
      if (isForward) {
        return isFirst ? '$stopName (Điểm đầu)' : '$stopName (Điểm cuối)';
      } else {
        return isFirst ? '$stopName (Điểm đầu)' : '$stopName (Điểm cuối)';
      }
    }
    return stopName;
  }

  /// Short display name without indicator
  String get shortName => stopName;

  /// Status display text for direction
  String statusDisplayForDirection(bool isForward, bool isFirst, bool isLast) {
    if (!isActive) {
      return 'Tạm dừng';
    }
    if (isOfficialStop) {
      if (isForward) {
        return isFirst ? 'Điểm đầu' : 'Điểm cuối';
      } else {
        return isFirst ? 'Điểm đầu' : 'Điểm cuối';
      }
    }
    return 'Hoạt động';
  }

  /// Get color for status indicator
  String get statusColor {
    if (!isActive) {
      return 'error'; // Red for inactive
    }
    if (isOfficialStop) {
      return 'primary'; // Primary color for official stops
    }
    return 'success'; // Green for active regular stops
  }
}
