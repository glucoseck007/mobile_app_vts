package vn.dktn.vts.dto.user;

import lombok.AllArgsConstructor;
import lombok.Builder;
import lombok.Data;
import lombok.NoArgsConstructor;
import vn.dktn.vts.dto.vehicle.VehicleResponse;

import java.time.LocalDate;
import java.time.LocalDateTime;
import java.util.List;

@Data
@Builder(toBuilder = true)
@NoArgsConstructor
@AllArgsConstructor
public class UserProfileDetailResponse {
    private Long id;
    private String fullName;
    private String nickname;
    private LocalDate dob;
    private String phone;
    private String email;
    private String zalo;
    private List<DriverLicenseResponse> driverLicenses;

    // Premium subscription information
    private Boolean isPremium;
    private LocalDateTime premiumExpiryDate;
    private Long remainingPremiumDays;

    // Role information
    private String role;
    private String roleDisplayName;

    // Registration center information (for staff)
    private Long centerId;
    private String centerName;

    // Vehicles information
    private List<VehicleResponse> vehicles;
}
