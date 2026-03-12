package vn.dktn.vts.controller;

import io.swagger.v3.oas.annotations.Operation;
import io.swagger.v3.oas.annotations.Parameter;
import io.swagger.v3.oas.annotations.media.Content;
import io.swagger.v3.oas.annotations.media.Schema;
import io.swagger.v3.oas.annotations.responses.ApiResponses;
import io.swagger.v3.oas.annotations.security.SecurityRequirement;
import io.swagger.v3.oas.annotations.tags.Tag;
import jakarta.validation.Valid;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.PageRequest;
import org.springframework.data.domain.Pageable;
import org.springframework.format.annotation.DateTimeFormat;
import org.springframework.http.ResponseEntity;
import org.springframework.security.access.prepost.PreAuthorize;
import org.springframework.web.bind.annotation.*;
import vn.dktn.vts.dto.ApiResponse;
import vn.dktn.vts.dto.vehicleregistrationplan.BulkVehicleRegistrationPlanCreateRequest;
import vn.dktn.vts.dto.vehicleregistrationplan.BulkVehicleRegistrationPlanCreateResponse;
import vn.dktn.vts.dto.vehicleregistrationplan.VehicleRegistrationPlanCreateRequest;
import vn.dktn.vts.dto.vehicleregistrationplan.VehicleRegistrationPlanModeratorRequest;
import vn.dktn.vts.dto.vehicleregistrationplan.VehicleRegistrationPlanResponse;
import vn.dktn.vts.dto.vehicleregistrationplan.VehicleRegistrationPlanStatisticsResponse;

import vn.dktn.vts.enums.VehicleRegistrationPlanStatus;
import vn.dktn.vts.service.VehicleRegistrationPlanService;

import java.time.LocalDate;
import java.util.List;

@Tag(name = "Vehicle Registration Plan", description = """
                API quản lý kế hoạch đăng kiểm xe. Tất cả các endpoint đều yêu cầu xác thực JWT Bearer token.

                **Các vai trò hỗ trợ:**
                - **ROLE_USER**: Người dùng tạo và xem kế hoạch của mình
                - **ROLE_ENTERPRISE_USER**: Người dùng doanh nghiệp (tính năng tương lai)
                - **ROLE_REGISTRATION_STAFF**: Nhân viên trung tâm đăng kiểm - chỉ quản lý kế hoạch của trung tâm được gán
                - **ROLE_MODERATOR**: Điều phối viên - duyệt tất cả kế hoạch
                - **ROLE_ADMIN**: Quản trị viên - toàn quyền

                **Quy trình:**
                1. Người dùng tạo kế hoạch (POST /api/registration-plans) → status=PENDING
                2. Nhân viên/Moderator duyệt (PUT /api/registration-plans/.../moderate) → status=ACCEPTED/REJECTED
                3. Người dùng tạo đăng kiểm với planId → status=COMPLETED
                """)
@RestController
@RequestMapping("/api/registration-plans")
@SecurityRequirement(name = "Bearer Authentication")
public class VehicleRegistrationPlanController {

        @Autowired
        private VehicleRegistrationPlanService planService;

        // =============================================
        // USER ENDPOINTS
        // =============================================

        @Operation(summary = "Tạo kế hoạch đăng kiểm", description = """
                        **Yêu cầu xác thực**: Bearer JWT Token (ROLE_USER, ROLE_ENTERPRISE_USER, ROLE_REGISTRATION_STAFF, ROLE_MODERATOR, ROLE_ADMIN)

                        Người dùng tạo kế hoạch đăng kiểm cho xe của mình. Chỉ có thể tạo kế hoạch cho xe mà người dùng sở hữu.

                        **Giới hạn Premium**:
                        - Người dùng miễn phí: chỉ tạo được kế hoạch cho xe đầu tiên
                        - Người dùng premium: không giới hạn

                        **Lưu ý quan trọng**: Bắt buộc phải chọn trung tâm đăng kiểm (centerId).
                        Kế hoạch sẽ được nhân viên của trung tâm đó duyệt.
                        Kế hoạch mới tạo sẽ có trạng thái PENDING và chờ duyệt.
                        """)
        @ApiResponses(value = {
                        @io.swagger.v3.oas.annotations.responses.ApiResponse(responseCode = "200", description = "Tạo kế hoạch thành công"),
                        @io.swagger.v3.oas.annotations.responses.ApiResponse(responseCode = "400", description = "Dữ liệu đầu vào không hợp lệ hoặc thiếu centerId"),
                        @io.swagger.v3.oas.annotations.responses.ApiResponse(responseCode = "401", description = "Chưa xác thực - Token không hợp lệ hoặc hết hạn"),
                        @io.swagger.v3.oas.annotations.responses.ApiResponse(responseCode = "403", description = "Xe chỉ dành cho người dùng premium (VEHICLE_NOT_ACCESSIBLE)"),
                        @io.swagger.v3.oas.annotations.responses.ApiResponse(responseCode = "404", description = "Không tìm thấy xe, trung tâm hoặc xe không thuộc quyền sở hữu của người dùng")
        })
        @PostMapping
        public ResponseEntity<ApiResponse<VehicleRegistrationPlanResponse>> createPlan(
                        @Valid @RequestBody VehicleRegistrationPlanCreateRequest request) {
                VehicleRegistrationPlanResponse response = planService.createPlan(request);
                return ResponseEntity.ok(ApiResponse.created(response, "Tạo kế hoạch đăng kiểm thành công"));
        }

