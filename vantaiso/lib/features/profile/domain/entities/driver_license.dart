class DriverLicense {
  final int id;
  final String licenseNumber;
  final String licenseClass;
  final DateTime expiryDate;
  final DateTime issueDate;
  final String issuedBy;
  final String frontImageUrl;
  final String backImageUrl;
  final List<int> notifyDays;
  final String type;

  const DriverLicense({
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

  DriverLicense copyWith({
    int? id,
    String? licenseNumber,
    String? licenseClass,
    DateTime? expiryDate,
    DateTime? issueDate,
    String? issuedBy,
    String? frontImageUrl,
    String? backImageUrl,
    List<int>? notifyDays,
    String? type,
  }) {
    return DriverLicense(
      id: id ?? this.id,
      licenseNumber: licenseNumber ?? this.licenseNumber,
      licenseClass: licenseClass ?? this.licenseClass,
      expiryDate: expiryDate ?? this.expiryDate,
      issueDate: issueDate ?? this.issueDate,
      issuedBy: issuedBy ?? this.issuedBy,
      frontImageUrl: frontImageUrl ?? this.frontImageUrl,
      backImageUrl: backImageUrl ?? this.backImageUrl,
      notifyDays: notifyDays ?? this.notifyDays,
      type: type ?? this.type,
    );
  }

  bool get isExpiringSoon {
    final now = DateTime.now();
    final daysUntilExpiry = expiryDate.difference(now).inDays;
    return notifyDays.any((days) => daysUntilExpiry <= days);
  }

  String get formattedExpiryDate {
    return '${expiryDate.day}/${expiryDate.month}/${expiryDate.year}';
  }

  String get formattedIssueDate {
    return '${issueDate.day}/${issueDate.month}/${issueDate.year}';
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is DriverLicense &&
          runtimeType == other.runtimeType &&
          id == other.id &&
          licenseNumber == other.licenseNumber &&
          licenseClass == other.licenseClass &&
          expiryDate == other.expiryDate &&
          issueDate == other.issueDate &&
          issuedBy == other.issuedBy &&
          frontImageUrl == other.frontImageUrl &&
          backImageUrl == other.backImageUrl &&
          type == other.type;

  @override
  int get hashCode =>
      id.hashCode ^
      licenseNumber.hashCode ^
      licenseClass.hashCode ^
      expiryDate.hashCode ^
      issueDate.hashCode ^
      issuedBy.hashCode ^
      frontImageUrl.hashCode ^
      backImageUrl.hashCode ^
      type.hashCode;

  @override
  String toString() {
    return 'DriverLicense{id: $id, licenseNumber: $licenseNumber, licenseClass: $licenseClass, expiryDate: $expiryDate, issueDate: $issueDate, issuedBy: $issuedBy, type: $type}';
  }
}
