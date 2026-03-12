import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:io';
import 'package:path_provider/path_provider.dart';
import '../../../../core/widgets/loading_overlay.dart';
import '../../../../core/utils/error_toast.dart';
import '../../../../core/utils/success_toast.dart';
import '../../../../core/utils/image_utils.dart';
import '../../domain/entities/driver_license.dart';
import '../../domain/enums/vehicle_type_enum.dart';
import '../../data/dtos/driver_license_request_dto.dart';
import '../providers/profile_provider.dart';

class DriverLicenseEditPage extends ConsumerStatefulWidget {
  final DriverLicense? license; // null for create mode

  const DriverLicenseEditPage({super.key, this.license});

  @override
  ConsumerState<DriverLicenseEditPage> createState() =>
      _DriverLicenseEditPageState();
}

class _DriverLicenseEditPageState extends ConsumerState<DriverLicenseEditPage> {
  static const List<String> _motorbikeLicenseClasses = ['A1', 'A', 'B1'];

  // Oto group: must be different from motorbike classes.
  static const List<String> _otoLicenseClasses = [
    'B2',
    'B',
    'C',
    'D',
    'E',
    'F',
    'FB2',
    'FC',
    'FD',
    'FE',
  ];

  final _formKey = GlobalKey<FormState>();
  final _licenseNumberController = TextEditingController();
  final _licenseClassController = TextEditingController();
  final _issuedByController = TextEditingController();

  DateTime? _expiryDate;
  DateTime? _issueDate;
  File? _frontImage;
  File? _backImage;
  String? _frontImageUrl; // Existing image URL
  String? _backImageUrl; // Existing image URL
  int _notificationDays = 30;
  bool _isNotificationEnabled = true;
  VehicleTypeEnum? _selectedVehicleType;

  final ImagePicker _picker = ImagePicker();
  bool _isLoading = false;

  bool get isEditMode => widget.license != null;

  List<String> _allowedLicenseClasses(VehicleTypeEnum? type) {
    if (type == null) return const [];
    if (type == VehicleTypeEnum.motorbike) return _motorbikeLicenseClasses;
    return _otoLicenseClasses;
  }

  String _defaultLicenseClass(VehicleTypeEnum? type) {
    if (type == null) return '';
    if (type == VehicleTypeEnum.motorbike) return 'A1';
    return _otoLicenseClasses.first;
  }

  String? _selectedLicenseClassValue() {
    final v = _licenseClassController.text.trim().toUpperCase();
    if (v.isEmpty) return null;
    return v;
  }

  void _setVehicleType(VehicleTypeEnum? type) {
    _selectedVehicleType = type;

    final allowed = _allowedLicenseClasses(type);
    if (allowed.isEmpty) {
      _licenseClassController.text = '';
      return;
    }

    final current = _licenseClassController.text.trim().toUpperCase();
    if (!allowed.contains(current)) {
      _licenseClassController.text = _defaultLicenseClass(type);
    } else {
      _licenseClassController.text = current;
    }
  }

  @override
  void initState() {
    super.initState();
    if (isEditMode) {
      _loadExistingData();
    }
  }

  void _loadExistingData() {
    final license = widget.license!;
    _licenseNumberController.text = license.licenseNumber;

    _setVehicleType(VehicleTypeEnum.fromApiValue(license.type));

    final normalizedClass = license.licenseClass.trim().toUpperCase();
    final allowed = _allowedLicenseClasses(_selectedVehicleType);
    if (allowed.contains(normalizedClass)) {
      _licenseClassController.text = normalizedClass;
    }

    _issuedByController.text = license.issuedBy;
    _expiryDate = license.expiryDate;
    _issueDate = license.issueDate;
    _frontImageUrl = license.frontImageUrl;
    _backImageUrl = license.backImageUrl;
    _notificationDays = license.notifyDays.isNotEmpty
        ? license.notifyDays.first
        : 30;
    _isNotificationEnabled = license.notifyDays.isNotEmpty;
  }

