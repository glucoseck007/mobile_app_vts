/// Payment Models for Premium Feature
library;

class PaymentQRResponse {
  final String bankName;
  final String accountNumber;
  final String accountName;
  final int amount;
  final String transferContent;
  final String qrCodeUrl;
  final int userId;
  final String instructions;

  PaymentQRResponse({
    required this.bankName,
    required this.accountNumber,
    required this.accountName,
    required this.amount,
    required this.transferContent,
    required this.qrCodeUrl,
    required this.userId,
    required this.instructions,
  });

  factory PaymentQRResponse.fromJson(Map<String, dynamic> json) {
    return PaymentQRResponse(
      bankName: json['bankName'] as String,
      accountNumber: json['accountNumber'] as String,
      accountName: json['accountName'] as String,
      amount: json['amount'] as int,
      transferContent: json['transferContent'] as String,
      qrCodeUrl: json['qrCodeUrl'] as String,
      userId: json['userId'] as int,
      instructions: json['instructions'] as String,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'bankName': bankName,
      'accountNumber': accountNumber,
      'accountName': accountName,
      'amount': amount,
      'transferContent': transferContent,
      'qrCodeUrl': qrCodeUrl,
      'userId': userId,
      'instructions': instructions,
    };
  }
}

class PremiumStatusResponse {
  final int userId;
  final bool isPremium;
  final String? expiryDate;
  final int? remainingDays;

  PremiumStatusResponse({
    required this.userId,
    required this.isPremium,
    this.expiryDate,
    this.remainingDays,
  });

  factory PremiumStatusResponse.fromJson(Map<String, dynamic> json) {
    return PremiumStatusResponse(
      userId: json['userId'] as int,
      isPremium: json['isPremium'] as bool,
      expiryDate: json['expiryDate'] as String?,
      remainingDays: json['remainingDays'] as int?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'userId': userId,
      'isPremium': isPremium,
      if (expiryDate != null) 'expiryDate': expiryDate,
      if (remainingDays != null) 'remainingDays': remainingDays,
    };
  }
}
