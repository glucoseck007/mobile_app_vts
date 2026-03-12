package vn.dktn.vts.service;

import lombok.RequiredArgsConstructor;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import vn.dktn.vts.dto.bus.InboundScheduleDTO;
import vn.dktn.vts.entity.BusRoute;
import vn.dktn.vts.entity.InboundSchedule;
import vn.dktn.vts.repository.BusRouteRepository;
import vn.dktn.vts.repository.InboundScheduleRepository;

import java.time.LocalTime;
import java.time.format.DateTimeFormatter;
import java.util.List;
import java.util.Optional;
import java.util.stream.Collectors;

@Service
@RequiredArgsConstructor
public class InboundScheduleService {

    private final InboundScheduleRepository inboundScheduleRepository;
    private final BusRouteRepository busRouteRepository;
    private final DateTimeFormatter timeFormatter = DateTimeFormatter.ofPattern("HH:mm");

    @Transactional(readOnly = true)
    public List<InboundScheduleDTO> getSchedulesByRoute(Long routeId) {
        List<InboundSchedule> schedules = inboundScheduleRepository.findByBusRouteIdAndIsActiveTrue(routeId);
        return schedules.stream()
                .map(this::convertToDTO)
                .collect(Collectors.toList());
    }

    @Transactional(readOnly = true)
    public List<InboundScheduleDTO> getSchedulesByRouteCode(String routeCode) {
        List<InboundSchedule> schedules = inboundScheduleRepository.findByRouteCodeAndIsActiveTrue(routeCode);
        return schedules.stream()
                .map(this::convertToDTO)
                .collect(Collectors.toList());
    }

    @Transactional(readOnly = true)
    public List<InboundScheduleDTO> getSchedulesByTimeRange(Long routeId, LocalTime startTime, LocalTime endTime) {
        List<InboundSchedule> schedules = inboundScheduleRepository.findByBusRouteIdAndTimeRange(routeId, startTime, endTime);
        return schedules.stream()
                .map(this::convertToDTO)
                .collect(Collectors.toList());
    }

    @Transactional(readOnly = true)
    public List<InboundScheduleDTO> getSchedulesByDayOfWeek(Long routeId, String dayOfWeek) {
        List<InboundSchedule> schedules = inboundScheduleRepository.findByBusRouteIdAndDayOfWeek(routeId, dayOfWeek);
        return schedules.stream()
                .map(this::convertToDTO)
                .collect(Collectors.toList());
    }

    @Transactional(readOnly = true)
    public Optional<InboundScheduleDTO> getScheduleById(Long id) {
        return inboundScheduleRepository.findById(id)
                .map(this::convertToDTO);
    }

    @Transactional
    public InboundScheduleDTO createSchedule(InboundScheduleDTO scheduleDTO) {
        BusRoute busRoute = busRouteRepository.findById(scheduleDTO.getBusRouteId())
                .orElseThrow(() -> new IllegalArgumentException("Không tìm thấy tuyến xe với ID: " + scheduleDTO.getBusRouteId()));

        InboundSchedule schedule = InboundSchedule.builder()
                .busRoute(busRoute)
                .tripNumber(scheduleDTO.getTripNumber())
                .departureTime(scheduleDTO.getDepartureTime())
                .arrivalTime(scheduleDTO.getArrivalTime())
                .applicableDays(scheduleDTO.getApplicableDays())
                .isActive(scheduleDTO.getIsActive() != null ? scheduleDTO.getIsActive() : true)
                .note(scheduleDTO.getNote())
                .build();

        InboundSchedule savedSchedule = inboundScheduleRepository.save(schedule);
        return convertToDTO(savedSchedule);
    }

    @Transactional
    public List<InboundScheduleDTO> createBulkSchedules(List<InboundScheduleDTO> scheduleDTOs) {
        return scheduleDTOs.stream()
                .map(this::createSchedule)
                .collect(Collectors.toList());
    }

    @Transactional
    public InboundScheduleDTO updateSchedule(Long id, InboundScheduleDTO scheduleDTO) {
        InboundSchedule existingSchedule = inboundScheduleRepository.findById(id)
                .orElseThrow(() -> new IllegalArgumentException("Không tìm thấy lịch trình với ID: " + id));

        if (scheduleDTO.getBusRouteId() != null && !scheduleDTO.getBusRouteId().equals(existingSchedule.getBusRoute().getId())) {
            BusRoute busRoute = busRouteRepository.findById(scheduleDTO.getBusRouteId())
                    .orElseThrow(() -> new IllegalArgumentException("Không tìm thấy tuyến xe với ID: " + scheduleDTO.getBusRouteId()));
            existingSchedule.setBusRoute(busRoute);
        }

        if (scheduleDTO.getTripNumber() != null) {
            existingSchedule.setTripNumber(scheduleDTO.getTripNumber());
        }
        if (scheduleDTO.getDepartureTime() != null) {
            existingSchedule.setDepartureTime(scheduleDTO.getDepartureTime());
        }
        if (scheduleDTO.getArrivalTime() != null) {
            existingSchedule.setArrivalTime(scheduleDTO.getArrivalTime());
        }
        if (scheduleDTO.getApplicableDays() != null) {
            existingSchedule.setApplicableDays(scheduleDTO.getApplicableDays());
        }
        if (scheduleDTO.getIsActive() != null) {
            existingSchedule.setIsActive(scheduleDTO.getIsActive());
        }
        if (scheduleDTO.getNote() != null) {
            existingSchedule.setNote(scheduleDTO.getNote());
        }

        InboundSchedule updatedSchedule = inboundScheduleRepository.save(existingSchedule);
        return convertToDTO(updatedSchedule);
    }

    @Transactional
    public void deleteSchedule(Long id) {
        if (!inboundScheduleRepository.existsById(id)) {
            throw new IllegalArgumentException("Không tìm thấy lịch trình với ID: " + id);
        }
        inboundScheduleRepository.deleteById(id);
    }

    @Transactional
    public void toggleScheduleStatus(Long id) {
        InboundSchedule schedule = inboundScheduleRepository.findById(id)
                .orElseThrow(() -> new IllegalArgumentException("Không tìm thấy lịch trình với ID: " + id));

        schedule.setIsActive(!schedule.getIsActive());
        inboundScheduleRepository.save(schedule);
    }

    @Transactional
    public void deleteAllSchedulesByRoute(Long routeId) {
        inboundScheduleRepository.deleteByBusRouteId(routeId);
    }

    private InboundScheduleDTO convertToDTO(InboundSchedule schedule) {
        return InboundScheduleDTO.builder()
                .id(schedule.getId())
                .busRouteId(schedule.getBusRoute().getId())
                .routeCode(schedule.getBusRoute().getRouteCode())
                .routeName(schedule.getBusRoute().getRouteName())
                .tripNumber(schedule.getTripNumber())
                .departureTime(schedule.getDepartureTime())
                .arrivalTime(schedule.getArrivalTime())
                .applicableDays(schedule.getApplicableDays())
                .isActive(schedule.getIsActive())
                .note(schedule.getNote())
                .departureTimeFormatted(schedule.getDepartureTime().format(timeFormatter))
                .arrivalTimeFormatted(schedule.getArrivalTime().format(timeFormatter))
                .startPoint(schedule.getBusRoute().getEndPoint()) // Chiều về: xuất phát từ điểm cuối
                .endPoint(schedule.getBusRoute().getStartPoint()) // Chiều về: đến điểm đầu
                .build();
    }
}
