package vn.dktn.vts.dto.bus;

import lombok.*;

import java.util.List;

@Getter
@Setter
@NoArgsConstructor
@AllArgsConstructor
@Builder
public class RouteSuggestionDTO {

    // Thông tin tuyến xe được đề xuất
    private String routeCode;

    private String routeName;

    private String displayText; // Ví dụ: "TUYẾN XE BUS SỐ 01 (TÂN LONG - PHỔ YÊN) Tổng đài liên hệ: 1900 0385"

    private String routeDescription; // Mô tả đặc điểm tuyến

    private Long routeId;

    private String startPoint;

    private String endPoint;

    private String operatingHours;

    private Integer dailyTrips;

    private Double distance;

    private String journeyDescription;

    // Các địa điểm khớp với từ khóa tìm kiếm
    private List<String> matchingLocations;

    // Điểm số độ liên quan (để sắp xếp kết quả)
    private Double relevanceScore;

    // Phương thức tạo text hiển thị theo format yêu cầu
    public String generateDisplayText() {
        return String.format("TUYẾN XE BUS SỐ %s (%s) Tổng đài liên hệ: 1900 0385",
                             routeCode, routeName.toUpperCase());
    }
}
