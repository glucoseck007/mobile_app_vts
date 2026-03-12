import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../network/http_client.dart';
import '../data/payment_models.dart';

/// Payment Service for Premium Feature
class PaymentService {
  final HttpClient httpClient;

  PaymentService(this.httpClient);

  /// Lấy thông tin QR Code thanh toán
  /// GET /api/payment/premium/qr
  Future<PaymentQRResponse> getPremiumQRCode() async {
    final response = await httpClient.get('/payment/premium/qr');
    return PaymentQRResponse.fromJson(response);
  }

  /// Kiểm tra trạng thái Premium
  /// GET /api/payment/premium/status
  Future<PremiumStatusResponse> checkPremiumStatus() async {
    final response = await httpClient.get('/payment/premium/status');
    return PremiumStatusResponse.fromJson(response);
  }
}

/// Provider for PaymentService
final paymentServiceProvider = Provider<PaymentService>((ref) {
  final httpClient = ref.watch(httpClientProvider);
  return PaymentService(httpClient);
});
