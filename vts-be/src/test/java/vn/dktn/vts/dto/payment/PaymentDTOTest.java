package vn.dktn.vts.dto.payment;

import org.junit.jupiter.api.DisplayName;
import org.junit.jupiter.api.Nested;
import org.junit.jupiter.api.Test;

import static org.junit.jupiter.api.Assertions.*;

@DisplayName("Payment DTO Tests")
class PaymentDTOTest {

    @Nested
    @DisplayName("SepayWebhookRequest Tests")
    class SepayWebhookRequestTests {

        @Test
        @DisplayName("Should create request with all fields using builder")
        void shouldCreateRequestWithBuilder() {
            SepayWebhookRequest request = SepayWebhookRequest.builder()
                    .id(12345L)
                    .gateway("Vietcombank")
                    .transactionDate("2024-12-30 10:00:00")
                    .accountNumber("1234567890")
                    .code("VTS123")
                    .content("VTS123 thanh toan premium")
                    .transferType("in")
                    .transferAmount(50000L)
                    .accumulated(100000L)
                    .subAccount("")
                    .referenceCode("MBVCB.123456789")
                    .description("")
                    .build();

            assertEquals(12345L, request.getId());
            assertEquals("Vietcombank", request.getGateway());
            assertEquals("2024-12-30 10:00:00", request.getTransactionDate());
            assertEquals("1234567890", request.getAccountNumber());
            assertEquals("VTS123", request.getCode());
            assertEquals("VTS123 thanh toan premium", request.getContent());
            assertEquals("in", request.getTransferType());
            assertEquals(50000L, request.getTransferAmount());
            assertEquals(100000L, request.getAccumulated());
            assertEquals("", request.getSubAccount());
            assertEquals("MBVCB.123456789", request.getReferenceCode());
            assertEquals("", request.getDescription());
        }

        @Test
        @DisplayName("Should create empty request using no-arg constructor")
        void shouldCreateEmptyRequest() {
            SepayWebhookRequest request = new SepayWebhookRequest();

            assertNull(request.getId());
            assertNull(request.getGateway());
            assertNull(request.getContent());
        }

        @Test
        @DisplayName("Should set and get fields correctly")
        void shouldSetAndGetFields() {
            SepayWebhookRequest request = new SepayWebhookRequest();
            request.setId(999L);
            request.setContent("test content");
            request.setTransferType("out");

            assertEquals(999L, request.getId());
            assertEquals("test content", request.getContent());
            assertEquals("out", request.getTransferType());
        }
    }

    @Nested
    @DisplayName("SepayWebhookResponse Tests")
    class SepayWebhookResponseTests {

        @Test
        @DisplayName("Should create success response")
        void shouldCreateSuccessResponse() {
            SepayWebhookResponse response = SepayWebhookResponse.success("Payment processed");

            assertTrue(response.isSuccess());
            assertEquals("Payment processed", response.getMessage());
        }

        @Test
        @DisplayName("Should create failure response")
        void shouldCreateFailureResponse() {
            SepayWebhookResponse response = SepayWebhookResponse.failure("Payment failed");

            assertFalse(response.isSuccess());
            assertEquals("Payment failed", response.getMessage());
        }

        @Test
        @DisplayName("Should create response with builder")
        void shouldCreateResponseWithBuilder() {
            SepayWebhookResponse response = SepayWebhookResponse.builder()
                    .success(true)
                    .message("Custom message")
                    .build();

            assertTrue(response.isSuccess());
            assertEquals("Custom message", response.getMessage());
        }

        @Test
        @DisplayName("Should create response using all-args constructor")
        void shouldCreateResponseWithAllArgsConstructor() {
            SepayWebhookResponse response = new SepayWebhookResponse(false, "Error message");

            assertFalse(response.isSuccess());
            assertEquals("Error message", response.getMessage());
        }
    }

    @Nested
    @DisplayName("PremiumPaymentInfoResponse Tests")
    class PremiumPaymentInfoResponseTests {

        @Test
        @DisplayName("Should create response with all fields using builder")
        void shouldCreateResponseWithBuilder() {
            PremiumPaymentInfoResponse response = PremiumPaymentInfoResponse.builder()
                    .bankName("VPBank")
                    .accountNumber("0335610213")
                    .accountName("NGUYEN THUONG QUYEN")
                    .amount(50000L)
                    .transferContent("VTS123")
                    .qrCodeUrl("https://qr.sepay.vn/img?acc=0335610213&bank=VPBank&amount=50000&des=VTS123")
                    .userId(123L)
                    .instructions("Quét mã QR để thanh toán")
                    .build();

            assertEquals("VPBank", response.getBankName());
            assertEquals("0335610213", response.getAccountNumber());
            assertEquals("NGUYEN THUONG QUYEN", response.getAccountName());
            assertEquals(50000L, response.getAmount());
            assertEquals("VTS123", response.getTransferContent());
            assertNotNull(response.getQrCodeUrl());
            assertTrue(response.getQrCodeUrl().contains("qr.sepay.vn"));
            assertEquals(123L, response.getUserId());
            assertNotNull(response.getInstructions());
        }

        @Test
        @DisplayName("Should generate QR URL with correct format")
        void shouldGenerateCorrectQrUrl() {
            String expectedUrl = "https://qr.sepay.vn/img?acc=0335610213&bank=VPBank&amount=50000&des=VTS123";

            PremiumPaymentInfoResponse response = PremiumPaymentInfoResponse.builder()
                    .qrCodeUrl(expectedUrl)
                    .build();

            assertTrue(response.getQrCodeUrl().startsWith("https://qr.sepay.vn/img"));
            assertTrue(response.getQrCodeUrl().contains("acc="));
            assertTrue(response.getQrCodeUrl().contains("bank="));
            assertTrue(response.getQrCodeUrl().contains("amount="));
            assertTrue(response.getQrCodeUrl().contains("des="));
        }

        @Test
        @DisplayName("Should allow setting all fields via setters")
        void shouldAllowSettingFields() {
            PremiumPaymentInfoResponse response = new PremiumPaymentInfoResponse();
            response.setBankName("ACB");
            response.setAccountNumber("123456");
            response.setAmount(100000L);
            response.setUserId(456L);

            assertEquals("ACB", response.getBankName());
            assertEquals("123456", response.getAccountNumber());
            assertEquals(100000L, response.getAmount());
            assertEquals(456L, response.getUserId());
        }
    }
}
