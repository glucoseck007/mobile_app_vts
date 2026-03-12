package vn.dktn.vts.service;

import lombok.RequiredArgsConstructor;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import vn.dktn.vts.dto.bus.OutboundScheduleDTO;
import vn.dktn.vts.entity.BusRoute;
import vn.dktn.vts.entity.OutboundSchedule;
import vn.dktn.vts.repository.BusRouteRepository;
import vn.dktn.vts.repository.OutboundScheduleRepository;

import java.time.LocalTime;
import java.time.format.DateTimeFormatter;
import java.util.List;
import java.util.Optional;
import java.util.stream.Collectors;

@Service
@RequiredArgsConstructor
public class OutboundScheduleService {

    private final OutboundScheduleRepository outboundScheduleRepository;
    private final BusRouteRepository busRouteRepository;
    private final DateTimeFormatter timeFormatter = DateTimeFormatter.ofPattern("HH:mm");

    @Transactional(readOnly = true)
    public List<OutboundScheduleDTO> getSchedulesByRoute(Long routeId) {
        List<OutboundSchedule> schedules = outboundScheduleRepository.findByBusRouteIdAndIsActiveTrue(routeId);
        return schedules.stream()
                .map(this::convertToDTO)
                .collect(Collectors.toList());
    }

    @Transactional(readOnly = true)
    public List<OutboundScheduleDTO> getSchedulesByRouteCode(String routeCode) {
        List<OutboundSchedule> schedules = outboundScheduleRepository.findByRouteCodeAndIsActiveTrue(routeCode);
        return schedules.stream()
                .map(this::convertToDTO)
                .collect(Collectors.toList());
    }

    @Transactional(readOnly = true)
    public List<OutboundScheduleDTO> getSchedulesByTimeRange(Long routeId, LocalTime startTime, LocalTime endTime) {
        List<OutboundSchedule> schedules = outboundScheduleRepository.findByBusRouteIdAndTimeRange(routeId, startTime, endTime);
        return schedules.stream()
                .map(this::convertToDTO)
                .collect(Collectors.toList());
    }

    @Transactional(readOnly = true)
    public List<OutboundScheduleDTO> getSchedulesByDayOfWeek(Long routeId, String dayOfWeek) {
        List<OutboundSchedule> schedules = outboundScheduleRepository.findByBusRouteIdAndDayOfWeek(routeId, dayOfWeek);
        return schedules.stream()
                .map(this::convertToDTO)
                .collect(Collectors.toList());
    }

    @Transactional(readOnly = true)
    public Optional<OutboundScheduleDTO> getScheduleById(Long id) {
        return outboundScheduleRepository.findById(id)
                .map(this::convertToDTO);
    }

    @Transactional
    public OutboundScheduleDTO createSchedule(OutboundScheduleDTO scheduleDTO) {
        BusRoute busRoute = busRouteRepository.findById(scheduleDTO.getBusRouteId())
                .orElseThrow(() -> new IllegalArgumentException("Không tìm thấy tuyến xe với ID: " + scheduleDTO.getBusRouteId()));

        OutboundSchedule schedule = OutboundSchedule.builder()
                .busRoute(busRoute)
                .tripNumber(scheduleDTO.getTripNumber())
                .departureTime(scheduleDTO.getDepartureTime())
                .arrivalTime(scheduleDTO.getArrivalTime())
                .applicableDays(scheduleDTO.getApplicableDays())
                .isActive(scheduleDTO.getIsActive() != null ? scheduleDTO.getIsActive() : true)
                .note(scheduleDTO.getNote())
                .build();

        OutboundSchedule savedSchedule = outboundScheduleRepository.save(schedule);
        return convertToDTO(savedSchedule);
    }

    @Transactional
    public List<OutboundScheduleDTO> createBulkSchedules(List<OutboundScheduleDTO> scheduleDTOs) {
        return scheduleDTOs.stream()
                .map(this::createSchedule)
                .collect(Collectors.toList());
    }

    @Transactional
    public OutboundScheduleDTO updateSchedule(Long id, OutboundScheduleDTO scheduleDTO) {
        OutboundSchedule existingSchedule = outboundScheduleRepository.findById(id)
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

        OutboundSchedule updatedSchedule = outboundScheduleRepository.save(existingSchedule);
        return convertToDTO(updatedSchedule);
    }

    @Transactional
    public void deleteSchedule(Long id) {
        if (!outboundScheduleRepository.existsById(id)) {
            throw new IllegalArgumentException("Không tìm thấy lịch trình với ID: " + id);
        }
        outboundScheduleRepository.deleteById(id);
    }

    @Transactional
    public void toggleScheduleStatus(Long id) {
        OutboundSchedule schedule = outboundScheduleRepository.findById(id)
                .orElseThrow(() -> new IllegalArgumentException("Không tìm thấy lịch trình với ID: " + id));

        schedule.setIsActive(!schedule.getIsActive());
        outboundScheduleRepository.save(schedule);
    }

    @Transactional
    public void deleteAllSchedulesByRoute(Long routeId) {
        outboundScheduleRepository.deleteByBusRouteId(routeId);
    }

    private OutboundScheduleDTO convertToDTO(OutboundSchedule schedule) {
        return OutboundScheduleDTO.builder()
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
                .startPoint(schedule.getBusRoute().getStartPoint())
                .endPoint(schedule.getBusRoute().getEndPoint())
                .build();
    }
}
