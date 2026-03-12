package vn.dktn.vts.controller;

import io.swagger.v3.oas.annotations.Operation;
import io.swagger.v3.oas.annotations.media.Content;
import io.swagger.v3.oas.annotations.media.Schema;
import io.swagger.v3.oas.annotations.responses.ApiResponse;
import io.swagger.v3.oas.annotations.responses.ApiResponses;
import io.swagger.v3.oas.annotations.security.SecurityRequirement;
import io.swagger.v3.oas.annotations.tags.Tag;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.PageRequest;
import org.springframework.data.domain.Pageable;
import org.springframework.http.ResponseEntity;
import org.springframework.security.access.prepost.PreAuthorize;
import org.springframework.security.core.Authentication;
import org.springframework.security.core.context.SecurityContextHolder;
import org.springframework.web.bind.annotation.*;
import vn.dktn.vts.dto.payment.PaymentWebhookLogFilterRequest;
import vn.dktn.vts.dto.payment.PaymentWebhookLogResponse;
import vn.dktn.vts.dto.payment.PremiumPaymentInfoResponse;
import vn.dktn.vts.dto.payment.SepayWebhookRequest;
import vn.dktn.vts.dto.payment.SepayWebhookResponse;
import vn.dktn.vts.service.PaymentWebhookLogService;
import vn.dktn.vts.service.PremiumService;

import java.net.URLEncoder;
import java.nio.charset.StandardCharsets;

/**
 * Controller for payment-related endpoints including Sepay webhook.
 */
@RestController
@RequestMapping("/api/payment")
@Tag(name = "Payment", description = "APIs for premium subscription and Sepay payment webhook")
public class PaymentController {
        private static final Logger logger = LoggerFactory.getLogger(PaymentController.class);
        private static final String SEPAY_QR_BASE_URL = "https://qr.sepay.vn/img";

        @Autowired
        private PremiumService premiumService;

        @Autowired
        private PaymentWebhookLogService webhookLogService;

        @Value("${sepay.account-number}")
        private String accountNumber;

        @Value("${sepay.account-name}")
        private String accountName;

        @Value("${sepay.bank-name}")
        private String bankName;

        @Value("${premium.payment-code-prefix:VTS}")
        private String paymentCodePrefix;

        @Value("${premium.price:49000}")
        private Long premiumPrice;

        /**
         * Extract userId from JWT token in SecurityContext.
         */
        private Long getCurrentUserId() {
                Authentication authentication = SecurityContextHolder.getContext().getAuthentication();
                if (authentication != null && authentication.getPrincipal() != null) {
                        // The principal is set to userId in JwtRequestFilter
                        return Long.parseLong(authentication.getPrincipal().toString());
                }
                throw new IllegalStateException("User not authenticated");
        }

        /**
         * Generate QR code and payment info for premium upgrade.
         * Requires JWT authentication - userId is extracted from token.
         */
        @Operation(summary = "Get Premium Payment QR Code", description = """
                        Generate a Sepay QR code for the authenticated user to scan and pay for premium upgrade.

                        **Requires JWT authentication** - userId is extracted from token.

                        The QR code contains:
                        - Bank account details
                        - Suggested amount (45,000 VND)
                        - Transfer content with user ID (VTS{userId})

                        User can scan this QR with any banking app to make the payment.
                        After successful transfer, the webhook will automatically grant 30 days of premium.
                        """, security = @SecurityRequirement(name = "Bearer Authentication"))
        @ApiResponses(value = {
                        @ApiResponse(responseCode = "200", description = "Payment info and QR code generated successfully", content = @Content(schema = @Schema(implementation = PremiumPaymentInfoResponse.class))),
                        @ApiResponse(responseCode = "401", description = "Unauthorized - JWT token required")
        })
        @GetMapping("/premium/qr")
        public ResponseEntity<PremiumPaymentInfoResponse> getPremiumQrCode() {
                Long userId = getCurrentUserId();
                String transferContent = paymentCodePrefix + userId;

                // Build QR URL using Sepay's QR service
                String qrUrl = String.format("%s?acc=%s&bank=%s&amount=%d&des=%s",
                                SEPAY_QR_BASE_URL,
                                accountNumber,
                                URLEncoder.encode(bankName, StandardCharsets.UTF_8),
                                premiumPrice,
                                URLEncoder.encode(transferContent, StandardCharsets.UTF_8));

                PremiumPaymentInfoResponse response = PremiumPaymentInfoResponse.builder()
                                .bankName(bankName)
                                .accountNumber(accountNumber)
                                .accountName(accountName)
                                .amount(premiumPrice)
                                .transferContent(transferContent)
                                .qrCodeUrl(qrUrl)
                                .userId(userId)
                                .instructions("Quét mã QR bằng ứng dụng ngân hàng hoặc chuyển khoản thủ công với nội dung: "
                                                + transferContent)
                                .build();

                logger.info("Generated premium QR code for userId={}", userId);
                return ResponseEntity.ok(response);
        }

