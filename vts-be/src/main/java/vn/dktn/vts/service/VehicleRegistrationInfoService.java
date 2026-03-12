package vn.dktn.vts.service;

import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.Pageable;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import vn.dktn.vts.dto.vehicleregistration.VehicleRegistrationInfoRequest;
import vn.dktn.vts.dto.vehicleregistration.VehicleRegistrationInfoUpdateRequest;
import vn.dktn.vts.dto.vehicleregistration.VehicleRegistrationInfoResponse;
import vn.dktn.vts.entity.User;
import vn.dktn.vts.entity.Vehicle;
import vn.dktn.vts.entity.VehicleRegistrationInfo;
import vn.dktn.vts.enums.LicenseType;
import vn.dktn.vts.exception.ResourceNotFoundException;
import vn.dktn.vts.exception.DuplicateResourceException;
import vn.dktn.vts.exception.CustomException;
import vn.dktn.vts.exception.ErrorCode;
import vn.dktn.vts.repository.VehicleRepository;
import vn.dktn.vts.repository.VehicleRegistrationInfoRepository;
import vn.dktn.vts.repository.UserRepository;

import java.util.List;
import java.util.stream.Collectors;

@Service
@RequiredArgsConstructor
@Slf4j
@Transactional(readOnly = true)
public class VehicleRegistrationInfoService {

    private final VehicleRegistrationInfoRepository vehicleRegistrationInfoRepository;
    private final VehicleRepository vehicleRepository;
    private final UserRepository userRepository;
    private final S3FileStorageService s3FileStorageService;
    private final S3PresignService s3PresignService;

    @Transactional
    public VehicleRegistrationInfoResponse createRegistration(VehicleRegistrationInfoRequest request, Long userId) {
        // Kiểm tra user tồn tại
        User user = userRepository.findById(userId)
                .orElseThrow(() -> new ResourceNotFoundException("Không tìm thấy người dùng với ID: " + userId));

        // Kiểm tra trùng lặp
        validateUniqueFields(request);

        // Upload ảnh nếu có
        String frontImageUrl = null;
        String backImageUrl = null;

        try {
            if (request.getRegistrationImageFront() != null && !request.getRegistrationImageFront().isEmpty()) {
                log.info("Uploading front image: name={}, size={}, contentType={}",
                        request.getRegistrationImageFront().getOriginalFilename(),
                        request.getRegistrationImageFront().getSize(),
                        request.getRegistrationImageFront().getContentType());
                frontImageUrl = s3FileStorageService.uploadFile(request.getRegistrationImageFront(), "vehicle-registration");
                log.debug("Uploaded front registration image to S3: {}", frontImageUrl);
            } else {
                log.info("No front image provided (null={}, empty={})",
                        request.getRegistrationImageFront() == null,
                        request.getRegistrationImageFront() != null && request.getRegistrationImageFront().isEmpty());
            }
            if (request.getRegistrationImageBack() != null && !request.getRegistrationImageBack().isEmpty()) {
                log.info("Uploading back image: name={}, size={}, contentType={}",
                        request.getRegistrationImageBack().getOriginalFilename(),
                        request.getRegistrationImageBack().getSize(),
                        request.getRegistrationImageBack().getContentType());
                backImageUrl = s3FileStorageService.uploadFile(request.getRegistrationImageBack(), "vehicle-registration");
                log.debug("Uploaded back registration image to S3: {}", backImageUrl);
            } else {
                log.info("No back image provided (null={}, empty={})",
                        request.getRegistrationImageBack() == null,
                        request.getRegistrationImageBack() != null && request.getRegistrationImageBack().isEmpty());
            }
        } catch (Exception e) {
            log.error("Error uploading registration images to S3. Exception type: {}, message: {}", 
                    e.getClass().getSimpleName(), e.getMessage(), e);
            throw new CustomException(ErrorCode.FILE_UPLOAD_ERROR);
        }

        // Tạo entity từ request
        VehicleRegistrationInfo registration = VehicleRegistrationInfo.builder()
                .user(user)
                .plateNumber(request.getPlateNumber())
                .vinNumber(request.getVinNumber())
                .engineNumber(request.getEngineNumber())
                .vehicleType(request.getVehicleType())
                .brand(request.getBrand())
                .model(request.getModel())
                .color(request.getColor())
                .manufactureYear(request.getManufactureYear())
                .manufactureCountry(request.getManufactureCountry())
                .notes(request.getNotes())
                .registrationImageFront(frontImageUrl)
                .registrationImageBack(backImageUrl)
                .build();

        VehicleRegistrationInfo savedRegistration = vehicleRegistrationInfoRepository.save(registration);

        // Đồng bộ tạo bản ghi Vehicle tương ứng
        syncVehicleFromRegistrationInfo(savedRegistration);

        return mapToResponse(savedRegistration);
    }

