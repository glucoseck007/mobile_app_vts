import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/widgets/loading_overlay.dart';
import '../../../../core/utils/error_toast.dart';
import '../../domain/entities/vehicle_detail.dart';
import '../../domain/entities/vehicle_maintenance_detail.dart';
import '../providers/vehicles_provider.dart';
import '../widgets/maintenance_form.dart';
import 'maintenance_history_page.dart';

class VehicleMaintenanceDetailPage extends ConsumerStatefulWidget {
  final int vehicleId;
  final String plateNumber;

  const VehicleMaintenanceDetailPage({
    super.key,
    required this.vehicleId,
    required this.plateNumber,
  });

  @override
  ConsumerState<VehicleMaintenanceDetailPage> createState() =>
      _VehicleMaintenanceDetailPageState();
}

class _VehicleMaintenanceDetailPageState
    extends ConsumerState<VehicleMaintenanceDetailPage> {
  bool _isEditing = false;
  bool _isInitialized = false;
  int? _editingMaintenanceId; // Track which maintenance record is being edited
  bool _isAddingNew = false; // Track if we're adding a new record

  @override
  void initState() {
    super.initState();
    _loadMaintenanceData();
  }

  void _loadMaintenanceData() {
    if (_isInitialized) return;
    _isInitialized = true;

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      try {
        ref
            .read(vehiclesControllerProvider.notifier)
            .loadVehicleDetail(widget.vehicleId);
        _loadMaintenanceDetailIfAvailable();
      } catch (e) {
        if (mounted) {
          print('Error loading maintenance data: $e');
        }
      }
    });
  }

  @override
  void didUpdateWidget(VehicleMaintenanceDetailPage oldWidget) {
    super.didUpdateWidget(oldWidget);
    // Reset initialization flag if vehicleId changes
    if (oldWidget.vehicleId != widget.vehicleId) {
      _isInitialized = false;
      _loadMaintenanceData();
    }
  }

  void _loadMaintenanceDetailIfAvailable() async {
    try {
      // Always try to load maintenance history from the API
      // regardless of whether maintenanceId exists or not
      final controller = ref.read(vehiclesControllerProvider.notifier);
      controller.loadVehicleMaintenanceStatus(widget.vehicleId);
    } catch (e) {
      if (mounted) {
        print('Could not load maintenance detail: $e');
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final vehiclesState = ref.watch(vehiclesControllerProvider);
    final vehicleDetail = vehiclesState.selectedVehicleDetail;
    final maintenanceDetail = vehiclesState.selectedVehicleMaintenance;

    ref.listen(vehiclesControllerProvider, (previous, next) {
      if (!mounted) return;
      try {
        if (next.hasError && next.errorMessage != null) {
          ErrorToast.show(context, next.errorMessage!);
        }
      } catch (e) {
        print('Warning: Error in vehicles provider listener: $e');
      }
    });

    return LoadingOverlay(
      isLoading:
          vehiclesState.isLoadingDetail || vehiclesState.isLoadingMaintenance,
      child: Scaffold(
        backgroundColor: Theme.of(context).colorScheme.surface,
        appBar: AppBar(
          title: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text('Thông tin bảo dưỡng'),
              Text(
                widget.plateNumber,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
          centerTitle: false,
          elevation: 0,
          scrolledUnderElevation: 1,
          actions: [
            if (!_isEditing)
              TextButton(
                onPressed: () {
                  setState(() {
                    _isEditing = true;
                    _isAddingNew = true; // Set flag for adding new record
                    _editingMaintenanceId = null; // Clear any editing ID
                  });
                },
                child: Row(
                  children: [
                    const Icon(Icons.add, color: Colors.blue),
                    const SizedBox(width: 4),
                    Text(
                      'Thêm',
                      style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                        color: Theme.of(context).colorScheme.primary,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
            if (_isEditing)
              TextButton(
                onPressed: () {
                  setState(() {
                    _isEditing = false;
                    _isAddingNew = false;
                    _editingMaintenanceId = null;
                  });
                },
                child: const Text('Hủy'),
              ),
          ],
        ),
        body: _buildBody(vehiclesState, vehicleDetail, maintenanceDetail),
      ),
    );
  }

  Widget _buildBody(
    VehiclesState state,
    VehicleDetail? vehicleDetail,
    VehicleMaintenanceDetail? maintenanceDetail,
  ) {
    // Debug logging
    print('[DEBUG] _buildBody called:');
    print('  - isLoadingDetail: ${state.isLoadingDetail}');
    print('  - isLoadingMaintenance: ${state.isLoadingMaintenance}');
    print('  - maintenanceHistory length: ${state.maintenanceHistory.length}');
    print('  - vehicleDetail: ${vehicleDetail != null ? "NOT NULL" : "NULL"}');
    print('  - _isEditing: $_isEditing');

    // Show loading if data is being fetched
    if (state.isLoadingDetail || state.isLoadingMaintenance) {
      print('[DEBUG] Showing loading indicator');
      return const Center(child: CircularProgressIndicator());
    }

    // Show content if we have maintenance history or in editing mode
    if (state.maintenanceHistory.isNotEmpty || _isEditing) {
      print('[DEBUG] Has maintenance data or editing mode');
      // If vehicleDetail is still loading but we have maintenance data, show it anyway
      if (vehicleDetail != null) {
        print('[DEBUG] Showing _buildContent with vehicleDetail');
        return _buildContent(vehicleDetail, maintenanceDetail);
      } else {
        print('[DEBUG] Showing _buildMaintenanceOnlyView');
        return _buildMaintenanceOnlyView(state);
      }
    }

    // Show empty state
    print('[DEBUG] Showing empty state');
    return _buildLoadingOrError(state);
  }

  Widget _buildMaintenanceOnlyView(VehiclesState state) {
    // Show maintenance history even without vehicle detail
    final maintenanceHistory = state.maintenanceHistory;
    final recentMaintenanceList = maintenanceHistory.take(2).toList();

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          // Header Card
          Card(
            elevation: 0,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
              side: BorderSide(
                color: Theme.of(context).colorScheme.outline.withOpacity(0.2),
              ),
            ),
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Theme.of(context).colorScheme.primaryContainer,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(
                      Icons.build,
                      color: Theme.of(context).colorScheme.onPrimaryContainer,
                      size: 28,
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Thông tin bảo dưỡng',
                          style: Theme.of(context).textTheme.titleLarge
                              ?.copyWith(fontWeight: FontWeight.bold),
                        ),
                        const SizedBox(height: 4),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 6,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.green[100],
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                Icons.check_circle,
                                size: 16,
                                color: Colors.green[700],
                              ),
                              const SizedBox(width: 4),
                              Text(
                                'Có thông tin bảo dưỡng',
                                style: TextStyle(
                                  color: Colors.green[700],
                                  fontSize: 12,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),

          // Recent Maintenance Records Section
          if (recentMaintenanceList.isNotEmpty) ...[
            Card(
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
                    Text(
                      'Chi tiết các lần bảo dưỡng',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 16),
                    ...recentMaintenanceList.asMap().entries.map((entry) {
                      final index = entry.key;
                      final maintenance = entry.value;
                      final maintenanceNumber =
                          maintenanceHistory.length - index;
                      return Column(
                        children: [
                          if (index > 0) const Divider(height: 32),
                          _buildMaintenanceRecord(
                            maintenance,
                            maintenanceNumber,
                          ),
                        ],
                      );
                    }),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
          ],

          // Maintenance History Button
          if (maintenanceHistory.length > 2)
            Card(
              elevation: 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
                side: BorderSide(
                  color: Theme.of(context).colorScheme.outline.withOpacity(0.2),
                ),
              ),
              child: InkWell(
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => MaintenanceHistoryPage(
                        vehicleId: widget.vehicleId,
                        plateNumber: widget.plateNumber,
                        onEdit: (maintenanceId) {
                          Navigator.pop(context);
                          setState(() {
                            _isEditing = true;
                            _isAddingNew = false;
                            _editingMaintenanceId = maintenanceId;
                          });
                        },
                      ),
                    ),
                  );
                },
                borderRadius: BorderRadius.circular(16),
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Row(
                    children: [
                      Icon(
                        Icons.history,
                        color: Theme.of(context).colorScheme.primary,
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Xem toàn bộ lịch sử',
                              style: Theme.of(context).textTheme.titleMedium
                                  ?.copyWith(fontWeight: FontWeight.bold),
                            ),
                            Text(
                              '${maintenanceHistory.length} lần bảo dưỡng',
                              style: Theme.of(context).textTheme.bodyMedium
                                  ?.copyWith(
                                    color: Theme.of(
                                      context,
                                    ).colorScheme.onSurfaceVariant,
                                  ),
                            ),
                          ],
                        ),
                      ),
                      Icon(
                        Icons.chevron_right,
                        color: Theme.of(context).colorScheme.onSurfaceVariant,
                      ),
                    ],
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildLoadingOrError(VehiclesState state) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.build_outlined,
              size: 64,
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
            const SizedBox(height: 16),
            Text(
              'Chưa có thông tin bảo dưỡng',
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Text(
              'Nhấn nút bên dưới để thêm thông tin bảo dưỡng cho xe',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),
            FilledButton.icon(
              onPressed: () {
                setState(() {
                  _isEditing = true;
                });
              },
              icon: const Icon(Icons.add),
              label: const Text('Thêm thông tin bảo dưỡng'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildContent(
    VehicleDetail vehicleDetail,
    VehicleMaintenanceDetail? maintenanceDetail,
  ) {
    if (_isEditing) {
      return _buildEditForm(vehicleDetail, maintenanceDetail);
    }
    return _buildViewMode(vehicleDetail, maintenanceDetail);
  }

  Widget _buildEditForm(
    VehicleDetail vehicleDetail,
    VehicleMaintenanceDetail? maintenanceDetail,
  ) {
    // Determine if we're editing an existing record or adding a new one
    final isEditing = !_isAddingNew && _editingMaintenanceId != null;
    final editingMaintenance = isEditing
        ? ref
              .read(vehiclesControllerProvider)
              .maintenanceHistory
              .firstWhere(
                (m) => m.id == _editingMaintenanceId,
                orElse: () => maintenanceDetail!,
              )
        : null;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Card(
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
                children: [
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Theme.of(context).colorScheme.primaryContainer,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(
                      Icons.build,
                      color: Theme.of(context).colorScheme.onPrimaryContainer,
                      size: 24,
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          _isAddingNew
                              ? 'Thêm thông tin bảo dưỡng mới'
                              : 'Chỉnh sửa thông tin bảo dưỡng',
                          style: Theme.of(context).textTheme.titleLarge
                              ?.copyWith(fontWeight: FontWeight.bold),
                        ),
                        Text(
                          _isAddingNew
                              ? 'Thêm lần bảo dưỡng mới cho xe'
                              : 'Cập nhật thông tin bảo dưỡng xe',
                          style: Theme.of(context).textTheme.bodyMedium
                              ?.copyWith(
                                color: Theme.of(
                                  context,
                                ).colorScheme.onSurfaceVariant,
                              ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),
              MaintenanceForm(
                vehicleId: widget.vehicleId,
                maintenanceId: isEditing ? _editingMaintenanceId : null,
                initialServiceDate: isEditing
                    ? editingMaintenance!.serviceDate
                    : DateTime.now(),
                initialOdometerKm: isEditing
                    ? editingMaintenance!.odometerKm
                    : null,
                initialNote: isEditing
                    ? (editingMaintenance!.serviceNotes ?? '')
                    : '',
                onSubmit: _handleMaintenanceUpdate,
                onCancel: () {
                  setState(() {
                    _isEditing = false;
                    _isAddingNew = false;
                    _editingMaintenanceId = null;
                  });
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildViewMode(
    VehicleDetail vehicleDetail,
    VehicleMaintenanceDetail? maintenanceDetail,
  ) {
    final vehiclesState = ref.watch(vehiclesControllerProvider);
    final maintenanceHistory = vehiclesState.maintenanceHistory;
    final recentMaintenanceList = maintenanceHistory.take(2).toList();

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          // Header Card
          Card(
            elevation: 0,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
              side: BorderSide(
                color: Theme.of(context).colorScheme.outline.withOpacity(0.2),
              ),
            ),
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Theme.of(context).colorScheme.primaryContainer,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(
                      Icons.build,
                      color: Theme.of(context).colorScheme.onPrimaryContainer,
                      size: 28,
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Thông tin bảo dưỡng',
                          style: Theme.of(context).textTheme.titleLarge
                              ?.copyWith(fontWeight: FontWeight.bold),
                        ),
                        const SizedBox(height: 4),
                        _buildStatusChip(vehicleDetail, maintenanceDetail),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),

          // Recent Maintenance Records Section
          if (recentMaintenanceList.isNotEmpty) ...[
            Card(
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
                    Text(
                      'Chi tiết các lần bảo dưỡng',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 16),
                    ...recentMaintenanceList.asMap().entries.map((entry) {
                      final index = entry.key;
                      final maintenance = entry.value;
                      // Calculate the actual maintenance number (reverse order)
                      final maintenanceNumber =
                          maintenanceHistory.length - index;
                      return Column(
                        children: [
                          if (index > 0) const Divider(height: 32),
                          _buildMaintenanceRecord(
                            maintenance,
                            maintenanceNumber,
                          ),
                        ],
                      );
                    }),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
          ],

          // Maintenance History Button
          if (maintenanceHistory.length > 2)
            Card(
              elevation: 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
                side: BorderSide(
                  color: Theme.of(context).colorScheme.outline.withOpacity(0.2),
                ),
              ),
              child: InkWell(
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => MaintenanceHistoryPage(
                        vehicleId: widget.vehicleId,
                        plateNumber: widget.plateNumber,
                        onEdit: (maintenanceId) {
                          setState(() {
                            _isEditing = true;
                            _isAddingNew = false;
                            _editingMaintenanceId = maintenanceId;
                          });
                        },
                      ),
                    ),
                  );
                },
                borderRadius: BorderRadius.circular(16),
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Row(
                    children: [
                      Icon(
                        Icons.history,
                        color: Theme.of(context).colorScheme.primary,
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Text(
                          'Lịch sử bảo dưỡng',
                          style: Theme.of(context).textTheme.titleMedium
                              ?.copyWith(
                                fontWeight: FontWeight.w600,
                                color: Theme.of(context).colorScheme.primary,
                              ),
                        ),
                      ),
                      Icon(
                        Icons.chevron_right,
                        color: Theme.of(context).colorScheme.primary,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          const SizedBox(height: 16),

          // Legacy view for vehicles without maintenance history
          if (recentMaintenanceList.isEmpty &&
              (maintenanceDetail != null || vehicleDetail.maintenance != null))
            Card(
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
                    Text(
                      'Chi tiết bảo dưỡng',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 16),
                    if (maintenanceDetail != null) ...[
                      _buildDetailRow(
                        icon: Icons.calendar_today_outlined,
                        label: 'Ngày bảo dưỡng gần nhất',
                        value: maintenanceDetail.serviceDate.toString().split(
                          ' ',
                        )[0],
                      ),
                      const SizedBox(height: 12),
                      _buildDetailRow(
                        icon: Icons.speed_outlined,
                        label: 'Số km bảo dưỡng',
                        value: '${maintenanceDetail.odometerKm} km',
                      ),
                      if (maintenanceDetail.serviceType != null) ...[
                        const SizedBox(height: 12),
                        _buildDetailRow(
                          icon: Icons.miscellaneous_services_outlined,
                          label: 'Loại dịch vụ',
                          value: maintenanceDetail.serviceType!,
                        ),
                      ],
                      if (maintenanceDetail.garageName != null) ...[
                        const SizedBox(height: 12),
                        _buildDetailRow(
                          icon: Icons.garage_outlined,
                          label: 'Tên garage',
                          value: maintenanceDetail.garageName!,
                        ),
                      ],
                      if (maintenanceDetail.garagePhone != null) ...[
                        const SizedBox(height: 12),
                        _buildDetailRow(
                          icon: Icons.phone_outlined,
                          label: 'Số điện thoại garage',
                          value: maintenanceDetail.garagePhone!,
                        ),
                      ],
                      if (maintenanceDetail.serviceNotes != null) ...[
                        const SizedBox(height: 12),
                        _buildDetailRow(
                          icon: Icons.note_outlined,
                          label: 'Ghi chú',
                          value: maintenanceDetail.serviceNotes!,
                        ),
                      ],
                    ] else if (vehicleDetail.maintenance != null) ...[
                      _buildDetailRow(
                        icon: Icons.calendar_today_outlined,
                        label: 'Ngày bảo dưỡng gần nhất',
                        value: vehicleDetail
                            .maintenance!
                            .mostRecentMaintenanceDate
                            .toString()
                            .split(' ')[0],
                      ),
                      const SizedBox(height: 12),
                      _buildDetailRow(
                        icon: Icons.speed_outlined,
                        label: 'Số km bảo dưỡng gần nhất',
                        value: '${vehicleDetail.maintenance!.odometer} km',
                      ),
                    ],
                  ],
                ),
              ),
            ),
          const SizedBox(height: 16),

          // Next Service Card
          if (maintenanceDetail?.nextServiceDate != null ||
              maintenanceDetail?.nextServiceKm != null)
            Card(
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
                      children: [
                        Icon(
                          Icons.schedule_outlined,
                          color: Theme.of(context).colorScheme.primary,
                          size: 20,
                        ),
                        const SizedBox(width: 8),
                        Text(
                          'Lịch bảo dưỡng tiếp theo',
                          style: Theme.of(context).textTheme.titleMedium
                              ?.copyWith(fontWeight: FontWeight.bold),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    if (maintenanceDetail!.nextServiceDate != null) ...[
                      _buildDetailRow(
                        icon: Icons.event_outlined,
                        label: 'Ngày bảo dưỡng tiếp theo',
                        value: maintenanceDetail.nextServiceDate!
                            .toString()
                            .split(' ')[0],
                        isNextService: true,
                      ),
                    ],
                    if (maintenanceDetail.nextServiceKm != null) ...[
                      if (maintenanceDetail.nextServiceDate != null)
                        const SizedBox(height: 12),
                      _buildDetailRow(
                        icon: Icons.speed_outlined,
                        label: 'Km bảo dưỡng tiếp theo',
                        value: '${maintenanceDetail.nextServiceKm} km',
                      ),
                    ],
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildStatusChip(
    VehicleDetail vehicleDetail,
    VehicleMaintenanceDetail? maintenanceDetail,
  ) {
    Color backgroundColor;
    Color textColor;
    String statusText;
    IconData icon;

    if (maintenanceDetail != null || vehicleDetail.maintenance != null) {
      backgroundColor = Theme.of(context).colorScheme.secondaryContainer;
      textColor = Theme.of(context).colorScheme.onSecondaryContainer;
      statusText = 'Có thông tin bảo dưỡng';
      icon = Icons.check_circle_outline;
    } else {
      backgroundColor = Theme.of(context).colorScheme.surfaceContainerHighest;
      textColor = Theme.of(context).colorScheme.onSurfaceVariant;
      statusText = 'Chưa có thông tin';
      icon = Icons.info_outline;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 16, color: textColor),
          const SizedBox(width: 4),
          Text(
            statusText,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
              color: textColor,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDetailRow({
    required IconData icon,
    required String label,
    required String value,
    bool isNextService = false,
  }) {
    Color? valueColor;
    if (isNextService) {
      try {
        final serviceDate = DateTime.parse(value);
        final daysUntilService = serviceDate.difference(DateTime.now()).inDays;

        if (daysUntilService < 0) {
          valueColor = Theme.of(context).colorScheme.error;
        } else if (daysUntilService <= 30) {
          valueColor = Theme.of(context).colorScheme.tertiary;
        }
      } catch (e) {
        // Invalid date format, use default color
      }
    }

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
              const SizedBox(height: 2),
              Text(
                value,
                style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                  fontWeight: FontWeight.w500,
                  color: valueColor,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  void _handleMaintenanceUpdate(
    DateTime serviceDate,
    int odometerKm,
    String note,
    DateTime? nextServiceDate,
  ) async {
    if (!mounted) return;

    try {
      // Use _isAddingNew flag to determine whether to create or update
      if (_isAddingNew) {
        // Creating a new maintenance record - POST request
        await ref
            .read(vehiclesControllerProvider.notifier)
            .createMaintenanceInfo(
              widget.vehicleId,
              serviceDate,
              odometerKm,
              note,
              nextServiceDate,
            );
      } else if (_editingMaintenanceId != null) {
        // Editing an existing maintenance record - PUT request
        await ref
            .read(vehiclesControllerProvider.notifier)
            .updateMaintenanceInfo(
              widget.vehicleId,
              _editingMaintenanceId!,
              serviceDate,
              odometerKm,
              note,
              nextServiceDate,
            );
      } else {
        throw Exception('Invalid state: not adding new and no editing ID');
      }

      await ref
          .read(vehiclesControllerProvider.notifier)
          .loadVehicleDetail(widget.vehicleId);

      _loadMaintenanceDetailIfAvailable();
    } catch (e) {
      if (mounted) {
        print('Error during maintenance update: $e');
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Lỗi cập nhật thông tin bảo dưỡng: $e'),
            backgroundColor: Colors.red,
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
      return;
    }

    if (!mounted) return;

    setState(() {
      _isEditing = false;
      _isAddingNew = false;
      _editingMaintenanceId = null;
    });

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          _isAddingNew
              ? 'Thêm thông tin bảo dưỡng thành công'
              : 'Cập nhật thông tin bảo dưỡng thành công',
        ),
        backgroundColor: Colors.green,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  Widget _buildMaintenanceRecord(
    VehicleMaintenanceDetail maintenance,
    int index,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Lần bảo dưỡng #$index',
              style: Theme.of(context).textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.w600,
                color: Theme.of(context).colorScheme.primary,
              ),
            ),
            TextButton.icon(
              onPressed: () {
                setState(() {
                  _isEditing = true;
                  _isAddingNew = false;
                  _editingMaintenanceId = maintenance.id;
                });
              },
              icon: const Icon(Icons.edit_outlined, size: 20),
              label: const Text('Chỉnh sửa'),
              style: TextButton.styleFrom(
                padding: EdgeInsets.zero,
                minimumSize: const Size(0, 0),
                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        _buildDetailRow(
          icon: Icons.calendar_today_outlined,
          label: 'Ngày bảo dưỡng',
          value: maintenance.serviceDate.toString().split(' ')[0],
        ),
        if (maintenance.odometerKm != null) ...[
          const SizedBox(height: 12),
          _buildDetailRow(
            icon: Icons.speed_outlined,
            label: 'Số km',
            value: '${maintenance.odometerKm} km',
          ),
        ],
        if (maintenance.serviceType != null) ...[
          const SizedBox(height: 12),
          _buildDetailRow(
            icon: Icons.miscellaneous_services_outlined,
            label: 'Loại dịch vụ',
            value: maintenance.serviceType!,
          ),
        ],
        if (maintenance.garageName != null) ...[
          const SizedBox(height: 12),
          _buildDetailRow(
            icon: Icons.garage_outlined,
            label: 'Garage',
            value: maintenance.garageName!,
          ),
        ],
        if (maintenance.garagePhone != null) ...[
          const SizedBox(height: 12),
          _buildDetailRow(
            icon: Icons.phone_outlined,
            label: 'Số điện thoại',
            value: maintenance.garagePhone!,
          ),
        ],
        if (maintenance.serviceNotes != null &&
            maintenance.serviceNotes!.isNotEmpty) ...[
          const SizedBox(height: 12),
          _buildDetailRow(
            icon: Icons.note_outlined,
            label: 'Ghi chú',
            value: maintenance.serviceNotes!,
          ),
        ],
      ],
    );
  }
}
