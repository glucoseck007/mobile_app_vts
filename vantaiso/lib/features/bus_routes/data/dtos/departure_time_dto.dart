class DepartureTimeDto {
  final int hour;
  final int minute;
  final int second;
  final int nano;

  const DepartureTimeDto({
    required this.hour,
    required this.minute,
    required this.second,
    required this.nano,
  });

  factory DepartureTimeDto.fromJson(Map<String, dynamic> json) {
    return DepartureTimeDto(
      hour: json['hour'] as int,
      minute: json['minute'] as int,
      second: json['second'] as int,
      nano: json['nano'] as int,
    );
  }

  Map<String, dynamic> toJson() {
    return {'hour': hour, 'minute': minute, 'second': second, 'nano': nano};
  }
}