        @Operation(summary = "Tạo kế hoạch đăng kiểm hàng loạt", description = """
                        **Yêu cầu xác thực**: Bearer JWT Token (ROLE_ENTERPRISE_USER, ROLE_ADMIN)

                        Người dùng doanh nghiệp tạo kế hoạch đăng kiểm cho nhiều xe cùng lúc.

                        **Đặc điểm:**
                        - Tạo kế hoạch cho nhiều xe với cùng ngày dự kiến và trung tâm đăng kiểm
                        - Hỗ trợ tạo kế hoạch cho xe mà user sở hữu (user_id) hoặc là enterprise owner (enterprise_owner_id)
                        - Người dùng doanh nghiệp không bị giới hạn premium
                        - Tất cả kế hoạch mới tạo sẽ có trạng thái PENDING

                        **Response bao gồm:**
                        - Danh sách kế hoạch tạo thành công
                        - Danh sách xe tạo thất bại kèm lý do
                        - Thống kê tổng số xe xử lý, thành công, thất bại

                        **Lưu ý**:
                        - Nếu một số xe không thể tạo kế hoạch (không tồn tại, không thuộc quyền sở hữu),
                          hệ thống vẫn tiếp tục tạo cho các xe còn lại
                        - API trả về HTTP 200 kể cả khi có xe thất bại, kiểm tra response để biết chi tiết
                        """)
        @ApiResponses(value = {
                        @io.swagger.v3.oas.annotations.responses.ApiResponse(responseCode = "200", description = "Xử lý thành công (kiểm tra response để biết số lượng thành công/thất bại)"),
                        @io.swagger.v3.oas.annotations.responses.ApiResponse(responseCode = "400", description = "Dữ liệu đầu vào không hợp lệ hoặc danh sách xe trống"),
                        @io.swagger.v3.oas.annotations.responses.ApiResponse(responseCode = "401", description = "Chưa xác thực - Token không hợp lệ hoặc hết hạn"),
                        @io.swagger.v3.oas.annotations.responses.ApiResponse(responseCode = "404", description = "Không tìm thấy trung tâm đăng kiểm")
        })
        @PostMapping("/bulk")
        @PreAuthorize("hasRole('ENTERPRISE_USER') or hasRole('ADMIN') or hasRole('USER')")
        public ResponseEntity<ApiResponse<BulkVehicleRegistrationPlanCreateResponse>> createBulkPlans(
                        @Valid @RequestBody BulkVehicleRegistrationPlanCreateRequest request) {
                BulkVehicleRegistrationPlanCreateResponse response = planService.createBulkPlans(request);

                String message;
                if (response.getFailedCount() == 0) {
                        message = String.format("Tạo kế hoạch đăng kiểm thành công cho tất cả %d xe",
                                              response.getSuccessCount());
                } else if (response.getSuccessCount() == 0) {
                        message = String.format("Không thể tạo kế hoạch cho tất cả %d xe",
                                              response.getFailedCount());
                } else {
                        message = String.format("Tạo kế hoạch thành công cho %d/%d xe",
                                              response.getSuccessCount(),
                                              response.getTotalProcessed());
                }

                return ResponseEntity.ok(ApiResponse.success(response, message));
        }

        @Operation(summary = "Lấy danh sách kế hoạch của tôi", description = """
                        **Yêu cầu xác thực**: Bearer JWT Token (Tất cả vai trò)

                        Lấy tất cả kế hoạch đăng kiểm của người dùng hiện tại, sắp xếp theo thời gian tạo giảm dần.

                        **Response** bao gồm thông tin cơ bản: ID, biển số xe, ngày dự kiến, trạng thái, ghi chú, thông tin trung tâm.
                        """)
        @ApiResponses(value = {
                        @io.swagger.v3.oas.annotations.responses.ApiResponse(responseCode = "200", description = "Lấy danh sách thành công"),
                        @io.swagger.v3.oas.annotations.responses.ApiResponse(responseCode = "401", description = "Chưa xác thực - Token không hợp lệ hoặc hết hạn")
        })
        @GetMapping
        public ResponseEntity<ApiResponse<List<VehicleRegistrationPlanResponse>>> getMyPlans() {
                List<VehicleRegistrationPlanResponse> plans = planService.getUserPlans();
                return ResponseEntity.ok(ApiResponse.success(plans, "Lấy danh sách kế hoạch thành công"));
        }

        @Operation(summary = "Xem chi tiết kế hoạch của tôi", description = """
                        **Yêu cầu xác thực**: Bearer JWT Token (Tất cả vai trò)

                        Xem chi tiết một kế hoạch đăng kiểm. Người dùng chỉ có thể xem kế hoạch của mình.

                        **Response** bao gồm: thông tin kế hoạch, xe, trung tâm, trạng thái duyệt, ghi chú.
                        """)
        @ApiResponses(value = {
                        @io.swagger.v3.oas.annotations.responses.ApiResponse(responseCode = "200", description = "Lấy thông tin thành công"),
                        @io.swagger.v3.oas.annotations.responses.ApiResponse(responseCode = "401", description = "Chưa xác thực - Token không hợp lệ hoặc hết hạn"),
                        @io.swagger.v3.oas.annotations.responses.ApiResponse(responseCode = "404", description = "Không tìm thấy kế hoạch hoặc kế hoạch không thuộc quyền sở hữu")
        })
        @GetMapping("/{planId}")
        public ResponseEntity<ApiResponse<VehicleRegistrationPlanResponse>> getPlanById(
                        @Parameter(description = "ID của kế hoạch đăng kiểm", example = "1") @PathVariable Long planId) {
                VehicleRegistrationPlanResponse response = planService.getPlanById(planId);
                return ResponseEntity.ok(ApiResponse.success(response, "Lấy thông tin kế hoạch thành công"));
        }

