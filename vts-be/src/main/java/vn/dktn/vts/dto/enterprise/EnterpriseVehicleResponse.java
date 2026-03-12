package vn.dktn.vts.dto.enterprise;

import lombok.AllArgsConstructor;
import lombok.Builder;
import lombok.Data;
import lombok.NoArgsConstructor;
import vn.dktn.vts.enums.LicenseType;

import java.time.LocalDateTime;

/**
 * Response DTO for enterprise-owned vehicles
 */
@Data
@Builder
@NoArgsConstructor
@AllArgsConstructor
public class EnterpriseVehicleResponse {

    private Long id;
    private String plateNumber;
    private LicenseType vehicleType;
    private Integer manufactureYear;
    private String color;
    private String chassisNumber;
    private String engineNumber;
    private String brand;
    private String model;
    private LocalDateTime createdAt;

    // Current operator info
    private Long currentUserId;
    private String currentUserPhone;
    private String currentUserFullName;
}
