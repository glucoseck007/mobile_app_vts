package vn.dktn.vts.config;

import com.amazonaws.auth.AWSStaticCredentialsProvider;
import com.amazonaws.auth.BasicAWSCredentials;
import com.amazonaws.regions.Regions;
import com.amazonaws.services.s3.AmazonS3;
import com.amazonaws.services.s3.AmazonS3ClientBuilder;
import lombok.extern.slf4j.Slf4j;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.context.annotation.Bean;
import org.springframework.context.annotation.Configuration;
import software.amazon.awssdk.auth.credentials.AwsBasicCredentials;
import software.amazon.awssdk.auth.credentials.StaticCredentialsProvider;
import software.amazon.awssdk.regions.Region;
import software.amazon.awssdk.services.s3.S3Client;
import software.amazon.awssdk.services.s3.presigner.S3Presigner;

/**
 * Cấu hình AWS S3 hỗ trợ cả SDK v1 và v2
 * - SDK v1: Cho S3FileStorageService (upload files)
 * - SDK v2: Cho S3PresignService (generate presigned URLs)
 */
@Configuration
@Slf4j
public class S3Config {

    @Value("${aws.s3.region}")
    private String region;

    @Value("${aws.s3.access-key}")
    private String accessKey;

    @Value("${aws.s3.secret-key}")
    private String secretKey;

    /**
     * Tạo bean AmazonS3 client (AWS SDK v1) cho S3FileStorageService
     * @return AmazonS3 client đã được cấu hình
     */
    @Bean
    public AmazonS3 amazonS3Client() {
        try {
            log.info("Initializing AWS S3 client v1 for region: {}", region);

            BasicAWSCredentials awsCredentials = new BasicAWSCredentials(accessKey, secretKey);

            AmazonS3 s3Client = AmazonS3ClientBuilder.standard()
                    .withRegion(Regions.fromName(region))
                    .withCredentials(new AWSStaticCredentialsProvider(awsCredentials))
                    .build();

            log.info("AWS S3 client v1 initialized successfully");
            return s3Client;

        } catch (Exception e) {
            log.error("Failed to create S3 client v1: {}", e.getMessage(), e);
            throw new RuntimeException("Could not initialize S3 client v1", e);
        }
    }

    /**
     * Tạo bean S3Client (AWS SDK v2) cho tương tác với S3
     * @return S3Client đã được cấu hình
     */
    @Bean
    public S3Client s3Client() {
        try {
            log.info("Initializing AWS S3 client v2 for region: {}", region);

            AwsBasicCredentials awsCredentials = AwsBasicCredentials.create(accessKey, secretKey);

            S3Client s3Client = S3Client.builder()
                    .region(Region.of(region))
                    .credentialsProvider(StaticCredentialsProvider.create(awsCredentials))
                    .build();

            log.info("AWS S3 client v2 initialized successfully");
            return s3Client;

        } catch (Exception e) {
            log.error("Failed to create S3 client v2: {}", e.getMessage(), e);
            throw new RuntimeException("Could not initialize S3 client v2", e);
        }
    }

    /**
     * Tạo bean S3Presigner (AWS SDK v2) để tạo presigned URLs
     * @return S3Presigner đã được cấu hình
     */
    @Bean
    public S3Presigner s3Presigner() {
        try {
            log.info("Initializing AWS S3 presigner for region: {}", region);

            AwsBasicCredentials awsCredentials = AwsBasicCredentials.create(accessKey, secretKey);

            S3Presigner s3Presigner = S3Presigner.builder()
                    .region(Region.of(region))
                    .credentialsProvider(StaticCredentialsProvider.create(awsCredentials))
                    .build();

            log.info("AWS S3 presigner initialized successfully");
            return s3Presigner;

        } catch (Exception e) {
            log.error("Failed to create S3 presigner: {}", e.getMessage(), e);
            throw new RuntimeException("Could not initialize S3 presigner", e);
        }
    }
}
