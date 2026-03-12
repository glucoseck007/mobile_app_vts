package vn.dktn.vts.service;

import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.PageImpl;
import org.springframework.data.domain.Pageable;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import vn.dktn.vts.dto.passengerbusstation.DepartureScheduleDTO;
import vn.dktn.vts.dto.passengerbusstation.PassengerBusStationDTO;
import vn.dktn.vts.dto.passengerbusstation.PassengerRouteDTO;
import vn.dktn.vts.entity.DepartureSchedule;
import vn.dktn.vts.entity.PassengerBusStation;
import vn.dktn.vts.entity.PassengerRoute;
import vn.dktn.vts.repository.DepartureScheduleRepository;
import vn.dktn.vts.repository.PassengerBusStationRepository;
import vn.dktn.vts.repository.PassengerRouteRepository;
import vn.dktn.vts.util.TextNormalizationUtil;

import java.util.ArrayList;
import java.util.List;
import java.util.Map;
import java.util.Optional;
import java.util.stream.Collectors;

@Slf4j
@Service
@RequiredArgsConstructor
public class PassengerRouteService {

    private final PassengerRouteRepository passengerRouteRepository;
    private final DepartureScheduleRepository departureScheduleRepository;
    private final PassengerBusStationRepository passengerBusStationRepository;
    private final PassengerBusStationService passengerBusStationService;

    /**
     * Get all passenger routes
     */
    public List<PassengerRouteDTO> getAllPassengerRoutes() {
        return passengerRouteRepository.findAll().stream()
                .map(this::convertToDTO)
                .collect(Collectors.toList());
    }

    /**
     * Get all passenger routes with pagination
     */
    public Page<PassengerRouteDTO> getAllPassengerRoutesWithPagination(Pageable pageable) {
        return passengerRouteRepository.findAll(pageable)
                .map(this::convertToDTO);
    }

    /**
     * Get passenger route by ID
     */
    public Optional<PassengerRouteDTO> getPassengerRouteById(Long id) {
        return passengerRouteRepository.findById(id)
                .map(this::convertToDTO);
    }

    /**
     * Search passenger routes by keyword - supports Vietnamese accent-insensitive search
     */
    public List<PassengerRouteDTO> searchPassengerRoutes(String keyword) {
        // Get all routes and filter with accent-insensitive search
        return passengerRouteRepository.findAll().stream()
                .filter(route ->
                        (route.getRouteName() != null && TextNormalizationUtil.containsIgnoreAccents(keyword, route.getRouteName())) ||
                                (route.getDepartureStation() != null && TextNormalizationUtil.containsIgnoreAccents(keyword, route.getDepartureStation())) ||
                                (route.getArrivalStation() != null && TextNormalizationUtil.containsIgnoreAccents(keyword, route.getArrivalStation())) ||
                                (route.getProvince() != null && TextNormalizationUtil.containsIgnoreAccents(keyword, route.getProvince())))
                .map(this::convertToDTO)
                .collect(Collectors.toList());
    }

    /**
     * Search passenger routes by keyword with pagination - supports Vietnamese accent-insensitive search
     */
    public Page<PassengerRouteDTO> searchPassengerRoutesWithPagination(String keyword, Pageable pageable) {
        // Get all routes and filter with accent-insensitive search
        List<PassengerRoute> filteredRoutes = passengerRouteRepository.findAll().stream()
                .filter(route ->
                        (route.getRouteName() != null && TextNormalizationUtil.containsIgnoreAccents(keyword, route.getRouteName())) ||
                                (route.getDepartureStation() != null && TextNormalizationUtil.containsIgnoreAccents(keyword, route.getDepartureStation())) ||
                                (route.getArrivalStation() != null && TextNormalizationUtil.containsIgnoreAccents(keyword, route.getArrivalStation())) ||
                                (route.getProvince() != null && TextNormalizationUtil.containsIgnoreAccents(keyword, route.getProvince())))
                .collect(Collectors.toList());

        // Apply pagination manually
        int totalElements = filteredRoutes.size();
        int start = Math.toIntExact(pageable.getOffset());
        int end = Math.min(start + pageable.getPageSize(), totalElements);

        List<PassengerRoute> paginatedRoutes = start >= totalElements ?
                new ArrayList<>() : filteredRoutes.subList(start, end);

        // Convert to DTOs
        List<PassengerRouteDTO> routeDTOs = paginatedRoutes.stream()
                .map(this::convertToDTO)
                .collect(Collectors.toList());

        return new PageImpl<>(routeDTOs, pageable, totalElements);
    }

