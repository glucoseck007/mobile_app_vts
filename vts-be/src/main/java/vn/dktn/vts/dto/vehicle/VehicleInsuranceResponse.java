package vn.dktn.vts.dto.vehicle;

import lombok.AllArgsConstructor;
import lombok.Builder;
import lombok.Data;
import lombok.NoArgsConstructor;

import java.time.LocalDate;
import java.util.List;

@Data
@Builder
@NoArgsConstructor
@AllArgsConstructor
public class VehicleInsuranceResponse {
    private Long id;
    private Long vehicleId;
    private LocalDate issueDate;
    private LocalDate expiryDate;
    private String insuranceImageFront;
    private String insuranceImageBack;
    private List<Integer> notifyDays;
}
