import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../domain/entities/vehicle_maintenance_detail.dart';
import '../providers/vehicles_provider.dart';
import 'package:intl/intl.dart';

class MaintenanceHistoryPage extends ConsumerWidget {
  final int vehicleId;
  final String plateNumber;
  final Function(int)? onEdit; // Callback for edit action

  const MaintenanceHistoryPage({
    super.key,
    required this.vehicleId,
    required this.plateNumber,
    this.onEdit,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final vehiclesState = ref.watch(vehiclesControllerProvider);
    final maintenanceHistory = vehiclesState.maintenanceHistory;

    return Scaffold(
      backgroundColor: Theme.of(context).colorScheme.surface,
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('Lịch sử bảo dưỡng'),
            Text(
              plateNumber,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
        centerTitle: false,
        elevation: 0,
        scrolledUnderElevation: 1,
      ),
      body: maintenanceHistory.isEmpty
          ? _buildEmptyState(context)
          : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: maintenanceHistory.length,
              itemBuilder: (context, index) {
                final maintenance = maintenanceHistory[index];
                // Calculate maintenance number (reverse order since sorted by ID desc)
                final maintenanceNumber = maintenanceHistory.length - index;
                return Padding(
                  padding: const EdgeInsets.only(bottom: 16),
                  child: _buildMaintenanceCard(
                    context,
                    ref,
                    maintenance,
                    maintenanceNumber,
                  ),
                );
              },
            ),
    );
  }

  Widget _buildEmptyState(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.history_outlined,
              size: 64,
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
            const SizedBox(height: 16),
            Text(
              'Chưa có lịch sử bảo dưỡng',
              style: Theme.of(
                context,
              ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Text(
              'Thêm thông tin bảo dưỡng để theo dõi lịch sử',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMaintenanceCard(
    BuildContext context,
    WidgetRef ref,
    VehicleMaintenanceDetail maintenance,
    int index,
  ) {
    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(
          color: Theme.of(context).colorScheme.outline.withOpacity(0.2),
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: Theme.of(context).colorScheme.primaryContainer,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Icon(
                        Icons.build,
                        size: 20,
                        color: Theme.of(context).colorScheme.onPrimaryContainer,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Text(
                      'Lần bảo dưỡng #$index',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    IconButton(
                      onPressed: () {
                        if (onEdit != null) {
                          Navigator.pop(context);
                          onEdit!(maintenance.id);
                        }
                      },
                      icon: const Icon(Icons.edit_outlined, size: 20),
                      tooltip: 'Chỉnh sửa',
                      style: IconButton.styleFrom(
                        minimumSize: const Size(40, 40),
                        padding: EdgeInsets.zero,
                      ),
                    ),
                    IconButton(
                      onPressed: () {
                        _showDeleteConfirmation(
                          context,
                          ref,
                          vehicleId,
                          maintenance.id,
                        );
                      },
                      icon: const Icon(Icons.delete_outline, size: 20),
                      tooltip: 'Xóa',
                      style: IconButton.styleFrom(
                        foregroundColor: Theme.of(context).colorScheme.error,
                        minimumSize: const Size(40, 40),
                        padding: EdgeInsets.zero,
                      ),
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 16),
            _buildDetailRow(
              context,
              icon: Icons.calendar_today_outlined,
              label: 'Ngày bảo dưỡng',
              value: DateFormat('dd/MM/yyyy').format(maintenance.serviceDate),
            ),
            const SizedBox(height: 12),
            _buildDetailRow(
              context,
              icon: Icons.speed_outlined,
              label: 'Số km',
              value: '${maintenance.odometerKm} km',
            ),
            if (maintenance.serviceType != null) ...[
              const SizedBox(height: 12),
              _buildDetailRow(
                context,
                icon: Icons.miscellaneous_services_outlined,
                label: 'Loại dịch vụ',
                value: maintenance.serviceType!,
              ),
            ],
            if (maintenance.garageName != null) ...[
              const SizedBox(height: 12),
              _buildDetailRow(
                context,
                icon: Icons.garage_outlined,
                label: 'Garage',
                value: maintenance.garageName!,
              ),
            ],
            if (maintenance.garagePhone != null) ...[
              const SizedBox(height: 12),
              _buildDetailRow(
                context,
                icon: Icons.phone_outlined,
                label: 'Số điện thoại',
                value: maintenance.garagePhone!,
              ),
            ],
            if (maintenance.serviceNotes != null &&
                maintenance.serviceNotes!.isNotEmpty) ...[
              const SizedBox(height: 12),
              _buildDetailRow(
                context,
                icon: Icons.note_outlined,
                label: 'Ghi chú',
                value: maintenance.serviceNotes!,
              ),
            ],
            if (maintenance.nextServiceDate != null) ...[
              const Divider(height: 32),
              Row(
                children: [
                  Icon(
                    Icons.notifications_outlined,
                    size: 20,
                    color: Theme.of(context).colorScheme.primary,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Lịch nhắc bảo dưỡng tiếp theo',
                          style: Theme.of(context).textTheme.bodySmall
                              ?.copyWith(
                                color: Theme.of(
                                  context,
                                ).colorScheme.onSurfaceVariant,
                              ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          DateFormat(
                            'dd/MM/yyyy',
                          ).format(maintenance.nextServiceDate!),
                          style: Theme.of(context).textTheme.bodyMedium
                              ?.copyWith(
                                fontWeight: FontWeight.w600,
                                color: Theme.of(context).colorScheme.primary,
                              ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildDetailRow(
    BuildContext context, {
    required IconData icon,
    required String label,
    required String value,
  }) {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: Theme.of(context).colorScheme.surfaceContainerHighest,
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(
            icon,
            size: 20,
            color: Theme.of(context).colorScheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                value,
                style: Theme.of(
                  context,
                ).textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w600),
              ),
            ],
          ),
        ),
      ],
    );
  }

  void _showDeleteConfirmation(
    BuildContext context,
    WidgetRef ref,
    int vehicleId,
    int maintenanceId,
  ) {
    showDialog(
      context: context,
      builder: (BuildContext dialogContext) {
        return AlertDialog(
          title: const Text('Xóa bản ghi bảo dưỡng'),
          content: const Text(
            'Bạn có chắc chắn muốn xóa bản ghi bảo dưỡng này không? Hành động này không thể hoàn tác.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('Hủy'),
            ),
            TextButton(
              onPressed: () async {
                Navigator.pop(dialogContext);
                try {
                  // Call API to delete maintenance record
                  await ref
                      .read(vehiclesControllerProvider.notifier)
                      .deleteMaintenanceRecord(vehicleId, maintenanceId);

                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Đã xóa bản ghi bảo dưỡng'),
                        backgroundColor: Colors.green,
                      ),
                    );
                  }
                } catch (e) {
                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text('Lỗi khi xóa: $e'),
                        backgroundColor: Colors.red,
                      ),
                    );
                  }
                }
              },
              style: TextButton.styleFrom(
                foregroundColor: Theme.of(context).colorScheme.error,
              ),
              child: const Text('Xóa'),
            ),
          ],
        );
      },
    );
  }
}