        @Operation(summary = "[Doanh nghiệp] Xem tất cả kế hoạch của xe thuộc doanh nghiệp", description = """
                        **Yêu cầu xác thực**: Bearer JWT Token (ROLE_ENTERPRISE_USER, ROLE_ADMIN)

                        Xem tất cả kế hoạch đăng kiểm của các xe mà user là enterprise owner.

                        **Đặc điểm:**
                        - Chỉ trả về kế hoạch của xe có enterprise_owner_id = current_user.id
                        - Sắp xếp theo thời gian tạo giảm dần
                        - Bao gồm đầy đủ thông tin xe, trung tâm, trạng thái, bảo hiểm, đăng kiểm gần nhất

                        **Use case**:
                        - Doanh nghiệp xem tổng quan các kế hoạch đăng kiểm của toàn bộ đội xe
                        - Quản lý lịch đăng kiểm tập trung cho nhiều xe

                        **Khác với GET /api/registration-plans**:
                        - /api/registration-plans: Chỉ trả về kế hoạch mà user tạo (user_id)
                        - /api/registration-plans/enterprise: Trả về tất cả kế hoạch của xe thuộc doanh nghiệp (enterprise_owner_id)
                        """)
        @ApiResponses(value = {
                        @io.swagger.v3.oas.annotations.responses.ApiResponse(responseCode = "200", description = "Lấy danh sách thành công"),
                        @io.swagger.v3.oas.annotations.responses.ApiResponse(responseCode = "401", description = "Chưa xác thực - Token không hợp lệ hoặc hết hạn"),
                        @io.swagger.v3.oas.annotations.responses.ApiResponse(responseCode = "403", description = "Không có quyền - Chỉ ENTERPRISE_USER hoặc ADMIN được phép")
        })
        @GetMapping("/enterprise")
        @PreAuthorize("hasRole('ENTERPRISE_USER') or hasRole('ADMIN')")
        public ResponseEntity<ApiResponse<List<VehicleRegistrationPlanResponse>>> getEnterpriseOwnedPlans() {
                List<VehicleRegistrationPlanResponse> plans = planService.getEnterpriseOwnedPlans();
                return ResponseEntity.ok(ApiResponse.success(plans, "Lấy danh sách kế hoạch doanh nghiệp thành công"));
        }

        @Operation(summary = "[Doanh nghiệp] Xem tất cả kế hoạch của một xe cụ thể", description = """
                        **Yêu cầu xác thực**: Bearer JWT Token (ROLE_ENTERPRISE_USER, ROLE_ADMIN)

                        Xem chi tiết tất cả kế hoạch đăng kiểm của một xe thuộc doanh nghiệp.

                        **Đặc điểm:**
                        - Chỉ trả về kế hoạch của xe có enterprise_owner_id = current_user.id
                        - Sắp xếp theo thời gian tạo giảm dần
                        - Bao gồm đầy đủ thông tin: xe, trung tâm, trạng thái, người tạo, người duyệt
                        - Hiển thị lịch sử đầy đủ: PENDING, ACCEPTED, REJECTED, COMPLETED, CANCELLED

                        **Use case**:
                        - Xem toàn bộ lịch sử kế hoạch đăng kiểm của một xe cụ thể
                        - Theo dõi timeline từ lúc tạo kế hoạch đến hoàn thành
                        - Kiểm tra kế hoạch đã bị hủy hoặc từ chối

                        **Ví dụ**:
                        GET /api/registration-plans/enterprise/vehicle/1
                        → Trả về tất cả kế hoạch của xe có vehicleId = 1
                        """)
        @ApiResponses(value = {
                        @io.swagger.v3.oas.annotations.responses.ApiResponse(responseCode = "200", description = "Lấy danh sách thành công"),
                        @io.swagger.v3.oas.annotations.responses.ApiResponse(responseCode = "401", description = "Chưa xác thực - Token không hợp lệ hoặc hết hạn"),
                        @io.swagger.v3.oas.annotations.responses.ApiResponse(responseCode = "403", description = "Không có quyền - Chỉ ENTERPRISE_USER hoặc ADMIN được phép"),
                        @io.swagger.v3.oas.annotations.responses.ApiResponse(responseCode = "404", description = "Không tìm thấy xe hoặc xe không thuộc doanh nghiệp")
        })
        @GetMapping("/enterprise/vehicle/{vehicleId}")
        @PreAuthorize("hasRole('ENTERPRISE_USER') or hasRole('ADMIN')")
        public ResponseEntity<ApiResponse<List<VehicleRegistrationPlanResponse>>> getEnterpriseVehiclePlans(
                        @Parameter(description = "ID của xe cần xem kế hoạch", example = "1") @PathVariable Long vehicleId) {
                List<VehicleRegistrationPlanResponse> plans = planService.getEnterpriseVehiclePlans(vehicleId);
                return ResponseEntity.ok(ApiResponse.success(plans, "Lấy danh sách kế hoạch của xe thành công"));
        }

