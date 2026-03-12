package vn.dktn.vts.dto.auth;

import io.swagger.v3.oas.annotations.media.Schema;
import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.Size;
import lombok.Data;

@Data
@Schema(description = "Yêu cầu đổi mật khẩu - Người dùng phải đăng nhập trước khi sử dụng API này")
public class ChangePasswordRequest {

    @NotBlank(message = "Current password is required")
    @Schema(description = "Mật khẩu hiện tại của người dùng", example = "oldPassword123", requiredMode = Schema.RequiredMode.REQUIRED)
    private String currentPassword;

    @NotBlank(message = "New password is required")
    @Size(min = 6, max = 50, message = "New password must be between 6 and 50 characters")
    @Schema(description = "Mật khẩu mới (6-50 ký tự)", example = "newPassword456", requiredMode = Schema.RequiredMode.REQUIRED, minLength = 6, maxLength = 50)
    private String newPassword;

    @NotBlank(message = "Confirm password is required")
    @Schema(description = "Xác nhận mật khẩu mới - Phải trùng với mật khẩu mới", example = "newPassword456", requiredMode = Schema.RequiredMode.REQUIRED)
    private String confirmPassword;
}
