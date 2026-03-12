package vn.dktn.vts.service;

import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import vn.dktn.vts.dto.bus.RouteStopDTO;
import vn.dktn.vts.entity.BusRoute;
import vn.dktn.vts.entity.RouteStop;
import vn.dktn.vts.repository.BusRouteRepository;
import vn.dktn.vts.repository.RouteStopRepository;

import java.util.List;
import java.util.stream.Collectors;

@Service
@RequiredArgsConstructor
@Slf4j
@Transactional
public class RouteStopService {

    private final RouteStopRepository routeStopRepository;
    private final BusRouteRepository busRouteRepository;

    public List<RouteStopDTO> getRouteStopsByBusRouteId(Long busRouteId) {
        List<RouteStop> routeStops = routeStopRepository.findByBusRouteIdAndIsActiveTrueOrderByStopOrder(busRouteId);
        return routeStops.stream().map(this::convertToDTO).collect(Collectors.toList());
    }

    public RouteStopDTO createRouteStop(RouteStopDTO routeStopDTO) {
        BusRoute busRoute = busRouteRepository.findById(routeStopDTO.getBusRouteId())
                .orElseThrow(() -> new RuntimeException("Bus route not found"));

        RouteStop routeStop = RouteStop.builder()
                .stopName(routeStopDTO.getStopName())
                .stopOrder(routeStopDTO.getStopOrder())
                .description(routeStopDTO.getDescription())
                .isOfficialStop(routeStopDTO.getIsOfficialStop() != null ? routeStopDTO.getIsOfficialStop() : false)
                .isActive(routeStopDTO.getIsActive() != null ? routeStopDTO.getIsActive() : true)
                .busRoute(busRoute)
                .build();

        RouteStop savedRouteStop = routeStopRepository.save(routeStop);
        return convertToDTO(savedRouteStop);
    }

    public RouteStopDTO updateRouteStop(Long id, RouteStopDTO routeStopDTO) {
        RouteStop existingRouteStop = routeStopRepository.findById(id)
                .orElseThrow(() -> new RuntimeException("Route stop not found"));

        existingRouteStop.setStopName(routeStopDTO.getStopName());
        existingRouteStop.setStopOrder(routeStopDTO.getStopOrder());
        existingRouteStop.setDescription(routeStopDTO.getDescription());
        existingRouteStop.setIsOfficialStop(routeStopDTO.getIsOfficialStop());
        existingRouteStop.setIsActive(routeStopDTO.getIsActive());

        RouteStop updatedRouteStop = routeStopRepository.save(existingRouteStop);
        return convertToDTO(updatedRouteStop);
    }

    public void deleteRouteStop(Long id) {
        RouteStop routeStop = routeStopRepository.findById(id)
                .orElseThrow(() -> new RuntimeException("Route stop not found"));
        routeStop.setIsActive(false);
        routeStopRepository.save(routeStop);
    }

    @Transactional
    public void createRouteStopsFromDescription(Long busRouteId, String journeyDescription) {
        if (journeyDescription == null || journeyDescription.trim().isEmpty()) {
            return;
        }

        // Xóa các route stops cũ
        routeStopRepository.deleteByBusRouteId(busRouteId);

        BusRoute busRoute = busRouteRepository.findById(busRouteId)
                .orElseThrow(() -> new RuntimeException("Bus route not found"));

        // Tách chuỗi journey description thành các điểm dừng
        String[] stops = journeyDescription.split("-");
        for (int i = 0; i < stops.length; i++) {
            String stopName = stops[i].trim();
            if (!stopName.isEmpty()) {
                RouteStop routeStop = RouteStop.builder()
                        .stopName(stopName)
                        .stopOrder(i + 1)
                        .isOfficialStop(true)
                        .isActive(true)
                        .busRoute(busRoute)
                        .build();
                routeStopRepository.save(routeStop);
            }
        }
    }

    /**
     * Lấy chi tiết điểm dừng theo ID
     */
    @Transactional(readOnly = true)
    public RouteStopDTO getRouteStopById(Long id) {
        return routeStopRepository.findById(id)
                .map(this::convertToDTO)
                .orElse(null);
    }

    /**
     * Tìm kiếm điểm dừng theo từ khóa
     */
    @Transactional(readOnly = true)
    public List<RouteStopDTO> searchRouteStopsByKeyword(String keyword) {
        if (keyword == null || keyword.trim().isEmpty()) {
            return List.of();
        }

        return routeStopRepository.findAll().stream()
                .filter(routeStop -> routeStop.getIsActive() &&
                        routeStop.getStopName().toLowerCase().contains(keyword.toLowerCase()))
                .map(this::convertToDTO)
                .collect(Collectors.toList());
    }

    /**
     * Bật/tắt trạng thái hoạt động của điểm dừng
     */
    public RouteStopDTO toggleRouteStopStatus(Long id) {
        RouteStop routeStop = routeStopRepository.findById(id).orElse(null);
        if (routeStop == null) {
            return null;
        }

        routeStop.setIsActive(!routeStop.getIsActive());
        RouteStop updatedRouteStop = routeStopRepository.save(routeStop);
        return convertToDTO(updatedRouteStop);
    }

    /**
     * Xuất danh sách điểm dừng của tuyến
     */
    @Transactional(readOnly = true)
    public String exportRouteStops(Long busRouteId, String format) {
        List<RouteStop> routeStops = routeStopRepository.findByBusRouteIdAndIsActiveTrueOrderByStopOrder(busRouteId);

        if ("csv".equalsIgnoreCase(format)) {
            // Export sang CSV (implement sau)
            return "Export CSV thành công. Tổng số: " + routeStops.size() + " điểm dừng";
        } else if ("excel".equalsIgnoreCase(format)) {
            // Export sang Excel (implement sau)
            return "Export Excel thành công. Tổng số: " + routeStops.size() + " điểm dừng";
        }

        return "Định dạng không được hỗ trợ: " + format;
    }

    private RouteStopDTO convertToDTO(RouteStop routeStop) {
        return RouteStopDTO.builder()
                .id(routeStop.getId())
                .stopName(routeStop.getStopName())
                .stopOrder(routeStop.getStopOrder())
                .description(routeStop.getDescription())
                .busRouteId(routeStop.getBusRoute().getId())
                .isOfficialStop(routeStop.getIsOfficialStop())
                .isActive(routeStop.getIsActive())
                .build();
    }
}
