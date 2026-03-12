class DriverLicenseRequestDto {
  final String licenseNumber;
  final String licenseClass;
  final String type;
  final String issueDate;
  final String expiryDate;
  final String? front; // base64 string - optional
  final String? back; // base64 string - optional
  final String issuedBy;
  final List<int> notifyDays; // Changed to List<int>

  const DriverLicenseRequestDto({
    required this.licenseNumber,
    required this.licenseClass,
    required this.type,
    required this.issueDate,
    required this.expiryDate,
    this.front,
    this.back,
    required this.issuedBy,
    required this.notifyDays,
  });

  Map<String, dynamic> toJson() {
    final json = {
      'licenseNumber': licenseNumber,
      'licenseClass': licenseClass,
      'type': type,
      'issueDate': issueDate,
      'expiryDate': expiryDate,
      'issuedBy': issuedBy,
      'notifyDays': notifyDays,
    };

    // Only add image fields if they are provided
    if (front != null) {
      json['front'] = front!;
    }
    if (back != null) {
      json['back'] = back!;
    }

    return json;
  }
}
