package vn.dktn.vts.dto.user;

import lombok.AllArgsConstructor;
import lombok.Builder;
import lombok.Data;
import lombok.NoArgsConstructor;
import vn.dktn.vts.dto.registrationcenter.RegistrationCenterDTO;

import java.time.LocalDate;
import java.time.LocalDateTime;
import java.util.List;

@Data
@Builder
@NoArgsConstructor
@AllArgsConstructor
public class UserResponse {

    private Long id;
    private String email;
    private Boolean active;
    private LocalDateTime createdAt;

    // Role information - now with nested object
    private Long roleId;
    private String roleName;
    private RoleInfo role;

    // User Profile information
    private Long profileId;
    private String username;
    private String phone;
    private String fullName;
    private LocalDate dob;
    private String zalo;
    private LocalDateTime profileCreatedAt;
    private LocalDateTime profileUpdatedAt;

    // Premium subscription information
    private Boolean isPremium;
    private LocalDateTime premiumExpiryDate;
    private Long remainingPremiumDays;

    // Driver licenses
    private List<DriverLicenseResponse> driverLicenses;

    // Manager information (for users managed by enterprise) - now with nested
    // object
    private Long managerId;
    private String managerEmail;
    private String managerFullName;
    private UserBasicInfo manager;

    // Registration center information (for registration staff) - now with nested
    // object
    private Long centerId;
    private String centerName;
    private String centerAddress;
    private RegistrationCenterDTO center;

    /**
     * Nested DTO for Role information
     */
    @Data
    @Builder
    @NoArgsConstructor
    @AllArgsConstructor
    public static class RoleInfo {
        private Long id;
        private String name;
        private String displayName;
    }

    /**
     * Nested DTO for basic user information (used for manager reference)
     */
    @Data
    @Builder
    @NoArgsConstructor
    @AllArgsConstructor
    public static class UserBasicInfo {
        private Long id;
        private String email;
        private String fullName;
        private String phone;
        private Boolean active;
    }
}
