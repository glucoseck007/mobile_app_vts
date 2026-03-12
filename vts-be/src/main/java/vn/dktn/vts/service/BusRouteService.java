package vn.dktn.vts.service;

import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.Pageable;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import vn.dktn.vts.dto.bus.BusRouteDTO;
import vn.dktn.vts.dto.bus.OutboundScheduleDTO;
import vn.dktn.vts.dto.bus.InboundScheduleDTO;
import vn.dktn.vts.entity.BusRoute;
import vn.dktn.vts.entity.OutboundSchedule;
import vn.dktn.vts.entity.InboundSchedule;
import vn.dktn.vts.entity.RouteStop;
import vn.dktn.vts.repository.BusRouteRepository;
import vn.dktn.vts.repository.OutboundScheduleRepository;
import vn.dktn.vts.repository.InboundScheduleRepository;

import java.text.Normalizer;
import java.time.LocalTime;
import java.time.format.DateTimeFormatter;
import java.time.format.DateTimeParseException;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;
import java.util.Optional;
import java.util.stream.Collectors;
import java.util.ArrayList;

@Service
@RequiredArgsConstructor
@Slf4j
public class BusRouteService {

    private final BusRouteRepository busRouteRepository;
    private final OutboundScheduleRepository outboundScheduleRepository;
    private final InboundScheduleRepository inboundScheduleRepository;
    private final RouteStopService routeStopService;

    private static final DateTimeFormatter TIME_FORMATTER = DateTimeFormatter.ofPattern("HH:mm");

    @Transactional(readOnly = true)
    public List<BusRouteDTO> getAllBusRoutes() {
        return busRouteRepository.findAll().stream()
                .map(this::convertToDTO)
                .collect(Collectors.toList());
    }

    @Transactional(readOnly = true)
    public List<BusRouteDTO> getActiveBusRoutes() {
        return busRouteRepository.findByIsActiveTrue().stream()
                .map(this::convertToDTO)
                .collect(Collectors.toList());
    }

    @Transactional(readOnly = true)
    public Page<BusRouteDTO> getAllBusRoutesWithPagination(Pageable pageable) {
        return busRouteRepository.findAll(pageable)
                .map(this::convertToDTO);
    }

    @Transactional(readOnly = true)
    public Optional<BusRouteDTO> getBusRouteById(Long id) {
        return busRouteRepository.findById(id)
                .map(this::convertToDTO);
    }

    @Transactional(readOnly = true)
    public Optional<BusRouteDTO> getBusRouteByCode(String routeCode) {
        return busRouteRepository.findByRouteCode(routeCode)
                .map(this::convertToDTO);
    }

    @Transactional(readOnly = true)
    public List<BusRouteDTO> searchBusRoutes(String keyword) {
        return busRouteRepository.searchByKeyword(keyword).stream()
                .map(this::convertToDTO)
                .collect(Collectors.toList());
    }

    @Transactional(readOnly = true)
    public List<BusRouteDTO> advancedSearchBusRoutes(String keyword, String routeName, String startPoint, String endPoint,
                                                      String departureTime, Boolean activeOnly) {
        LocalTime parsedDepartureTime = null;

        // Parse departure time if provided
        if (departureTime != null && !departureTime.trim().isEmpty()) {
            try {
                parsedDepartureTime = LocalTime.parse(departureTime, TIME_FORMATTER);
            } catch (DateTimeParseException e) {
                log.warn("Invalid departure time format: {}. Expected format: HH:mm", departureTime);
                // Continue search without departure time filter if parsing fails
            }
        }

        return busRouteRepository.advancedSearch(keyword, routeName, startPoint, endPoint, parsedDepartureTime, activeOnly)
                .stream()
                .map(this::convertToDTO)
                .collect(Collectors.toList());
    }

    @Transactional
    public BusRouteDTO createBusRoute(BusRouteDTO routeDTO) {
        // Validate unique route code
        if (busRouteRepository.findByRouteCode(routeDTO.getRouteCode()).isPresent()) {
            throw new IllegalArgumentException("Route code already exists: " + routeDTO.getRouteCode());
        }

        BusRoute busRoute = convertToEntity(routeDTO);
        BusRoute savedRoute = busRouteRepository.save(busRoute);

        log.info("Created new bus route: {}", savedRoute.getRouteCode());
        return convertToDTO(savedRoute);
    }

