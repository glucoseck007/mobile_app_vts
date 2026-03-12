package vn.dktn.vts.controller;

import org.springframework.web.bind.annotation.RequestMapping;
import vn.dktn.vts.dto.ApiResponse;
import vn.dktn.vts.dto.auth.AuthResponse;
import vn.dktn.vts.dto.auth.LoginRequest;
import vn.dktn.vts.dto.auth.RegisterRequest;
import vn.dktn.vts.dto.auth.ChangePasswordRequest;
import vn.dktn.vts.dto.auth.ResetPasswordRequest;
import vn.dktn.vts.service.AuthService;

import jakarta.validation.Valid;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.PutMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RestController;

import io.swagger.v3.oas.annotations.Operation;
import io.swagger.v3.oas.annotations.security.SecurityRequirement;
import io.swagger.v3.oas.annotations.tags.Tag;

@Tag(name = "Authentication", description = "Đăng nhập và đăng ký tài khoản")
@RestController
@RequestMapping("/api/auth")
public class AuthController {

    @Autowired
    private AuthService authService;

    @Operation(summary = "Đăng nhập")
    @PostMapping("/login")
    public ResponseEntity<ApiResponse<AuthResponse>> login(@Valid @RequestBody LoginRequest loginRequest) {
        AuthResponse response = authService.login(loginRequest);
        return ResponseEntity.ok(ApiResponse.success(response, "Đăng nhập thành công"));
    }

    @Operation(summary = "Đăng ký")
    @PostMapping("/register")
    public ResponseEntity<ApiResponse<AuthResponse>> register(@Valid @RequestBody RegisterRequest registerRequest) {
        AuthResponse response = authService.register(registerRequest);
        return ResponseEntity.ok(ApiResponse.success(response, "Đăng ký thành công"));
    }

    @Operation(summary = "Đổi mật khẩu (yêu cầu đăng nhập)", description = """
            **Mục đích**: Cho phép người dùng đã đăng nhập thay đổi mật khẩu.

            **Yêu cầu**:
            - Người dùng phải đăng nhập và có Bearer Token hợp lệ
            - Nhập đúng mật khẩu hiện tại
            - Mật khẩu mới từ 6-50 ký tự
            - Xác nhận mật khẩu phải trùng với mật khẩu mới

            **Lưu ý cho Tester**: Sau khi đổi mật khẩu thành công, token cũ vẫn hoạt động.
            """)
    @SecurityRequirement(name = "Bearer Authentication")
    @PutMapping("/change-password")
    public ResponseEntity<ApiResponse<AuthResponse>> changePassword(@Valid @RequestBody ChangePasswordRequest request) {
        AuthResponse response = authService.changePassword(request);
        return ResponseEntity.ok(ApiResponse.success(response, "Đổi mật khẩu thành công"));
    }

    @Operation(summary = "Đăng xuất")
    @SecurityRequirement(name = "Bearer Authentication")
    @PostMapping("/logout")
    public ResponseEntity<ApiResponse<AuthResponse>> logout() {
        AuthResponse response = authService.logout();
        return ResponseEntity.ok(ApiResponse.success(response));
    }

    @Operation(summary = "Reset mật khẩu (quên mật khẩu)", description = """
            **Mục đích**: Đặt lại mật khẩu khi người dùng quên mật khẩu.

            **Cách sử dụng**:
            - Cung cấp email HOẶC số điện thoại (chỉ cần 1 trong 2)
            - Mật khẩu sẽ được đặt lại thành: **12345678**

            **Lưu ý cho Tester**: Sau khi gọi API này, đăng nhập ngay với mật khẩu **12345678**
            """)
    @PostMapping("/reset-password")
    public ResponseEntity<ApiResponse<AuthResponse>> resetPassword(@Valid @RequestBody ResetPasswordRequest request) {
        AuthResponse response = authService.resetPassword(request);
        return ResponseEntity.ok(ApiResponse.success(response, "Gửi yêu cầu reset mật khẩu thành công"));
    }
}