    /**
     * Find routes by departure station ID
     */
    public List<PassengerRouteDTO> findRoutesByDepartureStationId(Long departureStationId) {
        return passengerRouteRepository.findByDepartureStationId(departureStationId).stream()
                .map(this::convertToDTO)
                .collect(Collectors.toList());
    }

    /**
     * Find routes by departure station ID with pagination
     */
    public Page<PassengerRouteDTO> findRoutesByDepartureStationIdWithPagination(Long departureStationId, Pageable pageable) {
        return passengerRouteRepository.findByDepartureStationId(departureStationId, pageable)
                .map(this::convertToDTO);
    }

    /**
     * Find routes by departure and arrival stations
     */
    public List<PassengerRouteDTO> findRoutesByStations(Long departureStationId, Long arrivalStationId) {
        return passengerRouteRepository.findRoutesByStations(departureStationId, arrivalStationId).stream()
                .map(this::convertToDTO)
                .collect(Collectors.toList());
    }

    /**
     * Find routes by province - supports Vietnamese accent-insensitive search
     */
    public List<PassengerRouteDTO> findRoutesByProvince(String province) {
        return passengerRouteRepository.findAll().stream()
                .filter(route -> route.getProvince() != null &&
                        TextNormalizationUtil.containsIgnoreAccents(province, route.getProvince()))
                .map(this::convertToDTO)
                .collect(Collectors.toList());
    }

    /**
     * Create new passenger route (schedules managed separately)
     */
    @Transactional
    public PassengerRouteDTO createPassengerRoute(PassengerRouteDTO passengerRouteDTO) {
        PassengerRoute passengerRoute = convertToEntity(passengerRouteDTO);

        // Save route
        PassengerRoute savedRoute = passengerRouteRepository.save(passengerRoute);

        // NOTE: Departure schedules are now managed through separate API endpoints
        // Use POST /api/passenger-routes/{routeId}/schedules to add schedules

        return convertToDTO(savedRoute);
    }

    /**
     * Update passenger route information (schedules managed separately)
     */
    @Transactional
    public Optional<PassengerRouteDTO> updatePassengerRoute(Long id, PassengerRouteDTO passengerRouteDTO) {
        return passengerRouteRepository.findById(id)
                .map(existingRoute -> {
                    // Update basic route information
                    existingRoute.setRouteCode(passengerRouteDTO.getRouteCode());
                    existingRoute.setRouteName(passengerRouteDTO.getRouteName());
                    existingRoute.setDepartureStation(passengerRouteDTO.getDepartureStation());
                    existingRoute.setArrivalStation(passengerRouteDTO.getArrivalStation());
                    existingRoute.setProvince(passengerRouteDTO.getProvince());
                    existingRoute.setPlateNumber(passengerRouteDTO.getPlateNumber());
                    existingRoute.setPhoneNumber(passengerRouteDTO.getPhoneNumber());
                    existingRoute.setDepartureSchedule(passengerRouteDTO.getDepartureSchedule());
                    existingRoute.setDistance(passengerRouteDTO.getDistance());
                    existingRoute.setRouteDetails(passengerRouteDTO.getRouteDetails());

                    // Update departure and arrival stations
                    if (passengerRouteDTO.getDepartureStationId() != null) {
                        passengerBusStationRepository.findById(passengerRouteDTO.getDepartureStationId())
                                .ifPresent(existingRoute::setDepartureStationObj);
                    }

                    if (passengerRouteDTO.getArrivalStationId() != null) {
                        passengerBusStationRepository.findById(passengerRouteDTO.getArrivalStationId())
                                .ifPresent(existingRoute::setArrivalStationObj);
                    }

                    // Save updated route
                    PassengerRoute savedRoute = passengerRouteRepository.save(existingRoute);
                    // NOTE: Departure schedules are now managed through separate API endpoints
                    // Use POST/DELETE /api/passenger-routes/{routeId}/schedules to manage schedules

                    return savedRoute;
                })
                .map(this::convertToDTO);
    }

