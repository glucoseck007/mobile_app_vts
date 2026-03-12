package vn.dktn.vts.dto.enterprise;

import lombok.AllArgsConstructor;
import lombok.Builder;
import lombok.Data;
import lombok.NoArgsConstructor;

import java.util.ArrayList;
import java.util.List;

/**
 * Response DTO for Excel import results
 */
@Data
@Builder
@NoArgsConstructor
@AllArgsConstructor
public class ExcelImportResponse {

    private int totalRows;
    private int successCount;
    private int failureCount;

    @Builder.Default
    private List<ImportError> errors = new ArrayList<>();

    @Data
    @Builder
    @NoArgsConstructor
    @AllArgsConstructor
    public static class ImportError {
        private int rowNumber;
        private String plateNumber;
        private String phone;
        private String errorMessage;
    }
}
