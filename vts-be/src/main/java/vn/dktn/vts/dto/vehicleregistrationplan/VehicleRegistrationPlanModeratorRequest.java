package vn.dktn.vts.dto.vehicleregistrationplan;

import jakarta.validation.constraints.NotNull;
import lombok.AllArgsConstructor;
import lombok.Builder;
import lombok.Data;
import lombok.NoArgsConstructor;

@Data
@Builder
@NoArgsConstructor
@AllArgsConstructor
public class VehicleRegistrationPlanModeratorRequest {
    @NotNull(message = "Phải chọn chấp nhận hoặc từ chối")
    private Boolean accept;

    private String note; // Bắt buộc khi từ chối
}
