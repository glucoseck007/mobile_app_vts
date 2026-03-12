import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/widgets/loading_overlay.dart';
import '../../../../core/utils/error_toast.dart';
import '../../domain/entities/vehicle_insurance_detail.dart';
import '../providers/vehicles_provider.dart';
import '../widgets/insurance_certificate_form.dart';

class VehicleInsuranceDetailPage extends ConsumerStatefulWidget {
  final int vehicleId;
  final String plateNumber;
  final bool initialEditMode;

  const VehicleInsuranceDetailPage({
    super.key,
    required this.vehicleId,
    required this.plateNumber,
    this.initialEditMode = false,
  });

  @override
  ConsumerState<VehicleInsuranceDetailPage> createState() =>
      _VehicleInsuranceDetailPageState();
}

class _VehicleInsuranceDetailPageState
    extends ConsumerState<VehicleInsuranceDetailPage> {
  bool _isEditing = false;
  bool _isInitialized = false;

  @override
  void initState() {
    super.initState();
    _isEditing = widget.initialEditMode;
    _loadInsuranceData();
  }

  void _loadInsuranceData() {
    if (_isInitialized) return;
    _isInitialized = true;

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      try {
        ref
            .read(vehiclesControllerProvider.notifier)
            .loadVehicleInsurance(widget.vehicleId);
      } catch (e) {
        if (mounted) {
          print('Error loading insurance data: $e');
        }
      }
    });
  }

  @override
  void didUpdateWidget(VehicleInsuranceDetailPage oldWidget) {
    super.didUpdateWidget(oldWidget);
    // Reset initialization flag if vehicleId changes
    if (oldWidget.vehicleId != widget.vehicleId) {
      _isInitialized = false;
      _loadInsuranceData();
    }
  }

  @override
  Widget build(BuildContext context) {
    final vehiclesState = ref.watch(vehiclesControllerProvider);
    final insurance = vehiclesState.selectedVehicleInsurance;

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
      isLoading: vehiclesState.isLoadingInsurance,
      child: Scaffold(
        backgroundColor: Theme.of(context).colorScheme.surface,
        appBar: AppBar(
          title: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text('Bảo hiểm TNDS'),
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
            if (insurance != null && insurance.isComplete && !_isEditing)
              TextButton(
                onPressed: () {
                  setState(() {
                    _isEditing = true;
                  });
                },
                child: const Text('Sửa'),
              ),
            if (_isEditing)
              TextButton(
                onPressed: () {
                  setState(() {
                    _isEditing = false;
                  });
                },
                child: const Text('Hủy'),
              ),
          ],
        ),
        body: insurance == null
            ? _buildLoadingOrError(vehiclesState)
            : _buildContent(insurance),
      ),
    );
  }

  Widget _buildLoadingOrError(VehiclesState state) {
    if (state.isLoadingInsurance) {
      return const Center(child: CircularProgressIndicator());
    }

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.shield_outlined,
              size: 64,
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
            const SizedBox(height: 16),
            Text(
              'Chưa có thông tin bảo hiểm',
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Text(
              'Nhấn nút bên dưới để thêm thông tin bảo hiểm cho xe',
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
              label: const Text('Thêm thông tin bảo hiểm'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildContent(VehicleInsuranceDetail insurance) {
    if (_isEditing || !insurance.isComplete) {
      return _buildEditForm(insurance);
    }
    return _buildViewMode(insurance);
  }

  Widget _buildEditForm(VehicleInsuranceDetail insurance) {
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
                      Icons.shield,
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
                          insurance.isComplete
                              ? 'Chỉnh sửa thông tin bảo hiểm'
                              : 'Thêm thông tin bảo hiểm',
                          style: Theme.of(context).textTheme.titleLarge
                              ?.copyWith(fontWeight: FontWeight.bold),
                        ),
                        Text(
                          'Cập nhật giấy chứng nhận bảo hiểm xe',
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
              InsuranceCertificateForm(
                vehicleId: widget.vehicleId,
                insurance: insurance, // Always pass insurance for update mode
                onSubmit: _handleInsuranceUpdate,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildViewMode(VehicleInsuranceDetail insurance) {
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
                      Icons.shield,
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
                          'Thông tin bảo hiểm',
                          style: Theme.of(context).textTheme.titleLarge
                              ?.copyWith(fontWeight: FontWeight.bold),
                        ),
                        const SizedBox(height: 4),
                        _buildStatusChip(insurance),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),

          // Insurance Details Card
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
                    'Chi tiết bảo hiểm',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 16),
                  _buildDetailRow(
                    icon: Icons.calendar_today_outlined,
                    label: 'Ngày có hiệu lực',
                    value: insurance.issueDate.toString().split(' ')[0],
                  ),
                  const SizedBox(height: 12),
                  _buildDetailRow(
                    icon: Icons.event_outlined,
                    label: 'Ngày hết hạn',
                    value: insurance.expiryDate.toString().split(' ')[0],
                    isExpiry: true,
                  ),
                  const SizedBox(height: 12),
                  _buildDetailRow(
                    icon: Icons.notifications_outlined,
                    label: 'Nhắc nhở trước',
                    value: '${insurance.notifyDays} ngày',
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),

          // Images Card
          if (insurance.frontImageUrl != null || insurance.backImageUrl != null)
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
                      'Hình ảnh giấy tờ',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 16),
                    _buildImagesGrid(insurance),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildStatusChip(VehicleInsuranceDetail insurance) {
    final now = DateTime.now();
    final expiryDate = insurance.expiryDate;

    Color backgroundColor;
    Color textColor;
    String statusText;
    IconData icon;

    // Handle null expiryDate
    if (expiryDate == null) {
      backgroundColor = Theme.of(context).colorScheme.surfaceContainerHighest;
      textColor = Theme.of(context).colorScheme.onSurfaceVariant;
      statusText = 'Chưa cập nhật';
      icon = Icons.help_outline;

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
              style: TextStyle(
                color: textColor,
                fontSize: 12,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      );
    }

    final daysUntilExpiry = expiryDate.difference(now).inDays;

    if (daysUntilExpiry < 0) {
      backgroundColor = Theme.of(context).colorScheme.errorContainer;
      textColor = Theme.of(context).colorScheme.onErrorContainer;
      statusText = 'Đã hết hạn';
      icon = Icons.error_outline;
    } else if (daysUntilExpiry <= 15) {
      backgroundColor = Theme.of(context).colorScheme.tertiaryContainer;
      textColor = Theme.of(context).colorScheme.onTertiaryContainer;
      statusText = 'Sắp hết hạn ($daysUntilExpiry ngày)';
      icon = Icons.warning_amber_outlined;
    } else {
      backgroundColor = Theme.of(context).colorScheme.secondaryContainer;
      textColor = Theme.of(context).colorScheme.onSecondaryContainer;
      statusText = 'Còn hiệu lực ($daysUntilExpiry ngày)';
      icon = Icons.check_circle_outline;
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
    bool isExpiry = false,
  }) {
    Color? valueColor;
    if (isExpiry) {
      try {
        final expiryDate = DateTime.parse(value);
        final daysUntilExpiry = expiryDate.difference(DateTime.now()).inDays;

        if (daysUntilExpiry < 0) {
          valueColor = Theme.of(context).colorScheme.error;
        } else if (daysUntilExpiry <= 15) {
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

  Widget _buildImagesGrid(VehicleInsuranceDetail insurance) {
    final images = <Widget>[];

    if (insurance.frontImageUrl != null) {
      images.add(_buildImageCard('Mặt trước', insurance.frontImageUrl!));
    }

    if (insurance.backImageUrl != null) {
      images.add(_buildImageCard('Mặt sau', insurance.backImageUrl!));
    }

    return Column(
      children: [
        if (images.length == 1)
          images.first
        else if (images.length == 2)
          Row(
            children: [
              Expanded(child: images[0]),
              const SizedBox(width: 12),
              Expanded(child: images[1]),
            ],
          ),
      ],
    );
  }

  Widget _buildImageCard(String title, String imageUrl) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
            fontWeight: FontWeight.w500,
            color: Theme.of(context).colorScheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 8),
        ClipRRect(
          borderRadius: BorderRadius.circular(12),
          child: AspectRatio(
            aspectRatio: 1.6,
            child: Image.network(
              imageUrl,
              fit: BoxFit.cover,
              loadingBuilder: (context, child, loadingProgress) {
                if (loadingProgress == null) return child;
                return Container(
                  decoration: BoxDecoration(
                    color: Theme.of(context).colorScheme.surfaceContainerHighest,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Center(
                    child: CircularProgressIndicator(
                      value: loadingProgress.expectedTotalBytes != null
                          ? loadingProgress.cumulativeBytesLoaded /
                                loadingProgress.expectedTotalBytes!
                          : null,
                      strokeWidth: 2.0,
                    ),
                  ),
                );
              },
              errorBuilder: (context, error, stackTrace) {
                return Container(
                  decoration: BoxDecoration(
                    color: Theme.of(context).colorScheme.surfaceContainerHighest,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.broken_image_outlined,
                        color: Theme.of(context).colorScheme.onSurfaceVariant,
                        size: 32,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Không thể tải ảnh',
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: Theme.of(context).colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
        ),
      ],
    );
  }

  void _handleInsuranceUpdate() async {
    if (!mounted) return;

    try {
      await ref
          .read(vehiclesControllerProvider.notifier)
          .loadVehicleInsurance(widget.vehicleId);
    } catch (e) {
      if (mounted) {
        print('Error during insurance update: $e');
      }
      return;
    }

    if (!mounted) return;

    setState(() {
      _isEditing = false;
    });

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Cập nhật thông tin bảo hiểm thành công'),
        backgroundColor: Colors.green,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }
}