    /**
     * Delete passenger route by ID
     */
    @Transactional
    public boolean deletePassengerRoute(Long id) {
        if (passengerRouteRepository.existsById(id)) {
            // Delete all departure schedules first
            departureScheduleRepository.deleteByPassengerRouteId(id);
            // Then delete the route
            passengerRouteRepository.deleteById(id);
            return true;
        }
        return false;
    }

    /**
     * Get all departure schedules for a route
     */
    public List<DepartureScheduleDTO> getSchedulesByRouteId(Long routeId) {
        return departureScheduleRepository.findByPassengerRouteId(routeId).stream()
                .map(this::convertScheduleToDTO)
                .collect(Collectors.toList());
    }

    /**
     * Add departure schedule to route
     */
    @Transactional
    public DepartureScheduleDTO addScheduleToRoute(Long routeId, DepartureScheduleDTO scheduleDTO) {
        return passengerRouteRepository.findById(routeId)
                .map(route -> {
                    DepartureSchedule schedule = convertScheduleToEntity(scheduleDTO);
                    schedule.setPassengerRoute(route);
                    return departureScheduleRepository.save(schedule);
                })
                .map(this::convertScheduleToDTO)
                .orElse(null);
    }

    /**
     * Delete departure schedule
     */
    public boolean deleteSchedule(Long scheduleId) {
        if (departureScheduleRepository.existsById(scheduleId)) {
            departureScheduleRepository.deleteById(scheduleId);
            return true;
        }
        return false;
    }

