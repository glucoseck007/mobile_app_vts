class ErrorCodeMapper {
  static const Map<String, String> _errorCodeToKey = {
    'INVALID_PASSWORD': 'error_invalid_password',
    'INVALID_EMAIL': 'error_invalid_email',
    'ACCOUNT_LOCKED': 'error_account_locked',
    'ACCOUNT_NOT_ACTIVATED': 'error_account_not_activated',
    'INVALID_CREDENTIALS': 'error_invalid_credentials',
    'USER_NOT_FOUND': 'error_user_not_found',
    'EMAIL_EXIST': 'error_email_exist',
    'USERNAME_EXIST': 'error_username_exist',
    'PHONE_EXIST': 'error_phone_exist',
    'USERNAME_IN_USE': 'error_username_in_use',
    'PHONE_IN_USE': 'error_phone_in_use',
    'EMAIL_ALREADY_EXISTS': 'error_email_already_exists',
    'USERNAME_ALREADY_EXISTS': 'error_username_already_exists',
    'PHONE_ALREADY_EXISTS': 'error_phone_already_exists',
    'OTP_NOT_FOUND': 'error_otp_not_found',
    'OTP_EXPIRED': 'error_otp_expired',
    'OTP_INVALID': 'error_otp_invalid',
    'OTP_MAX_ATTEMPTS_REACHED': 'error_otp_max_attempts_reached',
    'PLAN_DUPLICATE_DATE': 'error_plan_duplicate_date',
    'CONSTRAINT_VIOLATION': 'error_constraint_violation',
  };

  static const Map<String, String> _fallbackMessages = {
    'INVALID_PASSWORD': 'Mật khẩu không đúng',
    'USER_NOT_FOUND': 'Người dùng không tồn tại',
    'INVALID_EMAIL': 'Email không tồn tại',
    'ACCOUNT_LOCKED': 'Tài khoản đã bị khóa',
    'ACCOUNT_NOT_ACTIVATED': 'Tài khoản chưa được kích hoạt. Vui lòng kích hoạt.',
    'INVALID_CREDENTIALS': 'Thông tin đăng nhập không chính xác',
    'EMAIL_EXIST': 'Email đã tồn tại',
    'EMAIL_ALREADY_EXISTS': 'Email đã được sử dụng',
    'USERNAME_EXIST': 'Tên đăng nhập đã tồn tại',
    'USERNAME_IN_USE': 'Tên đăng nhập đã được sử dụng',
    'USERNAME_ALREADY_EXISTS': 'Tên đăng nhập đã được sử dụng',
    'PHONE_EXIST': 'Số điện thoại đã tồn tại',
    'PHONE_IN_USE': 'Số điện thoại đã được sử dụng',
    'PHONE_ALREADY_EXISTS': 'Số điện thoại đã được sử dụng',
    'OTP_NOT_FOUND': 'Mã OTP không tồn tại hoặc đã được xác thực',
    'OTP_EXPIRED': 'Mã OTP đã hết hạn. Vui lòng yêu cầu mã mới.',
    'OTP_INVALID': 'Mã OTP không đúng',
    'OTP_MAX_ATTEMPTS_REACHED': 'Đã vượt quá số lần xác thực OTP cho phép',
    'PLAN_DUPLICATE_DATE': 'Bạn đặt lịch trùng ngày. Vui lòng kiểm tra lại.',
    'CONSTRAINT_VIOLATION':
        'Không thể xóa phương tiện vì đang có dữ liệu liên quan. Vui lòng xóa đăng kiểm/bảo hiểm/bảo dưỡng trước.',
  };

  static String? getLocalizationKey(String? errorCode) {
    if (errorCode == null) return null;
    return _errorCodeToKey[errorCode];
  }

  static String? getFallbackMessage(String? errorCode) {
    if (errorCode == null) return null;
    return _fallbackMessages[errorCode];
  }

  static String getUserMessage(String? errorCode, [String? fallbackMessage]) {
    final message = getFallbackMessage(errorCode);
    if (message != null) return message;
    return fallbackMessage ?? 'Đã xảy ra lỗi';
  }
}

