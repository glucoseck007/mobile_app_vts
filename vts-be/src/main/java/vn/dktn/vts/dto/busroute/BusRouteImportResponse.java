package vn.dktn.vts.dto.busroute;

import lombok.AllArgsConstructor;
import lombok.Builder;
import lombok.Data;
import lombok.NoArgsConstructor;

import java.util.List;

/**
 * Response DTO cho việc import các điểm của tuyến bus
 */
@Data
@Builder
@NoArgsConstructor
@AllArgsConstructor
public class BusRouteImportResponse {

    private Integer totalRows;
    private Integer successCount;
    private Integer failureCount;
    private List<ImportError> errors;

    @Data
    @Builder
    @NoArgsConstructor
    @AllArgsConstructor
    public static class ImportError {
        private Integer rowNumber;
        private String routeCode;
        private String stopName;
        private String errorMessage;
    }
}
