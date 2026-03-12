package vn.dktn.vts.dto.user;

import jakarta.validation.constraints.Email;
import jakarta.validation.constraints.Pattern;
import jakarta.validation.constraints.Size;
import lombok.AllArgsConstructor;
import lombok.Builder;
import lombok.Data;
import lombok.NoArgsConstructor;

import java.time.LocalDate;
import java.time.LocalDateTime;

@Data
@Builder
@NoArgsConstructor
@AllArgsConstructor
public class UserUpdateRequest {

    @Email(message = "Email không hợp lệ")
    private String email;

    @Size(min = 6, message = "Mật khẩu phải có ít nhất 6 ký tự")
    private String password;

    private Long roleId;
    private Boolean active;

    // User Profile fields
    private String username;

    @Pattern(regexp = "^$|^\\d{10}$", message = "Số điện thoại phải có 10 ký tự")
    private String phone;

    private String fullName;
    private LocalDate dob;
    private String zalo;

    // Enhanced fields
    private Long managerId;
    private Long centerId;
    private LocalDateTime premiumExpiryDate;
}
