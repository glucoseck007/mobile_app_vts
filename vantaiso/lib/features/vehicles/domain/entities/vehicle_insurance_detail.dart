class VehicleInsuranceDetail {
  final int id;
  final int vehicleId;
  final DateTime? issueDate;
  final DateTime? expiryDate;
  final int notifyDays;
  final String? frontImageUrl;
  final String? backImageUrl;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  const VehicleInsuranceDetail({
    required this.id,
    required this.vehicleId,
    this.issueDate,
    this.expiryDate,
    required this.notifyDays,
    this.frontImageUrl,
    this.backImageUrl,
    this.createdAt,
    this.updatedAt,
  });

  VehicleInsuranceDetail copyWith({
    int? id,
    int? vehicleId,
    DateTime? issueDate,
    DateTime? expiryDate,
    int? notifyDays,
    String? frontImageUrl,
    String? backImageUrl,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return VehicleInsuranceDetail(
      id: id ?? this.id,
      vehicleId: vehicleId ?? this.vehicleId,
      issueDate: issueDate ?? this.issueDate,
      expiryDate: expiryDate ?? this.expiryDate,
      notifyDays: notifyDays ?? this.notifyDays,
      frontImageUrl: frontImageUrl ?? this.frontImageUrl,
      backImageUrl: backImageUrl ?? this.backImageUrl,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  String toString() {
    return 'VehicleInsuranceDetail('
        'id: $id, '
        'vehicleId: $vehicleId, '
        'issueDate: $issueDate, '
        'expiryDate: $expiryDate, '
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
    return other is VehicleInsuranceDetail &&
        other.id == id &&
        other.vehicleId == vehicleId &&
        other.issueDate == issueDate &&
        other.expiryDate == expiryDate &&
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
      issueDate,
      expiryDate,
      notifyDays,
      frontImageUrl,
      backImageUrl,
      createdAt,
      updatedAt,
    );
  }

  /// Check if this insurance is complete (has all required fields filled)
  /// An incomplete insurance is considered as auto-created placeholder
  bool get isComplete {
    return frontImageUrl != null && backImageUrl != null;
  }

  /// Check if this insurance is incomplete/auto-created
  bool get isIncomplete => !isComplete;
}
