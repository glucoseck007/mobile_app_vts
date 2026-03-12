package vn.dktn.vts.dto.user;

import jakarta.validation.constraints.Email;
import lombok.AllArgsConstructor;
import lombok.Builder;
import lombok.Data;
import lombok.NoArgsConstructor;

import java.time.LocalDate;

@Data
@Builder
@NoArgsConstructor
@AllArgsConstructor
public class UserProfileRequest {
    private String fullName;
    private String nickname;
    private String username;
    @Email(message = "Email không hợp lệ")
    private String email;
    private LocalDate dob;
    private String phone;
    private String zalo;
}
