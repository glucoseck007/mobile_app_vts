package vn.dktn.vts.dto.vehicle;

import io.swagger.v3.oas.annotations.media.Schema;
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
public class VehicleRegistrationResponse {
    private Long id;
    private Long vehicleId;
    private VehicleInfo vehicle;
    private LocalDate registrationDate;
    private LocalDate expiryDate;
    private Long centerId;
    private String centerName;
    private String certificateImageFront;
    private String certificateImageBack;
    private List<Integer> notifyDays;
    private Long planId;

    @Data
    @Builder
    @NoArgsConstructor
    @AllArgsConstructor
    @Schema(description = "Thông tin xe")
    public static class VehicleInfo {
        @Schema(description = "ID xe", example = "1")
        private Long id;

        @Schema(description = "Biển số xe", example = "30A-12345")
        private String plateNumber;

        @Schema(description = "Loại phương tiện", example = "CAR")
        private String vehicleType;

        @Schema(description = "Năm sản xuất", example = "2020")
        private Integer manufactureYear;
    }
}
