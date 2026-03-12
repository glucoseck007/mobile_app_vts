package vn.dktn.vts.service;

import lombok.RequiredArgsConstructor;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.Pageable;
import org.springframework.stereotype.Service;
import vn.dktn.vts.dto.passengerbusstation.PassengerBusStationDTO;
import vn.dktn.vts.entity.PassengerBusStation;
import vn.dktn.vts.repository.PassengerBusStationRepository;

import java.util.List;
import java.util.Optional;
import java.util.stream.Collectors;

@Service
@RequiredArgsConstructor
public class PassengerBusStationService {

    private final PassengerBusStationRepository passengerBusStationRepository;

    /**
     * Lấy danh sách tất cả các bến xe khách
     */
    public List<PassengerBusStationDTO> getAllPassengerBusStations() {
        return passengerBusStationRepository.findAll().stream()
                .map(this::convertToDTO)
                .collect(Collectors.toList());
    }

    /**
     * Lấy danh sách tất cả các bến xe khách với phân trang
     */
    public Page<PassengerBusStationDTO> getAllPassengerBusStationsWithPagination(Pageable pageable) {
        return passengerBusStationRepository.findAll(pageable)
                .map(this::convertToDTO);
    }

    /**
     * Lấy thông tin chi tiết của một bến xe khách theo ID
     */
    public Optional<PassengerBusStationDTO> getPassengerBusStationById(Long id) {
        return passengerBusStationRepository.findById(id)
                .map(this::convertToDTO);
    }

    /**
     * Tìm kiếm bến xe khách theo từ khóa (tên, địa chỉ hoặc đơn vị quản lý)
     */
    public List<PassengerBusStationDTO> searchPassengerBusStations(String keyword) {
        return passengerBusStationRepository.search(keyword).stream()
                .map(this::convertToDTO)
                .collect(Collectors.toList());
    }

    /**
     * Tìm kiếm bến xe khách theo từ khóa với phân trang
     */
    public Page<PassengerBusStationDTO> searchPassengerBusStationsWithPagination(String keyword, Pageable pageable) {
        return passengerBusStationRepository.searchWithPagination(keyword, pageable)
                .map(this::convertToDTO);
    }

    /**
     * Tìm kiếm bến xe khách theo loại bến
     */
    public List<PassengerBusStationDTO> getPassengerBusStationsByType(String stationType) {
        return passengerBusStationRepository.findByStationType(stationType).stream()
                .map(this::convertToDTO)
                .collect(Collectors.toList());
    }

    /**
     * Tìm kiếm bến xe khách theo loại bến với phân trang
     */
    public Page<PassengerBusStationDTO> getPassengerBusStationsByTypeWithPagination(String stationType, Pageable pageable) {
        return passengerBusStationRepository.findByStationType(stationType, pageable)
                .map(this::convertToDTO);
    }

    /**
     * Tạo mới một bến xe khách
     */
    public PassengerBusStationDTO createPassengerBusStation(PassengerBusStationDTO passengerBusStationDTO) {
        PassengerBusStation passengerBusStation = convertToEntity(passengerBusStationDTO);
        PassengerBusStation savedStation = passengerBusStationRepository.save(passengerBusStation);
        return convertToDTO(savedStation);
    }

    /**
     * Cập nhật thông tin của một bến xe khách
     */
    public Optional<PassengerBusStationDTO> updatePassengerBusStation(Long id, PassengerBusStationDTO passengerBusStationDTO) {
        return passengerBusStationRepository.findById(id)
                .map(existingStation -> {
                    existingStation.setName(passengerBusStationDTO.getName());
                    existingStation.setStationType(passengerBusStationDTO.getStationType());
                    existingStation.setOperator(passengerBusStationDTO.getOperator());
                    existingStation.setAddress(passengerBusStationDTO.getAddress());
                    existingStation.setTotalRoutes(passengerBusStationDTO.getTotalRoutes());
                    return passengerBusStationRepository.save(existingStation);
                })
                .map(this::convertToDTO);
    }

    /**
     * Xóa một bến xe khách theo ID
     */
    public boolean deletePassengerBusStation(Long id) {
        if (passengerBusStationRepository.existsById(id)) {
            passengerBusStationRepository.deleteById(id);
            return true;
        }
        return false;
    }

    /**
     * Chuyển đổi từ Entity sang DTO
     */
    public PassengerBusStationDTO convertToDTO(PassengerBusStation passengerBusStation) {
        return PassengerBusStationDTO.builder()
                .id(passengerBusStation.getId())
                .name(passengerBusStation.getName())
                .stationType(passengerBusStation.getStationType())
                .operator(passengerBusStation.getOperator())
                .address(passengerBusStation.getAddress())
                .totalRoutes(passengerBusStation.getTotalRoutes())
                .build();
    }

    /**
     * Chuyển đổi từ DTO sang Entity
     */
    private PassengerBusStation convertToEntity(PassengerBusStationDTO passengerBusStationDTO) {
        return PassengerBusStation.builder()
                .id(passengerBusStationDTO.getId())
                .name(passengerBusStationDTO.getName())
                .stationType(passengerBusStationDTO.getStationType())
                .operator(passengerBusStationDTO.getOperator())
                .address(passengerBusStationDTO.getAddress())
                .totalRoutes(passengerBusStationDTO.getTotalRoutes())
                .build();
    }
}
