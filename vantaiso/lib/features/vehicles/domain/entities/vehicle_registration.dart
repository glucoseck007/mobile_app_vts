class VehicleRegistration {
  final int id;
  final int vehicleId;
  final DateTime? registrationDate;
  final DateTime? expiryDate;
  final String? registrationCenter;
  final String? centerName;
  final int? notifyDays;
  final String? frontImageUrl;
  final String? backImageUrl;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  const VehicleRegistration({
    required this.id,
    required this.vehicleId,
    this.registrationDate,
    this.expiryDate,
    this.registrationCenter,
    this.centerName,
    this.notifyDays,
    this.frontImageUrl,
    this.backImageUrl,
    this.createdAt,
    this.updatedAt,
  });

  VehicleRegistration copyWith({
    int? id,
    int? vehicleId,
    DateTime? registrationDate,
    DateTime? expiryDate,
    String? registrationCenter,
    String? centerName,
    int? notifyDays,
    String? frontImageUrl,
    String? backImageUrl,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return VehicleRegistration(
      id: id ?? this.id,
      vehicleId: vehicleId ?? this.vehicleId,
      registrationDate: registrationDate ?? this.registrationDate,
      expiryDate: expiryDate ?? this.expiryDate,
      registrationCenter: registrationCenter ?? this.registrationCenter,
      centerName: centerName ?? this.centerName,
      notifyDays: notifyDays ?? this.notifyDays,
      frontImageUrl: frontImageUrl ?? this.frontImageUrl,
      backImageUrl: backImageUrl ?? this.backImageUrl,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  String toString() {
    return 'VehicleRegistration('
        'id: $id, '
        'vehicleId: $vehicleId, '
        'registrationDate: $registrationDate, '
        'expiryDate: $expiryDate, '
        'registrationCenter: $registrationCenter, '
        'centerName: $centerName, '
        'notifyDays: $notifyDays, '
        'frontImageUrl: $frontImageUrl, '
        'backImageUrl: $backImageUrl, '
        'createdAt: $createdAt, '
        'updatedAt: $updatedAt'
        ')';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is VehicleRegistration &&
        other.id == id &&
        other.vehicleId == vehicleId &&
        other.registrationDate == registrationDate &&
        other.expiryDate == expiryDate &&
        other.registrationCenter == registrationCenter &&
        other.centerName == centerName &&
        other.notifyDays == notifyDays &&
        other.frontImageUrl == frontImageUrl &&
        other.backImageUrl == backImageUrl &&
        other.createdAt == createdAt &&
        other.updatedAt == updatedAt;
  }

  @override
  int get hashCode {
    return Object.hash(
      id,
      vehicleId,
      registrationDate,
      expiryDate,
      registrationCenter,
      centerName,
      notifyDays,
      frontImageUrl,
      backImageUrl,
      createdAt,
      updatedAt,
    );
  }

  /// Check if this registration is complete (has all required fields filled)
  /// An incomplete registration is considered as auto-created placeholder
  bool get isComplete {
    return frontImageUrl != null && backImageUrl != null;
  }

  /// Check if this registration is incomplete/auto-created
  bool get isIncomplete => !isComplete;
}