    public VehicleRegistrationInfoResponse getRegistrationById(Long id) {
        VehicleRegistrationInfo registration = vehicleRegistrationInfoRepository.findById(id)
                .orElseThrow(() -> new ResourceNotFoundException("Không tìm thấy đăng ký xe với ID: " + id));
        return mapToResponse(registration);
    }

    public VehicleRegistrationInfoResponse getRegistrationByPlateNumber(String plateNumber) {
        return vehicleRegistrationInfoRepository.findByPlateNumber(plateNumber)
                .map(this::mapToResponse)
                .orElse(null);
    }

    public List<VehicleRegistrationInfoResponse> getRegistrationsByUser(Long userId) {
        return vehicleRegistrationInfoRepository.findByUserId(userId)
                .stream()
                .map(this::mapToResponse)
                .collect(Collectors.toList());
    }

    public Page<VehicleRegistrationInfoResponse> getAllRegistrations(Pageable pageable) {
        return vehicleRegistrationInfoRepository.findAll(pageable)
                .map(this::mapToResponse);
    }

    public Page<VehicleRegistrationInfoResponse> searchRegistrations(
            String plateNumber, String vinNumber, String brand, String model,
            LicenseType vehicleType, Long userId, Pageable pageable) {

        return vehicleRegistrationInfoRepository.findWithFilters(
                plateNumber, vinNumber, brand, model, vehicleType, userId, pageable)
                .map(this::mapToResponse);
    }

    @Transactional
    public VehicleRegistrationInfoResponse updateRegistration(Long id, VehicleRegistrationInfoRequest request) {
        VehicleRegistrationInfo registration = vehicleRegistrationInfoRepository.findById(id)
                .orElseThrow(() -> new ResourceNotFoundException("Không tìm thấy đăng ký xe với ID: " + id));

        // Lưu biển số cũ để tìm Vehicle tương ứng khi đồng bộ
        String oldPlateNumber = registration.getPlateNumber();

        // Kiểm tra trùng lặp (trừ bản ghi hiện tại)
        validateUniqueFieldsForUpdate(request, id);

        // Cập nhật thông tin
        registration.setPlateNumber(request.getPlateNumber());
        registration.setVinNumber(request.getVinNumber());
        registration.setEngineNumber(request.getEngineNumber());
        registration.setVehicleType(request.getVehicleType());
        registration.setBrand(request.getBrand());
        registration.setModel(request.getModel());
        registration.setColor(request.getColor());
        registration.setManufactureYear(request.getManufactureYear());
        registration.setManufactureCountry(request.getManufactureCountry());
        registration.setNotes(request.getNotes());

        VehicleRegistrationInfo updatedRegistration = vehicleRegistrationInfoRepository.save(registration);

        // Đồng bộ cập nhật bản ghi Vehicle tương ứng
        syncVehicleFromRegistrationInfo(updatedRegistration, oldPlateNumber);

        return mapToResponse(updatedRegistration);
    }

