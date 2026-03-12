package vn.dktn.vts.service;

import lombok.RequiredArgsConstructor;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.PageImpl;
import org.springframework.data.domain.Pageable;
import org.springframework.stereotype.Service;
import vn.dktn.vts.dto.registrationcenter.RegistrationCenterDTO;
import vn.dktn.vts.entity.RegistrationCenter;
import vn.dktn.vts.repository.RegistrationCenterRepository;
import vn.dktn.vts.util.TextNormalizationUtil;

import java.util.List;
import java.util.Optional;
import java.util.stream.Collectors;

@Service
@RequiredArgsConstructor
public class RegistrationCenterService {

    private final RegistrationCenterRepository registrationCenterRepository;

    /**
     * Lấy tất cả trung tâm đăng kiểm với phân trang
     */
    public Page<RegistrationCenterDTO> getAllRegistrationCentersWithPagination(Pageable pageable) {
        return registrationCenterRepository.findAll(pageable)
                .map(this::convertToDTO);
    }

    /**
     * Tìm kiếm trung tâm đăng kiểm theo từ khóa với phân trang
     * Hỗ trợ tìm kiếm cả có dấu và không dấu (tìm kiếm thông minh)
     */
    public Page<RegistrationCenterDTO> searchRegistrationCentersWithPagination(String keyword, Pageable pageable) {
        if (keyword == null || keyword.trim().isEmpty()) {
            return registrationCenterRepository.findAll(pageable).map(this::convertToDTO);
        }

        List<RegistrationCenter> allCenters = registrationCenterRepository.findAllCenters();
        String normalizedKeyword = TextNormalizationUtil.normalize(keyword.toLowerCase());
        String originalKeyword = keyword.toLowerCase();

        // Tìm kiếm thông minh: kết hợp cả tìm kiếm có dấu và không dấu
        List<RegistrationCenter> filteredResults = allCenters.stream()
                .filter(center -> {
                    String originalName = center.getName().toLowerCase();
                    String originalAddress = center.getAddress().toLowerCase();
                    String originalProvince = center.getProvince().toLowerCase();

                    String normalizedName = TextNormalizationUtil.normalize(center.getName().toLowerCase());
                    String normalizedAddress = TextNormalizationUtil.normalize(center.getAddress().toLowerCase());
                    String normalizedProvince = TextNormalizationUtil.normalize(center.getProvince().toLowerCase());

                    // Tìm kiếm với từ khóa gốc (có dấu)
                    boolean foundWithOriginal = originalName.contains(originalKeyword) ||
                            originalAddress.contains(originalKeyword) ||
                            originalProvince.contains(originalKeyword);

                    // Tìm kiếm với từ khóa không dấu
                    boolean foundWithNormalized = normalizedName.contains(normalizedKeyword) ||
                            normalizedAddress.contains(normalizedKeyword) ||
                            normalizedProvince.contains(normalizedKeyword);

                    return foundWithOriginal || foundWithNormalized;
                })
                .distinct()
                .collect(Collectors.toList());

        // Áp dụng phân trang thủ công
        int start = (int) pageable.getOffset();
        int end = Math.min(start + pageable.getPageSize(), filteredResults.size());

        List<RegistrationCenter> pagedResults = filteredResults.subList(
                Math.min(start, filteredResults.size()),
                Math.min(end, filteredResults.size())
        );

        Page<RegistrationCenter> resultPage = new PageImpl<>(
                pagedResults,
                pageable,
                filteredResults.size()
        );

        return resultPage.map(this::convertToDTO);
    }

    /**
     * Tìm kiếm trung tâm đăng kiểm theo từ khóa chung (q) - tìm trong địa chỉ và tỉnh thành
     * Hỗ trợ tìm kiếm cả có dấu và không dấu
     */
    public Page<RegistrationCenterDTO> searchByGeneralKeyword(String q, Pageable pageable) {
        return searchRegistrationCentersWithPagination(q, pageable);
    }

