package vn.dktn.vts.dto.payment;

import io.swagger.v3.oas.annotations.media.Schema;
import lombok.AllArgsConstructor;
import lombok.Builder;
import lombok.Data;
import lombok.NoArgsConstructor;

/**
 * Filter request DTO for searching payment webhook logs.
 */
@Data
@NoArgsConstructor
@AllArgsConstructor
@Builder
@Schema(description = "Payment webhook log filter/search request")
public class PaymentWebhookLogFilterRequest {

    @Schema(description = "Search text (searches in code, content, referenceCode, description)", example = "VTS")
    private String search;

    @Schema(description = "Filter by bank gateway", example = "VPBank")
    private String gateway;

    @Schema(description = "Filter by transfer type: in/out", example = "in")
    private String transferType;

    @Schema(description = "Filter by start date (ISO format)", example = "2026-01-01T00:00:00")
    private String startDate;

    @Schema(description = "Filter by end date (ISO format)", example = "2026-01-31T23:59:59")
    private String endDate;
}
