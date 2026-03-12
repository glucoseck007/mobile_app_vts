import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/error/api_error.dart';
import '../../../../core/error/error_code_mapper.dart';
import '../../../../core/widgets/loading_overlay.dart';
import '../../../../core/utils/error_toast.dart';
import '../../domain/entities/vehicle_detail.dart';
import '../providers/vehicles_provider.dart';
import '../widgets/vehicle_info_card.dart';
import '../widgets/inspection_info_card.dart';
import '../widgets/maintenance_info_card.dart';
import '../widgets/insurance_info_card.dart';
import '../widgets/complete_vehicle_info_form.dart';
import '../../../profile/presentation/providers/vehicle_registration_provider.dart';

class VehicleDetailPage extends ConsumerStatefulWidget {
  final int vehicleId;

  const VehicleDetailPage({super.key, required this.vehicleId});

  @override
  ConsumerState<VehicleDetailPage> createState() => _VehicleDetailPageState();
}

class _VehicleDetailPageState extends ConsumerState<VehicleDetailPage> {
  bool _isInitialized = false;

  @override
  void initState() {
    super.initState();
    _loadVehicleData();
  }

  void _loadVehicleData() {
    if (_isInitialized) return;
    _isInitialized = true;

    // Load vehicle detail and separate registration/insurance data when page initializes
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return; // Check if widget is still mounted
      try {
        final controller = ref.read(vehiclesControllerProvider.notifier);
        controller.loadVehicleDetail(widget.vehicleId);
        controller.loadVehicleRegistration(widget.vehicleId);
        controller.loadVehicleInsurance(widget.vehicleId);
        _loadMaintenanceDetailIfAvailable();
      } catch (e) {
        // Handle any errors during initial loading
        if (mounted) {
          print('Error during initial loading: $e');
        }
      }
    });
  }

  @override
  void didUpdateWidget(VehicleDetailPage oldWidget) {
    super.didUpdateWidget(oldWidget);
    // Reset initialization flag if vehicleId changes
    if (oldWidget.vehicleId != widget.vehicleId) {
      _isInitialized = false;
      _loadVehicleData();
    }
  }

  void _loadMaintenanceDetailIfAvailable() async {
    try {
      final vehiclesState = ref.read(vehiclesControllerProvider);
      final vehicle = vehiclesState.vehicles.firstWhere(
        (v) => v.id == widget.vehicleId,
        orElse: () => throw Exception('Vehicle not found'),
      );

      if (vehicle.maintenanceId != null) {
        final controller = ref.read(vehiclesControllerProvider.notifier);
        // Use the new method that calls /vehicles/{vehicleId}/maintenance
        controller.loadVehicleMaintenanceStatus(widget.vehicleId);
      }
    } catch (e) {
      // Silently handle errors - maintenance data is optional
      if (mounted) {
        print('Could not load maintenance detail: $e');
      }
    }
  }

  @override
  void dispose() {
    // Note: We intentionally don't clear the selected vehicle detail here
    // to avoid "Cannot use ref after disposal" errors.
    // The state will be cleared when navigating to another vehicle detail
    // or can be cleared manually from the vehicles list page if needed.
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final vehiclesState = ref.watch(vehiclesControllerProvider);
    final vehicleDetail = vehiclesState.selectedVehicleDetail;
    ref.watch(myVehicleRegistrationsProvider);

    ref.listen(vehiclesControllerProvider, (previous, next) {
      if (!mounted) return; // Check if widget is still mounted

      // Use a try-catch to handle any disposal-related errors
      try {
        if (next.hasError && next.errorMessage != null) {
          ErrorToast.show(context, next.errorMessage!);
        }
      } catch (e) {
        // Ignore errors that might occur during or after disposal
        print('Warning: Error in vehicles provider listener: $e');
      }
    });

    return LoadingOverlay(
      isLoading: vehiclesState.isLoadingDetail,
      child: Scaffold(
        appBar: AppBar(
          title: Text(vehicleDetail?.plateNumber ?? 'Chi tiết phương tiện'),
          centerTitle: true,
          actions: [
            TextButton(
              onPressed: () => _showDeleteConfirmDialog(context),
              child: const Text('Xóa', style: TextStyle(color: Colors.red)),
            ),
          ],
        ),
        body: vehicleDetail == null
            ? _buildLoadingOrError(vehiclesState)
            : _buildVehicleDetail(vehiclesState, vehicleDetail),
      ),
    );
  }

  Widget _buildLoadingOrError(VehiclesState state) {
    if (state.isLoadingDetail) {
      return const Center(child: CircularProgressIndicator());
    }

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.error_outline,
              size: 64,
              color: Theme.of(context).colorScheme.error,
            ),
            const SizedBox(height: 16),
            Text(
              'Không thể tải thông tin phương tiện',
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                color: Theme.of(context).colorScheme.error,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: () {
                if (!mounted) return;
                try {
                  ref
                      .read(vehiclesControllerProvider.notifier)
                      .loadVehicleDetail(widget.vehicleId);
                } catch (e) {
                  if (mounted) {
                    print('Error during retry: $e');
                  }
                }
              },
              child: const Text('Thử lại'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildVehicleDetail(
    VehiclesState vehiclesState,
    VehicleDetail vehicleDetail,
  ) {
    return RefreshIndicator(
      onRefresh: () async {
        if (!mounted) return;
        try {
          await ref
              .read(vehiclesControllerProvider.notifier)
              .loadVehicleDetail(widget.vehicleId);
        } catch (e) {
          // Handle errors gracefully during refresh
          if (mounted) {
            print('Error during refresh: $e');
          }
        }
      },
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // Basic vehicle info
          VehicleInfoCard(
            vehicleDetail: vehicleDetail,
            registration: vehiclesState.selectedVehicleRegistration,
            onEditDetails: () => _showVehicleDetailForm(vehicleDetail),
          ),
          const SizedBox(height: 16),

          // Document Images Section
          _buildDocumentImagesSection(vehiclesState),
          const SizedBox(height: 16),

          // Inspection info (if available)
          if (vehicleDetail.inspection != null) ...[
            InspectionInfoCard(inspection: vehicleDetail.inspection!),
            const SizedBox(height: 16),
          ],

          // Maintenance info (if available)
          if (vehicleDetail.maintenance != null) ...[
            MaintenanceInfoCard(maintenance: vehicleDetail.maintenance!),
            const SizedBox(height: 16),
          ],

          // Insurance info (if available)
          if (vehicleDetail.insurance != null) ...[
            InsuranceInfoCard(insurance: vehicleDetail.insurance!),
            const SizedBox(height: 16),
          ],

          // Quick Actions Section
          Text(
            'Thông tin chi tiết',
            style: Theme.of(
              context,
            ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 16),

          // Registration Section Card
          _buildNavigationCard(
            title: 'Giấy chứng nhận đăng kiểm',
            subtitle: _getRegistrationStatus(
              vehiclesState,
              vehicleDetail.plateNumber,
            ),
            icon: Icons.verified_user,
            onTap: () {
              context.push(
                '/vehicles/${widget.vehicleId}/registration?plate=${Uri.encodeComponent(vehicleDetail.plateNumber)}',
              );
            },
            status: _getRegistrationStatusType(vehiclesState),
          ),
          const SizedBox(height: 12),

          // Insurance Section Card
          _buildNavigationCard(
            title: 'Chi tiết Bảo hiểm Trách nhiệm dân sự',
            subtitle: _getInsuranceStatus(
              vehiclesState,
              vehicleDetail.plateNumber,
            ),
            icon: Icons.shield,
            onTap: () {
              context.push(
                '/vehicles/${widget.vehicleId}/insurance?plate=${Uri.encodeComponent(vehicleDetail.plateNumber)}&edit=true',
              );
            },
            status: _getInsuranceStatusType(vehiclesState),
          ),
          const SizedBox(height: 12),

          // Maintenance Section Card
          _buildNavigationCard(
            title: 'Thông tin bảo dưỡng',
            subtitle: _getMaintenanceStatus(vehicleDetail),
            icon: Icons.build,
            onTap: () {
              context.push(
                '/vehicles/${widget.vehicleId}/maintenance?plate=${Uri.encodeComponent(vehicleDetail.plateNumber)}',
              );
            },
            status: _getMaintenanceStatusType(vehicleDetail),
          ),
        ],
      ),
    );
  }

  // Navigation card widget
  Widget _buildNavigationCard({
    required String title,
    required String subtitle,
    required IconData icon,
    required VoidCallback onTap,
    required String status,
  }) {
    Color statusColor;
    Color iconColor;

    switch (status) {
      case 'complete':
        statusColor = Colors.green;
        iconColor = Colors.green;
        break;
      case 'incomplete':
        statusColor = Colors.orange;
        iconColor = Colors.orange;
        break;
      case 'expired':
        statusColor = Colors.red;
        iconColor = Colors.red;
        break;
      default:
        statusColor = Colors.grey;
        iconColor = Colors.grey;
    }

    return Card(
      elevation: 2,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(8),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: iconColor.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(24),
                ),
                child: Icon(icon, color: iconColor, size: 24),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      subtitle,
                      style: Theme.of(
                        context,
                      ).textTheme.bodyMedium?.copyWith(color: statusColor),
                    ),
                  ],
                ),
              ),
              Icon(Icons.arrow_forward_ios, color: Colors.grey[400], size: 16),
            ],
          ),
        ),
      ),
    );
  }

  // Document Images Section (Registration + Insurance)
  Widget _buildDocumentImagesSection(VehiclesState vehiclesState) {
    return Column(
      children: [
        // Registration Certificate Images
        if (vehiclesState.selectedVehicleRegistration != null)
          _buildDocumentCard(
            title: 'Giấy chứng nhận đăng kiểm',
            frontImageUrl:
                vehiclesState.selectedVehicleRegistration!.frontImageUrl,
            backImageUrl:
                vehiclesState.selectedVehicleRegistration!.backImageUrl,
            onUpload: () {
              context.push(
                '/vehicles/${widget.vehicleId}/registration?plate=${Uri.encodeComponent(vehiclesState.selectedVehicleDetail!.plateNumber)}&edit=true',
              );
            },
          ),
        const SizedBox(height: 16),
        // Insurance Certificate Images
        if (vehiclesState.selectedVehicleInsurance != null)
          _buildDocumentCard(
            title: 'Bảo hiểm TNDS',
            frontImageUrl:
                vehiclesState.selectedVehicleInsurance!.frontImageUrl,
            backImageUrl: vehiclesState.selectedVehicleInsurance!.backImageUrl,
            onUpload: () {
              context.push(
                '/vehicles/${widget.vehicleId}/insurance?plate=${Uri.encodeComponent(vehiclesState.selectedVehicleDetail!.plateNumber)}&edit=true',
              );
            },
          ),
      ],
    );
  }

  // Document Card Widget (for both registration and insurance)
  Widget _buildDocumentCard({
    required String title,
    required String? frontImageUrl,
    required String? backImageUrl,
    required VoidCallback onUpload,
  }) {
    final hasImages = frontImageUrl != null || backImageUrl != null;

    return Card(
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  Icons.description,
                  color: Theme.of(context).colorScheme.primary,
                  size: 24,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    title,
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                // Upload button
                OutlinedButton.icon(
                  onPressed: onUpload,
                  icon: Icon(hasImages ? Icons.edit : Icons.upload, size: 18),
                  label: Text(
                    hasImages ? 'Cập nhật' : 'Tải lên',
                    style: const TextStyle(fontSize: 13),
                  ),
                  style: OutlinedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 8,
                    ),
                  ),
                ),
              ],
            ),
            // Only show images section if at least one image exists
            if (hasImages) ...[
              const SizedBox(height: 16),
              Row(
                children: [
                  // Front Image
                  Expanded(
                    child: _buildImagePreview(
                      imageUrl: frontImageUrl,
                      label: 'Mặt trước',
                      onTap: () {
                        if (frontImageUrl != null) {
                          _showFullScreenImage(
                            frontImageUrl,
                            '$title - Mặt trước',
                          );
                        }
                      },
                    ),
                  ),
                  const SizedBox(width: 12),
                  // Back Image
                  Expanded(
                    child: _buildImagePreview(
                      imageUrl: backImageUrl,
                      label: 'Mặt sau',
                      onTap: () {
                        if (backImageUrl != null) {
                          _showFullScreenImage(
                            backImageUrl,
                            '$title - Mặt sau',
                          );
                        }
                      },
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

  Widget _buildImagePreview({
    required String? imageUrl,
    required String label,
    required VoidCallback onTap,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
            color: Theme.of(context).colorScheme.onSurfaceVariant,
            fontWeight: FontWeight.w500,
          ),
        ),
        const SizedBox(height: 8),
        InkWell(
          onTap: imageUrl != null ? onTap : null,
          borderRadius: BorderRadius.circular(8),
          child: Container(
            height: 120,
            decoration: BoxDecoration(
              color: imageUrl != null ? Colors.grey[100] : Colors.grey[200],
              borderRadius: BorderRadius.circular(8),
              border: Border.all(
                color: imageUrl != null
                    ? Theme.of(context).colorScheme.primary
                    : Colors.grey[300]!,
                width: 2,
              ),
            ),
            child: imageUrl != null
                ? ClipRRect(
                    borderRadius: BorderRadius.circular(6),
                    child: Image.network(
                      imageUrl,
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) {
                        return Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                Icons.broken_image,
                                color: Colors.grey[400],
                                size: 32,
                              ),
                              const SizedBox(height: 4),
                              Text(
                                'Không thể tải',
                                style: TextStyle(
                                  color: Colors.grey[600],
                                  fontSize: 10,
                                ),
                              ),
                            ],
                          ),
                        );
                      },
                      loadingBuilder: (context, child, loadingProgress) {
                        if (loadingProgress == null) return child;
                        return Center(
                          child: CircularProgressIndicator(
                            value: loadingProgress.expectedTotalBytes != null
                                ? loadingProgress.cumulativeBytesLoaded /
                                      loadingProgress.expectedTotalBytes!
                                : null,
                          ),
                        );
                      },
                    ),
                  )
                : Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.add_photo_alternate,
                          color: Colors.grey[400],
                          size: 32,
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Chưa có ảnh',
                          style: TextStyle(
                            color: Colors.grey[600],
                            fontSize: 10,
                          ),
                        ),
                      ],
                    ),
                  ),
          ),
        ),
      ],
    );
  }

  void _showFullScreenImage(String imageUrl, String title) {
    showDialog(
      context: context,
      barrierDismissible: true,
      builder: (BuildContext context) {
        return Dialog(
          backgroundColor: Colors.black,
          insetPadding: const EdgeInsets.all(0),
          child: Stack(
            children: [
              // Full screen image
              Center(
                child: InteractiveViewer(
                  minScale: 0.5,
                  maxScale: 4.0,
                  child: Image.network(
                    imageUrl,
                    fit: BoxFit.contain,
                    errorBuilder: (context, error, stackTrace) {
                      return const Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.broken_image,
                              color: Colors.white,
                              size: 64,
                            ),
                            SizedBox(height: 16),
                            Text(
                              'Không thể tải ảnh',
                              style: TextStyle(color: Colors.white),
                            ),
                          ],
                        ),
                      );
                    },
                    loadingBuilder: (context, child, loadingProgress) {
                      if (loadingProgress == null) return child;
                      return Center(
                        child: CircularProgressIndicator(
                          value: loadingProgress.expectedTotalBytes != null
                              ? loadingProgress.cumulativeBytesLoaded /
                                    loadingProgress.expectedTotalBytes!
                              : null,
                          color: Colors.white,
                        ),
                      );
                    },
                  ),
                ),
              ),
              // Close button and title
              Positioned(
                top: 0,
                left: 0,
                right: 0,
                child: Container(
                  padding: EdgeInsets.only(
                    top: MediaQuery.of(context).padding.top + 8,
                    left: 8,
                    right: 8,
                    bottom: 16,
                  ),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        Colors.black.withOpacity(0.7),
                        Colors.transparent,
                      ],
                    ),
                  ),
                  child: Row(
                    children: [
                      IconButton(
                        icon: const Icon(Icons.close, color: Colors.white),
                        onPressed: () => Navigator.of(context).pop(),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        title,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  // Status helper methods
  String _getRegistrationStatus(
    VehiclesState vehiclesState,
    String plateNumber,
  ) {
    if (vehiclesState.selectedVehicleRegistration == null) {
      return 'Chưa cập nhật thông tin đăng kiểm';
    }

    final registration = vehiclesState.selectedVehicleRegistration!;
    if (!registration.isComplete) {
      return 'Xe $plateNumber cần thiết lập để được nhắc nhở ngày sắp đến hạn đăng kiểm';
    }

    // Normalize dates to start of day for accurate comparison
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final expiry = registration.expiryDate;

    // Handle null expiryDate
    if (expiry == null) {
      return 'Xe $plateNumber cần thiết lập ngày hết hạn đăng kiểm';
    }

    final expiryDay = DateTime(expiry.year, expiry.month, expiry.day);
    final daysUntilExpiry = expiryDay.difference(today).inDays;

    if (daysUntilExpiry < 0) {
      return 'Đã hết hạn ${-daysUntilExpiry} ngày';
    } else if (daysUntilExpiry == 0) {
      return 'Đã hết hạn';
    } else if (daysUntilExpiry <= 15) {
      return 'Sắp hết hạn ($daysUntilExpiry ngày)';
    }

    return 'Thông tin đầy đủ';
  }

  String _getRegistrationStatusType(VehiclesState vehiclesState) {
    if (vehiclesState.selectedVehicleRegistration == null) {
      return 'incomplete';
    }

    final registration = vehiclesState.selectedVehicleRegistration!;
    if (!registration.isComplete) {
      return 'incomplete';
    }

    // Normalize dates to start of day for accurate comparison
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final expiry = registration.expiryDate;

    // Handle null expiryDate
    if (expiry == null) {
      return 'incomplete';
    }

    final expiryDay = DateTime(expiry.year, expiry.month, expiry.day);
    final daysUntilExpiry = expiryDay.difference(today).inDays;

    if (daysUntilExpiry < 0) {
      return 'expired';
    } else if (daysUntilExpiry == 0) {
      return 'expired';
    } else if (daysUntilExpiry <= 15) {
      return 'incomplete';
    }

    return 'complete';
  }

  String _getInsuranceStatus(VehiclesState vehiclesState, String plateNumber) {
    if (vehiclesState.selectedVehicleInsurance == null) {
      return 'Chưa cập nhật thông tin bảo hiểm';
    }

    final insurance = vehiclesState.selectedVehicleInsurance!;
    if (!insurance.isComplete) {
      return 'Xe $plateNumber cần thiết lập để được nhắc nhở ngày sắp đến hạn bảo hiểm';
    }

    // Normalize dates to start of day for accurate comparison
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final expiry = insurance.expiryDate;

    // Handle null expiryDate
    if (expiry == null) {
      return 'Xe $plateNumber cần thiết lập ngày hết hạn bảo hiểm';
    }

    final expiryDay = DateTime(expiry.year, expiry.month, expiry.day);
    final daysUntilExpiry = expiryDay.difference(today).inDays;

    if (daysUntilExpiry < 0) {
      return 'Đã hết hạn ${-daysUntilExpiry} ngày';
    } else if (daysUntilExpiry == 0) {
      return 'Đã hết hạn';
    } else if (daysUntilExpiry <= 15) {
      return 'Sắp hết hạn ($daysUntilExpiry ngày)';
    }

    return 'Thông tin đầy đủ';
  }

  String _getInsuranceStatusType(VehiclesState vehiclesState) {
    if (vehiclesState.selectedVehicleInsurance == null) {
      return 'incomplete';
    }

    final insurance = vehiclesState.selectedVehicleInsurance!;
    if (!insurance.isComplete) {
      return 'incomplete';
    }

    // Normalize dates to start of day for accurate comparison
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final expiry = insurance.expiryDate;

    // Handle null expiryDate
    if (expiry == null) {
      return 'incomplete';
    }

    final expiryDay = DateTime(expiry.year, expiry.month, expiry.day);
    final daysUntilExpiry = expiryDay.difference(today).inDays;

    if (daysUntilExpiry < 0) {
      return 'expired';
    } else if (daysUntilExpiry == 0) {
      return 'expired';
    } else if (daysUntilExpiry <= 15) {
      return 'incomplete';
    }

    return 'complete';
  }

  String _getMaintenanceStatus(VehicleDetail vehicleDetail) {
    // For now, return a simple status since we need to check the actual maintenance structure
    return 'Xem chi tiết bảo dưỡng';
  }

  String _getMaintenanceStatusType(VehicleDetail vehicleDetail) {
    // Return default status
    return 'complete';
  }

  void _showDeleteConfirmDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (BuildContext dialogContext) {
        return AlertDialog(
          title: const Text('Xác nhận xóa'),
          content: const Text(
            'Bạn có chắc chắn muốn xóa phương tiện này? '
            'Hành động này không thể hoàn tác.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(),
              child: const Text('Hủy'),
            ),
            TextButton(
              onPressed: () async {
                Navigator.of(dialogContext).pop();
                await _deleteVehicle();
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

  Future<void> _deleteVehicle() async {
    try {
      await ref
          .read(vehiclesControllerProvider.notifier)
          .deleteVehicle(widget.vehicleId);

      if (mounted) {
        // Show success message
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Đã xóa phương tiện thành công'),
            backgroundColor: Colors.green,
          ),
        );

        // Navigate back to vehicles list
        context.pop();
      }
    } catch (e) {
      if (mounted) {
        final localized = e is ApiError
            ? e.when(
                networkError: (m) => m,
                serverError: (m, _) => m,
                validationError: (m, _) => m,
                authenticationError: (m) => m,
                accountNotActivated: (m) => m,
                specificError: (m, code) =>
                    ErrorCodeMapper.getUserMessage(code, m),
                unknownError: (m) => m,
              )
            : e.toString();

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(localized), backgroundColor: Colors.red),
        );
      }
    }
  }

  Future<void> _showVehicleDetailForm(VehicleDetail vehicleDetail) async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => CompleteVehicleInfoForm(
          vehicleDetail: vehicleDetail,
          onCompleted: () {
            Navigator.pop(context, true);
          },
        ),
      ),
    );

    // Refresh vehicle details if form was completed successfully
    if (result == true && mounted) {
      final controller = ref.read(vehiclesControllerProvider.notifier);
      controller.loadVehicleDetail(widget.vehicleId);
      controller.loadVehicleRegistration(widget.vehicleId);
      controller.loadVehicleInsurance(widget.vehicleId);
      _loadMaintenanceDetailIfAvailable();
    }
  }
}