  @override
  void dispose() {
    _licenseNumberController.dispose();
    _licenseClassController.dispose();
    _issuedByController.dispose();
    super.dispose();
  }

  Future<void> _selectDate(bool isIssueDate) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: (isIssueDate ? _issueDate : _expiryDate) ?? DateTime.now(),
      firstDate: isIssueDate ? DateTime(1990) : DateTime.now(),
      lastDate: isIssueDate
          ? DateTime.now()
          : DateTime.now().add(const Duration(days: 365 * 10)),
    );

    if (picked != null) {
      setState(() {
        if (isIssueDate) {
          _issueDate = picked;
        } else {
          _expiryDate = picked;
        }
      });
    }
  }

  Future<void> _selectImage(bool isFront) async {
    if (!isFront && _frontImage == null && _frontImageUrl == null) {
      ErrorToast.show(context, 'Vui lòng chọn ảnh mặt trước trước');
      return;
    }

    final ImageSource? source = await showModalBottomSheet<ImageSource>(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                isFront ? 'Ảnh mặt trước' : 'Ảnh mặt sau',
                style: Theme.of(
                  context,
                ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 16),
              ListTile(
                leading: const Icon(Icons.photo_camera),
                title: const Text('Chụp ảnh'),
                onTap: () => Navigator.pop(context, ImageSource.camera),
              ),
              ListTile(
                leading: const Icon(Icons.photo_library),
                title: const Text('Chọn từ thư viện'),
                onTap: () => Navigator.pop(context, ImageSource.gallery),
              ),
            ],
          ),
        ),
      ),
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
          // This prevents "Path not found" errors on Android 10+ (Scoped Storage)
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
              _frontImageUrl = null; // Clear URL when new image selected
            } else {
              _backImage = persistentFile;
              _backImageUrl = null;
            }
          });
          SuccessToast.show(
            context,
            'Đã chọn ảnh ${isFront ? 'mặt trước' : 'mặt sau'}',
          );
        } catch (e) {
          ErrorToast.show(context, 'Lỗi khi lưu ảnh: ${e.toString()}');
        }
      }
    }
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) {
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
      print('🔵 Starting save process...');
      print('🖼️ Front image: ${_frontImage?.path}');
      print('🖼️ Back image: ${_backImage?.path}');
      print('🌐 Front URL (old): $_frontImageUrl');
      print('🌐 Back URL (old): $_backImageUrl');

      String? frontBase64;
      String? backBase64;

      // Convert front image (optional - BE có thể handle null)
      if (_frontImage != null) {
        print('📸 Converting front image to base64...');
        frontBase64 = await ImageUtils.fileToBase64(_frontImage!);
        print('✅ Front image converted (${frontBase64.length} chars)');
      } else {
        print('ℹ️ No new front image provided');
      }

      // Convert back image (optional - BE có thể handle null)
      if (_backImage != null) {
        print('📸 Converting back image to base64...');
        backBase64 = await ImageUtils.fileToBase64(_backImage!);
        print('✅ Back image converted (${backBase64.length} chars)');
      } else {
        print('ℹ️ No new back image provided');
      }

      print('📦 Creating request DTO...');
      final request = DriverLicenseRequestDto(
        licenseNumber: _licenseNumberController.text.trim(),
        licenseClass: _licenseClassController.text.trim(),
        type: _selectedVehicleType!.apiValue,
        issueDate: _issueDate!.toIso8601String(),
        expiryDate: _expiryDate!.toIso8601String(),
        front: frontBase64, // ✅ Bắt buộc phải có
        back: backBase64, // ℹ️ Optional
        issuedBy: _issuedByController.text.trim(),
        notifyDays: _isNotificationEnabled ? [_notificationDays] : [],
      );

      print('✅ Request DTO created');
      print('📤 Has front image: ${request.front != null}');
      print('📤 Has back image: ${request.back != null}');

      print('🚀 Calling API...');
      final success = await ref
          .read(profileControllerProvider.notifier)
          .createOrUpdateDriverLicense(
            request,
            isUpdate: isEditMode, // ✅ Dùng PUT nếu edit, POST nếu create
          );
      print('📥 API call completed: success=$success');

      if (mounted && success) {
        print('✅ Save successful, refreshing profile...');
        await ref.read(profileControllerProvider.notifier).refreshProfile();
        SuccessToast.show(context, 'Đã lưu thông tin thành công');

        if (context.canPop()) {
          context.pop(true);
        }
      } else if (mounted) {
        print('❌ Save failed');
        ErrorToast.show(context, 'Có lỗi xảy ra khi lưu');
      }
    } catch (e, stackTrace) {
      print('❌ Exception during save: $e');
      print('❌ Stack trace: $stackTrace');
      if (mounted) {
        ErrorToast.show(context, 'Lỗi: $e');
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
          title: Text(isEditMode ? 'Chỉnh sửa GPLX' : 'Thêm GPLX'),
          centerTitle: true,
        ),
        body: Form(
          key: _formKey,
          child: Column(
            children: [
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildNotificationSection(),
                      const SizedBox(height: 20),
                      _buildBasicInfoSectionV2(),
                      const SizedBox(height: 20),
                      _buildPhotosSection(),
                    ],
                  ),
                ),
              ),
              _buildBottomBar(),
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
            ? Theme.of(context).colorScheme.primaryContainer.withOpacity(0.3)
            : Theme.of(
                context,
              ).colorScheme.surfaceContainerHighest.withOpacity(0.3),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: _isNotificationEnabled
              ? Theme.of(context).colorScheme.primary
              : Theme.of(context).colorScheme.outline,
          width: 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                Icons.notifications_active,
                color: _isNotificationEnabled
                    ? Theme.of(context).colorScheme.primary
                    : Theme.of(context).colorScheme.onSurfaceVariant,
                size: 20,
              ),
              const SizedBox(width: 12),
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
              Switch(
                value: _isNotificationEnabled,
                onChanged: (value) =>
                    setState(() => _isNotificationEnabled = value),
              ),
            ],
          ),
          if (_isNotificationEnabled) ...[
            const SizedBox(height: 16),
            Text(
              'Chọn thời gian nhắc nhở:',
              style: Theme.of(context).textTheme.bodyMedium,
            ),
            const SizedBox(height: 12),
            Row(
              children: [30, 60, 90].map((days) {
                final isSelected = _notificationDays == days;
                return Expanded(
                  child: Padding(
                    padding: EdgeInsets.only(right: days != 90 ? 8 : 0),
                    child: InkWell(
                      onTap: () => setState(() => _notificationDays = days),
                      borderRadius: BorderRadius.circular(12),
                      child: Container(
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        decoration: BoxDecoration(
                          color: isSelected
                              ? Theme.of(context).colorScheme.primary
                              : Theme.of(context).colorScheme.surface,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: isSelected
                                ? Theme.of(context).colorScheme.primary
                                : Theme.of(context).colorScheme.outline,
                            width: 2,
                          ),
                        ),
                        child: Text(
                          '$days ngày',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: isSelected ? Colors.white : null,
                            fontWeight: isSelected ? FontWeight.bold : null,
                          ),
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

  Widget _buildBasicInfoSectionV2() {
    final allowedClasses = _allowedLicenseClasses(_selectedVehicleType);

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
                Icon(Icons.badge, color: Theme.of(context).colorScheme.primary),
                const SizedBox(width: 12),
                Text(
                  'Thông tin cơ bản',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),

            // Số GPLX: digits-only
            TextFormField(
              controller: _licenseNumberController,
              keyboardType: TextInputType.number,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              decoration: InputDecoration(
                labelText: 'Số giấy phép *',
                hintText: 'Nhập số GPLX',
                prefixIcon: const Icon(Icons.credit_card),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(width: 0.7),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide(
                    color: Theme.of(
                      context,
                    ).colorScheme.outline.withOpacity(0.5),
                    width: 0.7,
                  ),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide(
                    color: Theme.of(context).colorScheme.primary,
                    width: 0.7,
                  ),
                ),
              ),
              validator: (v) {
                final value = v?.trim() ?? '';
                if (value.isEmpty) return 'Vui lòng nhập số GPLX';
                if (!RegExp(r'^[0-9]+$').hasMatch(value)) {
                  return 'Số GPLX chỉ bao gồm ký tự là số';
                }
                return null;
              },
            ),
            const SizedBox(height: 16),

            // Chọn loại xe trước
            DropdownButtonFormField<VehicleTypeEnum>(
              initialValue: _selectedVehicleType,
              decoration: InputDecoration(
                labelText: 'Loại xe *',
                prefixIcon: const Icon(Icons.directions_car),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(width: 0.7),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide(
                    color: Theme.of(
                      context,
                    ).colorScheme.outline.withOpacity(0.5),
                    width: 0.7,
                  ),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide(
                    color: Theme.of(context).colorScheme.primary,
                    width: 0.7,
                  ),
                ),
              ),
              items: VehicleTypeEnum.values.map((type) {
                return DropdownMenuItem(
                  value: type,
                  child: Text(type.displayName),
                );
              }).toList(),
              onChanged: (value) {
                setState(() {
                  _setVehicleType(value);
                });
              },
              validator: (v) => v == null ? 'Vui lòng chọn loại xe' : null,
            ),
            const SizedBox(height: 16),

            // Hạng bằng: bị giới hạn theo loại xe, auto-fill mặc định
            DropdownButtonFormField<String>(
              value: _selectedLicenseClassValue(),
              decoration: InputDecoration(
                labelText: 'Hạng bằng *',
                hintText: _selectedVehicleType == null
                    ? 'Chọn loại xe trước'
                    : 'Chọn hạng bằng',
                prefixIcon: const Icon(Icons.style),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(width: 0.7),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide(
                    color: Theme.of(
                      context,
                    ).colorScheme.outline.withOpacity(0.5),
                    width: 0.7,
                  ),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide(
                    color: Theme.of(context).colorScheme.primary,
                    width: 0.7,
                  ),
                ),
              ),
              items: allowedClasses
                  .map(
                    (c) => DropdownMenuItem<String>(value: c, child: Text(c)),
                  )
                  .toList(),
              onChanged: _selectedVehicleType == null
                  ? null
                  : (value) {
                      setState(() {
                        _licenseClassController.text = (value ?? '')
                            .trim()
                            .toUpperCase();
                      });
                    },
              validator: (v) {
                if (_selectedVehicleType == null) {
                  return 'Vui lòng chọn loại xe trước khi chọn hạng bằng';
                }
                final value = (v ?? '').trim().toUpperCase();
                if (value.isEmpty) return 'Vui lòng chọn hạng bằng';
                if (!allowedClasses.contains(value)) {
                  return 'Hạng bằng không hợp lệ cho loại xe đã chọn';
                }
                return null;
              },
            ),
            const SizedBox(height: 16),

            // Reuse the existing UI below by delegating to the old section pieces.
            Row(
              children: [
                Expanded(
                  child: InkWell(
                    onTap: () => _selectDate(true),
                    child: InputDecorator(
                      decoration: InputDecoration(
                        labelText: 'Ngày cấp *',
                        prefixIcon: const Icon(Icons.calendar_today),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: const BorderSide(width: 0.7),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: BorderSide(
                            color: Theme.of(
                              context,
                            ).colorScheme.outline.withOpacity(0.5),
                            width: 0.7,
                          ),
                        ),
                      ),
                      child: Text(
                        _issueDate != null
                            ? '${_issueDate!.day}/${_issueDate!.month}/${_issueDate!.year}'
                            : 'Chọn ngày',
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: InkWell(
                    onTap: () => _selectDate(false),
                    child: InputDecorator(
                      decoration: InputDecoration(
                        labelText: 'Ngày hết hạn *',
                        prefixIcon: const Icon(Icons.event),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: const BorderSide(width: 0.7),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: BorderSide(
                            color: Theme.of(
                              context,
                            ).colorScheme.outline.withOpacity(0.5),
                            width: 0.7,
                          ),
                        ),
                      ),
                      child: Text(
                        _expiryDate != null
                            ? '${_expiryDate!.day}/${_expiryDate!.month}/${_expiryDate!.year}'
                            : 'Chọn ngày',
                      ),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _issuedByController,
              decoration: InputDecoration(
                labelText: 'Nơi cấp *',
                hintText: 'Ví dụ: Công an TP Hà Nội',
                prefixIcon: const Icon(Icons.location_city),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              validator: (v) => (v == null || v.trim().isEmpty)
                  ? 'Vui lòng nhập nơi cấp'
                  : null,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPhotosSection() {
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
                  Icons.photo_library,
                  color: Theme.of(context).colorScheme.primary,
                ),
                const SizedBox(width: 12),
                Text(
                  'Ảnh giấy phép',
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
                  child: _buildImageCard(
                    'Mặt trước *',
                    _frontImage,
                    _frontImageUrl,
                    true,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _buildImageCard(
                    'Mặt sau',
                    _backImage,
                    _backImageUrl,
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

  Widget _buildImageCard(
    String title,
    File? imageFile,
    String? imageUrl,
    bool isFront,
  ) {
    final hasImage =
        imageFile != null || (imageUrl != null && imageUrl.isNotEmpty);

    return InkWell(
      onTap: () => _selectImage(isFront),
      borderRadius: BorderRadius.circular(12),
      child: Container(
        height: 120,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: hasImage
                ? Theme.of(context).colorScheme.primary
                : Theme.of(context).colorScheme.outline.withOpacity(0.5),
            width: 2,
          ),
          color: hasImage
              ? null
              : Theme.of(
                  context,
                ).colorScheme.surfaceContainerHighest.withOpacity(0.3),
        ),
        child: hasImage
            ? Stack(
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(10),
                    child: imageFile != null
                        ? Image.file(
                            imageFile,
                            width: double.infinity,
                            height: double.infinity,
                            fit: BoxFit.cover,
                          )
                        : Image.network(
                            imageUrl!,
                            width: double.infinity,
                            height: double.infinity,
                            fit: BoxFit.cover,
                          ),
                  ),
                  const Positioned(
                    top: 8,
                    right: 8,
                    child: CircleAvatar(
                      backgroundColor: Colors.black54,
                      radius: 16,
                      child: Icon(Icons.edit, size: 16, color: Colors.white),
                    ),
                  ),
                ],
              )
            : Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.add_photo_alternate,
                    size: 32,
                    color: Theme.of(context).colorScheme.primary,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    title,
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Chạm để chọn ảnh',
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: Theme.of(
                        context,
                      ).colorScheme.onSurfaceVariant.withOpacity(0.7),
                    ),
                  ),
                ],
              ),
      ),
    );
  }

  Widget _buildBottomBar() {
    return Container(
      padding: const EdgeInsets.fromLTRB(24, 16, 24, 16),
      decoration: BoxDecoration(
        color: Theme.of(context).scaffoldBackgroundColor,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            offset: const Offset(0, -2),
            blurRadius: 8,
          ),
        ],
      ),
      child: SafeArea(
        child: Row(
          children: [
            Expanded(
              child: OutlinedButton(
                onPressed: () => context.pop(),
                style: OutlinedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  side: BorderSide(
                    color: Theme.of(context).colorScheme.outline,
                    width: 1,
                  ),
                  backgroundColor: Colors.white,
                ),
                child: const Text(
                  'Hủy',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                ),
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: ElevatedButton(
                onPressed: _save,
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  backgroundColor: Theme.of(context).colorScheme.primary,
                  foregroundColor: Colors.white,
                ),
                child: const Text(
                  'Lưu',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
