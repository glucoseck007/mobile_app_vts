package vn.dktn.vts.service;

import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.apache.poi.ss.usermodel.*;
import org.apache.poi.xssf.usermodel.XSSFWorkbook;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import vn.dktn.vts.dto.bus.BusLocationDTO;
import vn.dktn.vts.dto.bus.RouteSuggestionDTO;
import vn.dktn.vts.entity.BusLocation;
import vn.dktn.vts.entity.BusRoute;
import vn.dktn.vts.exception.CustomException;
import vn.dktn.vts.exception.ErrorCode;
import vn.dktn.vts.repository.BusLocationRepository;
import vn.dktn.vts.repository.BusRouteRepository;

import java.io.ByteArrayOutputStream;
import java.io.IOException;
import java.util.*;
import java.util.stream.Collectors;

@Service
@RequiredArgsConstructor
@Slf4j
public class BusLocationService {

    private final BusLocationRepository busLocationRepository;
    private final BusRouteRepository busRouteRepository;

    /**
     * Đề xuất tuyến xe dựa trên từ khóa địa điểm
     * Ví dụ: search "trạm y tế tân long" -> hiện tuyến 01
     */
    @Transactional(readOnly = true)
    public List<RouteSuggestionDTO> suggestRoutesByLocation(String locationKeyword) {
        if (locationKeyword == null || locationKeyword.trim().isEmpty()) {
            return new ArrayList<>();
        }

        // Tìm các tuyến xe dựa trên địa điểm
        List<BusRoute> matchingRoutes = busLocationRepository.findBusRoutesByLocationName(locationKeyword.trim());

        // Chuyển đổi thành DTO
        return matchingRoutes.stream()
                .map(this::buildRouteSuggestion)
                .collect(Collectors.toList());
    }

    /**
     * Import hàng loạt địa điểm cho một tuyến xe
     */
    @Transactional
    public List<BusLocationDTO> importLocationsForRoute(String routeCode, List<String> locationNames) {
        Optional<BusRoute> routeOpt = busRouteRepository.findByRouteCode(routeCode);
        if (routeOpt.isEmpty()) {
            throw new IllegalArgumentException("Tuyến xe không tồn tại với mã: " + routeCode);
        }

        BusRoute route = routeOpt.get();
        List<BusLocation> locations = new ArrayList<>();

        for (String locationName : locationNames) {
            if (locationName != null && !locationName.trim().isEmpty()) {
                BusLocation location = BusLocation.builder()
                        .locationName(locationName.trim())
                        .routeCode(routeCode)
                        .busRoute(route)
                        .build();
                locations.add(location);
            }
        }

        List<BusLocation> saved = busLocationRepository.saveAll(locations);
        return saved.stream()
                .map(BusLocationDTO::fromEntity)
                .collect(Collectors.toList());
    }

    /**
     * Tạo template import điểm dừng - trả về file Excel
     */
    @Transactional(readOnly = true)
    public byte[] generateImportTemplate() {
        try (Workbook workbook = new XSSFWorkbook()) {
            Sheet sheet = workbook.createSheet("Mẫu Import Điểm Dừng");

            // Create header row
            Row headerRow = sheet.createRow(0);
            String[] headers = { "Tên điểm dừng", "Mã tuyến xe", "Tên tuyến xe" };

            CellStyle headerStyle = workbook.createCellStyle();
            Font headerFont = workbook.createFont();
            headerFont.setBold(true);
            headerStyle.setFont(headerFont);

            for (int i = 0; i < headers.length; i++) {
                Cell cell = headerRow.createCell(i);
                cell.setCellValue(headers[i]);
                cell.setCellStyle(headerStyle);
                sheet.setColumnWidth(i, 6000);
            }

            // Add example rows
            Row example1 = sheet.createRow(1);
            String[] exampleData1 = { "Trạm Y tế Tân Long", "01", "Bến xe Miền Đông - Suối Tiên" };
            for (int i = 0; i < exampleData1.length; i++) {
                example1.createCell(i).setCellValue(exampleData1[i]);
            }

            Row example2 = sheet.createRow(2);
            String[] exampleData2 = { "Chợ Bình Triệu", "01", "Bến xe Miền Đông - Suối Tiên" };
            for (int i = 0; i < exampleData2.length; i++) {
                example2.createCell(i).setCellValue(exampleData2[i]);
            }

            Row example3 = sheet.createRow(3);
            String[] exampleData3 = { "Siêu thị Co.opmart", "02", "Bến Thành - Chợ Lớn" };
            for (int i = 0; i < exampleData3.length; i++) {
                example3.createCell(i).setCellValue(exampleData3[i]);
            }

            // Add instructions
            Row noteRow1 = sheet.createRow(5);
            noteRow1.createCell(0).setCellValue("Hướng dẫn:");

            Row noteRow2 = sheet.createRow(6);
            noteRow2.createCell(0).setCellValue("• Tên điểm dừng: Bắt buộc - Tên của điểm dừng xe buýt");

            Row noteRow3 = sheet.createRow(7);
            noteRow3.createCell(0).setCellValue("• Mã tuyến xe: Bắt buộc - Mã tuyến xe (VD: 01, 02, 03...)");

            Row noteRow4 = sheet.createRow(8);
            noteRow4.createCell(0).setCellValue("• Tên tuyến xe: Không bắt buộc - Hệ thống tự động lấy từ mã tuyến");

            Row noteRow5 = sheet.createRow(9);
            noteRow5.createCell(0).setCellValue("• Xóa các dòng ví dụ và hướng dẫn này trước khi import");

            Row noteRow6 = sheet.createRow(10);
            noteRow6.createCell(0).setCellValue("• Bắt đầu nhập dữ liệu từ hàng 2 trở đi");

            ByteArrayOutputStream outputStream = new ByteArrayOutputStream();
            workbook.write(outputStream);
            return outputStream.toByteArray();

        } catch (IOException e) {
            log.error("Failed to generate bus location import template", e);
            throw new CustomException(ErrorCode.INTERNAL_ERROR);
        }
    }

