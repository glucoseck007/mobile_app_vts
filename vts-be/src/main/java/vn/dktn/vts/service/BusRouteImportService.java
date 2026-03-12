package vn.dktn.vts.service;

import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.apache.poi.ss.usermodel.*;
import org.apache.poi.xssf.usermodel.XSSFWorkbook;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.web.multipart.MultipartFile;
import vn.dktn.vts.dto.busroute.BusRouteImportResponse;
import vn.dktn.vts.entity.BusLocation;
import vn.dktn.vts.entity.BusRoute;
import vn.dktn.vts.entity.RouteStop;
import vn.dktn.vts.exception.CustomException;
import vn.dktn.vts.exception.ErrorCode;
import vn.dktn.vts.repository.BusLocationRepository;
import vn.dktn.vts.repository.BusRouteRepository;
import vn.dktn.vts.repository.RouteStopRepository;

import java.io.ByteArrayOutputStream;
import java.io.IOException;
import java.util.ArrayList;
import java.util.Optional;

/**
 * Service để quản lý import các điểm của tuyến bus
 */
@Slf4j
@Service
@RequiredArgsConstructor
public class BusRouteImportService {

    private final BusRouteRepository busRouteRepository;
    private final RouteStopRepository routeStopRepository;
    private final BusLocationRepository busLocationRepository;

    /**
     * Import các điểm của tuyến bus từ file Excel
     * Format Excel: Mã tuyến | Tên điểm dừng | Thứ tự | Loại điểm | Mô tả
     */
    @Transactional
    public BusRouteImportResponse importBusRouteStops(MultipartFile file) {
        BusRouteImportResponse response = BusRouteImportResponse.builder()
                .totalRows(0)
                .successCount(0)
                .failureCount(0)
                .errors(new ArrayList<>())
                .build();

        try (Workbook workbook = WorkbookFactory.create(file.getInputStream())) {
            Sheet sheet = workbook.getSheetAt(0);
            int rowCount = 0;

            for (Row row : sheet) {
                // Bỏ qua header row và các row hướng dẫn
                if (row.getRowNum() <= 2) continue;

                rowCount++;
                try {
                    processBusStopRow(row);
                    response.setSuccessCount(response.getSuccessCount() + 1);
                } catch (Exception e) {
                    response.setFailureCount(response.getFailureCount() + 1);
                    response.getErrors().add(BusRouteImportResponse.ImportError.builder()
                            .rowNumber(row.getRowNum() + 1)
                            .routeCode(getCellValueAsString(row.getCell(0)))
                            .stopName(getCellValueAsString(row.getCell(1)))
                            .errorMessage(e.getMessage())
                            .build());
                    log.warn("Failed to import bus stop row {}: {}", row.getRowNum() + 1, e.getMessage());
                }
            }

            response.setTotalRows(rowCount);
            log.info("Bus route import completed: {} total, {} success, {} failed",
                    rowCount, response.getSuccessCount(), response.getFailureCount());

        } catch (IOException e) {
            log.error("Failed to parse Excel file", e);
            throw new CustomException(ErrorCode.EXCEL_PARSE_ERROR);
        }

        return response;
    }

    /**
     * Xử lý một dòng dữ liệu từ Excel
     */
    private void processBusStopRow(Row row) {
        String routeCode = getCellValueAsString(row.getCell(0));
        String stopName = getCellValueAsString(row.getCell(1));
        Integer stopOrder = getCellValueAsInteger(row.getCell(2));
        String stopType = getCellValueAsString(row.getCell(3)); // "STOP" hoặc "LOCATION"
        String description = getCellValueAsString(row.getCell(4));

        // Validate required fields
        if (routeCode == null || routeCode.isBlank()) {
            throw new RuntimeException("Mã tuyến xe là bắt buộc");
        }
        if (stopName == null || stopName.isBlank()) {
            throw new RuntimeException("Tên điểm dừng là bắt buộc");
        }

        // Tìm BusRoute theo routeCode
        Optional<BusRoute> busRouteOpt = busRouteRepository.findByRouteCode(routeCode);
        if (busRouteOpt.isEmpty()) {
            throw new RuntimeException("Không tìm thấy tuyến xe với mã: " + routeCode);
        }

        BusRoute busRoute = busRouteOpt.get();

        // Xử lý theo loại điểm
        if ("STOP".equalsIgnoreCase(stopType) || stopType == null || stopType.isBlank()) {
            // Tạo RouteStop (điểm dừng chính thức)
            createOrUpdateRouteStop(busRoute, stopName, stopOrder, description, true);
        } else if ("LOCATION".equalsIgnoreCase(stopType)) {
            // Tạo BusLocation (địa điểm tham khảo)
            createOrUpdateBusLocation(stopName, routeCode);
        } else if ("PASS".equalsIgnoreCase(stopType)) {
            // Tạo RouteStop (điểm đi qua, không phải điểm dừng chính thức)
            createOrUpdateRouteStop(busRoute, stopName, stopOrder, description, false);
        } else {
            throw new RuntimeException("Loại điểm không hợp lệ: " + stopType + ". Chỉ chấp nhận: STOP, LOCATION, PASS");
        }

        log.info("Processed {} for route {}: {}", stopType, routeCode, stopName);
    }

