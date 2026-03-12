package vn.dktn.vts.dto.vehicle;

import lombok.AllArgsConstructor;
import lombok.Builder;
import lombok.Data;
import lombok.NoArgsConstructor;

import java.time.LocalDate;

@Data
@Builder
@NoArgsConstructor
@AllArgsConstructor
public class VehicleMaintenanceResponse {
    private Long id;
    private Long vehicleId;
    private LocalDate serviceDate;
    private Integer odometerKm;
    private String serviceType;
    private String serviceNotes;
    private String garageName;
    private String garagePhone;
    private LocalDate nextServiceDate;
    private Integer nextServiceKm;
}