    // Helper method
    private RouteSuggestionDTO buildRouteSuggestion(BusRoute route) {
        return RouteSuggestionDTO.builder()
                .routeId(route.getId())
                .routeCode(route.getRouteCode())
                .routeName(route.getRouteName())
                .displayText(String.format("TUYẾN XE BUS SỐ %s (%s) Tổng đài liên hệ: 1900 0385",
                                         route.getRouteCode(), route.getRouteName().toUpperCase()))
                .routeDescription(buildRouteDescription(route))
                .startPoint(route.getStartPoint())
                .endPoint(route.getEndPoint())
                .operatingHours(route.getOperatingHours())
                .dailyTrips(route.getDailyTrips())
                .distance(route.getDistance())
                .journeyDescription(route.getJourneyDescription())
                .build();
    }

    private String buildRouteDescription(BusRoute route) {
        StringBuilder desc = new StringBuilder();
        desc.append("- Mã số tuyến: ").append(route.getRouteCode()).append("\n");
        desc.append("- Tên tuyến: ").append(route.getRouteName()).append("\n");
        desc.append("- Điểm Đầu- Cuối: ").append(route.getStartPoint()).append("- ").append(route.getEndPoint()).append("\n");

        if (route.getDistance() != null) {
            desc.append("- Cự ly tuyến: ").append(route.getDistance()).append(" km\n");
        }

        if (route.getJourneyDescription() != null) {
            desc.append("- Hành trình chạy xe: ").append(route.getJourneyDescription()).append("\n");
        }

        if (route.getDailyTrips() != null) {
            desc.append("- Tổng số lượt/ngày: ").append(route.getDailyTrips()).append(" lượt/ngày\n");
        }

        if (route.getOperatingHours() != null) {
            desc.append("- Thời gian hoạt động: ").append(route.getOperatingHours()).append("\n");
        }

        if (route.getTripDurationMinutes() != null) {
            desc.append("- Thời gian thực hiện một hành trình xe chạy: ").append(route.getTripDurationMinutes()).append(" phút");
        }

        return desc.toString();
    }

    /**
     * Lấy tất cả điểm dừng xe buýt
     */
    @Transactional(readOnly = true)
    public List<BusLocationDTO> getAllLocations() {
        return busLocationRepository.findAll().stream()
                .map(BusLocationDTO::fromEntity)
                .collect(Collectors.toList());
    }

    /**
     * Lấy điểm dừng theo mã tuyến xe
     */
    @Transactional(readOnly = true)
    public List<BusLocationDTO> getLocationsByRouteCode(String routeCode) {
        return busLocationRepository.findByRouteCode(routeCode).stream()
                .map(BusLocationDTO::fromEntity)
                .collect(Collectors.toList());
    }

    /**
     * Lấy thông tin điểm dừng xe buýt theo ID
     */
    @Transactional(readOnly = true)
    public BusLocationDTO getLocationById(String id) {
        try {
            Long locationId = Long.parseLong(id);
            Optional<BusLocation> locationOpt = busLocationRepository.findById(locationId);
            return locationOpt.map(BusLocationDTO::fromEntity).orElse(null);
        } catch (NumberFormatException e) {
            log.error("Invalid ID format: {}", id);
            return null;
        }
    }

    /**
     * Thêm mới một điểm dừng xe buýt
     */
    @Transactional
    public BusLocationDTO createLocation(BusLocationDTO busLocationDTO) {
        // Kiểm tra tuyến xe có tồn tại
        Optional<BusRoute> routeOpt = busRouteRepository.findByRouteCode(busLocationDTO.getRouteCode());
        if (routeOpt.isEmpty()) {
            throw new IllegalArgumentException("Tuyến xe không tồn tại với mã: " + busLocationDTO.getRouteCode());
        }

        BusRoute route = routeOpt.get();

        // Tạo entity mới
        BusLocation location = BusLocation.builder()
                .locationName(busLocationDTO.getLocationName())
                .routeCode(busLocationDTO.getRouteCode())
                .busRoute(route)
                .build();

        BusLocation savedLocation = busLocationRepository.save(location);
        return BusLocationDTO.fromEntity(savedLocation);
    }