    @Transactional
    public BusRouteDTO updateBusRoute(Long id, BusRouteDTO routeDTO) {
        BusRoute existingRoute = busRouteRepository.findById(id)
                .orElseThrow(() -> new IllegalArgumentException("Bus route not found with id: " + id));

        // Check if route code is being changed and is unique
        if (!existingRoute.getRouteCode().equals(routeDTO.getRouteCode()) &&
                busRouteRepository.findByRouteCode(routeDTO.getRouteCode()).isPresent()) {
            throw new IllegalArgumentException("Route code already exists: " + routeDTO.getRouteCode());
        }

        updateRouteFromDTO(existingRoute, routeDTO);
        BusRoute savedRoute = busRouteRepository.save(existingRoute);

        log.info("Updated bus route: {}", savedRoute.getRouteCode());
        return convertToDTO(savedRoute);
    }

    @Transactional
    public void deleteBusRoute(Long id) {
        BusRoute route = busRouteRepository.findById(id)
                .orElseThrow(() -> new IllegalArgumentException("Bus route not found with id: " + id));

        // Delete all schedule entries from both tables
        outboundScheduleRepository.deleteByBusRouteId(id);
        inboundScheduleRepository.deleteByBusRouteId(id);

        busRouteRepository.delete(route);
        log.info("Deleted bus route: {}", route.getRouteCode());
    }

    @Transactional
    public void toggleBusRouteStatus(Long id) {
        BusRoute route = busRouteRepository.findById(id)
                .orElseThrow(() -> new IllegalArgumentException("Bus route not found with id: " + id));

        route.setIsActive(!route.getIsActive());
        busRouteRepository.save(route);

        log.info("Toggled bus route status: {} - {}", route.getRouteCode(), route.getIsActive());
    }

    // Statistics methods
    @Transactional(readOnly = true)
    public Long getTotalActiveRoutes() {
        return busRouteRepository.countActiveRoutes();
    }

    @Transactional(readOnly = true)
    public Long getTotalDailyTrips() {
        return Optional.ofNullable(busRouteRepository.getTotalDailyTrips()).orElse(0L);
    }

    // Place-to-routes mapping and search
    @Transactional(readOnly = true)
    public Map<String, java.util.List<String>> buildPlaceToRoutesMapping() {
        Map<String, java.util.List<String>> result = new LinkedHashMap<>();

        java.util.List<BusRoute> routes = busRouteRepository.findAll();
        for (BusRoute route : routes) {
            String routeCode = route.getRouteCode();
            for (RouteStop stop : route.getRouteStops()) {
                if (stop.getIsActive() == null || !stop.getIsActive()) {
                    continue;
                }
                String placeName = normalizePlaceName(stop.getStopName());
                result.computeIfAbsent(placeName, k -> new java.util.ArrayList<>());
                if (!result.get(placeName).contains(routeCode)) {
                    result.get(placeName).add(routeCode);
                }
            }
        }
        return result;
    }


    private String normalizePlaceName(String value) {
        if (value == null) return "";
        return value.trim().replaceAll("\\s+", " ");
    }

    private String normalizeText(String value) {
        if (value == null) return "";
        String normalized = Normalizer.normalize(value, Normalizer.Form.NFD)
                .replaceAll("[\\u0300-\\u036f]", "")
                .toLowerCase();
        return normalized.trim().replaceAll("\\s+", " ");
    }

    // Helper methods
    private BusRouteDTO convertToDTO(BusRoute entity) {
        // Combine outbound and inbound schedules for backward compatibility
        List<OutboundScheduleDTO> outboundSchedules = entity.getOutboundSchedules().stream()
                .map(this::convertOutboundScheduleToDTO)
                .collect(Collectors.toList());

        List<InboundScheduleDTO> inboundSchedules = entity.getInboundSchedules().stream()
                .map(this::convertInboundScheduleToDTO)
                .collect(Collectors.toList());

        // For backward compatibility, we can still return schedule entries as a combined list
        // or create separate fields for outbound/inbound schedules
        List<Object> allSchedules = new ArrayList<>();
        allSchedules.addAll(outboundSchedules);
        allSchedules.addAll(inboundSchedules);

        return BusRouteDTO.builder()
                .id(entity.getId())
                .routeCode(entity.getRouteCode())
                .routeName(entity.getRouteName())
                .startPoint(entity.getStartPoint())
                .endPoint(entity.getEndPoint())
                .distance(entity.getDistance())
                .dailyTrips(entity.getDailyTrips())
                .tripInterval(entity.getTripInterval())
//                .routeStops(routeStopService.getRouteStopsByBusRouteId(entity.getId()))
                .operatingHours(entity.getOperatingHours())
                .tripDurationMinutes(entity.getTripDurationMinutes())
                .isActive(entity.getIsActive())
//                .outboundSchedules(outboundSchedules)
//                .inboundSchedules(inboundSchedules)
                .routeDetails(entity.getRouteDetails())
                .totalScheduleEntries(entity.getOutboundSchedules().size() + entity.getInboundSchedules().size())
                .activeScheduleEntries((int) (entity.getOutboundSchedules().stream()
                        .filter(OutboundSchedule::getIsActive)
                        .count() +
                        entity.getInboundSchedules().stream()
                        .filter(InboundSchedule::getIsActive)
                        .count()))
                .build();
    }

