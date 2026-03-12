package vn.dktn.vts.controller;

import io.swagger.v3.oas.annotations.Operation;
import io.swagger.v3.oas.annotations.Parameter;
import io.swagger.v3.oas.annotations.security.SecurityRequirement;
import io.swagger.v3.oas.annotations.tags.Tag;
import jakarta.validation.Valid;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.security.access.prepost.PreAuthorize;
import org.springframework.web.bind.annotation.*;
import vn.dktn.vts.dto.ApiResponse;
import vn.dktn.vts.dto.taxicompany.TaxiCompanyRequest;
import vn.dktn.vts.dto.taxicompany.TaxiCompanyResponse;
import vn.dktn.vts.service.TaxiCompanyService;

import java.util.List;

@Tag(name = "Taxi Company", description = "Quản lý công ty taxi")
@RestController
@RequestMapping("/api/taxi-companies")
public class TaxiCompanyController {

    private final TaxiCompanyService taxiCompanyService;

    @Autowired
    public TaxiCompanyController(TaxiCompanyService taxiCompanyService) {
        this.taxiCompanyService = taxiCompanyService;
    }

    @Operation(summary = "Lấy danh sách công ty taxi", description = "Lấy danh sách tất cả công ty taxi với bộ lọc tùy chọn")
    @GetMapping
    public ResponseEntity<ApiResponse<List<TaxiCompanyResponse>>> getAllTaxiCompanies(
            @Parameter(description = "Tên công ty taxi") @RequestParam(required = false) String name,
            @Parameter(description = "Số lượng xe tối thiểu") @RequestParam(required = false) Integer minFleetSize,
            @Parameter(description = "Số lượng xe tối đa") @RequestParam(required = false) Integer maxFleetSize) {

        List<TaxiCompanyResponse> companies;

        // Check if any search parameters are provided
        if (name != null || minFleetSize != null || maxFleetSize != null) {
            companies = taxiCompanyService.searchTaxiCompanies(name, minFleetSize, maxFleetSize);
        } else {
            companies = taxiCompanyService.getAllTaxiCompanies();
        }

        return ResponseEntity.ok(ApiResponse.success(companies, "Taxi companies retrieved successfully"));
    }

    @Operation(summary = "Lấy thông tin công ty taxi theo ID", description = "Lấy thông tin chi tiết của một công ty taxi dựa trên ID")
    @GetMapping("/{id}")
    public ResponseEntity<ApiResponse<TaxiCompanyResponse>> getTaxiCompanyById(@PathVariable Long id) {
        TaxiCompanyResponse company = taxiCompanyService.getTaxiCompanyById(id);
        return ResponseEntity.ok(ApiResponse.success(company, "Taxi company retrieved successfully"));
    }

    @Operation(summary = "Tạo mới công ty taxi", description = "Thêm một công ty taxi mới vào hệ thống")
    @PostMapping
    @PreAuthorize("hasRole('ADMIN') or hasRole('MODERATOR')")
    public ResponseEntity<ApiResponse<TaxiCompanyResponse>> createTaxiCompany(
            @Valid @RequestBody TaxiCompanyRequest request) {
        TaxiCompanyResponse createdCompany = taxiCompanyService.createTaxiCompany(request);
        return new ResponseEntity<>(
                ApiResponse.created(createdCompany, "Taxi company created successfully"),
                HttpStatus.CREATED);
    }

    @Operation(summary = "Cập nhật thông tin công ty taxi", description = "Cập nhật thông tin của một công ty taxi hiện có")
    @PutMapping("/{id}")
    @PreAuthorize("hasRole('ADMIN') or hasRole('MODERATOR')")
    public ResponseEntity<ApiResponse<TaxiCompanyResponse>> updateTaxiCompany(
            @PathVariable Long id,
            @Valid @RequestBody TaxiCompanyRequest request) {
        TaxiCompanyResponse updatedCompany = taxiCompanyService.updateTaxiCompany(id, request);
        return ResponseEntity.ok(ApiResponse.success(updatedCompany, "Taxi company updated successfully"));
    }

    @Operation(summary = "Xóa công ty taxi", description = "Xóa một công ty taxi khỏi hệ thống")
    @DeleteMapping("/{id}")
    @PreAuthorize("hasRole('ADMIN') or hasRole('MODERATOR')")
    public ResponseEntity<ApiResponse<Void>> deleteTaxiCompany(@PathVariable Long id) {
        taxiCompanyService.deleteTaxiCompany(id);
        return ResponseEntity.ok(ApiResponse.success(null, "Taxi company deleted successfully"));
    }
}