    @Transactional
    public VehicleRegistrationInfoResponse updateRegistrationWithImages(Long id, VehicleRegistrationInfoUpdateRequest request) {
        VehicleRegistrationInfo registration = vehicleRegistrationInfoRepository.findById(id)
                .orElseThrow(() -> new ResourceNotFoundException("Không tìm thấy đăng ký xe với ID: " + id));

        // Lưu biển số cũ để tìm Vehicle tương ứng khi đồng bộ
        String oldPlateNumber = registration.getPlateNumber();

        // Kiểm tra trùng lặp (trừ bản ghi hiện tại)
        validateUniqueFieldsForUpdateWithImages(request, id);

        // Cập nhật thông tin cơ bản
        registration.setPlateNumber(request.getPlateNumber());
        registration.setVinNumber(request.getVinNumber());
        registration.setEngineNumber(request.getEngineNumber());
        registration.setVehicleType(request.getVehicleType());
        registration.setBrand(request.getBrand());
        registration.setModel(request.getModel());
        registration.setColor(request.getColor());
        registration.setManufactureYear(request.getManufactureYear());
        registration.setManufactureCountry(request.getManufactureCountry());
        registration.setNotes(request.getNotes());

        // Cập nhật ảnh nếu có ảnh mới
        try {
            if (request.getRegistrationImageFront() != null && !request.getRegistrationImageFront().isEmpty()) {
                String newFrontImageUrl = s3FileStorageService.uploadFile(request.getRegistrationImageFront(), "vehicle-registration");
                registration.setRegistrationImageFront(newFrontImageUrl);
                log.debug("Updated front registration image in S3: {}", newFrontImageUrl);
            }

            if (request.getRegistrationImageBack() != null && !request.getRegistrationImageBack().isEmpty()) {
                String newBackImageUrl = s3FileStorageService.uploadFile(request.getRegistrationImageBack(), "vehicle-registration");
                registration.setRegistrationImageBack(newBackImageUrl);
                log.debug("Updated back registration image in S3: {}", newBackImageUrl);
            }
        } catch (Exception e) {
            log.error("Error uploading registration images to S3: ", e);
            throw new CustomException(ErrorCode.FILE_UPLOAD_ERROR);
        }

        VehicleRegistrationInfo updatedRegistration = vehicleRegistrationInfoRepository.save(registration);

        // Đồng bộ cập nhật bản ghi Vehicle tương ứng
        syncVehicleFromRegistrationInfo(updatedRegistration, oldPlateNumber);

        return mapToResponse(updatedRegistration);
    }

    @Transactional
    public void deleteRegistration(Long id) {
        VehicleRegistrationInfo registration = vehicleRegistrationInfoRepository.findById(id)
                .orElseThrow(() -> new ResourceNotFoundException("Không tìm thấy đăng ký xe với ID: " + id));

        // Xóa bản ghi Vehicle tương ứng (theo biển số)
        vehicleRepository.findByPlateNumber(registration.getPlateNumber())
                .ifPresent(vehicle -> {
                    vehicleRepository.delete(vehicle);
                    log.info("Đã xóa Vehicle tương ứng với biển số: {}", registration.getPlateNumber());
                });

        vehicleRegistrationInfoRepository.delete(registration);
    }

    /**
     * Đồng bộ dữ liệu từ VehicleRegistrationInfo sang bảng Vehicle (dùng khi tạo mới).
     */
    private void syncVehicleFromRegistrationInfo(VehicleRegistrationInfo regInfo) {
        syncVehicleFromRegistrationInfo(regInfo, null);
    }

    /**
     * Đồng bộ dữ liệu từ VehicleRegistrationInfo sang bảng Vehicle.
     * Nếu Vehicle đã tồn tại (theo biển số cũ hoặc mới) thì cập nhật, nếu chưa thì tạo mới.
     * Giúp các bảng liên kết khác (insurance, maintenance, registration plan...)
     * vẫn giữ nguyên logic tham chiếu đến Vehicle.
     *
     * @param regInfo         thông tin đăng ký xe đã được lưu
     * @param oldPlateNumber  biển số cũ (trước khi cập nhật), null nếu là tạo mới
     */
    private void syncVehicleFromRegistrationInfo(VehicleRegistrationInfo regInfo, String oldPlateNumber) {
        // Ưu tiên tìm theo biển số cũ (trường hợp đổi biển số), sau đó tìm theo biển số mới
        Vehicle vehicle = null;
        if (oldPlateNumber != null) {
            vehicle = vehicleRepository.findByPlateNumber(oldPlateNumber).orElse(null);
        }
        if (vehicle == null) {
            vehicle = vehicleRepository.findByPlateNumber(regInfo.getPlateNumber()).orElse(null);
        }

        if (vehicle == null) {
            // Tạo mới Vehicle
            vehicle = Vehicle.builder()
                    .user(regInfo.getUser())
                    .plateNumber(regInfo.getPlateNumber())
                    .vehicleType(regInfo.getVehicleType())
                    .brand(regInfo.getBrand())
                    .model(regInfo.getModel())
                    .color(regInfo.getColor())
                    .manufactureYear(regInfo.getManufactureYear())
                    .chassisNumber(regInfo.getVinNumber())
                    .engineNumber(regInfo.getEngineNumber())
                    .build();
            vehicleRepository.save(vehicle);
            log.info("Đã tạo Vehicle đồng bộ từ VehicleRegistrationInfo, biển số: {}", regInfo.getPlateNumber());
        } else {
            // Cập nhật Vehicle hiện tại (bao gồm cả biển số nếu đổi)
            vehicle.setPlateNumber(regInfo.getPlateNumber());
            vehicle.setVehicleType(regInfo.getVehicleType());
            vehicle.setBrand(regInfo.getBrand());
            vehicle.setModel(regInfo.getModel());
            vehicle.setColor(regInfo.getColor());
            vehicle.setManufactureYear(regInfo.getManufactureYear());
            vehicle.setChassisNumber(regInfo.getVinNumber());
            vehicle.setEngineNumber(regInfo.getEngineNumber());
            vehicleRepository.save(vehicle);
            log.info("Đã cập nhật Vehicle đồng bộ từ VehicleRegistrationInfo, biển số: {}", regInfo.getPlateNumber());
        }
    }