    /**
     * Filter passenger routes by multiple criteria with Vietnamese accent-insensitive search
     *
     * @param filters Map containing filter criteria:
     *                - keyword: search by keyword (supports accent-insensitive search)
     *                - province: filter by province (supports accent-insensitive search)
     *                - departure: filter by departure point (supports accent-insensitive search)
     *                - arrival: filter by arrival point (supports accent-insensitive search)
     *                - departureStationId: filter by departure station
     *                - arrivalStationId: filter by arrival station
     *                - minDistance: filter by minimum distance
     *                - maxDistance: filter by maximum distance
     * @param pageable pagination
     * @return page of matching routes
     */
    public Page<PassengerRouteDTO> filterPassengerRoutes(Map<String, Object> filters, Pageable pageable) {
        // Get all routes first, then apply filtering
        List<PassengerRoute> allRoutes = passengerRouteRepository.findAll();
        List<PassengerRoute> filteredRoutes = new ArrayList<>();

        // Apply filters
        for (PassengerRoute route : allRoutes) {
            boolean matches = true;

            // Filter by keyword - now with Vietnamese accent-insensitive search
            if (filters.get("keyword") != null) {
                String keyword = filters.get("keyword").toString();
                boolean keywordMatch =
                        (route.getRouteName() != null && TextNormalizationUtil.containsIgnoreAccents(keyword, route.getRouteName())) ||
                                (route.getDepartureStation() != null && TextNormalizationUtil.containsIgnoreAccents(keyword, route.getDepartureStation())) ||
                                (route.getArrivalStation() != null && TextNormalizationUtil.containsIgnoreAccents(keyword, route.getArrivalStation())) ||
                                (route.getProvince() != null && TextNormalizationUtil.containsIgnoreAccents(keyword, route.getProvince()));
                if (!keywordMatch) matches = false;
            }

            // Filter by departure point name - now with Vietnamese accent-insensitive search
            if (filters.get("departure") != null && matches) {
                String departure = filters.get("departure").toString();
                boolean departureMatch = false;

                // Search in departure station name
                if (route.getDepartureStation() != null &&
                        TextNormalizationUtil.containsIgnoreAccents(departure, route.getDepartureStation())) {
                    departureMatch = true;
                }

                // Search in departure station object name
                if (!departureMatch && route.getDepartureStationObj() != null &&
                        route.getDepartureStationObj().getName() != null &&
                        TextNormalizationUtil.containsIgnoreAccents(departure, route.getDepartureStationObj().getName())) {
                    departureMatch = true;
                }

                if (!departureMatch) matches = false;
            }

            // Filter by arrival point name - now with Vietnamese accent-insensitive search
            if (filters.get("arrival") != null && matches) {
                String arrival = filters.get("arrival").toString();
                boolean arrivalMatch = false;

                // Search in arrival station name
                if (route.getArrivalStation() != null &&
                        TextNormalizationUtil.containsIgnoreAccents(arrival, route.getArrivalStation())) {
                    arrivalMatch = true;
                }

                // Search in arrival station object name
                if (!arrivalMatch && route.getArrivalStationObj() != null &&
                        route.getArrivalStationObj().getName() != null &&
                        TextNormalizationUtil.containsIgnoreAccents(arrival, route.getArrivalStationObj().getName())) {
                    arrivalMatch = true;
                }

                if (!arrivalMatch) matches = false;
            }

            // Filter by province - now with Vietnamese accent-insensitive search
            if (filters.get("province") != null && matches) {
                String province = filters.get("province").toString();
                if (route.getProvince() == null || !TextNormalizationUtil.containsIgnoreAccents(province, route.getProvince())) {
                    matches = false;
                }
            }

            // Filter by departure station
            if (filters.get("departureStationId") != null && matches) {
                Long departureStationId = Long.valueOf(filters.get("departureStationId").toString());
                if (route.getDepartureStationObj() == null ||
                        !route.getDepartureStationObj().getId().equals(departureStationId)) {
                    matches = false;
                }
            }

            // Filter by arrival station
            if (filters.get("arrivalStationId") != null && matches) {
                Long arrivalStationId = Long.valueOf(filters.get("arrivalStationId").toString());
                if (route.getArrivalStationObj() == null ||
                        !route.getArrivalStationObj().getId().equals(arrivalStationId)) {
                    matches = false;
                }
            }

            // Filter by minimum distance
            if (filters.get("minDistance") != null && matches) {
                Integer minDistance = Integer.valueOf(filters.get("minDistance").toString());
                if (route.getDistance() == null || route.getDistance() < minDistance) {
                    matches = false;
                }
            }

            // Filter by maximum distance
            if (filters.get("maxDistance") != null && matches) {
                Integer maxDistance = Integer.valueOf(filters.get("maxDistance").toString());
                if (route.getDistance() == null || route.getDistance() > maxDistance) {
                    matches = false;
                }
            }

            if (matches) {
                filteredRoutes.add(route);
            }
        }

        // Apply pagination manually
        int totalElements = filteredRoutes.size();
        int start = Math.toIntExact(pageable.getOffset());
        int end = Math.min(start + pageable.getPageSize(), totalElements);

        List<PassengerRoute> paginatedRoutes = start >= totalElements ?
                new ArrayList<>() : filteredRoutes.subList(start, end);

        // Convert to DTOs
        List<PassengerRouteDTO> routeDTOs = paginatedRoutes.stream()
                .map(this::convertToDTO)
                .collect(Collectors.toList());

        return new PageImpl<>(routeDTOs, pageable, totalElements);
    }

