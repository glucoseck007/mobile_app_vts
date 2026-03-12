package vn.dktn.vts.dto.statistics;

import lombok.AllArgsConstructor;
import lombok.Data;
import lombok.NoArgsConstructor;

@Data
@NoArgsConstructor
@AllArgsConstructor
public class SystemStatisticsDTO {
    // Thống kê tuyến xe buýt
    private long totalBusRoutes;           // Tổng số tuyến xe buýt
    private long activeBusRoutes;          // Số tuyến xe buýt đang hoạt động
    private long inactiveBusRoutes;        // Số tuyến xe buýt ngừng hoạt động

    // Thống kê tuyến vận tải hành khách
    private long totalPassengerRoutes;     // Tổng số tuyến vận tải hành khách cố định

    // Thống kê bến xe khách
    private long totalPassengerBusStations; // Số lượng bến xe khách

    // Thống kê hãng taxi
    private long totalTaxiCompanies;       // Số lượng hãng taxi

    // Thống kê người dùng
    private long totalUsers;               // Tổng số người dùng
    private long activeUsers;              // Số người dùng đã kích hoạt
    private long inactiveUsers;            // Số người dùng chưa kích hoạt

    // Thống kê trung tâm đăng kiểm
    private long totalRegistrationCenters; // Số lượng trung tâm đăng kiểm
}

