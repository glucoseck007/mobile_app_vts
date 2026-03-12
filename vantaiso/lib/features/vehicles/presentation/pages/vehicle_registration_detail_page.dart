import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/widgets/loading_overlay.dart';
import '../../../../core/utils/error_toast.dart';
import '../../domain/entities/vehicle_registration.dart';
import '../providers/vehicles_provider.dart';
import '../widgets/registration_certificate_form.dart';

class VehicleRegistrationDetailPage extends ConsumerStatefulWidget {
  final int vehicleId;
  final String plateNumber;
  final bool initialEditMode;

  const VehicleRegistrationDetailPage({
    super.key,
    required this.vehicleId,
    required this.plateNumber,
    this.initialEditMode = false,
  });

  @override
  ConsumerState<VehicleRegistrationDetailPage> createState() =>
      _VehicleRegistrationDetailPageState();
}

class _VehicleRegistrationDetailPageState
    extends ConsumerState<VehicleRegistrationDetailPage> {
  late bool _isEditing;
  bool _isInitialized = false;

  @override
  void initState() {
    super.initState();
    _isEditing = widget.initialEditMode;
    _loadRegistrationData();
  }

  void _loadRegistrationData() {
    if (_isInitialized) return;
    _isInitialized = true;

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      try {
        ref
            .read(vehiclesControllerProvider.notifier)
            .loadVehicleRegistration(widget.vehicleId);
      } catch (e) {
        if (mounted) {
          print('Error loading registration data: $e');
        }
      }
    });
  }

  @override
  void didUpdateWidget(VehicleRegistrationDetailPage oldWidget) {
    super.didUpdateWidget(oldWidget);
    // Reset initialization flag if vehicleId changes
    if (oldWidget.vehicleId != widget.vehicleId) {
      _isInitialized = false;
      _loadRegistrationData();
    }
  }

  @override
  Widget build(BuildContext context) {
    final vehiclesState = ref.watch(vehiclesControllerProvider);
    final registration = vehiclesState.selectedVehicleRegistration;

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
      isLoading: vehiclesState.isLoadingRegistration,
      child: Scaffold(
        backgroundColor: Theme.of(context).colorScheme.surface,
        appBar: AppBar(
          title: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text('Giấy chứng nhận đăng kiểm'),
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
            if (registration != null && registration.isComplete && !_isEditing)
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
        body: registration == null
            ? _buildLoadingOrError(vehiclesState)
            : _buildContent(registration),
      ),
    );
  }

  Widget _buildLoadingOrError(VehiclesState state) {
    if (state.isLoadingRegistration) {
      return const Center(child: CircularProgressIndicator());
    }

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.description_outlined,
              size: 64,
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
            const SizedBox(height: 16),
            Text(
              'Chưa có thông tin đăng kiểm',
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Text(
              'Nhấn nút bên dưới để thêm thông tin đăng kiểm cho xe',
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
              label: const Text('Thêm thông tin đăng kiểm'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildContent(VehicleRegistration registration) {
    if (_isEditing || !registration.isComplete) {
      return _buildEditForm(registration);
    }
    return _buildViewMode(registration);
  }

  Widget _buildEditForm(VehicleRegistration registration) {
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
                      Icons.edit_document,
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
                          registration.isComplete
                              ? 'Chỉnh sửa thông tin đăng kiểm'
                              : 'Thêm thông tin đăng kiểm',
                          style: Theme.of(context).textTheme.titleMedium
                              ?.copyWith(fontWeight: FontWeight.bold),
                        ),
                        Text(
                          'Cập nhật giấy đăng kiểm xe',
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
              RegistrationCertificateForm(
                vehicleId: widget.vehicleId,
                registration: registration.isComplete ? registration : null,
                onSubmit: _handleRegistrationUpdate,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildViewMode(VehicleRegistration registration) {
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
                      Icons.verified_user,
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
                          'Thông tin đăng kiểm',
                          style: Theme.of(context).textTheme.titleLarge
                              ?.copyWith(fontWeight: FontWeight.bold),
                        ),
                        const SizedBox(height: 4),
                        _buildStatusChip(registration),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),

          // Registration Details Card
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
                    'Chi tiết đăng kiểm',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 16),
                  _buildDetailRow(
                    icon: Icons.calendar_today_outlined,
                    label: 'Ngày đăng kiểm',
                    value: registration.registrationDate.toString().split(
                      ' ',
                    )[0],
                  ),
                  const SizedBox(height: 12),
                  _buildDetailRow(
                    icon: Icons.event_outlined,
                    label: 'Ngày hết hạn',
                    value: registration.expiryDate.toString().split(' ')[0],
                    isExpiry: true,
                  ),
                  const SizedBox(height: 12),
                  _buildDetailRow(
                    icon: Icons.location_on_outlined,
                    label: 'Trung tâm đăng kiểm',
                    value: registration.centerName ?? 'Chưa cập nhật',
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),

          // Document Images Card
          _buildDocumentImagesCard(registration),
        ],
      ),
    );
  }

  Widget _buildStatusChip(VehicleRegistration registration) {
    // Normalize dates to start of day for accurate comparison
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final expiryDate = registration.expiryDate;

    // Handle null expiryDate
    if (expiryDate == null) {
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: Colors.grey[200],
          borderRadius: BorderRadius.circular(20),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.help_outline, size: 16, color: Colors.grey[700]),
            const SizedBox(width: 4),
            Text(
              'Chưa cập nhật',
              style: TextStyle(
                color: Colors.grey[700],
                fontSize: 12,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      );
    }

    final expiryDay = DateTime(
      expiryDate.year,
      expiryDate.month,
      expiryDate.day,
    );

    Color backgroundColor;
    Color textColor;
    String statusText;
    IconData icon;

    final daysUntilExpiry = expiryDay.difference(today).inDays;

    if (daysUntilExpiry < 0) {
      // Already expired
      backgroundColor = Colors.red[100]!;
      textColor = Colors.red[700]!;
      statusText = 'Đã hết hạn (${-daysUntilExpiry} ngày)';
      icon = Icons.error_outline;
    } else if (daysUntilExpiry == 0) {
      // Expires today - treat as expired
      backgroundColor = Colors.red[100]!;
      textColor = Colors.red[700]!;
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
        // Normalize dates to start of day for accurate comparison
        final now = DateTime.now();
        final today = DateTime(now.year, now.month, now.day);
        final expiryDay = DateTime(
          expiryDate.year,
          expiryDate.month,
          expiryDate.day,
        );
        final daysUntilExpiry = expiryDay.difference(today).inDays;

        if (daysUntilExpiry <= 0) {
          // Expired or expires today
          valueColor = Colors.red[700];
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

  Widget _buildDocumentImagesCard(VehicleRegistration registration) {
    final hasImages =
        registration.frontImageUrl != null || registration.backImageUrl != null;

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
              children: [
                Icon(
                  Icons.description,
                  color: Theme.of(context).colorScheme.primary,
                  size: 24,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'Giấy chứng nhận đăng kiểm',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                // Upload button
                OutlinedButton.icon(
                  onPressed: () {
                    setState(() {
                      _isEditing = true;
                    });
                  },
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
            const SizedBox(height: 16),
            _buildImagesGrid(registration),
          ],
        ),
      ),
    );
  }

  Widget _buildImagesGrid(VehicleRegistration registration) {
    final images = <Widget>[];

    if (registration.frontImageUrl != null) {
      images.add(_buildImageCard('Mặt trước', registration.frontImageUrl!));
    }

    if (registration.backImageUrl != null) {
      images.add(_buildImageCard('Mặt sau', registration.backImageUrl!));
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

  void _handleRegistrationUpdate() async {
    if (!mounted) return;

    try {
      await ref
          .read(vehiclesControllerProvider.notifier)
          .loadVehicleRegistration(widget.vehicleId);
    } catch (e) {
      if (mounted) {
        print('Error during registration update: $e');
      }
      return;
    }

    if (!mounted) return;

    setState(() {
      _isEditing = false;
    });

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Cập nhật thông tin đăng kiểm thành công'),
        backgroundColor: Colors.green,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }
}