    // Phương thức kiểm tra trùng lặp
    private void validateUniqueFields(VehicleRegistrationInfoRequest request) {
        // Luôn kiểm tra plate number vì nó bắt buộc và phải unique
        if (vehicleRegistrationInfoRepository.existsByPlateNumber(request.getPlateNumber())) {
            throw new DuplicateResourceException("Biển số xe " + request.getPlateNumber() + " đã tồn tại");
        }

        // CHỈ kiểm tra VIN number nếu có giá trị thực sự (không phải null, empty hoặc "N/A")
        if (request.getVinNumber() != null &&
            !request.getVinNumber().trim().isEmpty() &&
            !"N/A".equalsIgnoreCase(request.getVinNumber().trim())) {
            if (vehicleRegistrationInfoRepository.existsByVinNumber(request.getVinNumber())) {
                throw new DuplicateResourceException("Số khung VIN " + request.getVinNumber() + " đã tồn tại");
            }
        }

        // CHỈ kiểm tra Engine number nếu có giá trị thực sự (không phải null, empty hoặc "N/A")
        if (request.getEngineNumber() != null &&
            !request.getEngineNumber().trim().isEmpty() &&
            !"N/A".equalsIgnoreCase(request.getEngineNumber().trim())) {
            if (vehicleRegistrationInfoRepository.existsByEngineNumber(request.getEngineNumber())) {
                throw new DuplicateResourceException("Số máy " + request.getEngineNumber() + " đã tồn tại");
            }
        }
    }

    private void validateUniqueFieldsForUpdate(VehicleRegistrationInfoRequest request, Long excludeId) {
        vehicleRegistrationInfoRepository.findByPlateNumber(request.getPlateNumber())
                .ifPresent(existing -> {
                    if (!existing.getId().equals(excludeId)) {
                        throw new DuplicateResourceException("Biển số xe " + request.getPlateNumber() + " đã tồn tại");
                    }
                });

        // CHỈ kiểm tra VIN number nếu có giá trị thực sự
        if (request.getVinNumber() != null &&
            !request.getVinNumber().trim().isEmpty() &&
            !"N/A".equalsIgnoreCase(request.getVinNumber().trim())) {
            vehicleRegistrationInfoRepository.findByVinNumber(request.getVinNumber())
                    .ifPresent(existing -> {
                        if (!existing.getId().equals(excludeId)) {
                            throw new DuplicateResourceException("Số khung VIN " + request.getVinNumber() + " đã tồn tại");
                        }
                    });
        }

        // CHỈ kiểm tra Engine number nếu có giá trị thực sự
        if (request.getEngineNumber() != null &&
            !request.getEngineNumber().trim().isEmpty() &&
            !"N/A".equalsIgnoreCase(request.getEngineNumber().trim())) {
            vehicleRegistrationInfoRepository.findByEngineNumber(request.getEngineNumber())
                    .ifPresent(existing -> {
                        if (!existing.getId().equals(excludeId)) {
                            throw new DuplicateResourceException("Số máy " + request.getEngineNumber() + " đã tồn tại");
                        }
                    });
        }
    }

