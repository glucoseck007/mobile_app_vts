class RegistrationCenter {
  final int id;
  final String name;
  final String address;
  final String phone;
  final String email;
  final String? province;

  const RegistrationCenter({
    required this.id,
    required this.name,
    required this.address,
    required this.phone,
    required this.email,
    this.province,
  });

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is RegistrationCenter &&
          runtimeType == other.runtimeType &&
          id == other.id;

  @override
  int get hashCode => id.hashCode;

  @override
  String toString() {
    return 'RegistrationCenter(id: $id, name: $name, address: $address, phone: $phone, email: $email)';
  }
}
