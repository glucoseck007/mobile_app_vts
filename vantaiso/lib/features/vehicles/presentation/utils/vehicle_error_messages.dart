class VehicleErrorMessages {
  static const Map<String, String> _errorCodeMessages = {
    'PLATE_NUMBER_EXIST': 'Biển số xe đã tồn tại',
    'CHASSIS_NUMBER_EXIST': 'Số khung xe đã tồn tại',
    'INVALID_VEHICLE_TYPE': 'Loại phương tiện không hợp lệ',
    'INVALID_PLATE_NUMBER_FORMAT': 'Biển số xe không đúng định dạng',
    'INVALID_CHASSIS_NUMBER_FORMAT': 'Số khung xe không đúng định dạng',
    'INVALID_MANUFACTURE_YEAR': 'Năm sản xuất không hợp lệ',
    'VEHICLE_NOT_FOUND': 'Không tìm thấy phương tiện',
    'UNAUTHORIZED_ACCESS': 'Bạn không có quyền truy cập',
    'REGISTRATION_CENTER_NOT_FOUND': 'Không tìm thấy trung tâm đăng kiểm',
    'INSURANCE_COMPANY_NOT_FOUND': 'Không tìm thấy công ty bảo hiểm',
  };

  static String getErrorMessage(String? errorCode, String? defaultMessage) {
    if (errorCode != null && _errorCodeMessages.containsKey(errorCode)) {
      return _errorCodeMessages[errorCode]!;
    }
    return defaultMessage ?? 'Đã xảy ra lỗi không xác định';
  }

  static String getVehicleCreationErrorMessage(
    String? errorCode,
    String? defaultMessage,
  ) {
    switch (errorCode) {
      case 'PLATE_NUMBER_EXIST':
        return 'Biển số xe đã tồn tại. Vui lòng kiểm tra lại hoặc sử dụng biển số khác.';
      case 'CHASSIS_NUMBER_EXIST':
        return 'Số khung xe đã tồn tại. Vui lòng kiểm tra lại số khung.';
      case 'INVALID_PLATE_NUMBER_FORMAT':
        return 'Biển số xe không đúng định dạng. Vui lòng nhập theo mẫu: 30A-12345';
      case 'INVALID_CHASSIS_NUMBER_FORMAT':
        return 'Số khung xe phải có đúng 17 ký tự (chữ cái và số).';
      case 'INVALID_MANUFACTURE_YEAR':
        return 'Năm sản xuất phải từ 1990 đến 2030.';
      case 'INVALID_VEHICLE_TYPE':
        return 'Loại phương tiện không hợp lệ. Vui lòng chọn lại.';
      default:
        return getErrorMessage(errorCode, defaultMessage);
    }
  }
}
