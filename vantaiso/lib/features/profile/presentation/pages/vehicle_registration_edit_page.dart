import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:io';
import '../../domain/entities/my_vehicle_registration.dart';
import '../providers/vehicle_registration_provider.dart';
import '../../../vehicles/presentation/providers/vehicles_provider.dart';

class VehicleRegistrationEditPage extends ConsumerStatefulWidget {
  final MyVehicleRegistration registration;

  const VehicleRegistrationEditPage({super.key, required this.registration});

  @override
  ConsumerState<VehicleRegistrationEditPage> createState() =>
      _VehicleRegistrationEditPageState();
}

class _VehicleRegistrationEditPageState
    extends ConsumerState<VehicleRegistrationEditPage> {
  final _formKey = GlobalKey<FormState>();
  final ImagePicker _picker = ImagePicker();

  // Form controllers
  late final TextEditingController _plateNumberController;
  late final TextEditingController _vinNumberController;
  late final TextEditingController _engineNumberController;
  late final TextEditingController _brandController;
  late final TextEditingController _modelController;
  late final TextEditingController _colorController;
  late final TextEditingController _manufactureYearController;
  late final TextEditingController _manufactureCountryController;

  // Images
  File? _frontImage;
  File? _backImage;
  String? _currentFrontImageUrl;
  String? _currentBackImageUrl;

  @override
  void initState() {
    super.initState();
    // Initialize controllers with current data
    _plateNumberController = TextEditingController(
      text: widget.registration.plateNumber,
    );
    _vinNumberController = TextEditingController(
      text: widget.registration.vinNumber,
    );
    _engineNumberController = TextEditingController(
      text: widget.registration.engineNumber,
    );
    _brandController = TextEditingController(text: widget.registration.brand);
    _modelController = TextEditingController(text: widget.registration.model);
    _colorController = TextEditingController(text: widget.registration.color);
    _manufactureYearController = TextEditingController(
      text: widget.registration.manufactureYear.toString(),
    );
    _manufactureCountryController = TextEditingController(
      text: widget.registration.manufactureCountry,
    );

    _currentFrontImageUrl = widget.registration.registrationImageFront;
    _currentBackImageUrl = widget.registration.registrationImageBack;
  }

  @override
  void dispose() {
    _plateNumberController.dispose();
    _vinNumberController.dispose();
    _engineNumberController.dispose();
    _brandController.dispose();
    _modelController.dispose();
    _colorController.dispose();
    _manufactureYearController.dispose();
    _manufactureCountryController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Chỉnh sửa đăng ký xe'),
        centerTitle: true,
        elevation: 0,
        actions: [
          TextButton(onPressed: _saveChanges, child: const Text('Lưu')),
        ],
      ),
      body: Form(
        key: _formKey,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildVehicleInfoForm(),
              const SizedBox(height: 24),
              _buildImagesForm(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildVehicleInfoForm() {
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
                  Icons.directions_car,
                  color: Theme.of(context).colorScheme.primary,
                ),
                const SizedBox(width: 8),
                Text(
                  'Thông tin xe',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),

            // Plate Number field (read-only)
            TextFormField(
              controller: _plateNumberController,
              enabled: false,
              decoration: InputDecoration(
                labelText: 'Biển số xe',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(20),
                  borderSide: const BorderSide(width: 0.6),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(20),
                  borderSide: BorderSide(
                    width: 0.6,
                    color: Theme.of(
                      context,
                    ).colorScheme.outline.withOpacity(0.5),
                  ),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(20),
                  borderSide: BorderSide(
                    width: 0.6,
                    color: Theme.of(context).colorScheme.primary,
                  ),
                ),
                prefixIcon: const Icon(Icons.confirmation_number),
              ),
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'Vui lòng nhập biển số xe';
                }
                return null;
              },
            ),
            const SizedBox(height: 16),

            // Chassis number field
            TextFormField(
              controller: _vinNumberController,
              style: TextStyle(fontSize: 14, color: Colors.grey.shade800),
              decoration: InputDecoration(
                labelText: 'Số khung',
                labelStyle: TextStyle(
                  fontSize: 13,
                  color: Colors.grey.shade700,
                ),
                hintText: 'Nhập số khung',
                hintStyle: TextStyle(fontSize: 13, color: Colors.grey.shade500),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(20),
                  borderSide: const BorderSide(width: 0.6),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(20),
                  borderSide: BorderSide(
                    width: 0.6,
                    color: Theme.of(
                      context,
                    ).colorScheme.outline.withOpacity(0.5),
                  ),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(20),
                  borderSide: BorderSide(
                    width: 0.6,
                    color: Theme.of(context).colorScheme.primary,
                  ),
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
                hintText: 'Nhập số máy',
                hintStyle: TextStyle(fontSize: 13, color: Colors.grey.shade500),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(20),
                  borderSide: const BorderSide(width: 0.6),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(20),
                  borderSide: BorderSide(
                    width: 0.6,
                    color: Theme.of(
                      context,
                    ).colorScheme.outline.withOpacity(0.5),
                  ),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(20),
                  borderSide: BorderSide(
                    width: 0.6,
                    color: Theme.of(context).colorScheme.primary,
                  ),
                ),
                prefixIcon: const Icon(Icons.settings),
              ),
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
                  borderSide: const BorderSide(width: 0.6),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(20),
                  borderSide: BorderSide(
                    width: 0.6,
                    color: Theme.of(
                      context,
                    ).colorScheme.outline.withOpacity(0.5),
                  ),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(20),
                  borderSide: BorderSide(
                    width: 0.6,
                    color: Theme.of(context).colorScheme.primary,
                  ),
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
                  borderSide: const BorderSide(width: 0.6),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(20),
                  borderSide: BorderSide(
                    width: 0.6,
                    color: Theme.of(
                      context,
                    ).colorScheme.outline.withOpacity(0.5),
                  ),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(20),
                  borderSide: BorderSide(
                    width: 0.6,
                    color: Theme.of(context).colorScheme.primary,
                  ),
                ),
                prefixIcon: const Icon(Icons.directions_car),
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
                  borderSide: const BorderSide(width: 0.6),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(20),
                  borderSide: BorderSide(
                    width: 0.6,
                    color: Theme.of(
                      context,
                    ).colorScheme.outline.withOpacity(0.5),
                  ),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(20),
                  borderSide: BorderSide(
                    width: 0.6,
                    color: Theme.of(context).colorScheme.primary,
                  ),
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
                        borderSide: const BorderSide(width: 0.6),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(20),
                        borderSide: BorderSide(
                          width: 0.6,
                          color: Theme.of(
                            context,
                          ).colorScheme.outline.withOpacity(0.5),
                        ),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(20),
                        borderSide: BorderSide(
                          width: 0.6,
                          color: Theme.of(context).colorScheme.primary,
                        ),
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
                        borderSide: const BorderSide(width: 0.6),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(20),
                        borderSide: BorderSide(
                          width: 0.6,
                          color: Theme.of(
                            context,
                          ).colorScheme.outline.withOpacity(0.5),
                        ),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(20),
                        borderSide: BorderSide(
                          width: 0.6,
                          color: Theme.of(context).colorScheme.primary,
                        ),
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

  Widget _buildImagesForm() {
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
                  Icons.photo_library,
                  color: Theme.of(context).colorScheme.primary,
                ),
                const SizedBox(width: 8),
                Text(
                  'Hình ảnh giấy đăng ký xe',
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
                  child: _buildImageUploadContainer(
                    'Mặt trước',
                    _frontImage,
                    _currentFrontImageUrl,
                    true,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: _buildImageUploadContainer(
                    'Mặt sau',
                    _backImage,
                    _currentBackImageUrl,
                    false,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildImageUploadContainer(
    String title,
    File? image,
    String? currentImageUrl,
    bool isFront,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: Theme.of(
            context,
          ).textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w600),
        ),
        const SizedBox(height: 8),
        GestureDetector(
          onTap: () => _pickImage(isFront),
          child: Container(
            height: 120,
            width: double.infinity,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: Colors.grey[300]!),
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: image != null
                  ? Image.file(image, fit: BoxFit.cover)
                  : (currentImageUrl != null && currentImageUrl.isNotEmpty)
                  ? Image.network(
                      currentImageUrl,
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) {
                        return _buildPlaceholder();
                      },
                    )
                  : _buildPlaceholder(),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildPlaceholder() {
    return Container(
      color: Colors.grey[100],
      child: const Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.camera_alt_outlined, color: Colors.grey, size: 40),
          SizedBox(height: 8),
          Text(
            'Chạm để chọn ảnh',
            style: TextStyle(color: Colors.grey, fontSize: 12),
          ),
        ],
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
    return showModalBottomSheet<ImageSource>(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const SizedBox(height: 20),
              Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: Colors.grey[300],
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              const SizedBox(height: 20),
              ListTile(
                leading: Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.blue[100],
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Icon(
                    Icons.camera_alt,
                    color: Colors.blue,
                    size: 24,
                  ),
                ),
                title: const Text(
                  'Chụp ảnh',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
                ),
                onTap: () => Navigator.of(context).pop(ImageSource.camera),
                contentPadding: const EdgeInsets.symmetric(horizontal: 24),
              ),
              ListTile(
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
                contentPadding: const EdgeInsets.symmetric(horizontal: 24),
              ),
              const SizedBox(height: 20),
            ],
          ),
        );
      },
    );
  }

  Future<void> _saveChanges() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    final controller = ref.read(vehicleRegistrationControllerProvider.notifier);

    try {
      await controller.updateVehicleRegistration(
        id:
            widget.registration.vehicleId?.toString() ??
            widget.registration.id.toString(),
        plateNumber: widget.registration.plateNumber,
        vehicleType: widget.registration.vehicleType,
        engineNumber: _engineNumberController.text.trim().isNotEmpty
            ? _engineNumberController.text.trim()
            : null,
        vinNumber: _vinNumberController.text.trim().isNotEmpty
            ? _vinNumberController.text.trim()
            : null,
        brand: _brandController.text.trim().isNotEmpty
            ? _brandController.text.trim()
            : null,
        model: _modelController.text.trim().isNotEmpty
            ? _modelController.text.trim()
            : null,
        color: _colorController.text.trim().isNotEmpty
            ? _colorController.text.trim()
            : null,
        manufactureYear:
            int.tryParse(_manufactureYearController.text) ??
            DateTime.now().year,
        manufactureCountry: _manufactureCountryController.text.trim().isNotEmpty
            ? _manufactureCountryController.text.trim()
            : 'Việt Nam',
        registrationImageFront: _frontImage,
        registrationImageBack: _backImage,
      );

      // Backend đã tự động đồng bộ sang bảng vehicles khi cập nhật vehicle_registration_info,
      // nên không cần gọi updateVehicleBasicInfo thêm nữa.
      // Reload vehicles để refresh dữ liệu mới nhất từ server.
      ref.read(vehiclesControllerProvider.notifier).loadVehicles();

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Cập nhật thành công'),
            backgroundColor: Colors.green,
          ),
        );

        // Refresh the registrations list
        ref.invalidate(myVehicleRegistrationsProvider);

        // Navigate back
        context.pop();
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Cập nhật thất bại: ${e.toString()}'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }
}
