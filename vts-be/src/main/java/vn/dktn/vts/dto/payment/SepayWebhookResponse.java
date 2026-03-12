package vn.dktn.vts.dto.payment;

import io.swagger.v3.oas.annotations.media.Schema;
import lombok.AllArgsConstructor;
import lombok.Builder;
import lombok.Data;
import lombok.NoArgsConstructor;

/**
 * Response DTO for Sepay webhook.
 * Sepay expects {"success": true} with HTTP 200/201 for successful processing.
 */
@Data
@NoArgsConstructor
@AllArgsConstructor
@Builder
@Schema(description = "Response for Sepay webhook - Sepay expects success=true with HTTP 200/201")
public class SepayWebhookResponse {
    @Schema(description = "Whether the payment was processed successfully", example = "true")
    private boolean success;

    @Schema(description = "Status message", example = "Payment processed successfully")
    private String message;

    public static SepayWebhookResponse success(String message) {
        return new SepayWebhookResponse(true, message);
    }

    public static SepayWebhookResponse failure(String message) {
        return new SepayWebhookResponse(false, message);
    }
}
