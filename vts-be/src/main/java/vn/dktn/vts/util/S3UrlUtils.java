package vn.dktn.vts.util;

import lombok.extern.slf4j.Slf4j;
import org.springframework.util.StringUtils;

import java.net.URI;
import java.net.URISyntaxException;

/**
 * Utility class để xử lý S3 URLs và keys
 * Hỗ trợ convert giữa full S3 URL và object key
 */
@Slf4j
public class S3UrlUtils {

    private static final String S3_AMAZONAWS_COM = ".s3.";
    private static final String HTTPS_PREFIX = "https://";

    /**
     * Trích xuất S3 object key từ full S3 URL
     *
     * Input example:
     * https://vantaiso.s3.ap-southeast-1.amazonaws.com/driver-license/front/vantaiso/2ce1887d-1e82-40b2-9e1d-cbf375d864ba.jpg
     *
     * Output:
     * driver-license/front/vantaiso/2ce1887d-1e82-40b2-9e1d-cbf375d864ba.jpg
     *
     * @param s3Url Full S3 URL từ database
     * @return S3 object key, hoặc null nếu URL không hợp lệ
     */
    public static String extractS3Key(String s3Url) {
        if (!StringUtils.hasText(s3Url)) {
            log.warn("S3 URL is null or empty");
            return null;
        }

        try {
            // Parse URL
            URI uri = new URI(s3Url);

            // Validate this is an S3 URL
            String host = uri.getHost();
            if (host == null || !host.contains(S3_AMAZONAWS_COM)) {
                log.warn("Invalid S3 URL format: {}", s3Url);
                return null;
            }

            // Extract path (object key)
            String path = uri.getPath();
            if (path == null || path.length() <= 1) {
                log.warn("No object key found in S3 URL: {}", s3Url);
                return null;
            }

            // Remove leading slash
            String objectKey = path.startsWith("/") ? path.substring(1) : path;

            log.debug("Extracted S3 key: {} from URL: {}", objectKey, s3Url);
            return objectKey;

        } catch (URISyntaxException e) {
            log.error("Failed to parse S3 URL: {}, error: {}", s3Url, e.getMessage());
            return null;
        } catch (Exception e) {
            log.error("Unexpected error extracting S3 key from URL: {}, error: {}", s3Url, e.getMessage(), e);
            return null;
        }
    }

    /**
     * Validate xem string có phải là S3 URL không
     *
     * @param url URL cần kiểm tra
     * @return true nếu là S3 URL hợp lệ
     */
    public static boolean isValidS3Url(String url) {
        if (!StringUtils.hasText(url)) {
            return false;
        }

        return url.startsWith(HTTPS_PREFIX) && url.contains(S3_AMAZONAWS_COM);
    }

    /**
     * Construct S3 URL từ bucket name, region và object key
     * Hữu ích cho testing hoặc validation
     *
     * @param bucketName S3 bucket name
     * @param region AWS region
     * @param objectKey S3 object key
     * @return Full S3 URL
     */
    public static String buildS3Url(String bucketName, String region, String objectKey) {
        if (!StringUtils.hasText(bucketName) || !StringUtils.hasText(region) || !StringUtils.hasText(objectKey)) {
            throw new IllegalArgumentException("Bucket name, region and object key must not be null or empty");
        }

        return String.format("https://%s.s3.%s.amazonaws.com/%s", bucketName, region, objectKey);
    }
}