    /**
     * Tìm kiếm trung tâm đăng kiểm theo tỉnh thành (truy cập nhanh hơn)
     * Hỗ trợ tìm kiếm cả có dấu và không dấu (tìm kiếm thông minh)
     */
    public Page<RegistrationCenterDTO> searchByProvince(String province, Pageable pageable) {
        if (province == null || province.trim().isEmpty()) {
            return registrationCenterRepository.findAll(pageable).map(this::convertToDTO);
        }

        List<RegistrationCenter> allCenters = registrationCenterRepository.findAllCenters();
        String normalizedProvince = TextNormalizationUtil.normalize(province.toLowerCase());
        String originalProvince = province.toLowerCase();

        // Tìm kiếm thông minh: kết hợp cả tìm kiếm có dấu và không dấu
        List<RegistrationCenter> filteredResults = allCenters.stream()
                .filter(center -> {
                    String originalCenterProvince = center.getProvince().toLowerCase();
                    String normalizedCenterProvince = TextNormalizationUtil.normalize(center.getProvince().toLowerCase());

                    // Tìm kiếm với từ khóa gốc (có dấu)
                    boolean foundWithOriginal = originalCenterProvince.contains(originalProvince);

                    // Tìm kiếm với từ khóa không dấu
                    boolean foundWithNormalized = normalizedCenterProvince.contains(normalizedProvince);

                    return foundWithOriginal || foundWithNormalized;
                })
                .distinct()
                .collect(Collectors.toList());

        // Áp dụng phân trang thủ công
        int start = (int) pageable.getOffset();
        int end = Math.min(start + pageable.getPageSize(), filteredResults.size());

        List<RegistrationCenter> pagedResults = filteredResults.subList(
                Math.min(start, filteredResults.size()),
                Math.min(end, filteredResults.size())
        );

        Page<RegistrationCenter> resultPage = new PageImpl<>(
                pagedResults,
                pageable,
                filteredResults.size()
        );

        return resultPage.map(this::convertToDTO);
    }

    /**
     * Lấy danh sách tất cả các tỉnh thành từ trung tâm đăng kiểm
     */
    public List<String> getAllProvinces() {
        return registrationCenterRepository.findDistinctProvinces();
    }

    /**
     * Tìm kiếm các tỉnh thành có chứa từ khóa (hỗ trợ tìm kiếm không dấu)
     */
    public List<String> searchProvinces(String keyword) {
        if (keyword == null || keyword.trim().isEmpty()) {
            return getAllProvinces();
        }

        List<String> allProvinces = getAllProvinces();
        String normalizedKeyword = TextNormalizationUtil.normalize(keyword.toLowerCase());
        String originalKeyword = keyword.toLowerCase();

        return allProvinces.stream()
                .filter(province -> {
                    String originalProvince = province.toLowerCase();
                    String normalizedProvince = TextNormalizationUtil.normalize(province.toLowerCase());

                    return originalProvince.contains(originalKeyword) ||
                           normalizedProvince.contains(normalizedKeyword);
                })
                .collect(Collectors.toList());
    }

    /**
     * Tìm kiếm tất cả trung tâm đăng kiểm theo từ khóa chung (q) - KHÔNG phân trang
     * Trả về tất cả kết quả matching với từ khóa
     * Hỗ trợ tìm kiếm cả có dấu và không dấu (tìm kiếm thông minh)
     */
    public List<RegistrationCenterDTO> searchAllByKeyword(String keyword) {
        if (keyword == null || keyword.trim().isEmpty()) {
            return registrationCenterRepository.findAll().stream()
                    .map(this::convertToDTO)
                    .collect(Collectors.toList());
        }

        List<RegistrationCenter> allCenters = registrationCenterRepository.findAllCenters();
        String normalizedKeyword = TextNormalizationUtil.normalize(keyword.toLowerCase());
        String originalKeyword = keyword.toLowerCase();

        // Tìm kiếm thông minh: kết hợp cả tìm kiếm có dấu và không dấu
        return allCenters.stream()
                .filter(center -> {
                    String originalName = center.getName().toLowerCase();
                    String originalAddress = center.getAddress().toLowerCase();
                    String originalProvince = center.getProvince().toLowerCase();

                    String normalizedName = TextNormalizationUtil.normalize(center.getName().toLowerCase());
                    String normalizedAddress = TextNormalizationUtil.normalize(center.getAddress().toLowerCase());
                    String normalizedProvince = TextNormalizationUtil.normalize(center.getProvince().toLowerCase());

                    // Tìm kiếm với từ khóa gốc (có dấu)
                    boolean foundWithOriginal = originalName.contains(originalKeyword) ||
                            originalAddress.contains(originalKeyword) ||
                            originalProvince.contains(originalKeyword);

                    // Tìm kiếm với từ khóa không dấu
                    boolean foundWithNormalized = normalizedName.contains(normalizedKeyword) ||
                            normalizedAddress.contains(normalizedKeyword) ||
                            normalizedProvince.contains(normalizedKeyword);

                    return foundWithOriginal || foundWithNormalized;
                })
                .distinct()
                .map(this::convertToDTO)
                .collect(Collectors.toList());
    }

