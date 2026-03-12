class District {
  final String name;
  final String code;
  final String province;

  const District({
    required this.name,
    required this.code,
    required this.province,
  });

  @override
  String toString() =>
      'District(name: $name, code: $code, province: $province)';

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is District &&
        other.name == name &&
        other.code == code &&
        other.province == province;
  }

  @override
  int get hashCode => name.hashCode ^ code.hashCode ^ province.hashCode;
}