        @Operation(summary = "[Doanh nghiệp] Tìm kiếm và lọc kế hoạch của doanh nghiệp", description = """
                        **Yêu cầu xác thực**: Bearer JWT Token (ROLE_ENTERPRISE_USER, ROLE_ADMIN)

                        Doanh nghiệp tìm kiếm và lọc các kế hoạch đăng kiểm của các xe thuộc doanh nghiệp.

                        **Các bộ lọc:**
                        | Tham số | Mô tả | Ví dụ |
                        |---------|-------|-------|
                        | status | Lọc theo trạng thái | ACCEPTED, REJECTED, COMPLETED |
                        | pendingOnly | Chỉ lấy kế hoạch chờ duyệt | true/false |
                        | plateNumber | Tìm theo biển số (partial match) | 30A |
                        | fromDate/toDate | Khoảng ngày dự kiến | 2026-01-01 |

                        **Phân trang**: Hỗ trợ tham số page và size.

                        **Đặc điểm:**
                        - Chỉ trả về kế hoạch của xe có enterprise_owner_id = current_user.id
                        - Sắp xếp theo thời gian tạo giảm dần
                        - Hỗ trợ tìm kiếm theo biển số (partial match, không phân biệt chữ hoa/thường)
                        - Hỗ trợ lọc theo khoảng thời gian kế hoạch

                        **Use case**:
                        - Doanh nghiệp tìm kiếm kế hoạch theo biển số xe
                        - Lọc kế hoạch theo trạng thái để xem những xe nào đã/chưa được duyệt
                        - Xem kế hoạch trong khoảng thời gian cụ thể
                        - Quản lý và theo dõi tiến độ đăng kiểm của toàn bộ đội xe
                        """)
        @ApiResponses(value = {
                        @io.swagger.v3.oas.annotations.responses.ApiResponse(responseCode = "200", description = "Tìm kiếm thành công"),
                        @io.swagger.v3.oas.annotations.responses.ApiResponse(responseCode = "401", description = "Chưa xác thực - Token không hợp lệ hoặc hết hạn"),
                        @io.swagger.v3.oas.annotations.responses.ApiResponse(responseCode = "403", description = "Không có quyền - Chỉ ENTERPRISE_USER hoặc ADMIN được phép")
        })
        @GetMapping("/enterprise/search")
        @PreAuthorize("hasRole('ENTERPRISE_USER') or hasRole('ADMIN')")
        public ResponseEntity<ApiResponse<List<VehicleRegistrationPlanResponse>>> searchEnterpriseOwnedPlans(
                        @Parameter(description = "Lọc theo trạng thái: ACCEPTED, REJECTED, COMPLETED") @RequestParam(required = false) VehicleRegistrationPlanStatus status,
                        @Parameter(description = "Chỉ lấy kế hoạch đang chờ duyệt (status=null)") @RequestParam(required = false, defaultValue = "false") Boolean pendingOnly,
                        @Parameter(description = "Tìm theo biển số xe (hỗ trợ partial match)", example = "30A") @RequestParam(required = false) String plateNumber,
                        @Parameter(description = "Ngày bắt đầu khoảng lọc (yyyy-MM-dd)", example = "2026-01-01") @RequestParam(required = false) @DateTimeFormat(iso = DateTimeFormat.ISO.DATE) LocalDate fromDate,
                        @Parameter(description = "Ngày kết thúc khoảng lọc (yyyy-MM-dd)", example = "2026-12-31") @RequestParam(required = false) @DateTimeFormat(iso = DateTimeFormat.ISO.DATE) LocalDate toDate,
                        @Parameter(description = "Số trang (bắt đầu từ 0)", example = "0") @RequestParam(defaultValue = "0") int page,
                        @Parameter(description = "Số lượng mỗi trang", example = "20") @RequestParam(defaultValue = "20") int size) {

                Pageable pageable = PageRequest.of(page, size);
                Page<VehicleRegistrationPlanResponse> plans = planService.searchEnterpriseOwnedPlans(
                                status, pendingOnly, plateNumber, fromDate, toDate, pageable);

                return ResponseEntity.ok(ApiResponse.successWithPagination(
                                plans.getContent(),
                                "Tìm kiếm kế hoạch doanh nghiệp thành công",
                                page,
                                size,
                                plans.getTotalElements(),
                                plans.getTotalPages()));
        }