        /**
         * Webhook endpoint for Sepay payment notifications.
         * This endpoint is public and receives POST requests from Sepay when a payment
         * is made.
         * 
         * Sepay sends transaction data and expects:
         * - Response body: {"success": true, ...}
         * - HTTP status: 200 or 201
         * 
         * @param request The Sepay webhook payload
         * @return SepayWebhookResponse with success status
         */
        @Operation(summary = "Sepay Webhook", description = """
                                             Webhook endpoint to receive payment notifications from Sepay.

                                             **This endpoint is PUBLIC** - no authentication required.

                                             When a bank transfer is received, Sepay sends a POST request with transaction details.
                                             The system will:
                                             			1. Extract userId from transfer content (format: VTS{userId}, e.g., "VTS123")
                        2. Verify the transaction hasn't been processed before
                        3. Grant the user 30 days of premium (or extend existing subscription)

                                             **Payment Instructions for Users:**
                                             - Transfer any amount to the configured bank account
                                             - Include "VTS{your_user_id}" in the transfer content
                                             - Example: "VTS123 thanh toan premium"
                                             """, security = {})
        @ApiResponses(value = {
                        @ApiResponse(responseCode = "200", description = "Webhook processed successfully", content = @Content(schema = @Schema(implementation = SepayWebhookResponse.class)))
        })
        @PostMapping("/sepay/webhook")
        public ResponseEntity<SepayWebhookResponse> handleSepayWebhook(@RequestBody SepayWebhookRequest request) {
                logger.info("Received Sepay webhook: transactionId={}, transferType={}, amount={}",
                                request.getId(), request.getTransferType(), request.getTransferAmount());

                // Always save webhook log first
                webhookLogService.saveWebhookLog(request);

                try {
                        boolean processed = premiumService.processPayment(request);

                        if (processed) {
                                logger.info("Sepay webhook processed successfully: transactionId={}", request.getId());
                                return ResponseEntity
                                                .ok(SepayWebhookResponse.success("Payment processed successfully"));
                        } else {
                                logger.warn("Sepay webhook processing failed: transactionId={}", request.getId());
                                return ResponseEntity.ok(SepayWebhookResponse.failure("Payment processing failed"));
                        }
                } catch (Exception e) {
                        logger.error("Error processing Sepay webhook: transactionId={}", request.getId(), e);
                        return ResponseEntity.ok(SepayWebhookResponse.failure("Internal error: " + e.getMessage()));
                }
        }

