package vn.dktn.vts.service;

import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import vn.dktn.vts.dto.passengerbusstation.RouteDetailDTO;
import vn.dktn.vts.entity.RouteDetail;
import vn.dktn.vts.entity.PassengerRoute;
import vn.dktn.vts.repository.RouteDetailRepository;
import vn.dktn.vts.repository.PassengerRouteRepository;

import java.util.List;
import java.util.stream.Collectors;

@Service
@RequiredArgsConstructor
@Slf4j
public class RouteDetailService {

    private final RouteDetailRepository routeDetailRepository;
    private final PassengerRouteRepository passengerRouteRepository;

    /**
     * Lấy danh sách chi tiết hành trình theo passenger route id
     */
    public List<RouteDetailDTO> getRouteDetailsByPassengerRouteId(Long passengerRouteId) {
        List<RouteDetail> routeDetails = routeDetailRepository.findByPassengerRouteIdOrderBySequenceOrder(passengerRouteId);
        return routeDetails.stream()
                .map(this::convertToDTO)
                .collect(Collectors.toList());
    }

    /**
     * Tạo chi tiết hành trình mới
     */
    @Transactional
    public RouteDetailDTO createRouteDetail(RouteDetailDTO routeDetailDTO) {
        PassengerRoute passengerRoute = passengerRouteRepository.findById(routeDetailDTO.getPassengerRouteId())
                .orElseThrow(() -> new RuntimeException("Passenger route not found with id: " + routeDetailDTO.getPassengerRouteId()));

        RouteDetail routeDetail = RouteDetail.builder()
                .sequenceOrder(routeDetailDTO.getSequenceOrder())
                .locationName(routeDetailDTO.getLocationName())
                .description(routeDetailDTO.getDescription())
                .passengerRoute(passengerRoute)
                .build();

        RouteDetail savedRouteDetail = routeDetailRepository.save(routeDetail);
        return convertToDTO(savedRouteDetail);
    }

    /**
     * Cập nhật chi tiết hành trình
     */
    @Transactional
    public RouteDetailDTO updateRouteDetail(Long id, RouteDetailDTO routeDetailDTO) {
        RouteDetail existingRouteDetail = routeDetailRepository.findById(id)
                .orElseThrow(() -> new RuntimeException("Route detail not found with id: " + id));

        existingRouteDetail.setSequenceOrder(routeDetailDTO.getSequenceOrder());
        existingRouteDetail.setLocationName(routeDetailDTO.getLocationName());
        existingRouteDetail.setDescription(routeDetailDTO.getDescription());

        RouteDetail updatedRouteDetail = routeDetailRepository.save(existingRouteDetail);
        return convertToDTO(updatedRouteDetail);
    }

    /**
     * Xóa chi tiết hành trình
     */
    @Transactional
    public void deleteRouteDetail(Long id) {
        if (!routeDetailRepository.existsById(id)) {
            throw new RuntimeException("Route detail not found with id: " + id);
        }
        routeDetailRepository.deleteById(id);
    }

    /**
     * Tạo nhiều chi tiết hành trình cho một passenger route
     */
    @Transactional
    public List<RouteDetailDTO> createRouteDetailsForPassengerRoute(Long passengerRouteId, List<RouteDetailDTO> routeDetailDTOs) {
        PassengerRoute passengerRoute = passengerRouteRepository.findById(passengerRouteId)
                .orElseThrow(() -> new RuntimeException("Passenger route not found with id: " + passengerRouteId));

        // Xóa tất cả chi tiết hành trình cũ
        routeDetailRepository.deleteByPassengerRouteId(passengerRouteId);

        // Tạo danh sách chi tiết hành trình mới
        List<RouteDetail> routeDetails = routeDetailDTOs.stream()
                .map(dto -> RouteDetail.builder()
                        .sequenceOrder(dto.getSequenceOrder())
                        .locationName(dto.getLocationName())
                        .description(dto.getDescription())
                        .passengerRoute(passengerRoute)
                        .build())
                .collect(Collectors.toList());

        List<RouteDetail> savedRouteDetails = routeDetailRepository.saveAll(routeDetails);
        return savedRouteDetails.stream()
                .map(this::convertToDTO)
                .collect(Collectors.toList());
    }

    /**
     * Chuyển đổi từ Entity sang DTO
     */
    private RouteDetailDTO convertToDTO(RouteDetail routeDetail) {
        return RouteDetailDTO.builder()
                .id(routeDetail.getId())
                .sequenceOrder(routeDetail.getSequenceOrder())
                .locationName(routeDetail.getLocationName())
                .description(routeDetail.getDescription())
                .passengerRouteId(routeDetail.getPassengerRoute().getId())
                .build();
    }

    /**
     * Phân tích chuỗi hành trình thành danh sách RouteDetailDTO
     * Ví dụ: "BX trung tâm TP Thái Nguyên - QL3 - Cầu Thanh Trì - ..."
     */
    public List<RouteDetailDTO> parseRouteDetailsFromString(String routeDetailsString, Long passengerRouteId) {
        if (routeDetailsString == null || routeDetailsString.trim().isEmpty()) {
            return List.of();
        }

        String[] locations = routeDetailsString.split("\\s*-\\s*");
        List<RouteDetailDTO> routeDetailDTOs = new java.util.ArrayList<>();

        for (int i = 0; i < locations.length; i++) {
            RouteDetailDTO dto = RouteDetailDTO.builder()
                    .sequenceOrder(i + 1)
                    .locationName(locations[i].trim())
                    .description(null)
                    .passengerRouteId(passengerRouteId)
                    .build();
            routeDetailDTOs.add(dto);
        }

        return routeDetailDTOs;
    }
}
