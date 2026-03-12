import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:io';
import '../../../../core/widgets/single_line_button_text.dart';
import '../../domain/entities/vehicle_insurance_detail.dart';
import '../providers/vehicles_provider.dart';

class InsuranceCertificateForm extends ConsumerStatefulWidget {
  final int vehicleId;
  final VehicleInsuranceDetail? insurance; // For update mode
  final VoidCallback onSubmit;

  const InsuranceCertificateForm({
    super.key,
    required this.vehicleId,
    this.insurance, // Optional for update mode
    required this.onSubmit,
  });

  @override
  ConsumerState<InsuranceCertificateForm> createState() =>
      _InsuranceCertificateFormState();
}

class _InsuranceCertificateFormState
    extends ConsumerState<InsuranceCertificateForm> {
  final _formKey = GlobalKey<FormState>();
  DateTime? _issueDate;
  DateTime? _expiryDate;
  int _notifyDays = 7; // Default to 7 days
  bool _isNotificationEnabled = true; // Default enabled
  File? _frontImage;
  File? _backImage;
  String? _frontImageUrl; // For existing images from server
  String? _backImageUrl; // For existing images from server
  bool _isSubmitting = false;
  bool _showValidationErrors = false;

  final ImagePicker _picker = ImagePicker();

  @override
  void initState() {
    super.initState();
    // Load existing insurance data if available
    if (widget.insurance != null) {
      _issueDate = widget.insurance!.issueDate;
      _expiryDate = widget.insurance!.expiryDate;
      _notifyDays = widget.insurance!.notifyDays;
      _frontImageUrl = widget.insurance!.frontImageUrl;
      _backImageUrl = widget.insurance!.backImageUrl;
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

          // Issue date
          _buildDateField(
            label: 'Ngày phát hành *',
            selectedDate: _issueDate,
            onDateSelected: (date) {
              setState(() {
                _issueDate = date;
                // Reset expiry date if it's before issue date
                if (_expiryDate != null && _expiryDate!.isBefore(date)) {
                  _expiryDate = null;
                }
              });
            },
            validator: (date) {
              if (date == null) {
                return 'Vui lòng chọn ngày phát hành';
              }
              return null;
            },
          ),
          const SizedBox(height: 16),

          // Expiry date
          _buildDateField(
            label: 'Ngày hết hạn *',
            selectedDate: _expiryDate,
            onDateSelected: (date) {
              setState(() {
                _expiryDate = date;
              });
            },
            validator: (date) {
              if (date == null) {
                return 'Vui lòng chọn ngày hết hạn';
              }
              if (_issueDate != null && date.isBefore(_issueDate!)) {
                return 'Ngày hết hạn phải sau ngày phát hành';
              }
              return null;
            },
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
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const SingleLineButtonText(
                      'Cập nhật giấy chứng nhận bảo hiểm',
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.bold,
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
  }) {
    return InkWell(
      onTap: () => _selectDate(context, selectedDate, onDateSelected),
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
        color: Theme.of(context).colorScheme.primaryContainer.withOpacity(0.3),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: Theme.of(context).colorScheme.primary,
          width: 2,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                _isNotificationEnabled
                    ? Icons.notifications_active
                    : Icons.notifications_off,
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
                      'Tiện ích nhắc lịch bảo hiểm sắp đến hạn',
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
              'Chọn thời gian nhắc nhở trước khi bảo hiểm hết hạn:',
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
                                    color: !_isNotificationEnabled
                                        ? Colors.transparent
                                        : (isSelected
                                              ? Colors.white
                                              : Colors.transparent),
                                    border: Border.all(
                                      color: !_isNotificationEnabled
                                          ? Theme.of(context)
                                                .colorScheme
                                                .outline
                                                .withOpacity(0.3)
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
    Function(DateTime) onDateSelected,
  ) async {
    try {
      final DateTime? picked = await showDatePicker(
        context: context,
        initialDate: currentDate ?? DateTime.now(),
        firstDate: DateTime(2000),
        lastDate: DateTime(2030),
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

    // Check if we have images (either new files or existing URLs)
    final hasImages =
        (_frontImage != null || _frontImageUrl != null) &&
        (_backImage != null || _backImageUrl != null);

    if (!hasImages) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Vui lòng upload ảnh mặt trước và mặt sau'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    setState(() {
      _isSubmitting = true;
    });

    try {
      if (widget.insurance != null) {
        // Update mode - existing insurance
        await ref
            .read(vehiclesControllerProvider.notifier)
            .updateVehicleInsurance(
              vehicleId: widget.vehicleId,
              insuranceId: widget.insurance!.id,
              issueDate: _issueDate!,
              expiryDate: _expiryDate!,
              notifyDays: _notifyDays,
              insuranceImageFront:
                  _frontImage, // Can be null if keeping old image
              insuranceImageBack:
                  _backImage, // Can be null if keeping old image
            );
      } else {
        // Create mode - need to call create API (not implemented yet)
        // This would be for creating new insurance
        throw UnimplementedError('Create insurance not yet implemented');
      }

      if (mounted) {
        widget.onSubmit();
      }
    } catch (e) {
      // Error handling is done in the provider with error toast
      print('Error updating insurance: $e');
    } finally {
      if (mounted) {
        setState(() {
          _isSubmitting = false;
        });
      }
    }
  }
}
