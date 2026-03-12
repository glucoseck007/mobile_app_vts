class Province {
  final String name;
  final String code;

  const Province({required this.name, required this.code});

  @override
  String toString() => 'Province(name: $name, code: $code)';

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is Province && other.name == name && other.code == code;
  }

  @override
  int get hashCode => name.hashCode ^ code.hashCode;
}
