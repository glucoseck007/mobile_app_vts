package vn.dktn.vts.dto.payment;

import io.swagger.v3.oas.annotations.media.Schema;
import lombok.AllArgsConstructor;
import lombok.Builder;
import lombok.Data;
import lombok.NoArgsConstructor;

/**
 * Response DTO containing payment information and QR code URL for premium
 * upgrade.
 */
@Data
@NoArgsConstructor
@AllArgsConstructor
@Builder
@Schema(description = "Payment information for premium upgrade with QR code")
public class PremiumPaymentInfoResponse {
    @Schema(description = "Bank name", example = "VPBank")
    private String bankName;

    @Schema(description = "Bank account number", example = "0335610213")
    private String accountNumber;

    @Schema(description = "Account holder name", example = "NGUYEN THUONG QUYEN")
    private String accountName;

    @Schema(description = "Suggested transfer amount in VND", example = "50000")
    private Long amount;

    @Schema(description = "Transfer content - include this in your transfer", example = "VTS123")
    private String transferContent;

    @Schema(description = "QR code image URL - scan with banking app to pay", example = "https://qr.sepay.vn/img?acc=0335610213&bank=VPBank&amount=50000&des=VTS123")
    private String qrCodeUrl;

    @Schema(description = "User ID for the payment", example = "123")
    private Long userId;

    @Schema(description = "Instructions for the user")
    private String instructions;
}
