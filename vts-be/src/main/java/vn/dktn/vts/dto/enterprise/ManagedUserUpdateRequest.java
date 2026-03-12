package vn.dktn.vts.dto.enterprise;

import lombok.AllArgsConstructor;
import lombok.Builder;
import lombok.Data;
import lombok.NoArgsConstructor;

import java.time.LocalDate;

/**
 * Request DTO for updating a managed user
 */
@Data
@Builder
@NoArgsConstructor
@AllArgsConstructor
public class ManagedUserUpdateRequest {

    private String email;
    private String phone;
    private String password;
    private Boolean active;

    // Profile fields
    private String fullName;
    private String username;
    private LocalDate dob;
    private String zalo;
}
