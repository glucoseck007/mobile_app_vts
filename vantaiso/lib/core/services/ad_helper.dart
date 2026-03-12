import 'dart:io';

/// Helper class để quản lý Ad Unit IDs cho Google AdMob
/// PRODUCTION - Sử dụng Real Ad Unit IDs
class AdHelper {
  // Production App IDs
  static const String productionAppIdAndroid =
      'ca-app-pub-3881199981633178~9929549576';
  static const String productionAppIdIos =
      'ca-app-pub-3881199981633178~9929549576';

  // Production Banner Ad Unit IDs
  static String get bannerAdUnitId {
    if (Platform.isAndroid) {
      return 'ca-app-pub-3881199981633178/8844710371';
    } else if (Platform.isIOS) {
      return 'ca-app-pub-3881199981633178/8844710371'; // Tạo iOS Ad Unit riêng nếu cần
    }
    throw UnsupportedError('Unsupported platform');
  }
}
