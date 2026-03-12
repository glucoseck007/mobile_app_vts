import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:io';
import '../../../../core/widgets/loading_overlay.dart';
import '../../../../core/utils/error_toast.dart';
import '../../../vehicles/domain/entities/vehicle.dart';
import '../../../vehicles/presentation/providers/vehicles_provider.dart';
import '../providers/vehicle_registration_provider.dart';

class VehicleRegistrationUploadPage extends ConsumerStatefulWidget {
  final Vehicle vehicle;

  const VehicleRegistrationUploadPage({super.key, required this.vehicle});

  @override
  ConsumerState<VehicleRegistrationUploadPage> createState() =>
      _VehicleRegistrationUploadPageState();
}

class _VehicleRegistrationUploadPageState
    extends ConsumerState<VehicleRegistrationUploadPage> {
  final _formKey = GlobalKey<FormState>();
  final ImagePicker _picker = ImagePicker();

  // Form controllers for new fields
  late final TextEditingController _plateNumberController;
  final _brandController = TextEditingController();
  final _modelController = TextEditingController();
  final _chassisNumberController = TextEditingController();
  final _engineNumberController = TextEditingController();
  final _colorController = TextEditingController();
  final _manufactureYearController = TextEditingController();
  final _manufactureCountryController = TextEditingController();

  File? _frontImage;
  File? _backImage;

  @override
  void initState() {
    super.initState();
    _plateNumberController = TextEditingController(
      text: widget.vehicle.plateNumber.trim().toUpperCase(),
    );
  }

  @override
  void dispose() {
    _plateNumberController.dispose();
    _brandController.dispose();
    _modelController.dispose();
    _chassisNumberController.dispose();
    _engineNumberController.dispose();
    _colorController.dispose();
    _manufactureYearController.dispose();
    _manufactureCountryController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final registrationState = ref.watch(vehicleRegistrationControllerProvider);

    ref.listen(vehicleRegistrationControllerProvider, (previous, next) {
      if (next.hasError && next.errorMessage != null) {
        ErrorToast.show(context, next.errorMessage!);
      }
      if (previous?.isLoading == true &&
          next.isLoading == false &&
          !next.hasError) {
        // Success feedback
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Đăng ký xe thành công'),
            backgroundColor: Colors.green,
          ),
        );
        // Delay navigation to avoid conflicts with bottom navigation
        Future.delayed(const Duration(milliseconds: 100), () async {
          if (mounted && context.canPop()) {
            try {
              ref.invalidate(myVehicleRegistrationsProvider);
              await ref.read(vehiclesControllerProvider.notifier).loadVehicles();
            } catch (e) {
              print('Warning: failed to refresh vehicles after registration: $e');
            }
            context.pop();
          }
        });
      }
    });

    return LoadingOverlay(
      isLoading: registrationState.isLoading,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Đăng ký xe'),
          centerTitle: true,
          elevation: 0,
        ),
        body: Form(
          key: _formKey,
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildVehicleInfoCard(),
                const SizedBox(height: 24),
                _buildVehicleDetailsForm(),
                const SizedBox(height: 24),
                _buildInstructionCard(),
                const SizedBox(height: 24),
                _buildImageUploadSection(),
                const SizedBox(height: 32),
                _buildSubmitButton(),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildVehicleInfoCard() {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: _getVehicleTypeColor(
                  widget.vehicle.vehicleType,
                ).withOpacity(0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(
                _getVehicleTypeIcon(widget.vehicle.vehicleType),
                color: _getVehicleTypeColor(widget.vehicle.vehicleType),
                size: 24,
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    _plateNumberController.text.isNotEmpty
                        ? _plateNumberController.text
                        : 'Chưa cập nhật biển số',
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    widget.vehicle.vehicleType.displayName,
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                    ),
                  ),
                  if (widget.vehicle.color?.isNotEmpty == true) ...[
                    const SizedBox(height: 2),
                    Text(
                      'Màu: ${widget.vehicle.color}',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: Theme.of(context).colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildVehicleDetailsForm() {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            TextFormField(
              controller: _plateNumberController,
              enabled: false,
              decoration: InputDecoration(
                labelText: 'Biển số xe',
                border: const OutlineInputBorder(
                  borderRadius: BorderRadius.all(Radius.circular(20)),
                ),
                filled: true,
                fillColor: Colors.grey.shade100,
              ),
              textCapitalization: TextCapitalization.characters,
            ),
            const SizedBox(height: 16),
            Text(
              'Thông tin xe',
              style: Theme.of(
                context,
              ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),

            // Brand field
            TextFormField(
              controller: _brandController,
              style: TextStyle(fontSize: 14, color: Colors.grey.shade800),
              decoration: InputDecoration(
                labelText: 'Hãng xe',
                labelStyle: TextStyle(
                  fontSize: 13,
                  color: Colors.grey.shade700,
                ),
                hintText: 'Ví dụ: Toyota, Honda, Ford...',
                hintStyle: TextStyle(fontSize: 13, color: Colors.grey.shade500),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(20),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(20),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(20),
                ),
                prefixIcon: const Icon(Icons.branding_watermark),
              ),
            ),
            const SizedBox(height: 16),

            // Model field
            TextFormField(
              controller: _modelController,
              style: TextStyle(fontSize: 14, color: Colors.grey.shade800),
              decoration: InputDecoration(
                labelText: 'Mẫu xe',
                labelStyle: TextStyle(
                  fontSize: 13,
                  color: Colors.grey.shade700,
                ),
                hintText: 'Ví dụ: Camry, Civic, Focus...',
                hintStyle: TextStyle(fontSize: 13, color: Colors.grey.shade500),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(20),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(20),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(20),
                ),
                prefixIcon: const Icon(Icons.directions_car),
              ),
            ),
            const SizedBox(height: 16),

            // Chassis number field
            TextFormField(
              controller: _chassisNumberController,
              style: TextStyle(fontSize: 14, color: Colors.grey.shade800),
              decoration: InputDecoration(
                labelText: 'Số khung',
                labelStyle: TextStyle(
                  fontSize: 13,
                  color: Colors.grey.shade700,
                ),
                hintText: 'Nhập số khung xe',
                hintStyle: TextStyle(fontSize: 13, color: Colors.grey.shade500),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(20),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(20),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(20),
                ),
                prefixIcon: const Icon(Icons.qr_code_2),
              ),
            ),
            const SizedBox(height: 16),

            // Engine number field
            TextFormField(
              controller: _engineNumberController,
              style: TextStyle(fontSize: 14, color: Colors.grey.shade800),
              decoration: InputDecoration(
                labelText: 'Số máy',
                labelStyle: TextStyle(
                  fontSize: 13,
                  color: Colors.grey.shade700,
                ),
                hintText: 'Nhập số máy xe',
                hintStyle: TextStyle(fontSize: 13, color: Colors.grey.shade500),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(20),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(20),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(20),
                ),
                prefixIcon: const Icon(Icons.settings),
              ),
            ),
            const SizedBox(height: 16),

            // Color field
            TextFormField(
              controller: _colorController,
              style: TextStyle(fontSize: 14, color: Colors.grey.shade800),
              decoration: InputDecoration(
                labelText: 'Màu xe',
                labelStyle: TextStyle(
                  fontSize: 13,
                  color: Colors.grey.shade700,
                ),
                hintText: 'Ví dụ: Trắng, Đen, Xám...',
                hintStyle: TextStyle(fontSize: 13, color: Colors.grey.shade500),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(20),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(20),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(20),
                ),
                prefixIcon: const Icon(Icons.palette),
              ),
            ),
            const SizedBox(height: 16),

            Row(
              children: [
                // Manufacture Year field
                Expanded(
                  child: TextFormField(
                    controller: _manufactureYearController,
                    style: TextStyle(fontSize: 14, color: Colors.grey.shade800),
                    decoration: InputDecoration(
                      labelText: 'Năm sản xuất',
                      labelStyle: TextStyle(
                        fontSize: 12,
                        color: Colors.grey.shade700,
                      ),
                      hintText: '2020',
                      hintStyle: TextStyle(
                        fontSize: 12,
                        color: Colors.grey.shade500,
                      ),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(20),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(20),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(20),
                      ),
                      prefixIcon: const Icon(Icons.calendar_today),
                    ),
                    keyboardType: TextInputType.number,
                  ),
                ),
                const SizedBox(width: 16),
                // Manufacture Country field
                Expanded(
                  child: TextFormField(
                    controller: _manufactureCountryController,
                    style: TextStyle(fontSize: 14, color: Colors.grey.shade800),
                    decoration: InputDecoration(
                      labelText: 'Nước sản xuất',
                      labelStyle: TextStyle(
                        fontSize: 12,
                        color: Colors.grey.shade700,
                      ),
                      hintText: 'Việt Nam',
                      hintStyle: TextStyle(
                        fontSize: 12,
                        color: Colors.grey.shade500,
                      ),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(20),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(20),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(20),
                      ),
                      prefixIcon: const Icon(Icons.flag),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInstructionCard() {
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
                  Icons.info_outline,
                  color: Theme.of(context).colorScheme.primary,
                ),
                const SizedBox(width: 8),
                Text(
                  'Hướng dẫn tải ảnh',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            _buildInstructionItem('• Chụp ảnh mới hoặc chọn ảnh từ thư viện'),
            _buildInstructionItem(
              '• Chụp/chọn rõ nét cả hai mặt của giấy đăng ký xe',
            ),
            _buildInstructionItem(
              '• Đảm bảo thông tin trên giấy có thể đọc được',
            ),
            _buildInstructionItem('• Tránh bóng mờ và chói sáng'),
            _buildInstructionItem('• Chụp thẳng góc, không bị lệch'),
          ],
        ),
      ),
    );
  }

  Widget _buildInstructionItem(String text) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Text(
        text,
        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
          color: Theme.of(context).colorScheme.onSurfaceVariant,
        ),
      ),
    );
  }

  Widget _buildImageUploadSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Hình ảnh giấy đăng ký xe',
          style: Theme.of(
            context,
          ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 16),
        Row(
          children: [
            Expanded(
              child: _buildImagePicker(
                title: 'Mặt trước *',
                image: _frontImage,
                onTap: () => _pickImage(true),
                icon: Icons.document_scanner,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _buildImagePicker(
                title: 'Mặt sau *',
                image: _backImage,
                onTap: () => _pickImage(false),
                icon: Icons.document_scanner,
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildImagePicker({
    required String title,
    required File? image,
    required VoidCallback onTap,
    required IconData icon,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 180,
        decoration: BoxDecoration(
          border: Border.all(
            color: Theme.of(context).colorScheme.outline.withOpacity(0.3),
            width: 2,
          ),
          borderRadius: BorderRadius.circular(12),
          color: image != null
              ? null
              : Theme.of(context).colorScheme.surfaceContainerHighest.withOpacity(0.3),
        ),
        child: image != null
            ? ClipRRect(
                borderRadius: BorderRadius.circular(10),
                child: Stack(
                  children: [
                    Image.file(
                      image,
                      width: double.infinity,
                      height: double.infinity,
                      fit: BoxFit.cover,
                    ),
                    Positioned(
                      top: 8,
                      right: 8,
                      child: Container(
                        decoration: BoxDecoration(
                          color: Colors.black.withOpacity(0.6),
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: IconButton(
                          icon: const Icon(Icons.edit, color: Colors.white),
                          onPressed: onTap,
                          iconSize: 20,
                        ),
                      ),
                    ),
                    Positioned(
                      bottom: 8,
                      left: 8,
                      right: 8,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.black.withOpacity(0.6),
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: Text(
                          title,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 12,
                            fontWeight: FontWeight.w500,
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ),
                    ),
                  ],
                ),
              )
            : Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    icon,
                    size: 48,
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    title,
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                      fontWeight: FontWeight.w500,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Chạm để chọn ảnh',
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
      ),
    );
  }

  Widget _buildSubmitButton() {
    final bool canSubmit = _frontImage != null && _backImage != null;

    return SizedBox(
      width: double.infinity,
      child: ElevatedButton.icon(
        onPressed: canSubmit ? _submitRegistration : null,
        icon: const Icon(Icons.upload),
        label: const Text('Đăng ký xe'),
        style: ElevatedButton.styleFrom(
          padding: const EdgeInsets.symmetric(vertical: 16),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          backgroundColor: canSubmit
              ? null
              : Theme.of(context).colorScheme.surfaceContainerHighest,
        ),
      ),
    );
  }

  Future<void> _pickImage(bool isFront) async {
    try {
      // Show bottom sheet to choose between camera or gallery
      final ImageSource? source = await _showImageSourceBottomSheet();
      if (source == null) return;

      final XFile? image = await _picker.pickImage(
        source: source,
        imageQuality: 80,
        maxWidth: 1024,
        maxHeight: 1024,
      );

      if (image != null) {
        setState(() {
          if (isFront) {
            _frontImage = File(image.path);
          } else {
            _backImage = File(image.path);
          }
        });
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Không thể chọn ảnh. Vui lòng thử lại.'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  Future<ImageSource?> _showImageSourceBottomSheet() async {
    return await showModalBottomSheet<ImageSource>(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (BuildContext context) {
        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(
                  vertical: 16,
                  horizontal: 24,
                ),
                child: ListTile(
                  leading: Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.grey[100],
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: const Icon(
                      Icons.camera_alt,
                      color: Colors.black87,
                      size: 24,
                    ),
                  ),
                  title: const Text(
                    'Chụp ảnh',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
                  ),
                  onTap: () => Navigator.of(context).pop(ImageSource.camera),
                  contentPadding: EdgeInsets.zero,
                ),
              ),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(
                  vertical: 16,
                  horizontal: 24,
                ),
                child: ListTile(
                  leading: Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.grey[100],
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: const Icon(
                      Icons.photo_library,
                      color: Colors.black87,
                      size: 24,
                    ),
                  ),
                  title: const Text(
                    'Chọn từ thư viện',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
                  ),
                  onTap: () => Navigator.of(context).pop(ImageSource.gallery),
                  contentPadding: EdgeInsets.zero,
                ),
              ),
              const SizedBox(height: 20),
            ],
          ),
        );
      },
    );
  }

  Future<void> _submitRegistration() async {
    if (_frontImage == null || _backImage == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Vui lòng chọn ảnh cả hai mặt giấy đăng ký xe'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    try {
      // Provide default values for optional fields
      final brand = _brandController.text.trim().isEmpty
          ? 'Chưa xác định'
          : _brandController.text.trim();
      final model = _modelController.text.trim().isEmpty
          ? 'Chưa xác định'
          : _modelController.text.trim();
      final color = _colorController.text.trim().isEmpty
          ? 'Chưa xác định'
          : _colorController.text.trim();
      final manufactureCountry =
          _manufactureCountryController.text.trim().isEmpty
          ? 'Chưa xác định'
          : _manufactureCountryController.text.trim();

      final chassisNumber = _chassisNumberController.text.trim();
      final engineNumber = _engineNumberController.text.trim();

      // Parse year with default value
      int manufactureYear = DateTime.now().year;
      if (_manufactureYearController.text.trim().isNotEmpty) {
        final parsedYear = int.tryParse(_manufactureYearController.text.trim());
        if (parsedYear != null &&
            parsedYear >= 1900 &&
            parsedYear <= DateTime.now().year) {
          manufactureYear = parsedYear;
        }
      }

      await ref
          .read(vehicleRegistrationControllerProvider.notifier)
          .createVehicleRegistration(
            vehicleId: widget.vehicle.id,
            plateNumber: widget.vehicle.plateNumber,
            vehicleType: widget.vehicle.vehicleType.value,
            brand: brand,
            model: model,
            color: color,
            manufactureYear: manufactureYear,
            manufactureCountry: manufactureCountry,
            vinNumber: chassisNumber,
            engineNumber: engineNumber,
            registrationImageFront: _frontImage!,
            registrationImageBack: _backImage!,
          );
    } catch (e) {
      // Error handling is done by the provider and shown via ErrorToast
      print('Error submitting registration: $e');
    }
  }

  IconData _getVehicleTypeIcon(VehicleType type) {
    switch (type) {
      case VehicleType.car:
        return Icons.directions_car;
      case VehicleType.truck:
        return Icons.local_shipping;
      case VehicleType.bus:
        return Icons.directions_bus;
      case VehicleType.motorbike:
        return Icons.two_wheeler;
    }
  }

  Color _getVehicleTypeColor(VehicleType type) {
    switch (type) {
      case VehicleType.car:
        return Colors.blue;
      case VehicleType.truck:
        return Colors.orange;
      case VehicleType.bus:
        return Colors.green;
      case VehicleType.motorbike:
        return Colors.teal;
    }
  }
}
