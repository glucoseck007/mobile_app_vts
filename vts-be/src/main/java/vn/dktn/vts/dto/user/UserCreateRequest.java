package vn.dktn.vts.dto.user;

import io.swagger.v3.oas.annotations.media.Schema;
import jakarta.validation.constraints.Email;
import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.NotNull;
import jakarta.validation.constraints.Pattern;
import jakarta.validation.constraints.Size;
import lombok.AllArgsConstructor;
import lombok.Builder;
import lombok.Data;
import lombok.NoArgsConstructor;
import vn.dktn.vts.validation.AtLeastOneIdentifier;

import java.time.LocalDate;
import java.time.LocalDateTime;

@Data
@Builder
@NoArgsConstructor
@AllArgsConstructor
@Schema(description = "Request DTO for creating a new user")
@AtLeastOneIdentifier(message = "Ít nhất một trong các trường email, tên đăng nhập hoặc số điện thoại là bắt buộc")
public class UserCreateRequest {

    // Email is now optional
    @Email(message = "Email không hợp lệ")
    @Schema(description = "User email address", example = "user@example.com")
    private String email;

    @NotBlank(message = "Mật khẩu không được để trống")
    @Size(min = 6, message = "Mật khẩu phải có ít nhất 6 ký tự")
    @Schema(description = "User password (min 6 characters)")
    private String password;

    @NotNull(message = "Role ID không được để trống")
    @Schema(description = "Role ID for the user", example = "5")
    private Long roleId;

    @Schema(description = "Whether user is active", example = "true")
    private Boolean active = true;

    // User Profile fields
    @Schema(description = "Username")
    private String username;

    // Phone is now optional - empty string allowed, or must be exactly 10 digits
    @Pattern(regexp = "^$|^\\d{10}$", message = "Số điện thoại phải có 10 ký tự")
    @Schema(description = "Phone number (10 digits)", example = "0912345678")
    private String phone;

    @Schema(description = "Full name", example = "Nguyễn Văn A")
    private String fullName;

    @Schema(description = "Date of birth")
    private LocalDate dob;

    @Schema(description = "Zalo phone number")
    private String zalo;

    // Additional fields for specific roles
    @Schema(description = "Manager user ID - for ROLE_USER to be managed by ROLE_ENTERPRISE_USER")
    private Long managerId;

    @Schema(description = "Registration center ID - for ROLE_REGISTRATION_STAFF")
    private Long centerId;

    @Schema(description = "Premium subscription expiry date")
    private LocalDateTime premiumExpiryDate;
}
