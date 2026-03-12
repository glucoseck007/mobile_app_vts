import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'package:go_router/go_router.dart';
import 'dart:io';
import 'package:path_provider/path_provider.dart';
import '../../../../core/utils/app_logger.dart';
import '../../../../core/widgets/loading_overlay.dart';
import '../../../../core/utils/error_toast.dart';
import '../../../../core/utils/image_utils.dart';
import '../providers/profile_provider.dart';
import '../../data/dtos/driver_license_request_dto.dart';
import '../../domain/enums/vehicle_type_enum.dart';

class DriverLicensePage extends ConsumerStatefulWidget {
  final bool isCreateMode;

  const DriverLicensePage({super.key, this.isCreateMode = false});

  @override
  ConsumerState<DriverLicensePage> createState() => _DriverLicensePageState();
}

class _DriverLicensePageState extends ConsumerState<DriverLicensePage> {
  final _formKey = GlobalKey<FormState>();
  final _licenseNumberController = TextEditingController();
  final _licenseClassController = TextEditingController();
  final _issuedByController = TextEditingController();

  DateTime? _expiryDate;
  DateTime? _issueDate;
  File? _frontImage;
  File? _backImage;
  int _notificationDays = 30; // Default to 30 days
  bool _isNotificationEnabled = true; // Default enabled
  VehicleTypeEnum? _selectedVehicleType; // Selected vehicle type

