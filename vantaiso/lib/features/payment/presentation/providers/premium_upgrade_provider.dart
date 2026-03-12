import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/services/payment_service.dart';
import '../../../../core/services/premium_feature_service.dart';
import '../../../../core/data/payment_models.dart';
import '../../../../core/error/api_error.dart';

/// State cho Premium Upgrade
class PremiumUpgradeState {
  final PaymentQRResponse? paymentInfo;
  final bool isPremium;
  final bool isLoading;
  final bool isPolling;
  final String? error;
  final String? expiryDate;
  final int? remainingDays;

  PremiumUpgradeState({
    this.paymentInfo,
    this.isPremium = false,
    this.isLoading = false,
    this.isPolling = false,
    this.error,
    this.expiryDate,
    this.remainingDays,
  });

  PremiumUpgradeState copyWith({
    PaymentQRResponse? paymentInfo,
    bool? isPremium,
    bool? isLoading,
    bool? isPolling,
    String? error,
    String? expiryDate,
    int? remainingDays,
  }) {
    return PremiumUpgradeState(
      paymentInfo: paymentInfo ?? this.paymentInfo,
      isPremium: isPremium ?? this.isPremium,
      isLoading: isLoading ?? this.isLoading,
      isPolling: isPolling ?? this.isPolling,
      error: error,
      expiryDate: expiryDate ?? this.expiryDate,
      remainingDays: remainingDays ?? this.remainingDays,
    );
  }
}

/// Provider cho Premium Upgrade
class PremiumUpgradeNotifier extends StateNotifier<PremiumUpgradeState> {
  final PaymentService _paymentService;
  final PremiumFeatureService _premiumFeatureService;

  PremiumUpgradeNotifier(this._paymentService, this._premiumFeatureService)
    : super(PremiumUpgradeState());

  /// Lấy QR Code thanh toán
  Future<void> fetchQRCode() async {
    state = state.copyWith(isLoading: true, error: null);

    try {
      final paymentInfo = await _paymentService.getPremiumQRCode();
      state = state.copyWith(
        paymentInfo: paymentInfo,
        isLoading: false,
        isPolling: true,
      );
    } on ApiError catch (e) {
      state = state.copyWith(isLoading: false, error: e.message);
    } catch (e) {
      state = state.copyWith(isLoading: false, error: 'Đã xảy ra lỗi: $e');
    }
  }

  /// Kiểm tra trạng thái Premium
  Future<void> checkPremiumStatus() async {
    try {
      final statusResponse = await _paymentService.checkPremiumStatus();

      if (statusResponse.isPremium) {
        state = state.copyWith(
          isPremium: true,
          isPolling: false,
          expiryDate: statusResponse.expiryDate,
          remainingDays: statusResponse.remainingDays,
        );
        // Refresh cache trong PremiumFeatureService
        _premiumFeatureService.refreshPremiumStatus();
      }
    } on ApiError catch (e) {
      // Log error nhưng không hiển thị cho user khi polling
      print('Error checking premium status: ${e.message}');
    } catch (e) {
      print('Error checking premium status: $e');
    }
  }

  /// Dừng polling
  void stopPolling() {
    state = state.copyWith(isPolling: false);
  }

  /// Reset state
  void reset() {
    state = PremiumUpgradeState();
  }

  /// Bắt đầu flow gia hạn (cho user đã có Premium)
  void startRenewal() {
    // Giữ lại thông tin premium hiện tại nhưng cho phép tạo QR mới
    state = state.copyWith(paymentInfo: null, isPolling: false);
  }
}

/// Provider
final premiumUpgradeProvider =
    StateNotifierProvider<PremiumUpgradeNotifier, PremiumUpgradeState>((ref) {
      final paymentService = ref.watch(paymentServiceProvider);
      final premiumFeatureService = ref.watch(premiumFeatureServiceProvider);
      return PremiumUpgradeNotifier(paymentService, premiumFeatureService);
    });