        /**
         * Check the premium status of the authenticated user.
         * Requires JWT authentication - userId is extracted from token.
         */
        @Operation(summary = "Check Premium Status", description = """
                        Check if the authenticated user has active premium subscription.

                        **Requires JWT authentication** - userId is extracted from token.

                        Premium is granted for 30 days after each successful payment via Sepay.
                        Payments extend existing subscription if still active.
                        """, security = @SecurityRequirement(name = "Bearer Authentication"))
        @ApiResponses(value = {
                        @ApiResponse(responseCode = "200", description = "Premium status retrieved successfully", content = @Content(schema = @Schema(example = "{\"userId\": 1, \"isPremium\": true, \"expiryDate\": \"2024-02-01T12:00:00\", \"remainingDays\": 25}"))),
                        @ApiResponse(responseCode = "401", description = "Unauthorized - JWT token required")
        })
        @GetMapping("/premium/status")
        public ResponseEntity<?> getPremiumStatus() {
                Long userId = getCurrentUserId();
                boolean isPremium = premiumService.isPremium(userId);

                java.util.Map<String, Object> response = new java.util.HashMap<>();
                response.put("userId", userId);
                response.put("isPremium", isPremium);

                if (isPremium) {
                        response.put("expiryDate", premiumService.getPremiumExpiryDate(userId));
                        response.put("remainingDays", premiumService.getRemainingPremiumDays(userId));
                }

                return ResponseEntity.ok(response);
        }

        /**
         * List all payment webhook logs with pagination and filters.
         * Admin/Moderator only.
         */
        @Operation(summary = "List Payment Webhook Logs", description = """
                        Get a paginated list of all payment webhook logs with optional filters.

                        **Requires ADMIN or MODERATOR role.**

                        Filters:
                        - search: Search in code, content, referenceCode, description
                        - gateway: Filter by bank gateway (e.g., VPBank)
                        - transferType: Filter by transfer type (in/out)
                        - startDate/endDate: Filter by transaction date range (ISO format)
                        """, security = @SecurityRequirement(name = "Bearer Authentication"))
        @ApiResponses(value = {
                        @ApiResponse(responseCode = "200", description = "Webhook logs retrieved successfully"),
                        @ApiResponse(responseCode = "401", description = "Unauthorized - JWT token required"),
                        @ApiResponse(responseCode = "403", description = "Forbidden - Admin or Moderator role required")
        })
        @GetMapping("/admin/webhook-logs")
        @PreAuthorize("hasRole('ADMIN') or hasRole('MODERATOR')")
        public ResponseEntity<Page<PaymentWebhookLogResponse>> getWebhookLogs(
                        @RequestParam(required = false) String search,
                        @RequestParam(required = false) String gateway,
                        @RequestParam(required = false) String transferType,
                        @RequestParam(required = false) String startDate,
                        @RequestParam(required = false) String endDate,
                        @RequestParam(defaultValue = "0") int page,
                        @RequestParam(defaultValue = "10") int size) {

                PaymentWebhookLogFilterRequest filter = PaymentWebhookLogFilterRequest.builder()
                                .search(search)
                                .gateway(gateway)
                                .transferType(transferType)
                                .startDate(startDate)
                                .endDate(endDate)
                                .build();

                Pageable pageable = PageRequest.of(page, size);
                Page<PaymentWebhookLogResponse> logs = webhookLogService.searchLogs(filter, pageable);

                logger.info("Retrieved {} webhook logs (page {}, size {})", logs.getTotalElements(), page, size);
                return ResponseEntity.ok(logs);
        }

        /**
         * Get a single payment webhook log by ID.
         * Admin/Moderator only.
         */
        @Operation(summary = "Get Payment Webhook Log Detail", description = """
                        Get detailed information about a specific payment webhook log including the raw JSON payload.

                        **Requires ADMIN or MODERATOR role.**
                        """, security = @SecurityRequirement(name = "Bearer Authentication"))
        @ApiResponses(value = {
                        @ApiResponse(responseCode = "200", description = "Webhook log retrieved successfully"),
                        @ApiResponse(responseCode = "401", description = "Unauthorized - JWT token required"),
                        @ApiResponse(responseCode = "403", description = "Forbidden - Admin or Moderator role required"),
                        @ApiResponse(responseCode = "404", description = "Webhook log not found")
        })
        @GetMapping("/admin/webhook-logs/{id}")
        @PreAuthorize("hasRole('ADMIN') or hasRole('MODERATOR')")
        public ResponseEntity<PaymentWebhookLogResponse> getWebhookLogById(@PathVariable Long id) {
                PaymentWebhookLogResponse log = webhookLogService.getById(id);
                return ResponseEntity.ok(log);
        }
}
