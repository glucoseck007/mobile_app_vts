package vn.dktn.vts.service;

import lombok.RequiredArgsConstructor;
import org.springframework.stereotype.Service;
import vn.dktn.vts.dto.statistics.SystemStatisticsDTO;
import vn.dktn.vts.repository.*;

@Service
@RequiredArgsConstructor
public class StatisticsService {

    private final BusRouteRepository busRouteRepository;
    private final PassengerRouteRepository passengerRouteRepository;
    private final PassengerBusStationRepository passengerBusStationRepository;
    private final TaxiCompanyRepository taxiCompanyRepository;
    private final UserRepository userRepository;
    private final RegistrationCenterRepository registrationCenterRepository;

    /**
     * Lấy thống kê tổng quan hệ thống
     * @return SystemStatisticsDTO chứa tất cả các thống kê
     */
    public SystemStatisticsDTO getSystemStatistics() {
        SystemStatisticsDTO statistics = new SystemStatisticsDTO();

        // Thống kê tuyến xe buýt
        statistics.setTotalBusRoutes(busRouteRepository.count());
        statistics.setActiveBusRoutes(busRouteRepository.countByIsActive(true));
        statistics.setInactiveBusRoutes(busRouteRepository.countByIsActive(false));

        // Thống kê tuyến vận tải hành khách
        statistics.setTotalPassengerRoutes(passengerRouteRepository.count());

        // Thống kê bến xe khách
        statistics.setTotalPassengerBusStations(passengerBusStationRepository.count());

        // Thống kê hãng taxi
        statistics.setTotalTaxiCompanies(taxiCompanyRepository.count());

        // Thống kê người dùng
        statistics.setTotalUsers(userRepository.count());
        statistics.setActiveUsers(userRepository.countByActive(true));
        statistics.setInactiveUsers(userRepository.countByActive(false));

        // Thống kê trung tâm đăng kiểm
        statistics.setTotalRegistrationCenters(registrationCenterRepository.count());

        return statistics;
    }
}

