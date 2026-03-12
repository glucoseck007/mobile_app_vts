import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'payment_service.dart';

/// Service quản lý giới hạn tính năng Free vs Premium
class PremiumFeatureService {
  final PaymentService _paymentService;

  // Cache premium status
  bool? _cachedPremiumStatus;
  DateTime? _lastChecked;

  // Cache timeout: 5 phút
  static const _cacheTimeout = Duration(minutes: 5);

  PremiumFeatureService(this._paymentService);

  /// Kiểm tra user có premium không (với cache)
  Future<bool> isPremiumUser() async {
    // Check cache
    if (_cachedPremiumStatus != null &&
        _lastChecked != null &&
        DateTime.now().difference(_lastChecked!) < _cacheTimeout) {
      return _cachedPremiumStatus!;
    }

    // Fetch from API
    try {
      final status = await _paymentService.checkPremiumStatus();
      _cachedPremiumStatus = status.isPremium;
      _lastChecked = DateTime.now();
      return status.isPremium;
    } catch (e) {
      // Nếu API lỗi, giả định là Free user (safe default)
      return false;
    }
  }

  /// Refresh cache (gọi sau khi thanh toán thành công)
  void refreshPremiumStatus() {
    _cachedPremiumStatus = null;
    _lastChecked = null;
  }

  /// Clear cache (gọi khi logout)
  void clearCache() {
    _cachedPremiumStatus = null;
    _lastChecked = null;
  }

  // ========== GIỚI HẠN TÍNH NĂNG FREE ==========

  /// Nhắc lịch đăng kiểm - Free: 7 ngày trước, Premium: 7/14/30 ngày
  Future<List<int>> getRegistrationReminderDays() async {
    final isPremium = await isPremiumUser();
    if (isPremium) {
      return [7, 14, 30]; // Premium: 3 mốc nhắc
    } else {
      return [7]; // Free: chỉ 7 ngày
    }
  }

  /// Nhắc bảo hiểm TNDS - Free: 7 ngày, Premium: 7/14/30 ngày
  Future<List<int>> getInsuranceReminderDays() async {
    final isPremium = await isPremiumUser();
    if (isPremium) {
      return [7, 14, 30];
    } else {
      return [7];
    }
  }

  /// Nhắc ngày sắp hết hạn GPLX - Free: 7 ngày, Premium: 7/30/60 ngày
  Future<List<int>> getLicenseExpiryReminderDays() async {
    final isPremium = await isPremiumUser();
    if (isPremium) {
      return [7, 30, 60];
    } else {
      return [7];
    }
  }

  /// Nhắc lịch bảo dưỡng - Free: 12 tháng, Premium: 3/6/12 tháng
  Future<List<int>> getMaintenanceReminderMonths() async {
    final isPremium = await isPremiumUser();
    if (isPremium) {
      return [3, 6, 12];
    } else {
      return [12];
    }
  }

  /// Các hình thức thông báo - Free: in-app, Premium: in-app + Zalo OA
  Future<List<String>> getAvailableNotificationChannels() async {
    final isPremium = await isPremiumUser();
    if (isPremium) {
      return ['in_app', 'zalo_oa'];
    } else {
      return ['in_app'];
    }
  }

  /// Nhắc miễn lần - Free: không có, Premium: nhiều lần
  Future<bool> canUseMultipleReminders() async {
    return await isPremiumUser();
  }

  /// Đặt lịch đăng kiểm (đầy đủ) - Free: không có, Premium: có
  Future<bool> canUseFullRegistrationSchedule() async {
    return await isPremiumUser();
  }

  /// GCCN Đăng kiểm, đăng ký - Free: không có, Premium: có
  Future<bool> canAccessRegistrationCertificate() async {
    return await isPremiumUser();
  }

  /// Quảng cáo trong ứng dụng - Free: có, Premium: không
  Future<bool> shouldShowAds() async {
    final isPremium = await isPremiumUser();
    return !isPremium; // Premium users không thấy ads
  }