    /**
     * Tìm kiếm tất cả trung tâm đăng kiểm theo tỉnh thành - KHÔNG phân trang
     * Trả về tất cả kết quả matching với tỉnh thành
     * Hỗ trợ tìm kiếm cả có dấu và không dấu (tìm kiếm thông minh)
     */
    public List<RegistrationCenterDTO> searchAllByProvince(String province) {
        if (province == null || province.trim().isEmpty()) {
            return registrationCenterRepository.findAll().stream()
                    .map(this::convertToDTO)
                    .collect(Collectors.toList());
        }

        List<RegistrationCenter> allCenters = registrationCenterRepository.findAllCenters();
        String normalizedProvince = TextNormalizationUtil.normalize(province.toLowerCase());
        String originalProvince = province.toLowerCase();

        // Tìm kiếm thông minh: kết hợp cả tìm kiếm có dấu và không dấu
        return allCenters.stream()
                .filter(center -> {
                    String originalCenterProvince = center.getProvince().toLowerCase();
                    String normalizedCenterProvince = TextNormalizationUtil.normalize(center.getProvince().toLowerCase());

                    // Tìm kiếm với từ khóa gốc (có dấu)
                    boolean foundWithOriginal = originalCenterProvince.contains(originalProvince);

                    // Tìm kiếm với từ khóa không dấu
                    boolean foundWithNormalized = normalizedCenterProvince.contains(normalizedProvince);

                    return foundWithOriginal || foundWithNormalized;
                })
                .distinct()
                .map(this::convertToDTO)
                .collect(Collectors.toList());
    }

    /**
     * Lấy thông tin trung tâm đăng kiểm theo ID
     */
    public Optional<RegistrationCenterDTO> getRegistrationCenterById(Long id) {
        return registrationCenterRepository.findById(id)
                .map(this::convertToDTO);
    }

    /**
     * Tạo mới trung tâm đăng kiểm
     */
    public RegistrationCenterDTO createRegistrationCenter(RegistrationCenterDTO dto) {
        RegistrationCenter entity = convertToEntity(dto);
        RegistrationCenter savedEntity = registrationCenterRepository.save(entity);
        return convertToDTO(savedEntity);
    }

    /**
     * Cập nhật thông tin trung tâm đăng kiểm
     */
    public Optional<RegistrationCenterDTO> updateRegistrationCenter(Long id, RegistrationCenterDTO dto) {
        return registrationCenterRepository.findById(id)
                .map(existingCenter -> {
                    updateEntityFromDTO(existingCenter, dto);
                    RegistrationCenter savedEntity = registrationCenterRepository.save(existingCenter);
                    return convertToDTO(savedEntity);
                });
    }

    /**
     * Xóa trung tâm đăng kiểm (hard delete)
     */
    public boolean deleteRegistrationCenter(Long id) {
        return registrationCenterRepository.findById(id)
                .map(center -> {
                    registrationCenterRepository.delete(center);
                    return true;
                })
                .orElse(false);
    }

    /**
     * Chuyển đổi Entity sang DTO
     */
    private RegistrationCenterDTO convertToDTO(RegistrationCenter entity) {
        return RegistrationCenterDTO.builder()
                .id(entity.getId())
                .name(entity.getName())
                .address(entity.getAddress())
                .province(entity.getProvince())
                .phone(entity.getPhone())
                .email(entity.getEmail())
                .build();
    }

    /**
     * Chuyển đổi DTO sang Entity
     */
    private RegistrationCenter convertToEntity(RegistrationCenterDTO dto) {
        return RegistrationCenter.builder()
                .name(dto.getName())
                .address(dto.getAddress())
                .province(dto.getProvince())
                .phone(dto.getPhone())
                .email(dto.getEmail())
                .build();
    }

    /**
     * Cập nhật Entity từ DTO
     */
    private void updateEntityFromDTO(RegistrationCenter entity, RegistrationCenterDTO dto) {
        if (dto.getName() != null) {
            entity.setName(dto.getName());
        }
        if (dto.getAddress() != null) {
            entity.setAddress(dto.getAddress());
        }
        if (dto.getProvince() != null) {
            entity.setProvince(dto.getProvince());
        }
        if (dto.getPhone() != null) {
            entity.setPhone(dto.getPhone());
        }
        if (dto.getEmail() != null) {
            entity.setEmail(dto.getEmail());
        }
    }

    /**
     * Lấy danh sách trung tâm đăng kiểm của tỉnh Thái Nguyên và Bắc Kạn
     */
    public List<RegistrationCenterDTO> getThaiNguyenAndBacKanCenters() {
        return registrationCenterRepository.findByThaiNguyenAndBacKan().stream()
                .map(this::convertToDTO)
                .collect(Collectors.toList());
    }
}
