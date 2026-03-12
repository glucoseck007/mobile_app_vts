package vn.dktn.vts.dto.vehicle;

import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.NotNull;
import jakarta.validation.constraints.Pattern;
import lombok.Data;
import vn.dktn.vts.enums.LicenseType;

@Data
public class VehicleRequest {

    @NotBlank(message = "Biển số xe không được để trống")
    @Pattern(regexp = "^[0-9]{2}[A-Z]{1,2}-[0-9]{3,5}$", message = "Biển số xe không đúng định dạng")
    private String plateNumber;

    @NotNull(message = "Loại xe không được để trống")
    private LicenseType vehicleType;

    private Integer manufactureYear;

    private String color;

    private String chassisNumber;

    private String engineNumber;

    private String brand;

    private String model;
}
