import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';
import 'dart:io';
import '../../../registration_centers/presentation/providers/registration_centers_provider.dart';
import '../../domain/entities/vehicle_registration.dart';

class VehicleRegistrationUpdatePage extends ConsumerStatefulWidget {
  final String vehicleId;
  final VehicleRegistration? initialRegistration;

  const VehicleRegistrationUpdatePage({
    super.key,
    required this.vehicleId,
    this.initialRegistration,
  });

  @override
  ConsumerState<VehicleRegistrationUpdatePage> createState() =>
      _VehicleRegistrationUpdatePageState();
}

class _VehicleRegistrationUpdatePageState
    extends ConsumerState<VehicleRegistrationUpdatePage> {
  final _formKey = GlobalKey<FormState>();

  // Changed from TextEditingController to List for multiple selections
  List<int> _selectedNotifyDays = [7]; // Default: 7 days

  DateTime? _registrationDate;
  DateTime? _expiryDate;
  String? _selectedCenterId;
  File? _frontImage;
  File? _backImage;
  final ImagePicker _picker = ImagePicker();

  @override
  void initState() {
    super.initState();

    // Initialize fields with existing data if available
    final initial = widget.initialRegistration;
    if (initial != null) {
      _registrationDate = initial.registrationDate;
      _expiryDate = initial.expiryDate;
      // Initialize selected notify days from existing data
      if (initial.notifyDays != null && initial.notifyDays! > 0) {
        _selectedNotifyDays = [initial.notifyDays!];
      }
      // Don't set _selectedCenterId here because registrationCenter is a name, not an ID
      // We'll match it after centers are loaded
    }

    // Load registration centers when page loads
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(registrationCentersProvider.notifier).loadRegistrationCenters();

      // After centers are loaded, match the center name to ID
      if (initial?.registrationCenter != null) {
        _matchCenterNameToId(initial!.registrationCenter!);
      }
    });
  }

  void _matchCenterNameToId(String centerName) {
    // Wait a bit for centers to load
    Future.delayed(const Duration(milliseconds: 500), () {
      if (!mounted) return;
      final centers = ref.read(registrationCentersProvider).centers;
      final matchedCenter = centers.firstWhere(
        (center) => center.name == centerName,
        orElse: () => centers.first,
      );
      if (mounted) {
        setState(() {
          _selectedCenterId = matchedCenter.id.toString();
        });
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final registrationCentersState = ref.watch(registrationCentersProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Cập nhật đăng kiểm'),
        backgroundColor: Colors.blue,
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildDateSection(),
              const SizedBox(height: 20),
              _buildCenterSection(registrationCentersState),
              const SizedBox(height: 20),
              _buildNotifySection(),
              const SizedBox(height: 20),
              _buildImageSection(),
              const SizedBox(height: 30),
              _buildSubmitButton(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDateSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Thông tin thời gian',
          style: Theme.of(
            context,
          ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 12),
        _buildDateField(
          label: 'Ngày đăng kiểm',
          date: _registrationDate,
          onTap: () => _selectDate(context, true),
        ),
        const SizedBox(height: 12),
        _buildDateField(
          label: 'Ngày hết hạn',
          date: _expiryDate,
          onTap: () => _selectDate(context, false),
        ),
      ],
    );
  }

  Widget _buildDateField({
    required String label,
    required DateTime? date,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      child: InputDecorator(
        decoration: InputDecoration(
          labelText: label,
          border: const OutlineInputBorder(),
          suffixIcon: const Icon(Icons.calendar_today),
        ),
        child: Text(
          date != null ? DateFormat('dd/MM/yyyy').format(date) : 'Chọn ngày',
          style: date != null ? null : TextStyle(color: Colors.grey[600]),
        ),
      ),
    );
  }

  Widget _buildCenterSection(
    RegistrationCentersState registrationCentersState,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Trung tâm đăng kiểm',
          style: Theme.of(
            context,
          ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 12),
        if (registrationCentersState.isLoading)
          const Center(child: CircularProgressIndicator())
        else if (registrationCentersState.hasError)
          Text(
            'Lỗi: ${registrationCentersState.errorMessage ?? "Không thể tải danh sách"}',
            style: const TextStyle(color: Colors.red),
          )
        else
          DropdownButtonFormField<String>(
            initialValue: _selectedCenterId,
            decoration: const InputDecoration(
              labelText: 'Chọn trung tâm đăng kiểm',
              border: OutlineInputBorder(),
            ),
            items: registrationCentersState.centers.map((center) {
              return DropdownMenuItem(
                value: center.id.toString(),
                child: Text(center.name),
              );
            }).toList(),
            onChanged: (value) {
              setState(() {
                _selectedCenterId = value;
              });
            },
            validator: (value) {
              if (value == null || value.isEmpty) {
                return 'Vui lòng chọn trung tâm đăng kiểm';
              }
              return null;
            },
          ),
      ],
    );
  }

  Widget _buildNotifySection() {
    // Available notification options
    final notifyOptions = [7, 14, 30, 60, 90];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Thông báo trước hạn',
          style: Theme.of(
            context,
          ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 8),
        Text(
          'Chọn các mốc thời gian bạn muốn nhận thông báo (có thể chọn nhiều):',
          style: Theme.of(
            context,
          ).textTheme.bodySmall?.copyWith(color: Colors.grey[600]),
        ),
        const SizedBox(height: 12),
        Container(
          decoration: BoxDecoration(
            border: Border.all(color: Colors.grey[300]!),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Column(
            children: notifyOptions.map((days) {
              final isSelected = _selectedNotifyDays.contains(days);
              return CheckboxListTile(
                title: Text('$days ngày trước'),
                subtitle: Text(_getNotifyDescription(days)),
                value: isSelected,
                onChanged: (bool? value) {
                  setState(() {
                    if (value == true) {
                      _selectedNotifyDays.add(days);
                      _selectedNotifyDays.sort(); // Keep sorted
                    } else {
                      _selectedNotifyDays.remove(days);
                    }
                  });
                },
                controlAffinity: ListTileControlAffinity.leading,
              );
            }).toList(),
          ),
        ),
        if (_selectedNotifyDays.isEmpty)
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: Text(
              'Vui lòng chọn ít nhất một mốc thông báo',
              style: TextStyle(
                color: Theme.of(context).colorScheme.error,
                fontSize: 12,
              ),
            ),
          ),
      ],
    );
  }

  String _getNotifyDescription(int days) {
    if (days <= 7) {
      return 'Nhắc sát hạn';
    } else if (days <= 30) {
      return 'Nhắc trung hạn';
    } else {
      return 'Nhắc dài hạn';
    }
  }

  Widget _buildImageSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Hình ảnh giấy đăng kiểm',
          style: Theme.of(
            context,
          ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: _buildImagePicker(
                title: 'Mặt trước',
                image: _frontImage,
                imageUrl: widget.initialRegistration?.frontImageUrl,
                onTap: () => _pickImage(true),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _buildImagePicker(
                title: 'Mặt sau',
                image: _backImage,
                imageUrl: widget.initialRegistration?.backImageUrl,
                onTap: () => _pickImage(false),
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
    String? imageUrl,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 120,
        decoration: BoxDecoration(
          border: Border.all(color: Colors.grey),
          borderRadius: BorderRadius.circular(8),
        ),
        child: image != null
            ? ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: Image.file(image, fit: BoxFit.cover),
              )
            : imageUrl != null
            ? ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    Image.network(
                      imageUrl,
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) {
                        return Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Icon(
                              Icons.broken_image,
                              size: 40,
                              color: Colors.grey,
                            ),
                            const SizedBox(height: 8),
                            Text(
                              title,
                              style: const TextStyle(color: Colors.grey),
                            ),
                          ],
                        );
                      },
                    ),
                    Positioned(
                      bottom: 8,
                      right: 8,
                      child: Container(
                        padding: const EdgeInsets.all(4),
                        decoration: BoxDecoration(
                          color: Colors.black54,
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: const Icon(
                          Icons.edit,
                          color: Colors.white,
                          size: 16,
                        ),
                      ),
                    ),
                  ],
                ),
              )
            : Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.camera_alt, size: 40, color: Colors.grey),
                  const SizedBox(height: 8),
                  Text(title, style: const TextStyle(color: Colors.grey)),
                ],
              ),
      ),
    );
  }

  Widget _buildSubmitButton() {
    return SizedBox(
      width: double.infinity,
      child: ElevatedButton(
        onPressed: _submitForm,
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.blue,
          foregroundColor: Colors.white,
          padding: const EdgeInsets.symmetric(vertical: 16),
        ),
        child: const Text(
          'Cập nhật đăng kiểm',
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
        ),
      ),
    );
  }

  Future<void> _selectDate(
    BuildContext context,
    bool isRegistrationDate,
  ) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );

    if (picked != null) {
      setState(() {
        if (isRegistrationDate) {
          _registrationDate = picked;
        } else {
          _expiryDate = picked;
        }
      });
    }
  }

  Future<void> _pickImage(bool isFront) async {
    final XFile? image = await _picker.pickImage(
      source: ImageSource.camera,
      imageQuality: 80,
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
  }

  void _submitForm() {
    if (_formKey.currentState!.validate()) {
      if (_registrationDate == null) {
        _showError('Vui lòng chọn ngày đăng kiểm');
        return;
      }
      if (_expiryDate == null) {
        _showError('Vui lòng chọn ngày hết hạn');
        return;
      }
      if (_selectedNotifyDays.isEmpty) {
        _showError('Vui lòng chọn ít nhất một mốc thông báo');
        return;
      }

      // Only require images if this is a new registration (no initial data)
      final hasExistingImages =
          widget.initialRegistration?.frontImageUrl != null ||
          widget.initialRegistration?.backImageUrl != null;
      if (!hasExistingImages && (_frontImage == null || _backImage == null)) {
        _showError('Vui lòng chụp ảnh mặt trước và mặt sau giấy đăng kiểm');
        return;
      }

      // TODO: Call API to update vehicle registration with _selectedNotifyDays (List<int>)
      // Example:
      // await repository.updateVehicleRegistration(
      //   vehicleId,
      //   registrationId,
      //   registrationDate: _registrationDate!,
      //   expiryDate: _expiryDate!,
      //   centerId: int.parse(_selectedCenterId!),
      //   notifyDays: _selectedNotifyDays, // Now sending List<int>
      //   certificateImageFront: _frontImage,
      //   certificateImageBack: _backImage,
      // );

      _showSuccess(
        'Cập nhật đăng kiểm thành công! Đã chọn ${_selectedNotifyDays.length} mốc thông báo: ${_selectedNotifyDays.join(", ")} ngày',
      );
    }
  }

  void _showError(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), backgroundColor: Colors.red),
    );
  }

  void _showSuccess(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), backgroundColor: Colors.green),
    );
    Navigator.of(context).pop();
  }

  @override
  void dispose() {
    super.dispose();
  }
}
