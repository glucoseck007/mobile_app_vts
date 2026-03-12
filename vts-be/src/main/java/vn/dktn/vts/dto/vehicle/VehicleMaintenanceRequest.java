package vn.dktn.vts.dto.vehicle;

import jakarta.validation.constraints.NotNull;
import lombok.AllArgsConstructor;
import lombok.Builder;
import lombok.Data;
import lombok.NoArgsConstructor;

import java.time.LocalDate;

@Data
@Builder
@NoArgsConstructor
@AllArgsConstructor
public class VehicleMaintenanceRequest {
    @NotNull(message = "Ngày bảo dưỡng không được để trống")
    private LocalDate serviceDate;

    private Integer odometerKm;
    private String serviceType;
    private String serviceNotes;
    private String garageName;
    private String garagePhone;
    private LocalDate nextServiceDate;
    private Integer nextServiceKm;
}