        @Operation(summary = "Cập nhật kế hoạch đăng kiểm", description = """
                        **Yêu cầu xác thực**: Bearer JWT Token (Tất cả vai trò)

                        Cập nhật thông tin kế hoạch đăng kiểm của mình.

                        **Có thể cập nhật:**
                        - Ngày dự kiến đăng kiểm (plannedDate)
                        - Trung tâm đăng kiểm (centerId)
                        - Ghi chú (note)

                        **Ràng buộc:**
                        - Chỉ cập nhật được kế hoạch đang ở trạng thái PENDING (chờ duyệt)
                        - Chỉ cập nhật được kế hoạch thuộc quyền sở hữu
                        - Nếu kế hoạch đã được duyệt/từ chối/hoàn thành, không thể cập nhật
                        - Doanh nghiệp có thể cập nhật kế hoạch của xe có enterprise_owner_id
                        """)
        @ApiResponses(value = {
                        @io.swagger.v3.oas.annotations.responses.ApiResponse(responseCode = "200", description = "Cập nhật thành công"),
                        @io.swagger.v3.oas.annotations.responses.ApiResponse(responseCode = "400", description = "Kế hoạch đã được xử lý, không thể cập nhật"),
                        @io.swagger.v3.oas.annotations.responses.ApiResponse(responseCode = "401", description = "Chưa xác thực"),
                        @io.swagger.v3.oas.annotations.responses.ApiResponse(responseCode = "403", description = "Không có quyền cập nhật kế hoạch này"),
                        @io.swagger.v3.oas.annotations.responses.ApiResponse(responseCode = "404", description = "Không tìm thấy kế hoạch hoặc trung tâm")
        })
        @PutMapping("/{planId}")
        public ResponseEntity<ApiResponse<VehicleRegistrationPlanResponse>> updatePlan(
                        @Parameter(description = "ID của kế hoạch cần cập nhật", example = "1") @PathVariable Long planId,
                        @Valid @RequestBody VehicleRegistrationPlanCreateRequest request) {
                VehicleRegistrationPlanResponse response = planService.updatePlan(planId, request);
                return ResponseEntity.ok(ApiResponse.success(response, "Cập nhật kế hoạch thành công"));
        }

        @Operation(summary = "Hủy kế hoạch đăng kiểm", description = """
                        **Yêu cầu xác thực**: Bearer JWT Token (Tất cả vai trò)

                        Hủy kế hoạch đăng kiểm của mình.

                        **Ràng buộc:**
                        - Chỉ hủy được kế hoạch thuộc quyền sở hữu
                        - Không thể hủy kế hoạch đã COMPLETED (đã hoàn thành)
                        - Không thể hủy kế hoạch đã CANCELLED (đã hủy trước đó)
                        - Có thể hủy kế hoạch PENDING hoặc ACCEPTED
                        - Doanh nghiệp có thể hủy kế hoạch của xe có enterprise_owner_id

                        **Hành động:**
                        - Đổi trạng thái kế hoạch thành CANCELLED (không xóa khỏi database)
                        - Lưu lại lịch sử để tra cứu sau này
                        - Kế hoạch đã hủy vẫn xuất hiện trong danh sách với status = CANCELLED
                        """)
        @ApiResponses(value = {
                        @io.swagger.v3.oas.annotations.responses.ApiResponse(responseCode = "200", description = "Hủy thành công"),
                        @io.swagger.v3.oas.annotations.responses.ApiResponse(responseCode = "400", description = "Kế hoạch đã hoàn thành, không thể hủy"),
                        @io.swagger.v3.oas.annotations.responses.ApiResponse(responseCode = "401", description = "Chưa xác thực"),
                        @io.swagger.v3.oas.annotations.responses.ApiResponse(responseCode = "403", description = "Không có quyền hủy kế hoạch này"),
                        @io.swagger.v3.oas.annotations.responses.ApiResponse(responseCode = "404", description = "Không tìm thấy kế hoạch")
        })
        @DeleteMapping("/{planId}")
        public ResponseEntity<ApiResponse<Void>> cancelPlan(
                        @Parameter(description = "ID của kế hoạch cần hủy", example = "1") @PathVariable Long planId) {
                planService.cancelPlan(planId);
                return ResponseEntity.ok(ApiResponse.success(null, "Hủy kế hoạch thành công"));
        }

        // =============================================
        // MODERATOR/ADMIN ENDPOINTS
        // =============================================

        @Operation(summary = "[Moderator/Admin] Tìm kiếm TẤT CẢ kế hoạch", description = """
                        **Yêu cầu xác thực**: Bearer JWT Token
                        **Yêu cầu phân quyền**: ROLE_MODERATOR hoặc ROLE_ADMIN

                        Điều phối viên/Quản trị viên tìm kiếm và lọc TẤT CẢ kế hoạch đăng kiểm trong hệ thống (không phân biệt trung tâm).

                        **Các bộ lọc:**
                        | Tham số | Mô tả | Ví dụ |
                        |---------|-------|-------|
                        | status | Lọc theo trạng thái | ACCEPTED, REJECTED, COMPLETED |
                        | pendingOnly | Chỉ lấy kế hoạch chờ duyệt | true/false |
                        | vehicleId | Lọc theo ID xe | 1 |
                        | plateNumber | Tìm theo biển số (partial match) | 30A |
                        | fromDate/toDate | Khoảng ngày dự kiến | 2026-01-01 |

                        **Phân trang**: Hỗ trợ tham số page và size.
                        """)
        @ApiResponses(value = {
                        @io.swagger.v3.oas.annotations.responses.ApiResponse(responseCode = "200", description = "Tìm kiếm thành công"),
                        @io.swagger.v3.oas.annotations.responses.ApiResponse(responseCode = "401", description = "Chưa xác thực - Token không hợp lệ hoặc hết hạn"),
                        @io.swagger.v3.oas.annotations.responses.ApiResponse(responseCode = "403", description = "Không có quyền - Chỉ MODERATOR hoặc ADMIN được phép")
        })
        @GetMapping("/all")
        @PreAuthorize("hasRole('ADMIN') or hasRole('MODERATOR')")
        public ResponseEntity<ApiResponse<List<VehicleRegistrationPlanResponse>>> searchPlans(
                        @Parameter(description = "Lọc theo trạng thái: ACCEPTED, REJECTED, COMPLETED") @RequestParam(required = false) VehicleRegistrationPlanStatus status,
                        @Parameter(description = "Chỉ lấy kế hoạch đang chờ duyệt (status=null)") @RequestParam(required = false, defaultValue = "false") Boolean pendingOnly,
                        @Parameter(description = "Lọc theo ID xe") @RequestParam(required = false) Long vehicleId,
                        @Parameter(description = "Tìm theo biển số xe (hỗ trợ partial match)", example = "30A") @RequestParam(required = false) String plateNumber,
                        @Parameter(description = "Ngày bắt đầu khoảng lọc (yyyy-MM-dd)", example = "2026-01-01") @RequestParam(required = false) @DateTimeFormat(iso = DateTimeFormat.ISO.DATE) LocalDate fromDate,
                        @Parameter(description = "Ngày kết thúc khoảng lọc (yyyy-MM-dd)", example = "2026-12-31") @RequestParam(required = false) @DateTimeFormat(iso = DateTimeFormat.ISO.DATE) LocalDate toDate,
                        @Parameter(description = "Số trang (bắt đầu từ 0)", example = "0") @RequestParam(defaultValue = "0") int page,
                        @Parameter(description = "Số lượng mỗi trang", example = "20") @RequestParam(defaultValue = "20") int size) {

                Pageable pageable = PageRequest.of(page, size);
                Page<VehicleRegistrationPlanResponse> plans = planService.searchPlans(
                                status, pendingOnly, vehicleId, plateNumber, fromDate, toDate, pageable);

                return ResponseEntity.ok(ApiResponse.successWithPagination(
                                plans.getContent(),
                                "Tìm kiếm kế hoạch thành công",
                                page,
                                size,
                                plans.getTotalElements(),
                                plans.getTotalPages()));
        }

