class ProfileResponseDto {
  final int id;
  final String? fullName;
  final String? nickname;
  final String? dob;
  final String? phone;
  final String? email;
  final String? zalo;
  final List<DriverLicenseDto> driverLicenses;

  const ProfileResponseDto({
    required this.id,
    this.fullName,
    this.nickname,
    this.dob,
    this.phone,
    this.email,
    this.zalo,
    this.driverLicenses = const [],
  });

  factory ProfileResponseDto.fromJson(Map<String, dynamic> json) {
    // Handle both driverLicenses (array) and driverLicense (single object) for backward compatibility
    List<DriverLicenseDto> licenses = [];

    if (json['driverLicenses'] != null && json['driverLicenses'] is List) {
      licenses = (json['driverLicenses'] as List)
          .map((e) => DriverLicenseDto.fromJson(e as Map<String, dynamic>))
          .toList();
    } else if (json['driverLicense'] != null && json['driverLicense'] is Map) {
      // Backward compatibility: convert single license to list
      licenses = [
        DriverLicenseDto.fromJson(
          json['driverLicense'] as Map<String, dynamic>,
        ),
      ];
    }

    return ProfileResponseDto(
      id: json['id'] ?? 0,
      fullName: json['fullName'],
      nickname: json['nickname'],
      dob: json['dob'],
      phone: json['phone'],
      email: json['email'],
      zalo: json['zalo'],
      driverLicenses: licenses,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'fullName': fullName,
      'nickname': nickname,
      'dob': dob,
      'phone': phone,
      'email': email,
      'zalo': zalo,
      'driverLicenses': driverLicenses.map((e) => e.toJson()).toList(),
    };
  }
}

class DriverLicenseDto {
  final int id;
  final String licenseNumber;
  final String licenseClass;
  final String expiryDate;
  final String issueDate;
  final String issuedBy;
  final String frontImageUrl;
  final String backImageUrl;
  final List<int> notifyDays;
  final String type;

  const DriverLicenseDto({
    required this.id,
    required this.licenseNumber,
    required this.licenseClass,
    required this.expiryDate,
    required this.issueDate,
    required this.issuedBy,
    required this.frontImageUrl,
    required this.backImageUrl,
    required this.notifyDays,
    required this.type,
  });

  factory DriverLicenseDto.fromJson(Map<String, dynamic> json) {
    return DriverLicenseDto(
      id: json['id'] ?? 0,
      licenseNumber: json['licenseNumber'] ?? '',
      licenseClass: json['licenseClass'] ?? '',
      expiryDate: json['expiryDate'] ?? '',
      issueDate: json['issueDate'] ?? '',
      issuedBy: json['issuedBy'] ?? '',
      frontImageUrl: json['frontImageUrl'] ?? '',
      backImageUrl: json['backImageUrl'] ?? '',
      notifyDays: List<int>.from(json['notifyDays'] ?? []),
      type: json['type'] ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'licenseNumber': licenseNumber,
      'licenseClass': licenseClass,
      'expiryDate': expiryDate,
      'issueDate': issueDate,
      'issuedBy': issuedBy,
      'frontImageUrl': frontImageUrl,
      'backImageUrl': backImageUrl,
      'notifyDays': notifyDays,
      'type': type,
    };
  }
}
