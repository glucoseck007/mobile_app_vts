package vn.dktn.vts.dto.enterprise;

import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.NotNull;
import lombok.AllArgsConstructor;
import lombok.Builder;
import lombok.Data;
import lombok.NoArgsConstructor;
import vn.dktn.vts.enums.LicenseType;

/**
 * Request DTO for creating an enterprise vehicle assigned to a user
 */
@Data
@Builder
@NoArgsConstructor
@AllArgsConstructor
public class EnterpriseVehicleCreateRequest {

    @NotNull(message = "User ID is required")
    private Long userId;

    @NotBlank(message = "Plate number is required")
    private String plateNumber;

    @NotNull(message = "Vehicle type is required")
    private LicenseType vehicleType;

    private Integer manufactureYear;
    private String color;
    private String chassisNumber;
    private String engineNumber;
    private String brand;
    private String model;
}