  /// Affiliate marketing - Free: có, Premium: có (cả 2 đều có)
  Future<bool> canAccessAffiliate() async {
    return true; // Cả Free và Premium đều có
  }

  /// Giá - Free: Free, Premium: có giá
  Future<String> getPricingTier() async {
    final isPremium = await isPremiumUser();
    return isPremium ? 'Premium' : 'Free';
  }

  /// Kiểm tra có thể dùng tính năng Premium không
  /// Trả về: [canUse, reasonIfCannot]
  Future<(bool, String?)> canUseFeature(PremiumFeature feature) async {
    final isPremium = await isPremiumUser();

    if (isPremium) {
      return (true, null); // Premium user có thể dùng tất cả
    }

    // Free user - check từng feature
    switch (feature) {
      case PremiumFeature.multipleRegistrationReminders:
        return (false, 'Nâng cấp Premium để nhận nhắc nhở 7/14/30 ngày trước');

      case PremiumFeature.multipleInsuranceReminders:
        return (false, 'Nâng cấp Premium để nhận nhắc nhở 7/14/30 ngày trước');

      case PremiumFeature.multipleLicenseReminders:
        return (false, 'Nâng cấp Premium để nhận nhắc nhở 7/30/60 ngày trước');

      case PremiumFeature.multipleMaintenanceReminders:
        return (false, 'Nâng cấp Premium để nhận nhắc bảo dưỡng 3/6/12 tháng');

      case PremiumFeature.zaloNotifications:
        return (false, 'Nâng cấp Premium để nhận thông báo qua Zalo OA');

      case PremiumFeature.unlimitedReminders:
        return (false, 'Nâng cấp Premium để nhắc nhiều lần');

      case PremiumFeature.fullRegistrationSchedule:
        return (false, 'Nâng cấp Premium để đặt lịch đăng kiểm đầy đủ');

      case PremiumFeature.registrationCertificate:
        return (false, 'Nâng cấp Premium để truy cập GCCN Đăng kiểm, đăng ký');

      case PremiumFeature.noAds:
        return (false, 'Nâng cấp Premium để tắt quảng cáo');
    }
  }

  /// Get feature description
  String getFeatureDescription(PremiumFeature feature) {
    switch (feature) {
      case PremiumFeature.multipleRegistrationReminders:
        return 'Nhắc đăng kiểm 7/14/30 ngày trước';
      case PremiumFeature.multipleInsuranceReminders:
        return 'Nhắc bảo hiểm TNDS 7/14/30 ngày trước';
      case PremiumFeature.multipleLicenseReminders:
        return 'Nhắc hết hạn GPLX 7/30/60 ngày trước';
      case PremiumFeature.multipleMaintenanceReminders:
        return 'Nhắc bảo dưỡng 3/6/12 tháng';
      case PremiumFeature.zaloNotifications:
        return 'Thông báo qua Zalo OA';
      case PremiumFeature.unlimitedReminders:
        return 'Nhắc nhiều lần';
      case PremiumFeature.fullRegistrationSchedule:
        return 'Đặt lịch đăng kiểm đầy đủ';
      case PremiumFeature.registrationCertificate:
        return 'Truy cập GCCN Đăng kiểm, đăng ký';
      case PremiumFeature.noAds:
        return 'Không có quảng cáo';
    }
  }
}

/// Enum các tính năng Premium
enum PremiumFeature {
  multipleRegistrationReminders,
  multipleInsuranceReminders,
  multipleLicenseReminders,
  multipleMaintenanceReminders,
  zaloNotifications,
  unlimitedReminders,
  fullRegistrationSchedule,
  registrationCertificate,
  noAds,
}

/// Provider cho PremiumFeatureService
final premiumFeatureServiceProvider = Provider<PremiumFeatureService>((ref) {
  final paymentService = ref.watch(paymentServiceProvider);
  return PremiumFeatureService(paymentService);
});

/// Provider để check premium status (cached)
final isPremiumUserProvider = FutureProvider<bool>((ref) async {
  final service = ref.watch(premiumFeatureServiceProvider);
  return await service.isPremiumUser();
});
