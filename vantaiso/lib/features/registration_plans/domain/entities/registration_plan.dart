/// Entity cho kế hoạch đăng kiểm xe
class RegistrationPlan {
  final int id;
  final int vehicleId;
  final String plateNumber;
  final String vehicleType;
  final int userId;
  final String userEmail;
  final String plannedDate;
  final String? status; // null/"PENDING", "ACCEPTED", "REJECTED", "COMPLETED"
  final String? note;
  final int? centerId;
  final String? centerName;
  final String? centerAddress;
  final String createdAt;
  final String updatedAt;

  RegistrationPlan({
    required this.id,
    required this.vehicleId,
    required this.plateNumber,
    required this.vehicleType,
    required this.userId,
    required this.userEmail,
    required this.plannedDate,
    this.status,
    this.note,
    this.centerId,
    this.centerName,
    this.centerAddress,
    required this.createdAt,
    required this.updatedAt,
  });

  factory RegistrationPlan.fromJson(Map<String, dynamic> json) {
    // Handle nested user object
    final user = json['user'] as Map<String, dynamic>?;
    final vehicle = json['vehicle'] as Map<String, dynamic>?;
    final center = json['center'] as Map<String, dynamic>?;

    return RegistrationPlan(
      id: json['id'] as int,
      vehicleId: vehicle?['id'] as int? ?? 0,
      plateNumber: vehicle?['plateNumber'] as String? ?? '',
      vehicleType: vehicle?['vehicleType'] as String? ?? '',
      userId: user?['id'] as int? ?? 0,
      userEmail: user?['email'] as String? ?? user?['phone'] as String? ?? '',
      plannedDate: json['plannedDate'] as String,
      status: json['status'] as String?,
      note: json['note'] as String?,
      centerId: center?['id'] as int?,
      centerName: center?['name'] as String?,
      centerAddress: center?['address'] as String?,
      createdAt: json['createdAt'] as String,
      updatedAt: json['updatedAt'] as String,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'vehicleId': vehicleId,
      'plateNumber': plateNumber,
      'vehicleType': vehicleType,
      'userId': userId,
      'userEmail': userEmail,
      'plannedDate': plannedDate,
      'status': status,
      'note': note,
      'centerId': centerId,
      'centerName': centerName,
      'centerAddress': centerAddress,
      'createdAt': createdAt,
      'updatedAt': updatedAt,
    };
  }

  bool get isPending => status == null || status == 'PENDING';
  bool get isAccepted => status == 'ACCEPTED';
  bool get isRejected => status == 'REJECTED';
  bool get isCompleted => status == 'COMPLETED';

  String get statusDisplay {
    switch (status) {
      case 'ACCEPTED':
        return 'Đã duyệt';
      case 'REJECTED':
        return 'Bị từ chối';
      case 'COMPLETED':
        return 'Hoàn thành';
      default:
        return 'Chờ duyệt';
    }
  }
}