        // =============================================
        // REGISTRATION STAFF ENDPOINTS
        // =============================================

        @Operation(summary = "[Nhân viên] Tìm kiếm kế hoạch của trung tâm", description = """
                        **Yêu cầu xác thực**: Bearer JWT Token
                        **Yêu cầu phân quyền**: ROLE_REGISTRATION_STAFF

                        Nhân viên trung tâm đăng kiểm tìm kiếm các kế hoạch thuộc trung tâm của mình.

                        **Điều kiện tiên quyết**: Nhân viên phải được gán trung tâm trong profile (STAFF_CENTER_NOT_CONFIGURED nếu chưa).

                        **Các bộ lọc:**
                        | Tham số | Mô tả | Ví dụ |
                        |---------|-------|-------|
                        | status | Lọc theo trạng thái | ACCEPTED, REJECTED, COMPLETED |
                        | pendingOnly | Chỉ lấy kế hoạch chờ duyệt | true/false |
                        | plateNumber | Tìm theo biển số (partial match) | 30A |
                        | fromDate/toDate | Khoảng ngày dự kiến | 2026-01-01 |

                        **Cơ chế bảo mật**: Hệ thống tự động lọc và CHỈ TRẢ VỀ các kế hoạch mà center_id khớp với trung tâm của nhân viên thực hiện request. Nhân viên KHÔNG THỂ xem kế hoạch của trung tâm khác.
                        """)
        @ApiResponses(value = {
                        @io.swagger.v3.oas.annotations.responses.ApiResponse(responseCode = "200", description = "Tìm kiếm thành công"),
                        @io.swagger.v3.oas.annotations.responses.ApiResponse(responseCode = "400", description = "Nhân viên chưa được gán trung tâm (STAFF_CENTER_NOT_CONFIGURED)"),
                        @io.swagger.v3.oas.annotations.responses.ApiResponse(responseCode = "401", description = "Chưa xác thực - Token không hợp lệ hoặc hết hạn"),
                        @io.swagger.v3.oas.annotations.responses.ApiResponse(responseCode = "403", description = "Không có quyền - Chỉ REGISTRATION_STAFF được phép")
        })
        @GetMapping("/staff")
        @PreAuthorize("hasRole('REGISTRATION_STAFF') or hasRole('ADMIN')")
        public ResponseEntity<ApiResponse<List<VehicleRegistrationPlanResponse>>> searchPlansForStaff(
                        @Parameter(description = "Lọc theo trạng thái: ACCEPTED, REJECTED, COMPLETED") @RequestParam(required = false) VehicleRegistrationPlanStatus status,
                        @Parameter(description = "Chỉ lấy kế hoạch đang chờ duyệt (status=null)") @RequestParam(required = false, defaultValue = "false") Boolean pendingOnly,
                        @Parameter(description = "Tìm theo biển số xe (hỗ trợ partial match)", example = "30A") @RequestParam(required = false) String plateNumber,
                        @Parameter(description = "Ngày bắt đầu khoảng lọc (yyyy-MM-dd)", example = "2026-01-01") @RequestParam(required = false) @DateTimeFormat(iso = DateTimeFormat.ISO.DATE) LocalDate fromDate,
                        @Parameter(description = "Ngày kết thúc khoảng lọc (yyyy-MM-dd)", example = "2026-12-31") @RequestParam(required = false) @DateTimeFormat(iso = DateTimeFormat.ISO.DATE) LocalDate toDate,
                        @Parameter(description = "Số trang (bắt đầu từ 0)", example = "0") @RequestParam(defaultValue = "0") int page,
                        @Parameter(description = "Số lượng mỗi trang", example = "20") @RequestParam(defaultValue = "20") int size) {

                Pageable pageable = PageRequest.of(page, size);
                Page<VehicleRegistrationPlanResponse> plans = planService.searchPlansForStaff(
                                status, pendingOnly, plateNumber, fromDate, toDate, pageable);

                return ResponseEntity.ok(ApiResponse.successWithPagination(
                                plans.getContent(),
                                "Tìm kiếm kế hoạch thành công",
                                page,
                                size,
                                plans.getTotalElements(),
                                plans.getTotalPages()));
        }

