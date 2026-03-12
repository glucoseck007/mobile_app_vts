class ProvinceDto {
  final String name;
  final String code;

  const ProvinceDto({required this.name, required this.code});

  factory ProvinceDto.fromJson(Map<String, dynamic> json) => ProvinceDto(
    name: json['name'] as String? ?? '',
    code: json['code'] as String? ?? '',
  );

  Map<String, dynamic> toJson() => {'name': name, 'code': code};

  @override
  String toString() => 'ProvinceDto(name: $name, code: $code)';

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is ProvinceDto && other.name == name && other.code == code;
  }

  @override
  int get hashCode => name.hashCode ^ code.hashCode;
}
