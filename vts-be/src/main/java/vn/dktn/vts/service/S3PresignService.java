package vn.dktn.vts.service;

import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.stereotype.Service;
import org.springframework.util.StringUtils;
import software.amazon.awssdk.services.s3.model.GetObjectRequest;
import software.amazon.awssdk.services.s3.presigner.S3Presigner;
import software.amazon.awssdk.services.s3.presigner.model.GetObjectPresignRequest;
import software.amazon.awssdk.services.s3.presigner.model.PresignedGetObjectRequest;
import vn.dktn.vts.util.S3UrlUtils;

import java.time.Duration;

/**
 * Service để tạo presigned URLs từ stored S3 URLs trong database
 *
 * Flow hoạt động:
 * 1. Database lưu full S3 URLs (ví dụ: https://vantaiso.s3.ap-southeast-1.amazonaws.com/driver-license/front/abc.jpg)
 * 2. Extract S3 object key từ full URL (ví dụ: driver-license/front/abc.jpg)
 * 3. Generate presigned URL từ S3 key (valid 10 phút)
 * 4. Trả về presigned URL cho Flutter app
 */
@Service
@RequiredArgsConstructor
@Slf4j
public class S3PresignService {

    private final S3Presigner s3Presigner;

    @Value("${aws.s3.bucket-name}")
    private String bucketName;

    @Value("${aws.s3.presigned-url-expiration:10}")
    private int presignedUrlExpirationMinutes;

    /**
     * Tạo presigned URL từ stored S3 URL trong database
     *
     * @param storedS3Url Full S3 URL được lưu trong database
     *                    (ví dụ: https://vantaiso.s3.ap-southeast-1.amazonaws.com/driver-license/front/abc.jpg)
     * @return Presigned URL có thời hạn 10 phút, hoặc null nếu URL không hợp lệ
     */
    public String generatePresignedUrlFromStoredUrl(String storedS3Url) {
        if (!StringUtils.hasText(storedS3Url)) {
            log.warn("Stored S3 URL is null or empty, returning null");
            return null;
        }

        // Validate đây có phải S3 URL không
        if (!S3UrlUtils.isValidS3Url(storedS3Url)) {
            log.warn("Invalid S3 URL format: {}", storedS3Url);
            return null;
        }

        // Extract S3 object key từ full URL
        String s3ObjectKey = S3UrlUtils.extractS3Key(storedS3Url);
        if (s3ObjectKey == null) {
            log.warn("Failed to extract S3 key from URL: {}", storedS3Url);
            return null;
        }

        // Generate presigned URL từ S3 key
        return generatePresignedUrl(s3ObjectKey);
    }

    /**
     * Tạo presigned URL từ S3 object key
     *
     * @param s3ObjectKey S3 object key (ví dụ: driver-license/front/abc.jpg)
     * @return Presigned URL có thời hạn 10 phút
     */
    public String generatePresignedUrl(String s3ObjectKey) {
        if (!StringUtils.hasText(s3ObjectKey)) {
            log.warn("S3 object key is null or empty, returning null");
            return null;
        }

        try {
            // Tạo GetObjectRequest
            GetObjectRequest getObjectRequest = GetObjectRequest.builder()
                    .bucket(bucketName)
                    .key(s3ObjectKey)
                    .build();

            // Tạo presign request với thời gian hết hạn
            GetObjectPresignRequest presignRequest = GetObjectPresignRequest.builder()
                    .signatureDuration(Duration.ofMinutes(presignedUrlExpirationMinutes))
                    .getObjectRequest(getObjectRequest)
                    .build();

            // Generate presigned URL
            PresignedGetObjectRequest presignedRequest = s3Presigner.presignGetObject(presignRequest);
            String presignedUrl = presignedRequest.url().toString();

            log.debug("Generated presigned URL for key: {} with expiration: {} minutes",
                     s3ObjectKey, presignedUrlExpirationMinutes);

            return presignedUrl;

        } catch (Exception e) {
            log.error("Failed to generate presigned URL for key: {}, error: {}", s3ObjectKey, e.getMessage(), e);
            return null; // Trả về null thay vì throw exception để không làm crash API
        }
    }

    /**
     * Batch generate presigned URLs từ list stored S3 URLs
     *
     * @param storedS3Urls Danh sách full S3 URLs từ database
     * @return Danh sách presigned URLs tương ứng
     */
    public java.util.List<String> generatePresignedUrlsFromStoredUrls(java.util.List<String> storedS3Urls) {
        if (storedS3Urls == null || storedS3Urls.isEmpty()) {
            return java.util.Collections.emptyList();
        }

        return storedS3Urls.stream()
                .map(this::generatePresignedUrlFromStoredUrl)
                .filter(java.util.Objects::nonNull) // Loại bỏ các URL null
                .collect(java.util.stream.Collectors.toList());
    }
}
