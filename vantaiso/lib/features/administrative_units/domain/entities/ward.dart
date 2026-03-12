class Ward {
  final String name;
  final String code;
  final String province;
  final String district;

  const Ward({
    required this.name,
    required this.code,
    required this.province,
    required this.district,
  });

  @override
  String toString() =>
      'Ward(name: $name, code: $code, province: $province, district: $district)';

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is Ward &&
        other.name == name &&
        other.code == code &&
        other.province == province &&
        other.district == district;
  }

  @override
  int get hashCode =>
      name.hashCode ^ code.hashCode ^ province.hashCode ^ district.hashCode;
}