        @Operation(summary = "[Nhân viên] Xem chi tiết kế hoạch với thông tin xe đầy đủ", description = """
                        **Yêu cầu xác thực**: Bearer JWT Token
                        **Yêu cầu phân quyền**: ROLE_REGISTRATION_STAFF

                        Nhân viên xem chi tiết kế hoạch bao gồm:
                        - **Thông tin kế hoạch**: ID, ngày dự kiến, trạng thái, ghi chú
                        - **Thông tin người dùng**: email, số điện thoại, họ tên
                        - **Thông tin xe đầy đủ**: biển số, loại xe, năm sản xuất, màu sắc, số khung, số máy
                        - **Bảo hiểm mới nhất**: ngày phát hành, ngày hết hạn
                        - **Đăng kiểm gần nhất**: ngày đăng kiểm, ngày hết hạn

                        **Lưu ý**: Chỉ xem được kế hoạch thuộc trung tâm của nhân viên.
                        Trả về lỗi STAFF_CENTER_MISMATCH nếu kế hoạch không thuộc trung tâm.
                        """, responses = {
                        @io.swagger.v3.oas.annotations.responses.ApiResponse(responseCode = "200", description = "Lấy thông tin chi tiết thành công", content = @Content(schema = @Schema(implementation = VehicleRegistrationPlanResponse.class))),
                        @io.swagger.v3.oas.annotations.responses.ApiResponse(responseCode = "400", description = "Nhân viên chưa được gán trung tâm (STAFF_CENTER_NOT_CONFIGURED) hoặc kế hoạch không thuộc trung tâm (STAFF_CENTER_MISMATCH)"),
                        @io.swagger.v3.oas.annotations.responses.ApiResponse(responseCode = "401", description = "Chưa xác thực - Token không hợp lệ hoặc hết hạn"),
                        @io.swagger.v3.oas.annotations.responses.ApiResponse(responseCode = "403", description = "Không có quyền - Chỉ REGISTRATION_STAFF được phép"),
                        @io.swagger.v3.oas.annotations.responses.ApiResponse(responseCode = "404", description = "Không tìm thấy kế hoạch (PLAN_NOT_FOUND)")
        })
        @GetMapping("/staff/{planId}")
        @PreAuthorize("hasRole('REGISTRATION_STAFF') or hasRole('ADMIN')")
        public ResponseEntity<ApiResponse<VehicleRegistrationPlanResponse>> getPlanDetailForStaff(
                        @Parameter(description = "ID của kế hoạch đăng kiểm", example = "1") @PathVariable Long planId) {
                VehicleRegistrationPlanResponse response = planService.getPlanDetailForStaff(planId);
                return ResponseEntity.ok(ApiResponse.success(response, "Lấy thông tin chi tiết kế hoạch thành công"));
        }

        @Operation(summary = "[Nhân viên] Duyệt kế hoạch của trung tâm", description = """
                        **Yêu cầu xác thực**: Bearer JWT Token
                        **Yêu cầu phân quyền**: ROLE_REGISTRATION_STAFF

                        Nhân viên trung tâm chấp nhận hoặc từ chối kế hoạch đăng kiểm.

                        **Điều kiện tiên quyết**:
                        - Nhân viên phải được gán trung tâm trong profile
                        - Kế hoạch phải thuộc trung tâm của nhân viên (STAFF_CENTER_MISMATCH nếu không khớp)

                        **Quy tắc duyệt:**
                        - **Chấp nhận** (accept=true): Kế hoạch chuyển sang trạng thái ACCEPTED, note là tùy chọn
                        - **Từ chối** (accept=false): Kế hoạch chuyển sang trạng thái REJECTED, **BẮT BUỘC phải có note** (lý do từ chối)

                        **Lưu ý**: Chỉ duyệt được kế hoạch đang ở trạng thái PENDING.
                        """)
        @ApiResponses(value = {
                        @io.swagger.v3.oas.annotations.responses.ApiResponse(responseCode = "200", description = "Duyệt kế hoạch thành công"),
                        @io.swagger.v3.oas.annotations.responses.ApiResponse(responseCode = "400", description = "Nhân viên chưa được gán trung tâm (STAFF_CENTER_NOT_CONFIGURED), kế hoạch không thuộc trung tâm (STAFF_CENTER_MISMATCH), thiếu note khi từ chối (PLAN_REJECTION_NOTE_REQUIRED), hoặc đã xử lý (PLAN_ALREADY_PROCESSED)"),
                        @io.swagger.v3.oas.annotations.responses.ApiResponse(responseCode = "401", description = "Chưa xác thực - Token không hợp lệ hoặc hết hạn"),
                        @io.swagger.v3.oas.annotations.responses.ApiResponse(responseCode = "403", description = "Không có quyền - Chỉ REGISTRATION_STAFF được phép"),
                        @io.swagger.v3.oas.annotations.responses.ApiResponse(responseCode = "404", description = "Không tìm thấy kế hoạch (PLAN_NOT_FOUND)")
        })
        @PutMapping("/staff/{planId}/moderate")
        @PreAuthorize("hasRole('REGISTRATION_STAFF') or hasRole('ADMIN')")
        public ResponseEntity<ApiResponse<VehicleRegistrationPlanResponse>> moderatePlanAsStaff(
                        @Parameter(description = "ID của kế hoạch cần duyệt", example = "1") @PathVariable Long planId,
                        @Valid @RequestBody VehicleRegistrationPlanModeratorRequest request) {
                VehicleRegistrationPlanResponse response = planService.moderatePlanAsStaff(planId, request);
                String message = request.getAccept() ? "Chấp nhận kế hoạch thành công" : "Từ chối kế hoạch thành công";
                return ResponseEntity.ok(ApiResponse.success(response, message));
        }

