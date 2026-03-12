package vn.dktn.vts.controller;

import com.fasterxml.jackson.databind.ObjectMapper;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.DisplayName;
import org.junit.jupiter.api.Nested;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.autoconfigure.web.servlet.WebMvcTest;
import org.springframework.boot.test.mock.mockito.MockBean;
import org.springframework.context.annotation.Import;
import org.springframework.http.MediaType;
import org.springframework.test.web.servlet.MockMvc;
import vn.dktn.vts.config.SecurityConfig;
import vn.dktn.vts.dto.payment.SepayWebhookRequest;
import vn.dktn.vts.service.PaymentWebhookLogService;
import vn.dktn.vts.service.PremiumService;
import vn.dktn.vts.util.JwtUtil;

import static org.mockito.ArgumentMatchers.any;
import static org.mockito.Mockito.when;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.get;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.post;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.*;

@WebMvcTest(PaymentController.class)
@Import(SecurityConfig.class)
@DisplayName("PaymentController Tests")
class PaymentControllerTest {

    @Autowired
    private MockMvc mockMvc;

    @Autowired
    private ObjectMapper objectMapper;

    @MockBean
    private PremiumService premiumService;

    @MockBean
    private PaymentWebhookLogService webhookLogService;

    @MockBean
    private JwtUtil jwtUtil;

    @MockBean
    private vn.dktn.vts.repository.UserRepository userRepository;

    private SepayWebhookRequest validWebhookRequest;

    @BeforeEach
    void setUp() {
        validWebhookRequest = SepayWebhookRequest.builder()
                .id(12345L)
                .gateway("Vietcombank")
                .transactionDate("2024-12-30 10:00:00")
                .accountNumber("1234567890")
                .content("VTS1 thanh toan premium")
                .transferType("in")
                .transferAmount(50000L)
                .accumulated(100000L)
                .referenceCode("MBVCB.123456789")
                .description("")
                .build();
    }

    @Nested
    @DisplayName("Sepay Webhook Tests")
    class SepayWebhookTests {

        @Test
        @DisplayName("Should return success=true when payment is processed successfully")
        void shouldReturnSuccessWhenPaymentProcessed() throws Exception {
            when(premiumService.processPayment(any(SepayWebhookRequest.class))).thenReturn(true);

            mockMvc.perform(post("/api/payment/sepay/webhook")
                    .contentType(MediaType.APPLICATION_JSON)
                    .content(objectMapper.writeValueAsString(validWebhookRequest)))
                    .andExpect(status().isOk())
                    .andExpect(jsonPath("$.success").value(true))
                    .andExpect(jsonPath("$.message").value("Payment processed successfully"));
        }

        @Test
        @DisplayName("Should return success=false when payment processing fails")
        void shouldReturnFailureWhenPaymentNotProcessed() throws Exception {
            when(premiumService.processPayment(any(SepayWebhookRequest.class))).thenReturn(false);

            mockMvc.perform(post("/api/payment/sepay/webhook")
                    .contentType(MediaType.APPLICATION_JSON)
                    .content(objectMapper.writeValueAsString(validWebhookRequest)))
                    .andExpect(status().isOk())
                    .andExpect(jsonPath("$.success").value(false))
                    .andExpect(jsonPath("$.message").value("Payment processing failed"));
        }

        @Test
        @DisplayName("Should accept webhook without authentication (public endpoint)")
        void shouldAcceptWebhookWithoutAuth() throws Exception {
            when(premiumService.processPayment(any(SepayWebhookRequest.class))).thenReturn(true);

            mockMvc.perform(post("/api/payment/sepay/webhook")
                    .contentType(MediaType.APPLICATION_JSON)
                    .content(objectMapper.writeValueAsString(validWebhookRequest)))
                    .andExpect(status().isOk());
        }

        @Test
        @DisplayName("Should handle API Key authorization header from Sepay")
        void shouldHandleApiKeyAuthHeader() throws Exception {
            when(premiumService.processPayment(any(SepayWebhookRequest.class))).thenReturn(true);

            mockMvc.perform(post("/api/payment/sepay/webhook")
                    .contentType(MediaType.APPLICATION_JSON)
                    .header("Authorization", "Apikey test-api-key")
                    .content(objectMapper.writeValueAsString(validWebhookRequest)))
                    .andExpect(status().isOk())
                    .andExpect(jsonPath("$.success").value(true));
        }

        @Test
        @DisplayName("Should return 500 for invalid JSON body")
        void shouldReturn500ForInvalidJson() throws Exception {
            mockMvc.perform(post("/api/payment/sepay/webhook")
                    .contentType(MediaType.APPLICATION_JSON)
                    .content("invalid json"))
                    .andExpect(status().isInternalServerError());
        }

        @Test
        @DisplayName("Should handle outgoing transfer type")
        void shouldHandleOutgoingTransfer() throws Exception {
            validWebhookRequest.setTransferType("out");
            when(premiumService.processPayment(any(SepayWebhookRequest.class))).thenReturn(false);

            mockMvc.perform(post("/api/payment/sepay/webhook")
                    .contentType(MediaType.APPLICATION_JSON)
                    .content(objectMapper.writeValueAsString(validWebhookRequest)))
                    .andExpect(status().isOk())
                    .andExpect(jsonPath("$.success").value(false));
        }

        @Test
        @DisplayName("Should handle exception during payment processing")
        void shouldHandleException() throws Exception {
            when(premiumService.processPayment(any(SepayWebhookRequest.class)))
                    .thenThrow(new RuntimeException("Database error"));

            mockMvc.perform(post("/api/payment/sepay/webhook")
                    .contentType(MediaType.APPLICATION_JSON)
                    .content(objectMapper.writeValueAsString(validWebhookRequest)))
                    .andExpect(status().isOk())
                    .andExpect(jsonPath("$.success").value(false))
                    .andExpect(jsonPath("$.message").value("Internal error: Database error"));
        }
    }

    @Nested
    @DisplayName("Premium QR Code Tests")
    class PremiumQrCodeTests {

        @Test
        @DisplayName("Should return 401 when accessing QR endpoint without authentication")
        void shouldReturn401WithoutAuth() throws Exception {
            mockMvc.perform(get("/api/payment/premium/qr"))
                    .andExpect(status().isUnauthorized());
        }
    }

    @Nested
    @DisplayName("Premium Status Tests")
    class PremiumStatusTests {

        @Test
        @DisplayName("Should return 401 when accessing status endpoint without authentication")
        void shouldReturn401WithoutAuth() throws Exception {
            mockMvc.perform(get("/api/payment/premium/status"))
                    .andExpect(status().isUnauthorized());
        }
    }
}