  final ImagePicker _picker = ImagePicker();
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    if (!widget.isCreateMode) {
      _loadExistingData();
    }
  }

  void _loadExistingData() {
    // Load existing driver license data if available
    final profileState = ref.read(profileControllerProvider);
    if (profileState.profile?.driverLicenses.isNotEmpty == true) {
      // Load the first (or most recent) license from the list
      final license = profileState.profile!.driverLicenses.first;
      _licenseNumberController.text = license.licenseNumber;
      _licenseClassController.text = license.licenseClass;
      _selectedVehicleType = VehicleTypeEnum.fromApiValue(license.type);
      _issuedByController.text = license.issuedBy;
      _expiryDate = license.expiryDate;
      _issueDate = license.issueDate;
      // Load notification preference if stored (use first preference or default to 30)
      _notificationDays = license.notifyDays.isNotEmpty
          ? license.notifyDays.first
          : 30;
      _isNotificationEnabled = license.notifyDays.isNotEmpty;
    }
  }

  @override
  void dispose() {
    _licenseNumberController.dispose();
    _licenseClassController.dispose();
    _issuedByController.dispose();
    super.dispose();
  }

  Future<void> _selectExpiryDate() async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _expiryDate ?? DateTime.now().add(const Duration(days: 365)),
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 365 * 10)),
    );
    if (picked != null && picked != _expiryDate) {
      setState(() {
        _expiryDate = picked;
      });
    }
  }

  Future<void> _selectIssueDate() async {
    // First check if user has DOB in their profile
    final profileState = ref.read(profileControllerProvider);
    final userDob = profileState.profile?.dob;

    if (userDob == null || userDob.isEmpty) {
      // Show dialog asking user to update their profile with DOB
      _showDobRequiredDialog();
      return;
    }

    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _issueDate ?? DateTime.now(),
      firstDate: DateTime(1990),
      lastDate: DateTime.now(),
    );

    if (picked != null && picked != _issueDate) {
      // Validate age requirement (must be at least 18 when license was issued)
      if (!_validateMinimumAge(userDob, picked)) {
        _showAgeValidationError();
        return;
      }

      setState(() {
        _issueDate = picked;
      });
    }
  }

  bool _validateMinimumAge(String dobString, DateTime issueDate) {
    try {
      // Parse DOB string (assuming format: dd/MM/yyyy or yyyy-MM-dd)
      DateTime dob;
      if (dobString.contains('/')) {
        final parts = dobString.split('/');
        if (parts.length == 3) {
          dob = DateTime(
            int.parse(parts[2]),
            int.parse(parts[1]),
            int.parse(parts[0]),
          );
        } else {
          return false;
        }
      } else if (dobString.contains('-')) {
        dob = DateTime.parse(dobString);
      } else {
        return false;
      }

      // Calculate age at the time of license issue
      int age = issueDate.year - dob.year;
      if (issueDate.month < dob.month ||
          (issueDate.month == dob.month && issueDate.day < dob.day)) {
        age--;
      }

      return age >= 18;
    } catch (e) {
      // If parsing fails, return false for safety
      return false;
    }
  }

  void _showDobRequiredDialog() {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Cần cập nhật ngày sinh'),
          content: const Text(
            'Để xác minh tuổi khi cấp bằng lái xe, bạn cần cập nhật ngày sinh trong hồ sơ cá nhân. '
            'Người lái xe phải đủ 18 tuổi khi được cấp bằng lái.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Để sau'),
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.of(context).pop();
                // Navigate to profile update page
                context.push('/profile');
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.blue, // Màu nền
                foregroundColor: Colors.white, // Màu chữ/icon
                padding: const EdgeInsets.symmetric(
                  vertical: 12,
                  horizontal: 20,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              child: const Text('Cập nhật hồ sơ'),
            ),
          ],
        );
      },
    );
  }

  void _showAgeValidationError() {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Không đủ tuổi'),
          content: const Text(
            'Bạn phải đủ 18 tuổi khi được cấp bằng lái xe. '
            'Vui lòng kiểm tra lại ngày cấp bằng lái hoặc ngày sinh trong hồ sơ.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Đã hiểu'),
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.of(context).pop();
                // Navigate to profile update page to correct DOB if needed
                context.push('/profile/edit');
              },
              child: const Text('Cập nhật hồ sơ'),
            ),
          ],
        );
      },
    );
  }

  Future<void> _selectImage(bool isFront) async {
    // Check if trying to select back image before front image
    if (!isFront && _frontImage == null) {
      ErrorToast.show(
        context,
        'Vui lòng chụp/chọn ảnh mặt trước trước khi chụp mặt sau',
      );
      return;
    }

    final ImageSource? source = await showModalBottomSheet<ImageSource>(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (BuildContext context) {
        return SafeArea(
          child: Wrap(
            children: <Widget>[
              Padding(
                padding: const EdgeInsets.all(16),
                child: Text(
                  isFront ? 'Chụp/Chọn ảnh mặt trước' : 'Chụp/Chọn ảnh mặt sau',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              ListTile(
                leading: const Icon(Icons.photo_camera),
                title: const Text('Chụp ảnh'),
                onTap: () => Navigator.of(context).pop(ImageSource.camera),
              ),
              ListTile(
                leading: const Icon(Icons.photo_library),
                title: const Text('Chọn từ thư viện'),
                onTap: () => Navigator.of(context).pop(ImageSource.gallery),
              ),
            ],
          ),
        );
      },
    );

    if (source != null) {
      final XFile? image = await _picker.pickImage(
        source: source,
        maxWidth: 1080,
        maxHeight: 1080,
        imageQuality: 85,
      );

      if (image != null) {
        try {
          // ✅ FIX: Copy to persistent app directory immediately
          final Directory appDir = await getApplicationDocumentsDirectory();
          final String fileName =
              'gplx_${isFront ? 'front' : 'back'}_${DateTime.now().millisecondsSinceEpoch}.jpg';
          final String persistentPath = '${appDir.path}/$fileName';

          // Copy file to persistent location
          final File persistentFile = await File(
            image.path,
          ).copy(persistentPath);

          setState(() {
            if (isFront) {
              _frontImage = persistentFile;
              // Show success message and prompt for back side
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: const Text(
                    'Ảnh mặt trước đã được chọn! Tiếp tục chụp ảnh mặt sau.',
                  ),
                  backgroundColor: Colors.green,
                  behavior: SnackBarBehavior.floating,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(20),
                  ),
                ),
              );
            } else {
              _backImage = persistentFile;
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: const Text(
                    'Ảnh mặt sau đã được chọn! Hoàn tất tải ảnh.',
                  ),
                  backgroundColor: Colors.green,
                  behavior: SnackBarBehavior.floating,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(20),
                  ),
                ),
              );
            }
          });
        } catch (e) {
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text('Lỗi khi lưu ảnh: ${e.toString()}'),
                backgroundColor: Colors.red,
              ),
            );
          }
        }
      }
    }
  }

  Future<void> _saveLicense() async {
    AppLogger.d('_saveLicense called');

    if (!_formKey.currentState!.validate()) {
      AppLogger.d('Form validation failed');
      return;
    }

    if (_expiryDate == null) {
      ErrorToast.show(context, 'Vui lòng chọn ngày hết hạn');
      return;
    }

    if (_issueDate == null) {
      ErrorToast.show(context, 'Vui lòng chọn ngày cấp');
      return;
    }

    if (_selectedVehicleType == null) {
      ErrorToast.show(context, 'Vui lòng chọn loại xe');
      return;
    }

    setState(() => _isLoading = true);

    try {
      // Convert images to base64 if provided
      String? frontBase64;
      String? backBase64;

      if (_frontImage != null) {
        frontBase64 = await ImageUtils.fileToBase64(_frontImage!);
        AppLogger.d('Front image converted (${frontBase64.length} chars)');
      }

      if (_backImage != null) {
        backBase64 = await ImageUtils.fileToBase64(_backImage!);
        AppLogger.d('Back image converted (${backBase64.length} chars)');
      }

      // Create driver license request DTO with base64 images
      final driverLicenseRequest = DriverLicenseRequestDto(
        licenseNumber: _licenseNumberController.text.trim(),
        licenseClass: _licenseClassController.text.trim(),
        type: _selectedVehicleType!.apiValue,
        issueDate: _issueDate!.toIso8601String(),
        expiryDate: _expiryDate!.toIso8601String(),
        front: frontBase64,
        back: backBase64,
        issuedBy: _issuedByController.text.trim(),
        notifyDays: _isNotificationEnabled
            ? [_notificationDays]
            : [], // Send empty array if disabled
      );

      AppLogger.d(
        'Driver license request — '
        'number: ${driverLicenseRequest.licenseNumber}, '
        'class: ${driverLicenseRequest.licenseClass}, '
        'type: ${driverLicenseRequest.type}, '
        'notifyDays: ${driverLicenseRequest.notifyDays}, '
        'hasFront: ${frontBase64 != null}, '
        'hasBack: ${backBase64 != null}',
      );

      // Call API to create or update driver license
      final success = await ref
          .read(profileControllerProvider.notifier)
          .createOrUpdateDriverLicense(
            driverLicenseRequest,
            isUpdate: widget.isCreateMode ? false : null,
          );

      AppLogger.d('API call completed. Success: $success');

      if (mounted && success) {
        // Refresh profile data to ensure UI is updated
        await ref.read(profileControllerProvider.notifier).refreshProfile();
        AppLogger.d('Profile refreshed');

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Thông tin giấy phép lái xe đã được lưu thành công'),
            backgroundColor: Colors.green,
          ),
        );
        // Delay navigation to avoid conflicts with bottom navigation
        Future.delayed(const Duration(milliseconds: 100), () {
          if (mounted && context.canPop()) {
            context.pop(true); // Return true to indicate success
          }
        });
      } else if (mounted) {
        ErrorToast.show(context, 'Có lỗi xảy ra khi lưu thông tin');
      }
    } catch (e, stackTrace) {
      AppLogger.e('Exception in _saveLicense', e, stackTrace);
      if (mounted) {
        ErrorToast.show(context, 'Có lỗi xảy ra khi lưu thông tin: $e');
      }
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return LoadingOverlay(
      isLoading: _isLoading,
      child: Scaffold(
        appBar: AppBar(
          title: Text(
            widget.isCreateMode ? 'Thêm giấy phép lái xe' : 'Giấy phép lái xe',
          ),
          centerTitle: true,
          actions: [
            TextButton(
              onPressed: _saveLicense,
              child: const Text(
                'Lưu',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
            ),
          ],
        ),
        body: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildNotificationSection(),
                const SizedBox(height: 24),
                _buildBasicInfoSection(),
                const SizedBox(height: 24),
                _buildPhotosSection(),
                const SizedBox(height: 32),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildBasicInfoSection() {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: Theme.of(
                      context,
                    ).colorScheme.primary.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(
                    Icons.credit_card,
                    color: Theme.of(context).colorScheme.primary,
                    size: 24,
                  ),
                ),
                const SizedBox(width: 12),
                Text(
                  'Thông tin cơ bản',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _licenseNumberController,
              decoration: const InputDecoration(
                labelText: 'Số giấy phép lái xe *',
                hintText: 'Nhập số GPLX',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.all(Radius.circular(20)),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.all(Radius.circular(20)),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.all(Radius.circular(20)),
                ),
              ),
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'Vui lòng nhập số giấy phép lái xe';
                }
                return null;
              },
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _licenseClassController,
              decoration: const InputDecoration(
                labelText: 'Hạng bằng *',
                hintText: 'Ví dụ: B2, C1, D1...',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.all(Radius.circular(20)),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.all(Radius.circular(20)),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.all(Radius.circular(20)),
                ),
              ),
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'Vui lòng nhập hạng bằng';
                }
                return null;
              },
            ),
            const SizedBox(height: 16),
            DropdownButtonFormField<VehicleTypeEnum>(
              initialValue: _selectedVehicleType,
              decoration: const InputDecoration(
                labelText: 'Loại xe *',
                hintText: 'Chọn loại xe',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.all(Radius.circular(20)),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.all(Radius.circular(20)),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.all(Radius.circular(20)),
                ),
              ),
              items: VehicleTypeEnum.values.map((VehicleTypeEnum type) {
                return DropdownMenuItem<VehicleTypeEnum>(
                  value: type,
                  child: Text(
                    type.displayName,
                    style: const TextStyle(fontWeight: FontWeight.normal),
                  ),
                );
              }).toList(),
              onChanged: (VehicleTypeEnum? newValue) {
                setState(() {
                  _selectedVehicleType = newValue;
                });
              },
              validator: (value) {
                if (value == null) {
                  return 'Vui lòng chọn loại xe';
                }
                return null;
              },
            ),
            const SizedBox(height: 16),
            InkWell(
              onTap: _selectIssueDate,
              child: InputDecorator(
                decoration: const InputDecoration(
                  labelText: 'Ngày cấp *',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.all(Radius.circular(20)),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.all(Radius.circular(20)),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.all(Radius.circular(20)),
                  ),
                  suffixIcon: Icon(Icons.calendar_today),
                ),
                child: Text(
                  _issueDate != null
                      ? '${_issueDate!.day}/${_issueDate!.month}/${_issueDate!.year}'
                      : 'Chọn ngày cấp',
                  style: TextStyle(
                    color: _issueDate != null
                        ? Theme.of(context).textTheme.bodyLarge?.color
                        : Theme.of(context).hintColor,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 16),
            InkWell(
              onTap: _selectExpiryDate,
              child: InputDecorator(
                decoration: const InputDecoration(
                  labelText: 'Ngày hết hạn *',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.all(Radius.circular(20)),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.all(Radius.circular(20)),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.all(Radius.circular(20)),
                  ),
                  suffixIcon: Icon(Icons.calendar_today),
                ),
                child: Text(
                  _expiryDate != null
                      ? '${_expiryDate!.day}/${_expiryDate!.month}/${_expiryDate!.year}'
                      : 'Chọn ngày hết hạn',
                  style: TextStyle(
                    color: _expiryDate != null
                        ? Theme.of(context).textTheme.bodyLarge?.color
                        : Theme.of(context).hintColor,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _issuedByController,
              decoration: const InputDecoration(
                labelText: 'Nơi cấp *',
                hintText: 'Ví dụ: Công an TP Hà Nội',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.all(Radius.circular(20)),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.all(Radius.circular(20)),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.all(Radius.circular(20)),
                ),
              ),
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'Vui lòng nhập nơi cấp';
                }
                return null;
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPhotosSection() {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: Theme.of(
                      context,
                    ).colorScheme.primary.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(
                    Icons.photo_camera,
                    color: Theme.of(context).colorScheme.primary,
                    size: 24,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Ảnh giấy phép lái xe',
                        style: Theme.of(context).textTheme.titleMedium
                            ?.copyWith(fontWeight: FontWeight.bold),
                      ),
                      Text(
                        'Khuyến nghị upload ảnh để tiện tra cứu, sử dụng khi cần',
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: Theme.of(context).colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            // Front and back side images in a row
            Row(
              children: [
                // Front side image (always enabled)
                Expanded(
                  child: _buildImageCard(
                    'Bước 1: Mặt trước *',
                    _frontImage,
                    () => _selectImage(true),
                    isEnabled: true,
                    stepNumber: 1,
                  ),
                ),
                const SizedBox(width: 12),
                // Back side image (only enabled after front side is uploaded)
                Expanded(
                  child: _buildImageCard(
                    'Bước 2: Mặt sau *',
                    _backImage,
                    () => _selectImage(false),
                    isEnabled: _frontImage != null,
                    stepNumber: 2,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildImageCard(
    String title,
    File? image,
    VoidCallback onTap, {
    bool isEnabled = true,
    int? stepNumber,
  }) {
    final bool hasImage = image != null;

    return GestureDetector(
      onTap: isEnabled ? onTap : null,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        height: hasImage ? 180 : 160,
        decoration: BoxDecoration(
          border: Border.all(
            color: isEnabled
                ? (hasImage
                      ? Theme.of(context).colorScheme.primary
                      : Theme.of(context).colorScheme.outline)
                : Theme.of(context).colorScheme.outline.withValues(alpha: 0.3),
            width: hasImage ? 3 : 2,
          ),
          borderRadius: BorderRadius.circular(20),
          color: isEnabled
              ? (hasImage ? null : Theme.of(context).colorScheme.surface)
              : Theme.of(context).colorScheme.surface.withValues(alpha: 0.5),
          boxShadow: hasImage && isEnabled
              ? [
                  BoxShadow(
                    color: Theme.of(
                      context,
                    ).colorScheme.primary.withValues(alpha: 0.1),
                    spreadRadius: 0,
                    blurRadius: 8,
                    offset: const Offset(0, 2),
                  ),
                ]
              : null,
        ),
        child: image != null
            ? Stack(
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(17),
                    child: Image.file(
                      image,
                      width: double.infinity,
                      height: double.infinity,
                      fit: BoxFit.cover,
                    ),
                  ),
                  // Success indicator
                  Positioned(
                    top: 12,
                    left: 12,
                    child: Container(
                      width: 32,
                      height: 32,
                      decoration: BoxDecoration(
                        color: Colors.green,
                        borderRadius: BorderRadius.circular(16),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.2),
                            spreadRadius: 0,
                            blurRadius: 4,
                            offset: const Offset(0, 2),
                          ),
                        ],
                      ),
                      child: const Icon(
                        Icons.check,
                        color: Colors.white,
                        size: 20,
                      ),
                    ),
                  ),
                  // Edit button
                  Positioned(
                    top: 8,
                    right: 8,
                    child: Container(
                      decoration: BoxDecoration(
                        color: Colors.black.withValues(alpha: 0.7),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: IconButton(
                        icon: const Icon(
                          Icons.edit,
                          color: Colors.white,
                          size: 18,
                        ),
                        onPressed: isEnabled ? onTap : null,
                        padding: const EdgeInsets.all(8),
                        constraints: const BoxConstraints(),
                      ),
                    ),
                  ),
                  // Step indicator at bottom
                  Positioned(
                    bottom: 12,
                    left: 12,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.black.withValues(alpha: 0.7),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        title,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                ],
              )
            : Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    // Step number circle
                    Container(
                      width: 48,
                      height: 48,
                      margin: const EdgeInsets.only(bottom: 16),
                      decoration: BoxDecoration(
                        color: isEnabled
                            ? Theme.of(context).colorScheme.primary
                            : Theme.of(
                                context,
                              ).colorScheme.outline.withValues(alpha: 0.3),
                        borderRadius: BorderRadius.circular(24),
                        boxShadow: isEnabled
                            ? [
                                BoxShadow(
                                  color: Theme.of(
                                    context,
                                  ).colorScheme.primary.withValues(alpha: 0.3),
                                  spreadRadius: 0,
                                  blurRadius: 8,
                                  offset: const Offset(0, 2),
                                ),
                              ]
                            : null,
                      ),
                      child: stepNumber != null
                          ? Center(
                              child: Text(
                                stepNumber.toString(),
                                style: TextStyle(
                                  color: isEnabled ? Colors.white : Colors.grey,
                                  fontSize: 20,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            )
                          : Icon(
                              Icons.add_a_photo,
                              color: isEnabled ? Colors.white : Colors.grey,
                              size: 24,
                            ),
                    ),
                    // Title
                    Text(
                      title,
                      style: Theme.of(context).textTheme.titleSmall?.copyWith(
                        color: isEnabled
                            ? Theme.of(context).colorScheme.onSurface
                            : Theme.of(context).colorScheme.onSurfaceVariant
                                  .withValues(alpha: 0.5),
                        fontWeight: FontWeight.w600,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 8),
                    // Action text
                    Text(
                      isEnabled
                          ? 'Nhấn để chụp/chọn ảnh'
                          : 'Vui lòng hoàn thành bước trước',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: isEnabled
                            ? Theme.of(context).colorScheme.primary
                            : Theme.of(
                                context,
                              ).colorScheme.error.withValues(alpha: 0.7),
                        fontSize: 11,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),
      ),
    );
  }

  Widget _buildNotificationSection() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: _isNotificationEnabled
            ? Theme.of(
                context,
              ).colorScheme.primaryContainer.withValues(alpha: 0.3)
            : Theme.of(
                context,
              ).colorScheme.surfaceContainerHighest.withValues(alpha: 0.3),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: _isNotificationEnabled
              ? Theme.of(context).colorScheme.primary
              : Theme.of(context).colorScheme.outline,
          width: 0.5,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                Icons.notification_important,
                color: _isNotificationEnabled
                    ? Theme.of(context).colorScheme.primary
                    : Theme.of(context).colorScheme.onSurfaceVariant,
                size: 20,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Nhắc nhở trước hạn',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: Theme.of(context).colorScheme.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'Tiện ích nhắc lịch GPLX sắp đến hạn',
                      style: Theme.of(context).textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: _isNotificationEnabled
                            ? Theme.of(context).colorScheme.primary
                            : Theme.of(context).colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              PopupMenuButton<bool>(
                initialValue: _isNotificationEnabled,
                onSelected: (bool value) {
                  setState(() {
                    _isNotificationEnabled = value;
                  });
                },
                itemBuilder: (BuildContext context) => <PopupMenuEntry<bool>>[
                  PopupMenuItem<bool>(
                    value: true,
                    child: Row(
                      children: [
                        Icon(
                          Icons.notifications_active,
                          size: 20,
                          color: Theme.of(context).colorScheme.primary,
                        ),
                        const SizedBox(width: 12),
                        const Text('Bật nhắc nhở'),
                      ],
                    ),
                  ),
                  PopupMenuItem<bool>(
                    value: false,
                    child: Row(
                      children: [
                        Icon(
                          Icons.notifications_off,
                          size: 20,
                          color: Theme.of(context).colorScheme.error,
                        ),
                        const SizedBox(width: 12),
                        const Text('Tắt nhắc nhở'),
                      ],
                    ),
                  ),
                ],
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: Theme.of(context).colorScheme.outline,
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        _isNotificationEnabled ? 'Đặt lịch' : 'Hủy',
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(width: 4),
                      Icon(
                        Icons.arrow_drop_down,
                        size: 20,
                        color: Theme.of(context).colorScheme.onSurface,
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
          if (_isNotificationEnabled) ...[
            const SizedBox(height: 16),
            Text(
              'Chọn thời gian nhắc nhở trước khi GPLX hết hạn:',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 16),
            Row(
              children: [30, 60, 90].map((days) {
                final bool isSelected = _notificationDays == days;
                return Expanded(
                  child: Padding(
                    padding: EdgeInsets.only(right: days != 90 ? 8 : 0),
                    child: GestureDetector(
                      onTap: _isNotificationEnabled
                          ? () {
                              setState(() {
                                _notificationDays = days;
                              });
                            }
                          : null,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          vertical: 12,
                          horizontal: 8,
                        ),
                        decoration: BoxDecoration(
                          color: !_isNotificationEnabled
                              ? Theme.of(
                                  context,
                                ).colorScheme.surfaceContainerHighest
                              : (isSelected
                                    ? Theme.of(context).colorScheme.primary
                                    : Theme.of(context).colorScheme.surface),
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(
                            color: !_isNotificationEnabled
                                ? Theme.of(
                                    context,
                                  ).colorScheme.outline.withValues(alpha: 0.3)
                                : (isSelected
                                      ? Theme.of(context).colorScheme.primary
                                      : Theme.of(context).colorScheme.outline),
                            width: 2,
                          ),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Container(
                              width: 16,
                              height: 16,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: !_isNotificationEnabled
                                    ? Colors.transparent
                                    : (isSelected
                                          ? Colors.white
                                          : Colors.transparent),
                                border: Border.all(
                                  color: !_isNotificationEnabled
                                      ? Theme.of(context).colorScheme.outline
                                            .withValues(alpha: 0.3)
                                      : (isSelected
                                            ? Colors.white
                                            : Theme.of(
                                                context,
                                              ).colorScheme.outline),
                                  width: 2,
                                ),
                              ),
                              child: isSelected
                                  ? Center(
                                      child: Container(
                                        width: 6,
                                        height: 6,
                                        decoration: const BoxDecoration(
                                          shape: BoxShape.circle,
                                          color: Colors.white,
                                        ),
                                      ),
                                    )
                                  : null,
                            ),
                            const SizedBox(width: 6),
                            Flexible(
                              child: Text(
                                '$days ngày',
                                style: Theme.of(context).textTheme.bodySmall
                                    ?.copyWith(
                                      color: !_isNotificationEnabled
                                          ? Theme.of(context)
                                                .colorScheme
                                                .onSurfaceVariant
                                                .withValues(alpha: 0.5)
                                          : (isSelected
                                                ? Colors.white
                                                : Theme.of(
                                                    context,
                                                  ).colorScheme.onSurface),
                                      fontWeight: isSelected
                                          ? FontWeight.bold
                                          : FontWeight.normal,
                                      fontSize: 12,
                                    ),
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),
          ],
        ],
      ),
    );
  }
}