    private void validateUniqueFieldsForUpdateWithImages(VehicleRegistrationInfoUpdateRequest request, Long excludeId) {
        vehicleRegistrationInfoRepository.findByPlateNumber(request.getPlateNumber())
                .ifPresent(existing -> {
                    if (!existing.getId().equals(excludeId)) {
                        throw new DuplicateResourceException("Biển số xe " + request.getPlateNumber() + " đã tồn tại");
                    }
                });

        // CHỈ kiểm tra VIN number nếu có giá trị thực sự
        if (request.getVinNumber() != null &&
            !request.getVinNumber().trim().isEmpty() &&
            !"N/A".equalsIgnoreCase(request.getVinNumber().trim())) {
            vehicleRegistrationInfoRepository.findByVinNumber(request.getVinNumber())
                    .ifPresent(existing -> {
                        if (!existing.getId().equals(excludeId)) {
                            throw new DuplicateResourceException("Số khung VIN " + request.getVinNumber() + " đã tồn tại");
                        }
                    });
        }

        // CHỈ kiểm tra Engine number nếu có giá trị thực sự
        if (request.getEngineNumber() != null &&
            !request.getEngineNumber().trim().isEmpty() &&
            !"N/A".equalsIgnoreCase(request.getEngineNumber().trim())) {
            vehicleRegistrationInfoRepository.findByEngineNumber(request.getEngineNumber())
                    .ifPresent(existing -> {
                        if (!existing.getId().equals(excludeId)) {
                            throw new DuplicateResourceException("Số máy " + request.getEngineNumber() + " đã tồn tại");
                        }
                    });
        }
    }

    // Phương thức chuyển đổi Entity sang Response DTO
    private VehicleRegistrationInfoResponse mapToResponse(VehicleRegistrationInfo registration) {
        User user = registration.getUser();
        String fullName = null;
        if (user.getUserProfile() != null) {
            fullName = user.getUserProfile().getFullName();
        }

        // Generate pre-signed URLs for images using S3PresignService
        String registrationImageFrontUrl = null;
        String registrationImageBackUrl = null;

        if (registration.getRegistrationImageFront() != null && !registration.getRegistrationImageFront().isEmpty()) {
            registrationImageFrontUrl = s3PresignService.generatePresignedUrlFromStoredUrl(registration.getRegistrationImageFront());
            log.debug("Converted front registration image URL to presigned URL for registration ID: {}", registration.getId());
        }

        if (registration.getRegistrationImageBack() != null && !registration.getRegistrationImageBack().isEmpty()) {
            registrationImageBackUrl = s3PresignService.generatePresignedUrlFromStoredUrl(registration.getRegistrationImageBack());
            log.debug("Converted back registration image URL to presigned URL for registration ID: {}", registration.getId());
        }

        return VehicleRegistrationInfoResponse.builder()
                .id(registration.getId())
                .plateNumber(registration.getPlateNumber())
                .vinNumber(registration.getVinNumber())
                .engineNumber(registration.getEngineNumber())
                .vehicleType(registration.getVehicleType())
                .vehicleTypeDisplayName(registration.getVehicleType().getDisplayName())
                .brand(registration.getBrand())
                .model(registration.getModel())
                .color(registration.getColor())
                .manufactureYear(registration.getManufactureYear())
                .manufactureCountry(registration.getManufactureCountry())
                .registrationDate(registration.getRegistrationDate())
                .registrationImageFront(registrationImageFrontUrl)
                .registrationImageBack(registrationImageBackUrl)
                .notes(registration.getNotes())
                .createdAt(registration.getCreatedAt())
                .updatedAt(registration.getUpdatedAt())
                .userId(registration.getUser().getId())
                .userName(fullName)
                .userEmail(registration.getUser().getEmail())
                .build();
    }

    /**
     * Get all registrations for a specific registration center
     * This is used by registration staff to view registrations in their center
     */
    public Page<VehicleRegistrationInfoResponse> getRegistrationsByCenter(Long centerId, Pageable pageable) {
        log.info("Getting registrations for center ID: {} with pagination", centerId);
        Page<VehicleRegistrationInfo> registrations = vehicleRegistrationInfoRepository
                .findByUserProfileRegistrationCenterId(centerId, pageable);
        return registrations.map(this::mapToResponse);
    }
}
