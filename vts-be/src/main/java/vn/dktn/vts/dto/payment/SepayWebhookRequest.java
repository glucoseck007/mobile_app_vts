package vn.dktn.vts.dto.payment;

import io.swagger.v3.oas.annotations.media.Schema;
import lombok.AllArgsConstructor;
import lombok.Builder;
import lombok.Data;
import lombok.NoArgsConstructor;

/**
 * DTO matching Sepay's webhook POST payload.
 * Sepay sends this when a bank transaction occurs.
 */
@Data
@NoArgsConstructor
@AllArgsConstructor
@Builder
@Schema(description = "Sepay webhook request payload sent when a bank transaction occurs")
public class SepayWebhookRequest {
    @Schema(description = "Transaction ID from Sepay", example = "12345")
    private Long id;

    @Schema(description = "Bank brand name", example = "Vietcombank")
    private String gateway;

    @Schema(description = "Transaction timestamp (format: yyyy-MM-dd HH:mm:ss)", example = "2024-12-30 10:00:00")
    private String transactionDate;

    @Schema(description = "Bank account number", example = "1234567890")
    private String accountNumber;

    @Schema(description = "Payment code (auto-detected by Sepay)", example = "VTS123")
    private String code;

    @Schema(description = "Transfer content - should contain VTS{userId} for premium upgrade", example = "VTS123 thanh toan premium")
    private String content;

    @Schema(description = "Transfer type: 'in' = incoming, 'out' = outgoing", example = "in", allowableValues = { "in",
            "out" })
    private String transferType;

    @Schema(description = "Transfer amount in VND", example = "50000")
    private Long transferAmount;

    @Schema(description = "Account balance after transaction", example = "100000")
    private Long accumulated;

    @Schema(description = "Sub-account (virtual account)", example = "")
    private String subAccount;

    @Schema(description = "SMS reference code", example = "MBVCB.123456789")
    private String referenceCode;

    @Schema(description = "Full SMS message content", example = "")
    private String description;
}