    private OutboundScheduleDTO convertOutboundScheduleToDTO(OutboundSchedule entity) {
        return OutboundScheduleDTO.builder()
                .id(entity.getId())
                .busRouteId(entity.getBusRoute().getId())
                .routeCode(entity.getBusRoute().getRouteCode())
                .routeName(entity.getBusRoute().getRouteName())
                .tripNumber(entity.getTripNumber())
                .departureTime(entity.getDepartureTime())
                .arrivalTime(entity.getArrivalTime())
                .applicableDays(entity.getApplicableDays())
                .isActive(entity.getIsActive())
                .note(entity.getNote())
                .departureTimeFormatted(entity.getDepartureTime().format(TIME_FORMATTER))
                .arrivalTimeFormatted(entity.getArrivalTime().format(TIME_FORMATTER))
                .startPoint(entity.getBusRoute().getStartPoint())
                .endPoint(entity.getBusRoute().getEndPoint())
                .build();
    }

    private InboundScheduleDTO convertInboundScheduleToDTO(InboundSchedule entity) {
        return InboundScheduleDTO.builder()
                .id(entity.getId())
                .busRouteId(entity.getBusRoute().getId())
                .routeCode(entity.getBusRoute().getRouteCode())
                .routeName(entity.getBusRoute().getRouteName())
                .tripNumber(entity.getTripNumber())
                .departureTime(entity.getDepartureTime())
                .arrivalTime(entity.getArrivalTime())
                .applicableDays(entity.getApplicableDays())
                .isActive(entity.getIsActive())
                .note(entity.getNote())
                .departureTimeFormatted(entity.getDepartureTime().format(TIME_FORMATTER))
                .arrivalTimeFormatted(entity.getArrivalTime().format(TIME_FORMATTER))
                .startPoint(entity.getBusRoute().getEndPoint()) // Chiều về: từ điểm cuối
                .endPoint(entity.getBusRoute().getStartPoint()) // Chiều về: về điểm đầu
                .build();
    }

    private BusRoute convertToEntity(BusRouteDTO dto) {
        return BusRoute.builder()
                .routeCode(dto.getRouteCode())
                .routeName(dto.getRouteName())
                .startPoint(dto.getStartPoint())
                .endPoint(dto.getEndPoint())
                .distance(dto.getDistance())
                .dailyTrips(dto.getDailyTrips())
                .tripInterval(dto.getTripInterval())
                .operatingHours(dto.getOperatingHours())
                .tripDurationMinutes(dto.getTripDurationMinutes())
                .routeDetails(dto.getRouteDetails())
                .isActive(dto.getIsActive() != null ? dto.getIsActive() : true)
                .build();
    }

    private void updateRouteFromDTO(BusRoute entity, BusRouteDTO dto) {
        entity.setRouteCode(dto.getRouteCode());
        entity.setRouteName(dto.getRouteName());
        entity.setStartPoint(dto.getStartPoint());
        entity.setEndPoint(dto.getEndPoint());
        entity.setDistance(dto.getDistance());
        entity.setDailyTrips(dto.getDailyTrips());
        entity.setTripInterval(dto.getTripInterval());
        entity.setOperatingHours(dto.getOperatingHours());
        entity.setTripDurationMinutes(dto.getTripDurationMinutes());
        entity.setRouteDetails(dto.getRouteDetails());

        if (dto.getIsActive() != null) {
            entity.setIsActive(dto.getIsActive());
        }
    }
}