    /**
     * Cập nhật thông tin một điểm dừng xe buýt
     */
    @Transactional
    public BusLocationDTO updateLocation(String id, BusLocationDTO busLocationDTO) {
        try {
            Long locationId = Long.parseLong(id);
            Optional<BusLocation> locationOpt = busLocationRepository.findById(locationId);

            if (locationOpt.isEmpty()) {
                return null;
            }

            BusLocation location = locationOpt.get();

            // Cập nhật thông tin
            if (busLocationDTO.getLocationName() != null) {
                location.setLocationName(busLocationDTO.getLocationName());
            }

            if (busLocationDTO.getRouteCode() != null && !busLocationDTO.getRouteCode().equals(location.getRouteCode())) {
                // Kiểm tra tuyến xe mới có tồn tại
                Optional<BusRoute> routeOpt = busRouteRepository.findByRouteCode(busLocationDTO.getRouteCode());
                if (routeOpt.isEmpty()) {
                    throw new IllegalArgumentException("Tuyến xe không tồn tại với mã: " + busLocationDTO.getRouteCode());
                }
                location.setRouteCode(busLocationDTO.getRouteCode());
            }

            BusLocation updatedLocation = busLocationRepository.save(location);
            return BusLocationDTO.fromEntity(updatedLocation);
        } catch (NumberFormatException e) {
            log.error("Invalid ID format: {}", id);
            return null;
        }
    }

    /**
     * Xóa một điểm dừng xe buýt
     */
    @Transactional
    public boolean deleteLocation(String id) {
        try {
            Long locationId = Long.parseLong(id);
            Optional<BusLocation> locationOpt = busLocationRepository.findById(locationId);

            if (locationOpt.isEmpty()) {
                return false;
            }

            busLocationRepository.deleteById(locationId);
            return true;
        } catch (NumberFormatException e) {
            log.error("Invalid ID format: {}", id);
            return false;
        }
    }

    /**
     * Tìm kiếm điểm dừng xe buýt theo từ khóa
     */
    @Transactional(readOnly = true)
    public List<BusLocationDTO> searchLocationsByKeyword(String keyword) {
        if (keyword == null || keyword.trim().isEmpty()) {
            return new ArrayList<>();
        }

        // Lấy tất cả và filter theo keyword
        return busLocationRepository.findAll().stream()
                .filter(location -> location.getLocationName().toLowerCase().contains(keyword.toLowerCase()))
                .map(BusLocationDTO::fromEntity)
                .collect(Collectors.toList());
    }

    /**
     * Xuất danh sách điểm dừng xe buýt ra file Excel
     */
    @Transactional(readOnly = true)
    public byte[] exportLocations() {
        List<BusLocation> locations = busLocationRepository.findAll();

        try (Workbook workbook = new XSSFWorkbook()) {
            Sheet sheet = workbook.createSheet("Danh Sách Điểm Dừng");

            // Create header row
            Row headerRow = sheet.createRow(0);
            String[] headers = { "ID", "Tên điểm dừng", "Mã tuyến xe", "Tên tuyến xe" };

            CellStyle headerStyle = workbook.createCellStyle();
            Font headerFont = workbook.createFont();
            headerFont.setBold(true);
            headerStyle.setFont(headerFont);
            headerStyle.setFillForegroundColor(IndexedColors.GREY_25_PERCENT.getIndex());
            headerStyle.setFillPattern(FillPatternType.SOLID_FOREGROUND);

            for (int i = 0; i < headers.length; i++) {
                Cell cell = headerRow.createCell(i);
                cell.setCellValue(headers[i]);
                cell.setCellStyle(headerStyle);
                sheet.setColumnWidth(i, 6000);
            }

            // Add data rows
            int rowNum = 1;
            for (BusLocation location : locations) {
                Row row = sheet.createRow(rowNum++);
                row.createCell(0).setCellValue(location.getId());
                row.createCell(1).setCellValue(location.getLocationName());
                row.createCell(2).setCellValue(location.getRouteCode());
                row.createCell(3).setCellValue(location.getBusRoute() != null ?
                    location.getBusRoute().getRouteName() : "");
            }

            ByteArrayOutputStream outputStream = new ByteArrayOutputStream();
            workbook.write(outputStream);
            return outputStream.toByteArray();

        } catch (IOException e) {
            log.error("Failed to export bus locations", e);
            throw new CustomException(ErrorCode.INTERNAL_ERROR);
        }
    }
}
