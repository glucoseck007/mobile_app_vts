class ProvinceDto {
  final String name;

  const ProvinceDto({required this.name});

  factory ProvinceDto.fromString(String provinceName) {
    return ProvinceDto(name: provinceName);
  }

  factory ProvinceDto.fromJson(dynamic json) {
    if (json is String) {
      return ProvinceDto(name: json);
    } else if (json is Map<String, dynamic>) {
      return ProvinceDto(name: json['name'] as String? ?? '');
    }
    return const ProvinceDto(name: '');
  }

  Map<String, dynamic> toJson() {
    return {'name': name};
  }
}

class ProvincesResponseDto {
  final List<ProvinceDto> data;

  const ProvincesResponseDto({required this.data});

  factory ProvincesResponseDto.fromJson(Map<String, dynamic> json) {
    return ProvincesResponseDto(
      data:
          (json['data'] as List<dynamic>?)
              ?.map((item) => ProvinceDto.fromJson(item))
              .toList() ??
          [],
    );
  }

  Map<String, dynamic> toJson() {
    return {'data': data.map((province) => province.toJson()).toList()};
  }
}