        // =============================================
        // STATISTICS ENDPOINTS
        // =============================================

        @Operation(summary = "[Moderator/Admin] Thống kê tổng quan kế hoạch đăng kiểm", description = """
                        **Yêu cầu xác thực**: Bearer JWT Token
                        **Yêu cầu phân quyền**: ROLE_MODERATOR hoặc ROLE_ADMIN

                        Lấy thống kê tổng quan cho TẤT CẢ kế hoạch đăng kiểm trong hệ thống.

                        **Thông tin thống kê bao gồm:**
                        - Tổng số kế hoạch
                        - Số kế hoạch theo từng trạng thái (PENDING, ACCEPTED, REJECTED, COMPLETED)
                        - Số kế hoạch hôm nay, tuần này, tháng này
                        - Tỷ lệ chấp nhận và từ chối (%)
                        - Thống kê theo trạng thái (breakdown)
                        - Thống kê theo tháng (6 tháng gần nhất)

                        **Use case**: Dashboard tổng quan cho quản trị viên/điều phối viên
                        """)
        @ApiResponses(value = {
                        @io.swagger.v3.oas.annotations.responses.ApiResponse(responseCode = "200", description = "Lấy thống kê thành công"),
                        @io.swagger.v3.oas.annotations.responses.ApiResponse(responseCode = "401", description = "Chưa xác thực - Token không hợp lệ hoặc hết hạn"),
                        @io.swagger.v3.oas.annotations.responses.ApiResponse(responseCode = "403", description = "Không có quyền - Chỉ MODERATOR hoặc ADMIN được phép")
        })
        @GetMapping("/statistics/overall")
        @PreAuthorize("hasRole('REGISTRATION_STAFF') or hasRole('ADMIN') or hasRole('MODERATOR')")
        public ResponseEntity<ApiResponse<VehicleRegistrationPlanStatisticsResponse>> getOverallStatistics() {
                VehicleRegistrationPlanStatisticsResponse statistics = planService.getOverallStatistics();
                return ResponseEntity.ok(ApiResponse.success(statistics, "Lấy thống kê tổng quan thành công"));
        }

        @Operation(summary = "[Nhân viên] Thống kê kế hoạch của trung tâm", description = """
                        **Yêu cầu xác thực**: Bearer JWT Token
                        **Yêu cầu phân quyền**: ROLE_REGISTRATION_STAFF

                        Lấy thống kê cho các kế hoạch thuộc trung tâm của nhân viên.

                        **Điều kiện tiên quyết**: Nhân viên phải được gán trung tâm trong profile (STAFF_CENTER_NOT_CONFIGURED nếu chưa).

                        **Thông tin thống kê bao gồm:**
                        - Tổng số kế hoạch của trung tâm
                        - Số kế hoạch theo từng trạng thái (PENDING, ACCEPTED, REJECTED, COMPLETED)
                        - Số kế hoạch hôm nay, tuần này, tháng này
                        - Tỷ lệ chấp nhận và từ chối (%)
                        - Thống kê theo trạng thái (breakdown)
                        - Thống kê theo tháng (6 tháng gần nhất)

                        **Use case**: Dashboard cho nhân viên trung tâm đăng kiểm
                        **Lưu ý**: Chỉ thống kê kế hoạch thuộc trung tâm của nhân viên, KHÔNG bao gồm kế hoạch của trung tâm khác.
                        """)
        @ApiResponses(value = {
                        @io.swagger.v3.oas.annotations.responses.ApiResponse(responseCode = "200", description = "Lấy thống kê thành công"),
                        @io.swagger.v3.oas.annotations.responses.ApiResponse(responseCode = "400", description = "Nhân viên chưa được gán trung tâm (STAFF_CENTER_NOT_CONFIGURED)"),
                        @io.swagger.v3.oas.annotations.responses.ApiResponse(responseCode = "401", description = "Chưa xác thực - Token không hợp lệ hoặc hết hạn"),
                        @io.swagger.v3.oas.annotations.responses.ApiResponse(responseCode = "403", description = "Không có quyền - Chỉ REGISTRATION_STAFF được phép")
        })
        @GetMapping("/statistics/staff")
        @PreAuthorize("hasRole('REGISTRATION_STAFF') or hasRole('ADMIN')")
        public ResponseEntity<ApiResponse<VehicleRegistrationPlanStatisticsResponse>> getStatisticsForStaff() {
                VehicleRegistrationPlanStatisticsResponse statistics = planService.getStatisticsForStaff();
                return ResponseEntity.ok(ApiResponse.success(statistics, "Lấy thống kê trung tâm thành công"));
        }
}
