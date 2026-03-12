package vn.dktn.vts.dto.payment;

import io.swagger.v3.oas.annotations.media.Schema;
import lombok.AllArgsConstructor;
import lombok.Builder;
import lombok.Data;
import lombok.NoArgsConstructor;

import java.time.LocalDateTime;

/**
 * Response DTO for payment webhook log data.
 */
@Data
@NoArgsConstructor
@AllArgsConstructor
@Builder
@Schema(description = "Payment webhook log response")
public class PaymentWebhookLogResponse {

    @Schema(description = "Log ID", example = "1")
    private Long id;

    @Schema(description = "Sepay transaction ID", example = "37981543")
    private Long sepayTransactionId;

    @Schema(description = "Bank gateway name", example = "VPBank")
    private String gateway;

    @Schema(description = "Transaction date and time")
    private LocalDateTime transactionDate;

    @Schema(description = "Bank account number", example = "0335610213")
    private String accountNumber;

    @Schema(description = "Sub-account (virtual account)")
    private String subAccount;

    @Schema(description = "Payment code", example = "VTS2")
    private String code;

    @Schema(description = "Transfer content")
    private String content;

    @Schema(description = "Transfer type: in/out", example = "in")
    private String transferType;

    @Schema(description = "Full description/SMS content")
    private String description;

    @Schema(description = "Transfer amount in VND", example = "45000")
    private Long transferAmount;

    @Schema(description = "Bank reference code", example = "FT26007813462643")
    private String referenceCode;

    @Schema(description = "Account balance after transaction", example = "0")
    private Long accumulated;

    @Schema(description = "Complete raw JSON payload")
    private String rawPayload;

    @Schema(description = "When the webhook was received")
    private LocalDateTime createdAt;
}
