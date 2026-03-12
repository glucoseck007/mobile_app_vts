package vn.dktn.vts.enums;

/**
 * Status của kế hoạch đăng kiểm xe
 * null = Đang chờ xử lý (PENDING)
 * ACCEPTED = Đã chấp nhận
 * REJECTED = Đã từ chối
 * COMPLETED = Đã hoàn thành (khi tạo đăng kiểm từ kế hoạch)
 */
public enum VehicleRegistrationPlanStatus {
    ACCEPTED,
    REJECTED,
    COMPLETED
}
