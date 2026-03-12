import 'package:flutter/material.dart';
import '../../domain/entities/vehicle_detail.dart';
import '../../domain/entities/vehicle.dart';
import '../../domain/entities/vehicle_registration.dart';
import '../../../../core/widgets/responsive_text.dart';

class VehicleInfoCard extends StatelessWidget {
  final VehicleDetail vehicleDetail;
  final VehicleRegistration? registration;
  final VoidCallback? onEditDetails;

  const VehicleInfoCard({
    super.key,
    required this.vehicleDetail,
    this.registration,
    this.onEditDetails,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: _getVehicleTypeColor().withOpacity(0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Icon(
                    _getVehicleTypeIcon(),
                    color: _getVehicleTypeColor(),
                    size: 24,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      ResponsiveText(
                        vehicleDetail.plateNumber,
                        style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.bold,
                          fontFamily: 'monospace',
                        ),
                        maxLines: 1,
                      ),
                      ResponsiveText(
                        vehicleDetail.vehicleType.displayName,
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: Theme.of(context).colorScheme.onSurfaceVariant,
                        ),
                        maxLines: 1,
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            _buildInfoGrid(context),
            if (onEditDetails != null) ...[
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  onPressed: onEditDetails,
                  icon: const Icon(Icons.edit_outlined, size: 18),
                  label: const Text('Thông tin chi tiết'),
                  style: OutlinedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 12),
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildInfoGrid(BuildContext context) {
    // Format dates
    String formatDate(DateTime? date) {
      if (date == null) return 'Chưa cập nhật';
      return '${date.day.toString().padLeft(2, '0')}/${date.month.toString().padLeft(2, '0')}/${date.year}';
    }

    return Column(
      children: [
        _buildInfoItem(
          context,
          'Năm sản xuất',
          vehicleDetail.manufactureYear?.toString() ?? 'Chưa cập nhật',
          Icons.calendar_today,
          isFullWidth: true,
        ),
        const SizedBox(height: 12),
        _buildInfoItem(
          context,
          'Số khung',
          vehicleDetail.chassisNumber ?? 'Chưa cập nhật',
          Icons.qr_code_2,
          isFullWidth: true,
        ),
        const SizedBox(height: 12),
        _buildInfoItem(
          context,
          'Số máy',
          vehicleDetail.engineNumber ?? 'Chưa cập nhật',
          Icons.settings,
          isFullWidth: true,
        ),
        _buildInfoItem(
          context,
          'Ngày đăng kiểm',
          formatDate(registration?.registrationDate),
          Icons.event_available,
          isFullWidth: true,
        ),
        const SizedBox(height: 12),
        _buildInfoItem(
          context,
          'Ngày hết hạn đăng kiểm',
          formatDate(registration?.expiryDate),
          Icons.event_busy,
          isFullWidth: true,
        ),
      ],
    );
  }

  Widget _buildInfoItem(
    BuildContext context,
    String label,
    String value,
    IconData icon, {
    bool isFullWidth = false,
  }) {
    return Container(
      width: isFullWidth ? double.infinity : null,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Theme.of(
          context,
        ).colorScheme.surfaceContainerHighest.withOpacity(0.5),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        children: [
          Icon(
            icon,
            size: 16,
            color: Theme.of(context).colorScheme.onSurfaceVariant,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ResponsiveText(
                  label,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
                  maxLines: 1,
                  minFontSize: 10,
                ),
                const SizedBox(height: 2),
                ResponsiveText(
                  value,
                  style: Theme.of(
                    context,
                  ).textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w500),
                  maxLines: 1,
                  minFontSize: 11,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  IconData _getVehicleTypeIcon() {
    switch (vehicleDetail.vehicleType) {
      case VehicleType.car:
        return Icons.directions_car;
      case VehicleType.bus:
        return Icons.directions_bus;
      case VehicleType.truck:
        return Icons.local_shipping;
      case VehicleType.motorbike:
        return Icons.two_wheeler;
    }
  }

  Color _getVehicleTypeColor() {
    switch (vehicleDetail.vehicleType) {
      case VehicleType.car:
        return Colors.blue;
      case VehicleType.bus:
        return Colors.green;
      case VehicleType.truck:
        return Colors.orange;
      case VehicleType.motorbike:
        return Colors.purple;
    }
  }
}