    /**
     * Tạo hoặc cập nhật RouteStop
     */
    private void createOrUpdateRouteStop(BusRoute busRoute, String stopName, Integer stopOrder,
                                       String description, boolean isOfficialStop) {
        // Kiểm tra xem đã tồn tại chưa
        Optional<RouteStop> existing = routeStopRepository
                .findByBusRouteAndStopNameAndStopOrder(busRoute, stopName, stopOrder);

        RouteStop routeStop;
        if (existing.isPresent()) {
            // Cập nhật existing
            routeStop = existing.get();
            routeStop.setDescription(description);
            routeStop.setIsOfficialStop(isOfficialStop);
            routeStop.setIsActive(true);
        } else {
            // Tạo mới
            routeStop = RouteStop.builder()
                    .busRoute(busRoute)
                    .stopName(stopName)
                    .stopOrder(stopOrder != null ? stopOrder : 1)
                    .description(description)
                    .isOfficialStop(isOfficialStop)
                    .isActive(true)
                    .build();
        }

        routeStopRepository.save(routeStop);
    }

    /**
     * Tạo hoặc cập nhật BusLocation
     */
    private void createOrUpdateBusLocation(String locationName, String routeCode) {
        // Kiểm tra xem đã tồn tại chưa
        Optional<BusLocation> existing = busLocationRepository
                .findByRouteCodeAndLocationName(routeCode, locationName);

        if (existing.isEmpty()) {
            // Tạo mới
            BusLocation busLocation = BusLocation.builder()
                    .routeCode(routeCode)
                    .locationName(locationName)
                    .build();

            busLocationRepository.save(busLocation);
        }
        // Nếu đã tồn tại thì không cần làm gì
    }

    /**
     * Tạo template Excel cho import
     */
    public byte[] generateBusRouteImportTemplate() {
        try (Workbook workbook = new XSSFWorkbook()) {
            Sheet sheet = workbook.createSheet("Mẫu Import Điểm Tuyến Bus");

            // Create header row
            Row headerRow = sheet.createRow(0);
            String[] headers = {
                "Mã tuyến xe", "Tên điểm dừng/địa điểm", "Thứ tự", "Loại điểm", "Mô tả"
            };

            CellStyle headerStyle = workbook.createCellStyle();
            Font headerFont = workbook.createFont();
            headerFont.setBold(true);
            headerStyle.setFont(headerFont);

            for (int i = 0; i < headers.length; i++) {
                Cell cell = headerRow.createCell(i);
                cell.setCellValue(headers[i]);
                cell.setCellStyle(headerStyle);
                sheet.setColumnWidth(i, 5000);
            }

            // Add example rows
            Row example1 = sheet.createRow(1);
            String[] exampleData1 = { "01", "Bến xe Tân Long", "1", "STOP", "Điểm dừng chính thức" };
            for (int i = 0; i < exampleData1.length; i++) {
                example1.createCell(i).setCellValue(exampleData1[i]);
            }

            Row example2 = sheet.createRow(2);
            String[] exampleData2 = { "01", "Khách sạn Mimosa", "2", "LOCATION", "Địa điểm tham khảo" };
            for (int i = 0; i < exampleData2.length; i++) {
                example2.createCell(i).setCellValue(exampleData2[i]);
            }

            // Add instructions
            Row noteRow1 = sheet.createRow(4);
            noteRow1.createCell(0).setCellValue("Hướng dẫn:");

            Row noteRow2 = sheet.createRow(5);
            noteRow2.createCell(0).setCellValue("• Mã tuyến xe: Bắt buộc (VD: 01, 02, 03...)");

            Row noteRow3 = sheet.createRow(6);
            noteRow3.createCell(0).setCellValue("• Tên điểm dừng/địa điểm: Bắt buộc");

            Row noteRow4 = sheet.createRow(7);
            noteRow4.createCell(0).setCellValue("• Thứ tự: Số thứ tự của điểm dừng trong hành trình (1, 2, 3...)");

            Row noteRow5 = sheet.createRow(8);
            noteRow5.createCell(0).setCellValue("• Loại điểm: STOP (điểm dừng chính thức), LOCATION (địa điểm tham khảo), PASS (điểm đi qua)");

            Row noteRow6 = sheet.createRow(9);
            noteRow6.createCell(0).setCellValue("• Mô tả: Thông tin bổ sung về điểm dừng (không bắt buộc)");

            ByteArrayOutputStream outputStream = new ByteArrayOutputStream();
            workbook.write(outputStream);
            return outputStream.toByteArray();

        } catch (IOException e) {
            log.error("Failed to generate bus route import template", e);
            throw new CustomException(ErrorCode.INTERNAL_ERROR);
        }
    }

    // Helper methods
    private String getCellValueAsString(Cell cell) {
        if (cell == null) return null;

        return switch (cell.getCellType()) {
            case STRING -> cell.getStringCellValue().trim();
            case NUMERIC -> String.valueOf((long) cell.getNumericCellValue());
            case BOOLEAN -> String.valueOf(cell.getBooleanCellValue());
            default -> null;
        };
    }

    private Integer getCellValueAsInteger(Cell cell) {
        if (cell == null) return null;

        return switch (cell.getCellType()) {
            case NUMERIC -> (int) cell.getNumericCellValue();
            case STRING -> {
                try {
                    yield Integer.parseInt(cell.getStringCellValue().trim());
                } catch (NumberFormatException e) {
                    yield null;
                }
            }
            default -> null;
        };
    }
}
