package vn.dktn.vts.service;

import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;
import org.springframework.web.multipart.MultipartFile;
import vn.dktn.vts.dto.advertisement.AdvertisementRequest;
import vn.dktn.vts.dto.advertisement.AdvertisementResponse;
import vn.dktn.vts.entity.Advertisement;
import vn.dktn.vts.exception.ResourceNotFoundException;
import vn.dktn.vts.repository.AdvertisementRepository;

import java.time.LocalDate;
import java.util.List;
import java.util.stream.Collectors;

/**
 * Service xử lý logic nghiệp vụ cho quảng cáo
 */
@Service
public class AdvertisementService {

    @Autowired
    private AdvertisementRepository advertisementRepository;

    @Autowired
    private S3FileStorageService s3FileStorageService;

    /**
     * Tạo quảng cáo mới
     */
    public AdvertisementResponse createAdvertisement(AdvertisementRequest request) {
        // Validate dates
        if (request.getStartDate().isAfter(request.getEndDate())) {
            throw new IllegalArgumentException("Ngày bắt đầu không thể sau ngày kết thúc");
        }

        Advertisement advertisement = new Advertisement();
        mapRequestToEntity(request, advertisement);

        Advertisement savedAdvertisement = advertisementRepository.save(advertisement);
        return mapEntityToResponse(savedAdvertisement);
    }

    /**
     * Lấy tất cả quảng cáo
     */
    public List<AdvertisementResponse> getAllAdvertisements() {
        return advertisementRepository.findAll()
                .stream()
                .map(this::mapEntityToResponse)
                .collect(Collectors.toList());
    }

    /**
     * Lấy quảng cáo theo ID
     */
    public AdvertisementResponse getAdvertisementById(Long id) {
        Advertisement advertisement = advertisementRepository.findById(id)
                .orElseThrow(() -> new ResourceNotFoundException("Không tìm thấy quảng cáo với ID: " + id));
        return mapEntityToResponse(advertisement);
    }

    /**
     * Cập nhật quảng cáo
     */
    public AdvertisementResponse updateAdvertisement(Long id, AdvertisementRequest request) {
        Advertisement existingAdvertisement = advertisementRepository.findById(id)
                .orElseThrow(() -> new ResourceNotFoundException("Không tìm thấy quảng cáo với ID: " + id));

        // Validate dates
        if (request.getStartDate().isAfter(request.getEndDate())) {
            throw new IllegalArgumentException("Ngày bắt đầu không thể sau ngày kết thúc");
        }

        mapRequestToEntity(request, existingAdvertisement);
        Advertisement updatedAdvertisement = advertisementRepository.save(existingAdvertisement);
        return mapEntityToResponse(updatedAdvertisement);
    }

    /**
     * Xóa quảng cáo
     */
    public void deleteAdvertisement(Long id) {
        if (!advertisementRepository.existsById(id)) {
            throw new ResourceNotFoundException("Không tìm thấy quảng cáo với ID: " + id);
        }
        advertisementRepository.deleteById(id);
    }

    /**
     * Lấy quảng cáo đang hoạt động
     */
    public List<AdvertisementResponse> getActiveAdvertisements() {
        return advertisementRepository.findActiveAdvertisements(LocalDate.now())
                .stream()
                .map(this::mapEntityToResponse)
                .collect(Collectors.toList());
    }

    /**
     * Lấy quảng cáo theo vị trí
     */
    public List<AdvertisementResponse> getAdvertisementsByPosition(String position) {
        return advertisementRepository.findByPosition(position)
                .stream()
                .map(this::mapEntityToResponse)
                .collect(Collectors.toList());
    }

    /**
     * Lấy quảng cáo đang hoạt động theo vị trí
     */
    public List<AdvertisementResponse> getActiveAdvertisementsByPosition(String position) {
        return advertisementRepository.findActiveAdvertisementsByPosition(position, LocalDate.now())
                .stream()
                .map(this::mapEntityToResponse)
                .collect(Collectors.toList());
    }

    /**
     * Tìm kiếm quảng cáo theo tiêu đề
     */
    public List<AdvertisementResponse> searchAdvertisementsByTitle(String title) {
        return advertisementRepository.findByTitleContainingIgnoreCase(title)
                .stream()
                .map(this::mapEntityToResponse)
                .collect(Collectors.toList());
    }

    /**
     * Lấy quảng cáo trong khoảng thời gian
     */
    public List<AdvertisementResponse> getAdvertisementsByDateRange(LocalDate startDate, LocalDate endDate) {
        if (startDate.isAfter(endDate)) {
            throw new IllegalArgumentException("Ngày bắt đầu không thể sau ngày kết thúc");
        }

        return advertisementRepository.findByDateRange(startDate, endDate)
                .stream()
                .map(this::mapEntityToResponse)
                .collect(Collectors.toList());
    }

