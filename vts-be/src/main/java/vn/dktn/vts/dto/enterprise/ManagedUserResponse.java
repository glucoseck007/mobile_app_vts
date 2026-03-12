package vn.dktn.vts.dto.enterprise;

import lombok.AllArgsConstructor;
import lombok.Builder;
import lombok.Data;
import lombok.NoArgsConstructor;

import java.time.LocalDate;
import java.time.LocalDateTime;

/**
 * Response DTO for managed user with profile information
 */
@Data
@Builder
@NoArgsConstructor
@AllArgsConstructor
public class ManagedUserResponse {

    private Long id;
    private String email;
    private String phone;
    private boolean active;
    private LocalDateTime createdAt;

    // Profile information
    private String fullName;
    private String username;
    private LocalDate dob;
    private String zalo;

    // Vehicle count for this user
    private Long vehicleCount;
}
