package vn.dktn.vts.service;

import com.fasterxml.jackson.databind.ObjectMapper;
import lombok.extern.slf4j.Slf4j;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.Pageable;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import vn.dktn.vts.dto.payment.PaymentWebhookLogFilterRequest;
import vn.dktn.vts.dto.payment.PaymentWebhookLogResponse;
import vn.dktn.vts.dto.payment.SepayWebhookRequest;
import vn.dktn.vts.entity.PaymentWebhookLog;
import vn.dktn.vts.exception.CustomException;
import vn.dktn.vts.exception.ErrorCode;
import vn.dktn.vts.repository.PaymentWebhookLogRepository;

import java.time.LocalDateTime;
import java.time.format.DateTimeFormatter;

@Slf4j
@Service
public class PaymentWebhookLogService {

    private static final DateTimeFormatter WEBHOOK_DATE_FORMAT = DateTimeFormatter.ofPattern("yyyy-MM-dd HH:mm:ss");
    private static final DateTimeFormatter ISO_DATE_FORMAT = DateTimeFormatter.ISO_LOCAL_DATE_TIME;

    @Autowired
    private PaymentWebhookLogRepository webhookLogRepository;

    @Autowired
    private ObjectMapper objectMapper;

    /**
     * Save webhook payload to database.
     * Returns true if saved successfully, false if already exists.
     */
    @Transactional
    public boolean saveWebhookLog(SepayWebhookRequest request) {
        if (request.getId() == null) {
            log.warn("Webhook request missing transaction ID, skipping save");
            return false;
        }

        // Check for duplicate
        if (webhookLogRepository.findBySepayTransactionId(request.getId()).isPresent()) {
            log.info("Webhook already processed: sepayTransactionId={}", request.getId());
            return false;
        }

        try {
            String rawPayload = objectMapper.writeValueAsString(request);
            LocalDateTime transactionDate = parseTransactionDate(request.getTransactionDate());

            PaymentWebhookLog webhookLog = PaymentWebhookLog.builder()
                    .sepayTransactionId(request.getId())
                    .gateway(request.getGateway())
                    .transactionDate(transactionDate)
                    .accountNumber(request.getAccountNumber())
                    .subAccount(request.getSubAccount())
                    .code(request.getCode())
                    .content(request.getContent())
                    .transferType(request.getTransferType())
                    .description(request.getDescription())
                    .transferAmount(request.getTransferAmount())
                    .referenceCode(request.getReferenceCode())
                    .accumulated(request.getAccumulated())
                    .rawPayload(rawPayload)
                    .build();

            webhookLogRepository.save(webhookLog);
            log.info("Saved webhook log: sepayTransactionId={}, code={}, amount={}",
                    request.getId(), request.getCode(), request.getTransferAmount());
            return true;
        } catch (Exception e) {
            log.error("Failed to save webhook log: sepayTransactionId={}", request.getId(), e);
            return false;
        }
    }

    /**
     * Search webhook logs with filters and pagination.
     */
    public Page<PaymentWebhookLogResponse> searchLogs(PaymentWebhookLogFilterRequest filter, Pageable pageable) {
        LocalDateTime startDate = parseIsoDate(filter.getStartDate());
        LocalDateTime endDate = parseIsoDate(filter.getEndDate());

        Page<PaymentWebhookLog> logs = webhookLogRepository.searchWebhookLogs(
                filter.getSearch(),
                filter.getGateway(),
                filter.getTransferType(),
                startDate,
                endDate,
                pageable);

        return logs.map(this::mapToResponse);
    }

    /**
     * Get webhook log by ID.
     */
    public PaymentWebhookLogResponse getById(Long id) {
        PaymentWebhookLog log = webhookLogRepository.findById(id)
                .orElseThrow(() -> new CustomException(ErrorCode.WEBHOOK_LOG_NOT_FOUND));
        return mapToResponse(log);
    }

    private PaymentWebhookLogResponse mapToResponse(PaymentWebhookLog entity) {
        return PaymentWebhookLogResponse.builder()
                .id(entity.getId())
                .sepayTransactionId(entity.getSepayTransactionId())
                .gateway(entity.getGateway())
                .transactionDate(entity.getTransactionDate())
                .accountNumber(entity.getAccountNumber())
                .subAccount(entity.getSubAccount())
                .code(entity.getCode())
                .content(entity.getContent())
                .transferType(entity.getTransferType())
                .description(entity.getDescription())
                .transferAmount(entity.getTransferAmount())
                .referenceCode(entity.getReferenceCode())
                .accumulated(entity.getAccumulated())
                .rawPayload(entity.getRawPayload())
                .createdAt(entity.getCreatedAt())
                .build();
    }

    private LocalDateTime parseTransactionDate(String dateStr) {
        if (dateStr == null || dateStr.isEmpty()) {
            return null;
        }
        try {
            return LocalDateTime.parse(dateStr, WEBHOOK_DATE_FORMAT);
        } catch (Exception e) {
            log.warn("Failed to parse transaction date: {}", dateStr);
            return null;
        }
    }

    private LocalDateTime parseIsoDate(String dateStr) {
        if (dateStr == null || dateStr.isEmpty()) {
            return null;
        }
        try {
            return LocalDateTime.parse(dateStr, ISO_DATE_FORMAT);
        } catch (Exception e) {
            log.warn("Failed to parse ISO date: {}", dateStr);
            return null;
        }
    }
}
