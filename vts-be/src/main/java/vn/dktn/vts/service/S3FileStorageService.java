package vn.dktn.vts.service;

import com.amazonaws.HttpMethod;
import com.amazonaws.services.s3.AmazonS3;
import com.amazonaws.services.s3.model.GeneratePresignedUrlRequest;
import com.amazonaws.services.s3.model.ObjectMetadata;
import com.amazonaws.services.s3.model.PutObjectRequest;
import lombok.RequiredArgsConstructor;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.stereotype.Service;
import org.springframework.web.multipart.MultipartFile;
import vn.dktn.vts.exception.FileStorageException;

import java.io.IOException;
import java.util.Date;
import java.util.UUID;

@Service
@RequiredArgsConstructor
public class S3FileStorageService {

    private final AmazonS3 amazonS3Client;

    @Value("${aws.s3.bucket-name}")
    private String bucketName;

    /**
     * Upload file lên Amazon S3
     * @param file File cần upload
     * @param folder Thư mục trên S3 (prefix)
     * @return URL của file đã upload
     */
    public String uploadFile(MultipartFile file, String folder) {
        return uploadFile(file, folder, null);
    }

    /**
     * Upload file lên Amazon S3 với prefix cụ thể
     * @param file File cần upload
     * @param folder Thư mục trên S3 (prefix)
     * @param fileNamePrefix Tiền tố cho tên file
     * @return URL của file đã upload
     */
    public String uploadFile(MultipartFile file, String folder, String fileNamePrefix) {
        try {
            if (file.isEmpty()) {
                throw new FileStorageException("Không thể upload file trống");
            }

            String originalFilename = file.getOriginalFilename();
            String extension = "";
            if (originalFilename != null && originalFilename.contains(".")) {
                extension = originalFilename.substring(originalFilename.lastIndexOf("."));
            }

            String uuidString = UUID.randomUUID().toString();

            // Tạo key theo cấu trúc prefix/sub-prefix/filename
            // Chuyển đổi cấu trúc folder từ folder/subfolder thành folder/subfolder/
            String key = folder;
            if (!key.endsWith("/")) {
                key += "/";
            }

            // Thêm prefix vantaiso nếu chưa có
            if (fileNamePrefix != null && !fileNamePrefix.isEmpty()) {
                // Tạo tên file với prefix
                key += fileNamePrefix + "/" + uuidString + extension;
            } else {
                key += uuidString + extension;
            }

            // Thiết lập metadata
            ObjectMetadata metadata = new ObjectMetadata();
            metadata.setContentType(file.getContentType());
            metadata.setContentLength(file.getSize());

            // Upload file lên S3 - Đã xóa tham số ACL
            amazonS3Client.putObject(new PutObjectRequest(
                    bucketName, key, file.getInputStream(), metadata));

            // Trả về URL công khai của file
            return amazonS3Client.getUrl(bucketName, key).toString();
        } catch (IOException ex) {
            throw new FileStorageException("Không thể upload file " + file.getOriginalFilename(), ex);
        }
    }

    public void deleteFile(String fileUrl) {
        try {
            // Lấy tên file từ URL
            String key = fileUrl.substring(fileUrl.indexOf(bucketName) + bucketName.length() + 1);
            amazonS3Client.deleteObject(bucketName, key);
        } catch (Exception ex) {
            throw new FileStorageException("Không thể xóa file " + fileUrl, ex);
        }
    }

    public boolean isFileExists(String fileUrl) {
        try {
            if (fileUrl == null || fileUrl.isEmpty()) {
                return false;
            }
            String key = fileUrl.substring(fileUrl.indexOf(bucketName) + bucketName.length() + 1);
            return amazonS3Client.doesObjectExist(bucketName, key);
        } catch (Exception ex) {
            return false;
        }
    }

    public String generatePresignedUrl(String fileUrl, int expirationInMinutes) {
        try {
            // Lấy tên file từ URL
            String key = fileUrl.substring(fileUrl.indexOf(bucketName) + bucketName.length() + 1);

            // Thiết lập thời gian hết hạn cho URL
            Date expiration = new Date();
            long expTimeMillis = expiration.getTime();
            expTimeMillis += 1000 * 60 * expirationInMinutes;
            expiration.setTime(expTimeMillis);

            // Tạo request để sinh ra pre-signed URL
            GeneratePresignedUrlRequest request = new GeneratePresignedUrlRequest(bucketName, key)
                    .withMethod(HttpMethod.GET)
                    .withExpiration(expiration);

            // Tạo pre-signed URL
            return amazonS3Client.generatePresignedUrl(request).toString();
        } catch (Exception ex) {
            throw new FileStorageException("Không thể tạo pre-signed URL cho file " + fileUrl, ex);
        }
    }
}
