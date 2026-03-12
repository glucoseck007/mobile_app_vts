class TimeDto {
  final int hour;
  final int minute;
  final int second;
  final int nano;

  const TimeDto({
    required this.hour,
    required this.minute,
    required this.second,
    required this.nano,
  });

  factory TimeDto.fromJson(Map<String, dynamic> json) {
    return TimeDto(
      hour: json['hour'] as int,
      minute: json['minute'] as int,
      second: json['second'] as int,
      nano: json['nano'] as int,
    );
  }

  Map<String, dynamic> toJson() {
    return {'hour': hour, 'minute': minute, 'second': second, 'nano': nano};
  }

  String get formattedTime {
    return '${hour.toString().padLeft(2, '0')}:${minute.toString().padLeft(2, '0')}';
  }
}
