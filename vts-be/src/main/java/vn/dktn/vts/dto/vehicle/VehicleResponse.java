package vn.dktn.vts.dto.vehicle;

import io.swagger.v3.oas.annotations.media.Schema;
import lombok.AllArgsConstructor;
import lombok.Builder;
import lombok.Data;
import lombok.NoArgsConstructor;
import vn.dktn.vts.enums.LicenseType;

import java.time.LocalDateTime;

@Data
@Builder
@NoArgsConstructor
@AllArgsConstructor
@Schema(description = "Vehicle response with owner information")
public class VehicleResponse {
    @Schema(description = "Vehicle ID", example = "1")
    private Long id;

    @Schema(description = "License plate number", example = "30A-12345")
    private String plateNumber;

    @Schema(description = "Vehicle type", example = "CAR")
    private LicenseType vehicleType;

    @Schema(description = "Manufacture year", example = "2020")
    private Integer manufactureYear;

    @Schema(description = "Vehicle brand", example = "Toyota")
    private String brand;

    @Schema(description = "Vehicle model", example = "Vios")
    private String model;

    @Schema(description = "Vehicle color", example = "Đen")
    private String color;

    @Schema(description = "Chassis number", example = "1HGCM82633A004572")
    private String chassisNumber;

    @Schema(description = "Engine number", example = "1HGCM82633A004572")
    private String engineNumber;

    @Schema(description = "Created timestamp")
    private LocalDateTime createdAt;

    @Schema(description = "Additional message")
    private String message;

    // Related entity IDs
    @Schema(description = "Registration record ID")
    private Long registrationId;

    @Schema(description = "Insurance record ID")
    private Long insuranceId;

    @Schema(description = "Maintenance record ID")
    private Long maintenanceId;

    // Owner information
    @Schema(description = "Owner user ID", example = "1")
    private Long ownerId;

    @Schema(description = "Owner email", example = "user@example.com")
    private String ownerEmail;

    @Schema(description = "Owner full name", example = "Nguyễn Văn A")
    private String ownerFullName;

    @Schema(description = "Owner phone number", example = "0901234567")
    private String ownerPhone;
}
