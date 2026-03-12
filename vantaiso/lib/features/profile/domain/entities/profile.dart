import 'driver_license.dart';

class Profile {
  final int id;
  final String? fullName;
  final String? nickname;
  final String? dob; // Changed to String to match API response format
  final String? phone;
  final String? email;
  final String? zalo;
  final List<DriverLicense> driverLicenses;

  const Profile({
    required this.id,
    this.fullName,
    this.nickname,
    this.dob,
    this.phone,
    this.email,
    this.zalo,
    this.driverLicenses = const [],
  });

  Profile copyWith({
    int? id,
    String? fullName,
    String? nickname,
    String? dob,
    String? phone,
    String? email,
    String? zalo,
    List<DriverLicense>? driverLicenses,
  }) {
    return Profile(
      id: id ?? this.id,
      fullName: fullName ?? this.fullName,
      nickname: nickname ?? this.nickname,
      dob: dob ?? this.dob,
      phone: phone ?? this.phone,
      email: email ?? this.email,
      zalo: zalo ?? this.zalo,
      driverLicenses: driverLicenses ?? this.driverLicenses,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Profile &&
          runtimeType == other.runtimeType &&
          id == other.id &&
          fullName == other.fullName &&
          nickname == other.nickname &&
          dob == other.dob &&
          phone == other.phone &&
          email == other.email &&
          zalo == other.zalo &&
          _listEquals(driverLicenses, other.driverLicenses);

  bool _listEquals(List? a, List? b) {
    if (a == null) return b == null;
    if (b == null || a.length != b.length) return false;
    for (int i = 0; i < a.length; i++) {
      if (a[i] != b[i]) return false;
    }
    return true;
  }

  @override
  int get hashCode =>
      id.hashCode ^
      fullName.hashCode ^
      nickname.hashCode ^
      dob.hashCode ^
      phone.hashCode ^
      email.hashCode ^
      zalo.hashCode ^
      driverLicenses.hashCode;

  @override
  String toString() {
    return 'Profile{id: $id, fullName: $fullName, nickname: $nickname, dob: $dob, phone: $phone, email: $email, zalo: $zalo, driverLicenses: $driverLicenses}';
  }
}
