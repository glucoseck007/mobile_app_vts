class RegistrationCenterDto {
  final int id;
  final String name;
  final String address;
  final String phone;
  final String email;
  final String? province;

  RegistrationCenterDto({
    required this.id,
    required this.name,
    required this.address,
    required this.phone,
    required this.email,
    this.province,
  });

  factory RegistrationCenterDto.fromJson(Map<String, dynamic> json) {
    return RegistrationCenterDto(
      id: json['id'],
      name: json['name'] ?? '',
      address: json['address'] ?? '',
      phone: json['phone'] ?? '',
      email: json['email'] ?? '',
      province: json['province'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'address': address,
      'phone': phone,
      'email': email,
      'province': province,
    };
  }
}

class RegistrationCentersResponseDto {
  final List<RegistrationCenterDto> data;

  RegistrationCentersResponseDto({required this.data});

  factory RegistrationCentersResponseDto.fromJson(Map<String, dynamic> json) {
    return RegistrationCentersResponseDto(
      data: (json['data'] as List<dynamic>)
          .map((item) => RegistrationCenterDto.fromJson(item))
          .toList(),
    );
  }

  Map<String, dynamic> toJson() {
    return {'data': data.map((center) => center.toJson()).toList()};
  }
}