    /**
     * Map từ request DTO sang entity
     */
    private void mapRequestToEntity(AdvertisementRequest request, Advertisement advertisement) {
        advertisement.setTitle(request.getTitle());
        advertisement.setImageUrl(request.getImageUrl());
        advertisement.setLinkUrl(request.getLinkUrl());
        advertisement.setPosition(request.getPosition());
        advertisement.setStartDate(request.getStartDate());
        advertisement.setEndDate(request.getEndDate());
    }

    /**
     * Map từ entity sang response DTO
     */
    private AdvertisementResponse mapEntityToResponse(Advertisement advertisement) {
        AdvertisementResponse response = new AdvertisementResponse();
        response.setId(advertisement.getId());
        response.setTitle(advertisement.getTitle());
        response.setImageUrl(advertisement.getImageUrl());
        response.setLinkUrl(advertisement.getLinkUrl());
        response.setPosition(advertisement.getPosition());
        response.setStartDate(advertisement.getStartDate());
        response.setEndDate(advertisement.getEndDate());
        response.setActive(response.isCurrentlyActive());
        return response;
    }

    /**
     * Tạo quảng cáo mới với upload ảnh
     */
    public AdvertisementResponse createAdvertisementWithImage(String title, String linkUrl, String position,
                                                            LocalDate startDate, LocalDate endDate, MultipartFile imageFile) {
        // Validate dates
        if (startDate.isAfter(endDate)) {
            throw new IllegalArgumentException("Ngày bắt đầu không thể sau ngày kết thúc");
        }

        // Validate image file
        if (imageFile == null || imageFile.isEmpty()) {
            throw new IllegalArgumentException("File ảnh không được để trống");
        }

        Advertisement advertisement = new Advertisement();
        advertisement.setTitle(title);
        advertisement.setLinkUrl(linkUrl);
        advertisement.setPosition(position);
        advertisement.setStartDate(startDate);
        advertisement.setEndDate(endDate);

        // Upload image to S3
        try {
            String imageUrl = s3FileStorageService.uploadFile(imageFile, "advertisements");
            advertisement.setImageUrl(imageUrl);
        } catch (Exception e) {
            throw new RuntimeException("Lỗi khi upload ảnh: " + e.getMessage());
        }

        Advertisement savedAdvertisement = advertisementRepository.save(advertisement);
        return mapEntityToResponse(savedAdvertisement);
    }

    /**
     * Cập nhật quảng cáo với upload ảnh mới
     */
    public AdvertisementResponse updateAdvertisementWithImage(Long id, String title, String linkUrl, String position,
                                                            LocalDate startDate, LocalDate endDate, MultipartFile imageFile) {
        Advertisement existingAdvertisement = advertisementRepository.findById(id)
                .orElseThrow(() -> new ResourceNotFoundException("Không tìm thấy quảng cáo với ID: " + id));

        // Validate dates
        if (startDate.isAfter(endDate)) {
            throw new IllegalArgumentException("Ngày bắt đầu không thể sau ngày kết thúc");
        }

        // Validate image file
        if (imageFile == null || imageFile.isEmpty()) {
            throw new IllegalArgumentException("File ảnh không được để trống");
        }

        // Update basic information
        existingAdvertisement.setTitle(title);
        existingAdvertisement.setLinkUrl(linkUrl);
        existingAdvertisement.setPosition(position);
        existingAdvertisement.setStartDate(startDate);
        existingAdvertisement.setEndDate(endDate);

        // Upload new image to S3
        try {
            String imageUrl = s3FileStorageService.uploadFile(imageFile, "advertisements");
            existingAdvertisement.setImageUrl(imageUrl);
        } catch (Exception e) {
            throw new RuntimeException("Lỗi khi upload ảnh mới: " + e.getMessage());
        }

        Advertisement updatedAdvertisement = advertisementRepository.save(existingAdvertisement);
        return mapEntityToResponse(updatedAdvertisement);
    }

    /**
     * Chỉ cập nhật ảnh của quảng cáo
     */
    public AdvertisementResponse updateAdvertisementImage(Long id, MultipartFile imageFile) {
        Advertisement existingAdvertisement = advertisementRepository.findById(id)
                .orElseThrow(() -> new ResourceNotFoundException("Không tìm thấy quảng cáo với ID: " + id));

        // Validate image file
        if (imageFile == null || imageFile.isEmpty()) {
            throw new IllegalArgumentException("File ảnh không được để trống");
        }

        // Upload new image to S3
        try {
            String imageUrl = s3FileStorageService.uploadFile(imageFile, "advertisements");
            existingAdvertisement.setImageUrl(imageUrl);
        } catch (Exception e) {
            throw new RuntimeException("Lỗi khi upload ảnh mới: " + e.getMessage());
        }

        Advertisement updatedAdvertisement = advertisementRepository.save(existingAdvertisement);
        return mapEntityToResponse(updatedAdvertisement);
    }
}
