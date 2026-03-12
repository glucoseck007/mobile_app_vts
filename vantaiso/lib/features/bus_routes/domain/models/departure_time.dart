class DepartureTime {
  final int hour;
  final int minute;
  final int second;
  final int nano;

  const DepartureTime({
    required this.hour,
    required this.minute,
    required this.second,
    required this.nano,
  });

  /// Format time as HH:MM
  String get formatted {
    return '${hour.toString().padLeft(2, '0')}:${minute.toString().padLeft(2, '0')}';
  }
}
