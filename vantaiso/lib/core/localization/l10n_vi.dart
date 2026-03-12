// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'l10n.dart';

// ignore_for_file: type=lint

/// The translations for Vietnamese (`vi`).
class SVi extends S {
  SVi([String locale = 'vi']) : super(locale);

  @override
  String get appTitle => 'Đăng kiểm phương tiện';

  @override
  String get login_title => 'Đăng nhập';

  @override
  String get login_input_email => 'Email';

  @override
  String get login_input_password => 'Mật khẩu';

  @override
  String get login_hint_email => 'Nhập email';

  @override
  String get login_hint_password => 'Nhập mật khẩu';

  @override
  String get login_button_login => 'Đăng nhập';

  @override
  String get login_button_register => 'Đăng ký';

  @override
  String get register_title => 'Đăng ký';

  @override
  String get register_input_email => 'Email';

  @override
  String get register_input_phone => 'Số điện thoại';

  @override
  String get register_input_username => 'Tên đăng nhập';

  @override
  String get register_input_password => 'Mật khẩu';

  @override
  String get register_input_confirmPassword => 'Xác nhận mật khẩu';

  @override
  String get register_hint_email => 'Nhập địa chỉ email';

  @override
  String get register_hint_phone => 'Nhập số điện thoại';

  @override
  String get register_hint_username => 'Chọn tên đăng nhập';

  @override
  String get register_hint_password => 'Tạo mật khẩu';

  @override
  String get register_hint_confirmPassword => 'Xác nhận mật khẩu';

  @override
  String get register_button_register => 'Đăng ký';

  @override
  String get register_button_backToLogin => 'Quay lại đăng nhập';

  @override
  String get validation_required => 'Trường này là bắt buộc';

  @override
  String get validation_email_invalid => 'Định dạng email không hợp lệ';

  @override
  String get validation_password_mismatch => 'Mật khẩu không khớp';

  @override
  String get validation_password_min_length =>
      'Mật khẩu phải có ít nhất 6 ký tự';

  @override
  String get validation_phone_invalid => 'Định dạng số điện thoại không hợp lệ';

  @override
  String get validation_username_min_length =>
      'Tên đăng nhập phải có ít nhất 3 ký tự';

  @override
  String get validation_username_invalid_chars =>
      'Tên đăng nhập chỉ được chứa chữ cái, số, dấu chấm và gạch dưới';

  @override
  String get validation_full_name_min_length =>
      'Họ và tên phải có ít nhất 2 ký tự';

  @override
  String get validation_full_name_invalid_chars =>
      'Họ và tên chỉ được chứa chữ cái, khoảng trắng và các ký tự tên thường dùng';

  @override
  String get app_name => 'Vận Tải Số';

  @override
  String get app_description => 'Giao thông số - Kết nối số';

  @override
  String get login_subtitle => 'Đăng nhập vào tài khoản của bạn';

  @override
  String get login_forgot_password => 'Quên mật khẩu?';

  @override
  String get login_no_account => 'Chưa có tài khoản?';

  @override
  String get register_subtitle => 'Vui lòng điền thông tin của bạn';

  @override
  String get register_button_create => 'Tạo tài khoản';

  @override
  String get register_already_have_account => 'Đã có tài khoản?';

  @override
  String get register_sign_in_link => 'Đăng nhập';

  @override
  String get forgot_password_title => 'Đặt lại mật khẩu';

  @override
  String get forgot_password_subtitle => 'Quên mật khẩu của bạn?';

  @override
  String get forgot_password_description =>
      'Nhập địa chỉ email và chúng tôi sẽ gửi cho bạn liên kết đặt lại';

  @override
  String get forgot_password_email_label => 'Địa chỉ Email';

  @override
  String get forgot_password_email_hint => 'Nhập địa chỉ email của bạn';

  @override
  String get forgot_password_send_button => 'Gửi email đặt lại';

  @override
  String get forgot_password_success_title => 'Kiểm tra Email của bạn';

  @override
  String get forgot_password_success_message =>
      'Chúng tôi đã gửi liên kết đặt lại mật khẩu đến';

  @override
  String get forgot_password_check_email_message =>
      'Vui lòng kiểm tra email và nhấp vào liên kết để đặt lại mật khẩu của bạn.';

  @override
  String get forgot_password_no_email => 'Chưa nhận được email? ';

  @override
  String get forgot_password_resend => 'Gửi lại';

  @override
  String get forgot_password_back_to_login => 'Quay lại Đăng nhập';

  @override
  String get forgot_password_success_instruction =>
      'Vui lòng kiểm tra email và nhấp vào liên kết để đặt lại mật khẩu.';

  @override
  String get forgot_password_resend_question => 'Không nhận được?';

  @override
  String get forgot_password_resend_button => 'Gửi lại';

  @override
  String get forgot_password_remember_password => 'Nhớ lại mật khẩu?';

  @override
  String get common_back_to_login => 'Quay lại Đăng nhập';

  @override
  String get error_invalid_password => 'Mật khẩu không đúng';

  @override
  String get error_invalid_email => 'Email không tồn tại';

  @override
  String get error_account_locked => 'Tài khoản đã bị khóa';

  @override
  String get error_account_not_activated => 'Tài khoản chưa được kích hoạt';

  @override
  String get error_invalid_credentials => 'Thông tin đăng nhập không chính xác';

  @override
  String get error_user_not_found => 'Người dùng không tồn tại';

  @override
  String get error_network => 'Lỗi kết nối mạng';

  @override
  String get error_server => 'Lỗi máy chủ';

  @override
  String get error_unknown => 'Đã xảy ra lỗi';

  @override
  String get error => 'Lỗi';
}
