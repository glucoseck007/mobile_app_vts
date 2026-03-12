import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/widgets/loading_overlay.dart';
import '../../../../core/utils/error_toast.dart';
import '../../../../core/services/vehicle_registration_status_service.dart';
import '../../domain/entities/vehicle.dart';
import '../providers/vehicles_provider.dart';
import '../widgets/vehicle_type_section.dart';

class VehiclesPage extends ConsumerStatefulWidget {
  const VehiclesPage({super.key});

  @override
  ConsumerState<VehiclesPage> createState() => _VehiclesPageState();
}

class _VehiclesPageState extends ConsumerState<VehiclesPage> {
  final Map<VehicleType, bool> _expandedSections = {};
  final TextEditingController _searchController = TextEditingController();
  final TextEditingController _chassisController = TextEditingController();
  String? _selectedVehicleType;
  int? _manufactureYear;
  bool _isSearchExpanded = false;
  Timer? _debounceTimer;

  @override
  void initState() {
    super.initState();
    // Load vehicles when page initializes
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      try {
        final controller = ref.read(vehiclesControllerProvider.notifier);
        // Clear any selected vehicle detail when returning to vehicles list
        controller.clearSelectedVehicleDetail();
        controller.loadVehicles();
      } catch (e) {
        if (mounted) {
          print('Error during vehicles page initialization: $e');
        }
      }
    });
  }

  @override
  void dispose() {
    _debounceTimer?.cancel();
    _searchController.dispose();
    _chassisController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final vehiclesState = ref.watch(vehiclesControllerProvider);

    ref.listen(vehiclesControllerProvider, (previous, next) {
      if (!mounted) return;
      try {
        if (next.hasError && next.errorMessage != null) {
          ErrorToast.show(context, next.errorMessage!);
        }
      } catch (e) {
        print('Warning: Error in vehicles page listener: $e');
      }
    });

    return LoadingOverlay(
      isLoading: vehiclesState.isLoading,
      child: Scaffold(
        appBar: AppBar(
          leading: IconButton(
            icon: const Icon(Icons.arrow_back),
            onPressed: () => context.go('/'),
            tooltip: 'Quay về trang chủ',
          ),
          title: const Text('Phương tiện'),
          centerTitle: true,
          actions: [
            TextButton.icon(
              onPressed: () => _showAddVehicleInfo(),
              icon: const Icon(Icons.add),
              label: const Text('Thêm'),
              style: TextButton.styleFrom(
                foregroundColor: Theme.of(context).colorScheme.primary,
              ),
            ),
            const SizedBox(width: 8),
          ],
        ),
        body: Column(
          children: [
            _buildSearchFilters(),
            Expanded(
              child: vehiclesState.vehicles.isEmpty && !vehiclesState.isLoading
                  ? _buildEmptyState()
                  : _buildVehiclesList(vehiclesState),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    final isSearchActive =
        _searchController.text.isNotEmpty ||
        _chassisController.text.isNotEmpty ||
        _selectedVehicleType != null ||
        _manufactureYear != null;

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Stack(
              alignment: Alignment.center,
              children: [
                Icon(
                  isSearchActive ? Icons.search : Icons.directions_car_outlined,
                  size: 80,
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
                if (isSearchActive)
                  Positioned(
                    right: 0,
                    bottom: 0,
                    child: Container(
                      padding: const EdgeInsets.all(4),
                      decoration: BoxDecoration(
                        color: Colors.red.shade400,
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.close,
                        size: 24,
                        color: Colors.white,
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 24),
            Text(
              isSearchActive
                  ? 'Không tìm thấy phương tiện'
                  : 'Chưa có phương tiện nào',
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 12),
            Text(
              isSearchActive
                  ? 'Không tìm thấy phương tiện phù hợp.\nVui lòng thử tìm kiếm khác.'
                  : 'Bạn chưa đăng kiểm phương tiện nào.\nThêm phương tiện để quản lý thông tin.',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 32),
            if (!isSearchActive)
              ElevatedButton.icon(
                onPressed: () => _showAddVehicleInfo(),
                icon: const Icon(Icons.add),
                label: const Text('Thêm phương tiện'),
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 32,
                    vertical: 16,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildVehiclesList(VehiclesState state) {
    final vehiclesByType = state.vehiclesByType;

    if (vehiclesByType.isEmpty) {
      return _buildEmptyState();
    }

    return RefreshIndicator(
      onRefresh: () async {
        if (!mounted) return;
        try {
          await ref.read(vehiclesControllerProvider.notifier).loadVehicles();
        } catch (e) {
          if (mounted) {
            print('Error during vehicles refresh: $e');
          }
        }
      },
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // Status notifications banner
          ..._buildStatusNotifications(state.vehicles),
          _buildSummaryCard(state.vehicles),
          const SizedBox(height: 16), // Vehicle sections grouped by type
          ...VehicleType.values.map((vehicleType) {
            final vehicles = vehiclesByType[vehicleType] ?? [];
            if (vehicles.isEmpty) return const SizedBox.shrink();

            return Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: VehicleTypeSection(
                vehicleType: vehicleType,
                vehicles: vehicles,
                isExpanded: _expandedSections[vehicleType] ?? false,
                onToggleExpanded: () => _toggleSection(vehicleType),
                onVehicleTap: (vehicle) => _navigateToVehicleDetail(vehicle),
              ),
            );
          }),
        ],
      ),
    );
  }

  List<Widget> _buildStatusNotifications(List<Vehicle> vehicles) {
    return [
      // Use async widget to display registration issues
      Consumer(
        builder: (context, ref, child) {
          final issuesAsync = ref.watch(
            allVehicleRegistrationIssuesProvider(vehicles),
          );

          return issuesAsync.when(
            data: (issuesList) {
              if (issuesList.isEmpty) return const SizedBox.shrink();

              final List<Widget> notifications = [];

              // Add header
              notifications.add(
                Container(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  child: Row(
                    children: [
                      Icon(
                        Icons.priority_high,
                        color: Colors.red[600],
                        size: 20,
                      ),
                      const SizedBox(width: 8),
                      Text(
                        'Tình trạng đăng kiểm',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: Colors.red[600],
                        ),
                      ),
                    ],
                  ),
                ),
              );

              // Add issue banners
              for (final issue in issuesList) {
                notifications.add(
                  _buildNotificationBanner(
                    message: issue['message'] as String,
                    type: issue['type'] as String,
                    vehicleId: issue['vehicleId'] as int,
                    plateNumber: issue['plateNumber'] as String,
                  ),
                );
              }

              notifications.add(const SizedBox(height: 16));
              return Column(children: notifications);
            },
            loading: () => Container(
              padding: const EdgeInsets.symmetric(vertical: 8),
              child: Row(
                children: [
                  const SizedBox(
                    width: 16,
                    height: 16,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    'Đang kiểm tra tình trạng đăng kiểm...',
                    style: TextStyle(fontSize: 14, color: Colors.grey[600]),
                  ),
                ],
              ),
            ),
            error: (error, stack) => const SizedBox.shrink(),
          );
        },
      ),
    ];
  }

  Widget _buildNotificationBanner({
    required String message,
    required String type,
    required int vehicleId,
    required String plateNumber,
  }) {
    Color backgroundColor;
    Color textColor;
    Color borderColor;
    IconData icon;

    switch (type) {
      case 'expired':
        backgroundColor = Colors.red[50]!;
        textColor = Colors.red[900]!;
        borderColor = Colors.red[200]!;
        icon = Icons.error;
        break;
      case 'warning':
        backgroundColor = Colors.orange[50]!;
        textColor = Colors.orange[900]!;
        borderColor = Colors.orange[200]!;
        icon = Icons.warning;
        break;
      case 'incomplete':
      case 'missing':
        backgroundColor = Colors.blue[50]!;
        textColor = Colors.blue[900]!;
        borderColor = Colors.blue[200]!;
        icon = Icons.info_outline;
        break;
      case 'notify_missing':
        backgroundColor = Colors.amber[50]!;
        textColor = Colors.amber[900]!;
        borderColor = Colors.amber[200]!;
        icon = Icons.notifications_none;
        break;
      default:
        backgroundColor = Colors.grey[50]!;
        textColor = Colors.grey[800]!;
        borderColor = Colors.grey[200]!;
        icon = Icons.notifications;
    }

    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: borderColor, width: 1),
        boxShadow: [
          BoxShadow(
            color: borderColor.withOpacity(0.3),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () => context.go('/home/registration-centers'),
          borderRadius: BorderRadius.circular(12),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: borderColor.withOpacity(0.3),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Icon(icon, color: textColor, size: 20),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildFormattedMessage(message, textColor),
                      const SizedBox(height: 2),
                      Text(
                        'Nhấn để đặt lịch đăng kiểm ngay',
                        style: TextStyle(
                          color: textColor.withOpacity(0.7),
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ),
                Icon(
                  Icons.arrow_forward_ios,
                  color: textColor.withOpacity(0.7),
                  size: 16,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildFormattedMessage(String message, Color textColor) {
    // Check if message contains time information in parentheses
    final regex = RegExp(r'^(.*?)(\([^)]*\))$');
    final match = regex.firstMatch(message);

    if (match != null) {
      // Split the message into main part and time part
      final mainMessage = match.group(1)?.trim() ?? message;
      final timeInfo = match.group(2) ?? '';

      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            mainMessage,
            style: TextStyle(
              color: textColor,
              fontWeight: FontWeight.w600,
              fontSize: 14,
            ),
          ),
          if (timeInfo.isNotEmpty) ...[
            const SizedBox(height: 2),
            Text(
              timeInfo,
              style: TextStyle(
                color: textColor.withOpacity(0.8),
                fontWeight: FontWeight.w500,
                fontSize: 13,
              ),
            ),
          ],
        ],
      );
    } else {
      // If no parentheses found, show as single line
      return Text(
        message,
        style: TextStyle(
          color: textColor,
          fontWeight: FontWeight.w600,
          fontSize: 14,
        ),
      );
    }
  }

  Widget _buildSummaryCard(List<Vehicle> vehicles) {
    final Map<VehicleType, int> counts = {};
    for (final vehicle in vehicles) {
      counts[vehicle.vehicleType] = (counts[vehicle.vehicleType] ?? 0) + 1;
    }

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
                Icon(
                  Icons.dashboard,
                  color: Theme.of(context).colorScheme.primary,
                ),
                const SizedBox(width: 8),
                Text(
                  'Tổng quan phương tiện',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: _buildSummaryItem(
                    'Tổng số',
                    vehicles.length.toString(),
                    Icons.format_list_numbered,
                  ),
                ),
                ...VehicleType.values.map((type) {
                  final count = counts[type] ?? 0;
                  if (count == 0) return const SizedBox.shrink();
                  return Expanded(
                    child: _buildSummaryItem(
                      type.displayName,
                      count.toString(),
                      _getVehicleTypeIcon(type),
                    ),
                  );
                }),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSummaryItem(String label, String value, IconData icon) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Column(
        children: [
          Icon(icon, size: 24, color: Theme.of(context).colorScheme.secondary),
          const SizedBox(height: 4),
          Text(
            value,
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.bold,
              color: Theme.of(context).colorScheme.secondary,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            label,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSearchFilters() {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Thanh search với icon 3 chấm
          TextField(
            controller: _searchController,
            style: TextStyle(fontSize: 14, color: Colors.grey.shade800),
            decoration: InputDecoration(
              hintText: 'Tìm kiếm theo biển số xe...',
              hintStyle: TextStyle(fontSize: 14, color: Colors.grey.shade500),
              prefixIcon: Icon(
                Icons.search,
                size: 22,
                color: Colors.grey.shade600,
              ),
              suffixIcon: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (_searchController.text.isNotEmpty)
                    IconButton(
                      icon: Icon(
                        Icons.clear,
                        size: 20,
                        color: Colors.grey.shade600,
                      ),
                      onPressed: () {
                        setState(() {
                          _searchController.clear();
                        });
                        ref
                            .read(vehiclesControllerProvider.notifier)
                            .loadVehicles();
                      },
                    ),
                  IconButton(
                    icon: Icon(
                      Icons.more_vert,
                      size: 22,
                      color: Colors.grey.shade700,
                    ),
                    onPressed: () {
                      setState(() {
                        _isSearchExpanded = !_isSearchExpanded;
                      });
                    },
                  ),
                ],
              ),
              filled: true,
              fillColor: Colors.transparent,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(20),
                borderSide: BorderSide(color: Colors.grey.shade300),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(20),
                borderSide: BorderSide(color: Colors.grey.shade300),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(20),
                borderSide: BorderSide(
                  color: Theme.of(context).colorScheme.primary,
                  width: 1.5,
                ),
              ),
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 16,
                vertical: 14,
              ),
            ),
            onChanged: (value) {
              setState(() {}); // Rebuild để hiển thị nút clear

              // Cancel previous timer
              _debounceTimer?.cancel();

              // Set new timer for debouncing (500ms)
              _debounceTimer = Timer(const Duration(milliseconds: 500), () {
                if (mounted) {
                  _performSearch();
                }
              });
            },
            onSubmitted: (_) => _performSearch(),
          ),
          // Các bộ lọc mở rộng với animation
          AnimatedSize(
            duration: const Duration(milliseconds: 300),
            curve: Curves.easeInOut,
            child: _isSearchExpanded
                ? Column(
                    children: [
                      const SizedBox(height: 12),
                      // Số khung
                      TextField(
                        controller: _chassisController,
                        style: TextStyle(
                          fontSize: 14,
                          color: Colors.grey.shade800,
                        ),
                        decoration: InputDecoration(
                          labelText: 'Số khung',
                          labelStyle: TextStyle(
                            fontSize: 14,
                            color: Colors.grey.shade700,
                          ),
                          hintText: 'Nhập số khung',
                          hintStyle: TextStyle(
                            fontSize: 14,
                            color: Colors.grey.shade500,
                          ),
                          prefixIcon: Icon(
                            Icons.settings,
                            size: 20,
                            color: Colors.grey.shade600,
                          ),
                          filled: true,
                          fillColor: Colors.transparent,
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(20),
                            borderSide: BorderSide(color: Colors.grey.shade300),
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(20),
                            borderSide: BorderSide(color: Colors.grey.shade300),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(20),
                            borderSide: BorderSide(
                              color: Theme.of(context).colorScheme.primary,
                              width: 1.5,
                            ),
                          ),
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 12,
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          // Loại phương tiện
                          Expanded(
                            child: DropdownButtonFormField<String>(
                              initialValue: _selectedVehicleType,
                              decoration: InputDecoration(
                                labelText: 'Loại xe',
                                labelStyle: TextStyle(
                                  fontSize: 13,
                                  color: Colors.grey.shade700,
                                ),
                                prefixIcon: Icon(
                                  Icons.category,
                                  size: 20,
                                  color: Colors.grey.shade600,
                                ),
                                filled: true,
                                fillColor: Colors.transparent,
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(20),
                                  borderSide: BorderSide(
                                    color: Colors.grey.shade300,
                                  ),
                                ),
                                enabledBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(20),
                                  borderSide: BorderSide(
                                    color: Colors.grey.shade300,
                                  ),
                                ),
                                focusedBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(20),
                                  borderSide: BorderSide(
                                    color: Theme.of(
                                      context,
                                    ).colorScheme.primary,
                                    width: 1.5,
                                  ),
                                ),
                                contentPadding: const EdgeInsets.symmetric(
                                  horizontal: 12,
                                  vertical: 12,
                                ),
                              ),
                              style: TextStyle(
                                fontSize: 14,
                                color: Colors.grey.shade800,
                              ),
                              items: const [
                                DropdownMenuItem<String>(
                                  value: null,
                                  child: Text('Tất cả'),
                                ),
                                DropdownMenuItem<String>(
                                  value: 'CAR',
                                  child: Text('Ô tô'),
                                ),
                                DropdownMenuItem<String>(
                                  value: 'MOTORBIKE',
                                  child: Text('Xe máy'),
                                ),
                              ],
                              onChanged: (value) {
                                setState(() {
                                  _selectedVehicleType = value;
                                });
                              },
                            ),
                          ),
                          const SizedBox(width: 12),
                          // Năm sản xuất
                          Expanded(
                            child: TextField(
                              decoration: InputDecoration(
                                labelText: 'Năm SX',
                                labelStyle: TextStyle(
                                  fontSize: 13,
                                  color: Colors.grey.shade700,
                                ),
                                hintText: '2020',
                                hintStyle: TextStyle(
                                  fontSize: 13,
                                  color: Colors.grey.shade500,
                                ),
                                prefixIcon: Icon(
                                  Icons.calendar_today,
                                  size: 20,
                                  color: Colors.grey.shade600,
                                ),
                                filled: true,
                                fillColor: Colors.transparent,
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(20),
                                  borderSide: BorderSide(
                                    color: Colors.grey.shade300,
                                  ),
                                ),
                                enabledBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(20),
                                  borderSide: BorderSide(
                                    color: Colors.grey.shade300,
                                  ),
                                ),
                                focusedBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(20),
                                  borderSide: BorderSide(
                                    color: Theme.of(
                                      context,
                                    ).colorScheme.primary,
                                    width: 1.5,
                                  ),
                                ),
                                contentPadding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                  vertical: 12,
                                ),
                              ),
                              style: TextStyle(
                                fontSize: 14,
                                color: Colors.grey.shade800,
                              ),
                              keyboardType: TextInputType.number,
                              onChanged: (value) {
                                setState(() {
                                  _manufactureYear = value.isEmpty
                                      ? null
                                      : int.tryParse(value);
                                });
                              },
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          // Nút xóa bộ lọc
                          Expanded(
                            child: OutlinedButton.icon(
                              onPressed: () {
                                setState(() {
                                  _searchController.clear();
                                  _chassisController.clear();
                                  _selectedVehicleType = null;
                                  _manufactureYear = null;
                                });
                                ref
                                    .read(vehiclesControllerProvider.notifier)
                                    .loadVehicles();
                              },
                              icon: const Icon(Icons.clear, size: 18),
                              label: const Text('Xóa bộ lọc'),
                              style: OutlinedButton.styleFrom(
                                padding: const EdgeInsets.symmetric(
                                  vertical: 12,
                                ),
                                backgroundColor: Colors.grey.shade100,
                                foregroundColor: Colors.grey.shade700,
                                side: BorderSide(color: Colors.grey.shade400),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(20),
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          // Nút áp dụng bộ lọc
                          Expanded(
                            child: ElevatedButton.icon(
                              onPressed: _performSearch,
                              icon: const Icon(Icons.search, size: 18),
                              label: const Text('Áp dụng'),
                              style: ElevatedButton.styleFrom(
                                padding: const EdgeInsets.symmetric(
                                  vertical: 12,
                                ),
                                backgroundColor: Theme.of(
                                  context,
                                ).colorScheme.primary,
                                foregroundColor: Colors.white,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(20),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  )
                : const SizedBox.shrink(),
          ),
        ],
      ),
    );
  }

  void _performSearch() {
    final plateNumber = _searchController.text.trim();
    final chassisNumber = _chassisController.text.trim();

    ref
        .read(vehiclesControllerProvider.notifier)
        .searchVehicles(
          plateNumber: plateNumber.isNotEmpty ? plateNumber : null,
          chassisNumber: chassisNumber.isNotEmpty ? chassisNumber : null,
          manufactureYear: _manufactureYear,
          vehicleType: _selectedVehicleType,
        );
  }

  IconData _getVehicleTypeIcon(VehicleType type) {
    switch (type) {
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

  void _toggleSection(VehicleType vehicleType) {
    setState(() {
      _expandedSections[vehicleType] =
          !(_expandedSections[vehicleType] ?? false);
    });
  }

  void _navigateToVehicleDetail(Vehicle vehicle) {
    context.push('/vehicles/${vehicle.id}');
  }

  void _showAddVehicleInfo() {
    context.push('/vehicles/add');
  }
}
