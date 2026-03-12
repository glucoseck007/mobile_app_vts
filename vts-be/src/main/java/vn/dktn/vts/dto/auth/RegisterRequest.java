package vn.dktn.vts.dto.auth;

import jakarta.validation.constraints.Email;
import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.Size;
import lombok.AllArgsConstructor;
import lombok.Data;
import lombok.NoArgsConstructor;
import vn.dktn.vts.validation.AtLeastOneIdentifier;

@Data
@NoArgsConstructor
@AllArgsConstructor
@AtLeastOneIdentifier(message = "Ít nhất một trong các trường email, tên đăng nhập hoặc số điện thoại là bắt buộc")
public class RegisterRequest {

    // Username is now optional
    @Size(min = 3, max = 50, message = "Username must be between 3 and 50 characters")
    private String username;

    // Email is now optional
    @Email(message = "Email should be valid")
    private String email;

    @NotBlank(message = "Password is required")
    @Size(min = 6, message = "Password must be at least 6 characters")
    private String password;

    // Phone is now optional
    private String phone;
}
