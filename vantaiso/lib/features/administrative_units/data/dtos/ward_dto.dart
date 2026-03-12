class WardDto {
  final String name;
  final String code;
  final String province;
  final String district;

  const WardDto({
    required this.name,
    required this.code,
    required this.province,
    required this.district,
  });

  factory WardDto.fromJson(Map<String, dynamic> json) => WardDto(
    name: json['name'] as String? ?? '',
    code: json['code'] as String? ?? '',
    province: json['province'] as String? ?? '',
    district: json['district'] as String? ?? '',
  );

  Map<String, dynamic> toJson() => {
    'name': name,
    'code': code,
    'province': province,
    'district': district,
  };

  @override
  String toString() =>
      'WardDto(name: $name, code: $code, province: $province, district: $district)';

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is WardDto &&
        other.name == name &&
        other.code == code &&
        other.province == province &&
        other.district == district;
  }

  @override
  int get hashCode =>
      name.hashCode ^ code.hashCode ^ province.hashCode ^ district.hashCode;
}
