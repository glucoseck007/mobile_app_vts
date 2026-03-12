import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:io';
import '../../../../core/domain/entities/registration_center.dart' as core;
import '../../../../core/widgets/single_line_button_text.dart';
import '../../domain/entities/vehicle_registration.dart';
import '../../../registration_centers/presentation/widgets/advanced_registration_center_selector.dart';
import '../../../registration_centers/domain/usecases/get_registration_center_by_id_use_case.dart';
import '../../../registration_centers/data/repositories/registration_centers_repository_impl.dart';
import '../providers/vehicles_provider.dart';

class RegistrationCertificateForm extends ConsumerStatefulWidget {
  final int vehicleId;
  final VehicleRegistration? registration; // For update mode
  final VoidCallback onSubmit;

  const RegistrationCertificateForm({
    super.key,
    required this.vehicleId,
    this.registration, // Optional for update mode
    required this.onSubmit,
  });

  @override
  ConsumerState<RegistrationCertificateForm> createState() =>
      _RegistrationCertificateFormState();
}

class _RegistrationCertificateFormState
    extends ConsumerState<RegistrationCertificateForm> {
  final _formKey = GlobalKey<FormState>();
  DateTime? _registrationDate;
  DateTime? _expiryDate;
  core.RegistrationCenter? _selectedCenter;
  int _notifyDays = 7; // Default to 7 days
  bool _isNotificationEnabled = true; // Enable notification by default
  File? _frontImage;
  File? _backImage;
  String? _frontImageUrl; // For existing images from server
  String? _backImageUrl; // For existing images from server
  bool _isSubmitting = false;
  bool _showValidationErrors = false;
  bool _isLoadingCenter = false;

  final ImagePicker _picker = ImagePicker();

  @override
  void initState() {
    super.initState();
    _loadExistingData();
  }

  Future<void> _loadExistingData() async {
    // Load existing registration data if available
    if (widget.registration == null) return;

    setState(() {
      _registrationDate = widget.registration!.registrationDate;
      _expiryDate = widget.registration!.expiryDate;
      _notifyDays = widget.registration!.notifyDays ?? 7;
      _isNotificationEnabled = (widget.registration!.notifyDays ?? 0) > 0;
      _frontImageUrl = widget.registration!.frontImageUrl;
      _backImageUrl = widget.registration!.backImageUrl;
    });

    // Load full registration center details from API if centerId is available
    if (widget.registration!.registrationCenter != null) {
      final centerId = int.tryParse(widget.registration!.registrationCenter!);
      if (centerId != null) {
        await _loadRegistrationCenter(centerId);
      }
    }
  }

  Future<void> _loadRegistrationCenter(int centerId) async {
    if (!mounted) return;

    print('🔍 Loading registration center with ID: $centerId');

    setState(() {
      _isLoadingCenter = true;
    });

    try {
      final repository = ref.read(registrationCentersRepositoryProvider);
      final useCase = GetRegistrationCenterByIdUseCase(repository);
      final center = await useCase.call(centerId);

      print('✅ Loaded center: ${center.name}, Province: ${center.province}');

      if (mounted) {
        setState(() {
          // Convert feature entity to core entity
          _selectedCenter = core.RegistrationCenter(
            id: center.id,
            name: center.name,
            address: center.address,
            phone: center.phone,
            email: center.email,
            province: center.province,
          );
          _isLoadingCenter = false;
        });

        print(
          '✅ Selected center set: ${_selectedCenter?.name}, Province: ${_selectedCenter?.province}',
        );
      }
    } catch (e) {
      print('❌ Error loading registration center: $e');

      if (mounted) {
        setState(() {
          _isLoadingCenter = false;
          // Fallback to basic center info if API call fails
          _selectedCenter = core.RegistrationCenter(
            id: centerId,
            name: widget.registration!.centerName ?? 'Không rõ',
            address: '',
            phone: '',
            email: '',
          );
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Form(
      key: _formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Notification days - highlighted and first
          _buildNotificationSection(),
          const SizedBox(height: 24),

          // Registration date
          _buildDateField(
            label: 'Ngày đăng kiểm *',
            selectedDate: _registrationDate,
            maxDate: DateTime.now(), // Cannot select future dates
            onDateSelected: (date) {
              setState(() {
                _registrationDate = date;
                // Reset expiry date if it's before registration date
                if (_expiryDate != null && _expiryDate!.isBefore(date)) {
                  _expiryDate = null;
                }
              });
            },
            validator: (date) {
              if (date == null) {
                return 'Vui lòng chọn ngày đăng kiểm';
              }
              if (date.isAfter(DateTime.now())) {
                return 'Ngày đăng kiểm không thể ở tương lai';
              }
              return null;
            },
          ),
          const SizedBox(height: 16),

          // Expiry date
          _buildDateField(
            label: 'Ngày hết hạn *',
            selectedDate: _expiryDate,
            minDate: DateTime.now(), // Prevent selecting past dates
            onDateSelected: (date) {
              setState(() {
                _expiryDate = date;
              });
            },
            validator: (date) {
              if (date == null) {
                return 'Vui lòng chọn ngày hết hạn';
              }
              if (date.isBefore(DateTime.now())) {
                return 'Ngày hết hạn không thể ở quá khứ';
              }
              if (_registrationDate != null &&
                  date.isBefore(_registrationDate!)) {
                return 'Ngày hết hạn phải sau ngày đăng kiểm';
              }
              return null;
            },
          ),
          const SizedBox(height: 16),

          // Advanced registration center selector
          if (_isLoadingCenter)
            const Center(
              child: Padding(
                padding: EdgeInsets.all(16.0),
                child: CircularProgressIndicator(),
              ),
            )
          else
            AdvancedRegistrationCenterSelector(
              selectedCenter: _selectedCenter,
              onChanged: (center) {
                setState(() {
                  _selectedCenter = center;
                });
              },
              errorText: _showValidationErrors && _selectedCenter == null
                  ? 'Vui lòng chọn trung tâm đăng kiểm'
                  : null,
            ),
          const SizedBox(height: 16),

          // Image upload section
          _buildImageUploadSection(),
          const SizedBox(height: 24),

          // Submit button
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: _isSubmitting ? null : _handleSubmit,
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 16),
                backgroundColor: Theme.of(context).colorScheme.primary,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              child: _isSubmitting
                  ? const SizedBox(
                      height: 20,
                      width: 20,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                      ),
                    )
                  : const SingleLineButtonText(
                      'Cập nhật giấy chứng nhận đăng kiểm',
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDateField({
    required String label,
    required DateTime? selectedDate,
    required Function(DateTime) onDateSelected,
    required String? Function(DateTime?) validator,
    DateTime? maxDate, // Optional max date restriction
    DateTime? minDate, // Optional min date restriction
  }) {
    return InkWell(
      onTap: () => _selectDate(
        context,
        selectedDate,
        onDateSelected,
        maxDate: maxDate,
        minDate: minDate,
      ),
      child: InputDecorator(
        decoration: InputDecoration(
          labelText: label,
          border: const OutlineInputBorder(
            borderRadius: BorderRadius.all(Radius.circular(18)),
          ),
          suffixIcon: const Icon(Icons.calendar_today),
          errorText: _showValidationErrors ? validator(selectedDate) : null,
        ),
        child: Text(
          selectedDate != null
              ? '${selectedDate.day}/${selectedDate.month}/${selectedDate.year}'
              : 'Chọn ngày',
          style: selectedDate != null
              ? null
              : TextStyle(
                  color: Theme.of(
                    context,
                  ).colorScheme.onSurfaceVariant.withOpacity(0.6),
                ),
        ),
      ),
    );
  }

  Widget _buildNotificationSection() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: _isNotificationEnabled
            ? Theme.of(context).colorScheme.primaryContainer.withOpacity(0.3)
            : Theme.of(context).colorScheme.surfaceContainerHighest.withOpacity(0.3),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: _isNotificationEnabled
              ? Theme.of(context).colorScheme.primary
              : Theme.of(context).colorScheme.outline,
          width: 2,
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
                      'Tiện ích nhắc lịch đăng kiểm sắp đến hạn',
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
              // Menu button to enable/disable notification
              PopupMenuButton<bool>(
                initialValue: _isNotificationEnabled,
                onSelected: (bool value) {
                  setState(() {
                    _isNotificationEnabled = value;
                    // If disabled, can keep current _notifyDays or reset to 0
                    // We'll keep it for when user re-enables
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
                    color: Theme.of(context).colorScheme.surface,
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
              'Chọn thời gian nhắc nhở trước khi giấy chứng nhận hết hạn. Cần gọi TTĐK khi chọn:',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 16),
            LayoutBuilder(
              builder: (context, constraints) {
                // Calculate dynamic font size based on available width
                final buttonWidth =
                    (constraints.maxWidth - 16) / 3; // 16 for spacing
                final fontSize = buttonWidth < 90
                    ? 11.0
                    : (buttonWidth < 110 ? 12.0 : 13.0);

                return Row(
                  children: [3, 7, 14].map((days) {
                    final bool isSelected = _notifyDays == days;
                    return Expanded(
                      child: Padding(
                        padding: EdgeInsets.only(right: days != 14 ? 8 : 0),
                        child: GestureDetector(
                          onTap: _isNotificationEnabled
                              ? () {
                                  setState(() {
                                    _notifyDays = days;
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
                                  ? Theme.of(context).colorScheme.surfaceContainerHighest
                                        .withOpacity(0.5)
                                  : (isSelected
                                        ? Theme.of(context).colorScheme.primary
                                        : Theme.of(
                                            context,
                                          ).colorScheme.surface),
                              borderRadius: BorderRadius.circular(20),
                              border: Border.all(
                                color: !_isNotificationEnabled
                                    ? Theme.of(
                                        context,
                                      ).colorScheme.outline.withOpacity(0.3)
                                    : (isSelected
                                          ? Theme.of(
                                              context,
                                            ).colorScheme.primary
                                          : Theme.of(
                                              context,
                                            ).colorScheme.outline),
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
                                    color: isSelected
                                        ? Colors.white
                                        : Colors.transparent,
                                    border: Border.all(
                                      color: isSelected
                                          ? Colors.white
                                          : Theme.of(
                                              context,
                                            ).colorScheme.outline,
                                      width: 2,
                                    ),
                                  ),
                                  child: isSelected
                                      ? Center(
                                          child: Container(
                                            width: 6,
                                            height: 6,
                                            decoration: BoxDecoration(
                                              shape: BoxShape.circle,
                                              color: Theme.of(
                                                context,
                                              ).colorScheme.primary,
                                            ),
                                          ),
                                        )
                                      : null,
                                ),
                                const SizedBox(width: 6),
                                Flexible(
                                  child: FittedBox(
                                    fit: BoxFit.scaleDown,
                                    child: Text(
                                      '$days ngày',
                                      style: TextStyle(
                                        color: isSelected
                                            ? Colors.white
                                            : Theme.of(
                                                context,
                                              ).colorScheme.onSurface,
                                        fontWeight: isSelected
                                            ? FontWeight.bold
                                            : FontWeight.normal,
                                        fontSize: fontSize,
                                      ),
                                      maxLines: 1,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    );
                  }).toList(),
                );
              },
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildImageUploadSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Giấy chứng nhận',
          style: Theme.of(
            context,
          ).textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w500),
        ),
        const SizedBox(height: 8),
        Text(
          'Khuyến nghị upload ảnh để tiện tra cứu, sử dụng khi cần như: tra cứu phạt nguội',
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
            color: Theme.of(context).colorScheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: _buildImageUploadCard(
                'Mặt trước',
                _frontImage,
                _frontImageUrl,
                () => _pickImage(true),
                Icons.credit_card,
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: _buildImageUploadCard(
                'Mặt sau',
                _backImage,
                _backImageUrl,
                () => _pickImage(false),
                Icons.flip_to_back,
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildImageUploadCard(
    String title,
    File? imageFile,
    String? imageUrl,
    VoidCallback onTap,
    IconData icon,
  ) {
    final hasImage = imageFile != null || imageUrl != null;

    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 120,
        decoration: BoxDecoration(
          border: Border.all(
            color: Theme.of(context).colorScheme.outline.withOpacity(0.3),
          ),
          borderRadius: BorderRadius.circular(8),
          color: hasImage
              ? null
              : Theme.of(context).colorScheme.surfaceContainerHighest.withOpacity(0.3),
        ),
        child: hasImage
            ? ClipRRect(
                borderRadius: BorderRadius.circular(7),
                child: Stack(
                  children: [
                    // Display image from File or URL
                    if (imageFile != null)
                      Image.file(
                        imageFile,
                        width: double.infinity,
                        height: double.infinity,
                        fit: BoxFit.cover,
                      )
                    else if (imageUrl != null)
                      Image.network(
                        imageUrl,
                        width: double.infinity,
                        height: double.infinity,
                        fit: BoxFit.cover,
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
                        errorBuilder: (context, error, stackTrace) {
                          return Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                Icons.broken_image,
                                size: 32,
                                color: Theme.of(context).colorScheme.error,
                              ),
                              const SizedBox(height: 4),
                              Text(
                                'Lỗi tải ảnh',
                                style: TextStyle(
                                  color: Theme.of(context).colorScheme.error,
                                  fontSize: 12,
                                ),
                              ),
                            ],
                          );
                        },
                      ),
                    Positioned(
                      top: 4,
                      right: 4,
                      child: Container(
                        decoration: BoxDecoration(
                          color: Colors.black.withOpacity(0.6),
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: IconButton(
                          icon: const Icon(
                            Icons.edit,
                            color: Colors.white,
                            size: 16,
                          ),
                          onPressed: onTap,
                          padding: const EdgeInsets.all(4),
                          constraints: const BoxConstraints(
                            minWidth: 24,
                            minHeight: 24,
                          ),
                        ),
                      ),
                    ),
                    // Show indicator if this is URL (old image)
                    if (imageFile == null && imageUrl != null)
                      Positioned(
                        bottom: 4,
                        left: 4,
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 6,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.blue.withOpacity(0.8),
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: const Text(
                            'Ảnh hiện tại',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 10,
                              fontWeight: FontWeight.bold,
                            ),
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
                    size: 32,
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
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
                    'Chụp/Chọn ảnh',
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
      ),
    );
  }

  Future<void> _selectDate(
    BuildContext context,
    DateTime? currentDate,
    Function(DateTime) onDateSelected, {
    DateTime? maxDate,
    DateTime? minDate,
  }) async {
    try {
      final DateTime now = DateTime.now();
      final DateTime initialDate = currentDate ?? now;
      final DateTime effectiveMaxDate = maxDate ?? DateTime(2030);
      final DateTime effectiveMinDate = minDate ?? DateTime(2000);

      final DateTime? picked = await showDatePicker(
        context: context,
        initialDate: initialDate.isAfter(effectiveMaxDate)
            ? effectiveMaxDate
            : (initialDate.isBefore(effectiveMinDate)
                  ? effectiveMinDate
                  : initialDate),
        firstDate: effectiveMinDate,
        lastDate: effectiveMaxDate,
      );
      if (picked != null && mounted) {
        onDateSelected(picked);
      }
    } catch (e) {
      print('Error selecting date: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Không thể mở lịch. Vui lòng thử lại.'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  Future<void> _pickImage(bool isFront) async {
    try {
      final ImageSource? source = await showModalBottomSheet<ImageSource>(
        context: context,
        builder: (BuildContext context) {
          return SafeArea(
            child: Wrap(
              children: [
                ListTile(
                  leading: const Icon(Icons.camera_alt),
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

      if (source != null && mounted) {
        final XFile? image = await _picker.pickImage(
          source: source,
          maxWidth: 1080,
          maxHeight: 1080,
          imageQuality: 85,
        );

        if (image != null && mounted) {
          setState(() {
            if (isFront) {
              _frontImage = File(image.path);
            } else {
              _backImage = File(image.path);
            }
          });
        }
      }
    } catch (e) {
      print('Error picking image: $e');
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

  Future<void> _handleSubmit() async {
    // Show validation errors when user attempts to submit
    setState(() {
      _showValidationErrors = true;
    });

    if (!_formKey.currentState!.validate()) {
      return;
    }

    if (_selectedCenter == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Vui lòng chọn trung tâm đăng kiểm'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    setState(() {
      _isSubmitting = true;
    });

    try {
      if (widget.registration != null) {
        // Update mode - existing registration
        await ref
            .read(vehiclesControllerProvider.notifier)
            .updateVehicleRegistration(
              vehicleId: widget.vehicleId,
              registrationId: widget.registration!.id,
              registrationDate: _registrationDate!,
              expiryDate: _expiryDate!,
              centerId: _selectedCenter!.id,
              notifyDays: _isNotificationEnabled ? _notifyDays : 0,
              certificateImageFront: _frontImage,
              certificateImageBack: _backImage,
            );
      } else {
        // Create mode - create new registration
        await ref
            .read(vehiclesControllerProvider.notifier)
            .createVehicleRegistration(
              vehicleId: widget.vehicleId,
              registrationDate: _registrationDate!,
              expiryDate: _expiryDate!,
              centerId: _selectedCenter!.id,
              notifyDays: _isNotificationEnabled ? _notifyDays : 0,
              certificateImageFront: _frontImage,
              certificateImageBack: _backImage,
            );
      }

      if (mounted) {
        widget.onSubmit();
      }
    } catch (e) {
      // Error handling is done in the provider with error toast
      print('Error updating registration: $e');
    } finally {
      if (mounted) {
        setState(() {
          _isSubmitting = false;
        });
      }
    }
  }
}