    /**
     * Convert Entity to DTO for passenger route
     */
    public PassengerRouteDTO convertToDTO(PassengerRoute passengerRoute) {
        PassengerRouteDTO dto = PassengerRouteDTO.builder()
                .id(passengerRoute.getId())
                .routeCode(passengerRoute.getRouteCode())
                .routeName(passengerRoute.getRouteName())
                .departureStation(passengerRoute.getDepartureStation())
                .arrivalStation(passengerRoute.getArrivalStation())
                .province(passengerRoute.getProvince())
                .departureSchedule(passengerRoute.getDepartureSchedule())
                .plateNumber(passengerRoute.getPlateNumber())
                .distance(passengerRoute.getDistance())
                .phoneNumber(passengerRoute.getPhoneNumber())
                .routeDetails(passengerRoute.getRouteDetails())
                .build();

        // Get departure and arrival station information
        if (passengerRoute.getDepartureStationObj() != null) {
            dto.setDepartureStationId(passengerRoute.getDepartureStationObj().getId());
            dto.setDepartureStationObj(convertBusStationToDTO(passengerRoute.getDepartureStationObj()));
        }

        if (passengerRoute.getArrivalStationObj() != null) {
            dto.setArrivalStationId(passengerRoute.getArrivalStationObj().getId());
            dto.setArrivalStationObj(convertBusStationToDTO(passengerRoute.getArrivalStationObj()));
        }

        // Get departure schedules list
//        if (passengerRoute.getSchedules() != null && !passengerRoute.getSchedules().isEmpty()) {
//            List<DepartureScheduleDTO> scheduleDTOs = passengerRoute.getSchedules().stream()
//                    .map(this::convertScheduleToDTO)
//                    .collect(Collectors.toList());
//            dto.setSchedules(scheduleDTOs);
//        }

        return dto;
    }

    /**
     * Helper method to convert PassengerBusStation entity to DTO
     */
    private PassengerBusStationDTO convertBusStationToDTO(PassengerBusStation station) {
        if (station == null) {
            return null;
        }
        return PassengerBusStationDTO.builder()
                .id(station.getId())
                .name(station.getName())
                .stationType(station.getStationType())
                .operator(station.getOperator())
                .address(station.getAddress())
                .totalRoutes(station.getTotalRoutes())
                .build();
    }

    /**
     * Convert DTO to Entity for passenger route
     */
    public PassengerRoute convertToEntity(PassengerRouteDTO dto) {
        PassengerRoute entity = PassengerRoute.builder()
                .id(dto.getId())
                .routeName(dto.getRouteName())
                .departureStation(dto.getDepartureStation())
                .arrivalStation(dto.getArrivalStation())
                .province(dto.getProvince())
                .plateNumber(dto.getPlateNumber())
                .phoneNumber(dto.getPhoneNumber())
                .departureSchedule(dto.getDepartureSchedule())
                .distance(dto.getDistance())
                .build();

        // Set departure and arrival stations
        if (dto.getDepartureStationId() != null) {
            passengerBusStationRepository.findById(dto.getDepartureStationId())
                    .ifPresent(entity::setDepartureStationObj);
        }

        if (dto.getArrivalStationId() != null) {
            passengerBusStationRepository.findById(dto.getArrivalStationId())
                    .ifPresent(entity::setArrivalStationObj);
        }

        return entity;
    }

    /**
     * Convert Entity to DTO for departure schedule
     */
    public DepartureScheduleDTO convertScheduleToDTO(DepartureSchedule schedule) {
        return DepartureScheduleDTO.builder()
                .id(schedule.getId())
                .departureTime(schedule.getDepartureTime())
                .note(schedule.getNote())
                .passengerRouteId(schedule.getPassengerRoute() != null ? schedule.getPassengerRoute().getId() : null)
                .build();
    }

    /**
     * Convert DTO to Entity for departure schedule
     */
    public DepartureSchedule convertScheduleToEntity(DepartureScheduleDTO dto) {
        return DepartureSchedule.builder()
                .id(dto.getId())
                .departureTime(dto.getDepartureTime())
                .note(dto.getNote())
                .build();
    }
}
