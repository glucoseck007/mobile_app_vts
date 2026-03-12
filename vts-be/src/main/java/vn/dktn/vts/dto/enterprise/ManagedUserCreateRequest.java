package vn.dktn.vts.dto.enterprise;

import jakarta.validation.constraints.NotBlank;
import lombok.AllArgsConstructor;
import lombok.Builder;
import lombok.Data;
import lombok.NoArgsConstructor;

import java.time.LocalDate;

/**
 * Request DTO for creating a managed user under an enterprise
 */
@Data
@Builder
@NoArgsConstructor
@AllArgsConstructor
public class ManagedUserCreateRequest {

    private String email;

    @NotBlank(message = "Phone number is required")
    private String phone;

    private String password; // Optional, defaults to "12345678"

    // Profile fields
    private String fullName;
    private String username;
    private LocalDate dob;
    private String zalo;
}
