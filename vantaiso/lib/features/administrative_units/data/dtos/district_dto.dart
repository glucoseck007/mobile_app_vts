class DistrictDto {
  final String name;
  final String code;
  final String province;

  const DistrictDto({
    required this.name,
    required this.code,
    required this.province,
  });

  factory DistrictDto.fromJson(Map<String, dynamic> json) => DistrictDto(
    name: json['name'] as String? ?? '',
    code: json['code'] as String? ?? '',
    province: json['province'] as String? ?? '',
  );

  Map<String, dynamic> toJson() => {
    'name': name,
    'code': code,
    'province': province,
  };

  @override
  String toString() =>
      'DistrictDto(name: $name, code: $code, province: $province)';

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is DistrictDto &&
        other.name == name &&
        other.code == code &&
        other.province == province;
  }

  @override
  int get hashCode => name.hashCode ^ code.hashCode ^ province.hashCode;
}
