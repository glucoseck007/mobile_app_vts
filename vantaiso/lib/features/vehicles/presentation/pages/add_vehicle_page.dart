import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/widgets/loading_overlay.dart';
import '../../../../core/error/api_error.dart';
import '../../domain/entities/vehicle.dart';
import '../providers/vehicles_provider.dart';
import '../utils/vehicle_error_messages.dart';

class AddVehiclePage extends ConsumerStatefulWidget {
  const AddVehiclePage({super.key});

  @override
  ConsumerState<AddVehiclePage> createState() => _AddVehiclePageState();
}

class _AddVehiclePageState extends ConsumerState<AddVehiclePage> {
  final _formKey = GlobalKey<FormState>();

  // Vehicle basic info controllers
  final _plateNumberController = TextEditingController();
  final _manufactureYearController = TextEditingController();
  final _chassisNumberController = TextEditingController();
  final _colorController = TextEditingController();

  VehicleType _selectedVehicleType = VehicleType.car;
  bool _isLoading = false;

  @override
  void dispose() {
    _plateNumberController.dispose();
    _manufactureYearController.dispose();
    _chassisNumberController.dispose();
    _colorController.dispose();
    super.dispose();
  }

  bool _validateForm() {
    return _formKey.currentState!.validate();
  }

  Future<void> _saveVehicle() async {
    if (!_validateForm()) return;

    setState(() => _isLoading = true);

    try {
      // Call API to create basic vehicle
      final manufactureYear = _manufactureYearController.text.trim().isNotEmpty
          ? int.tryParse(_manufactureYearController.text.trim())
          : null;

      await ref
          .read(vehiclesControllerProvider.notifier)
          .createBasicVehicle(
            plateNumber: _plateNumberController.text.trim(),
            vehicleType: _selectedVehicleType,
            manufactureYear: manufactureYear,
            chassisNumber: _chassisNumberController.text.trim().isNotEmpty
                ? _chassisNumberController.text.trim()
                : null,
            color: _colorController.text.trim().isNotEmpty
                ? _colorController.text.trim()
                : null,
          );

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Thêm phương tiện thành công'),
            backgroundColor: Colors.green,
          ),
        );
        // Delay navigation to avoid conflicts with bottom navigation
        Future.delayed(const Duration(milliseconds: 100), () {
          if (mounted && context.canPop()) {
            context.pop();
          }
        });
      }
    } catch (e) {
      if (mounted) {
        String errorMessage = 'Có lỗi xảy ra khi thêm phương tiện';

        // Handle ApiError with specific error codes
        if (e is ApiError) {
          e.when(
            networkError: (message) => errorMessage =
                'Lỗi kết nối mạng. Vui lòng kiểm tra kết nối internet.',
            serverError: (message, statusCode) =>
                errorMessage = 'Lỗi máy chủ. Vui lòng thử lại sau.',
            validationError: (message, fieldErrors) =>
                errorMessage = 'Dữ liệu không hợp lệ. Vui lòng kiểm tra lại.',
            authenticationError: (message) => errorMessage =
                'Phiên đăng nhập đã hết hạn. Vui lòng đăng nhập lại.',
            specificError: (message, errorCode) {
              errorMessage =
                  VehicleErrorMessages.getVehicleCreationErrorMessage(
                    errorCode,
                    message,
                  );
            },
            accountNotActivated: (message) =>
                errorMessage = 'Tài khoản chưa được kích hoạt.',
            unknownError: (message) =>
                errorMessage = 'Đã xảy ra lỗi không xác định.',
          );
        } else {
          // Try to extract error code from the error string
          final errorString = e.toString();
          if (errorString.contains('PLATE_NUMBER_EXIST')) {
            errorMessage = VehicleErrorMessages.getVehicleCreationErrorMessage(
              'PLATE_NUMBER_EXIST',
              null,
            );
          } else if (errorString.contains('CHASSIS_NUMBER_EXIST')) {
            errorMessage = VehicleErrorMessages.getVehicleCreationErrorMessage(
              'CHASSIS_NUMBER_EXIST',
              null,
            );
          } else if (errorString.contains('INVALID_PLATE_NUMBER_FORMAT')) {
            errorMessage = VehicleErrorMessages.getVehicleCreationErrorMessage(
              'INVALID_PLATE_NUMBER_FORMAT',
              null,
            );
          } else if (errorString.contains('INVALID_CHASSIS_NUMBER_FORMAT')) {
            errorMessage = VehicleErrorMessages.getVehicleCreationErrorMessage(
              'INVALID_CHASSIS_NUMBER_FORMAT',
              null,
            );
          } else if (errorString.contains('INVALID_MANUFACTURE_YEAR')) {
            errorMessage = VehicleErrorMessages.getVehicleCreationErrorMessage(
              'INVALID_MANUFACTURE_YEAR',
              null,
            );
          }
        }

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(errorMessage),
            backgroundColor: Colors.red,
            duration: const Duration(seconds: 4),
          ),
        );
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
          title: const Text('Thêm phương tiện'),
          centerTitle: true,
          backgroundColor: Colors.transparent,
          elevation: 0,
          actions: [
            TextButton(
              onPressed: _saveVehicle,
              child: const Text(
                'Lưu',
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
              ),
            ),
          ],
        ),
        body: Form(
          key: _formKey,
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(children: [_buildBasicInfoSection()]),
          ),
        ),
      ),
    );
  }

  Widget _buildBasicInfoSection() {
    return Card(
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
                  'Thông tin cơ bản',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),

            // Vehicle Type Dropdown
            DropdownButtonFormField<VehicleType>(
              initialValue: _selectedVehicleType,
              decoration: const InputDecoration(
                labelText: 'Loại phương tiện *',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.all(Radius.circular(20)),
                ),
              ),
              items: [VehicleType.car, VehicleType.motorbike].map((type) {
                return DropdownMenuItem(
                  value: type,
                  child: Text(_getVehicleTypeDisplayName(type)),
                );
              }).toList(),
              onChanged: (value) {
                if (value != null) {
                  setState(() => _selectedVehicleType = value);
                }
              },
            ),
            const SizedBox(height: 16),

            // Plate Number
            TextFormField(
              controller: _plateNumberController,
              decoration: const InputDecoration(
                labelText: 'Biển số xe *',
                hintText: 'Ví dụ: 30A-12345, 51B-234567',
                helperText: 'Định dạng: [2 số][1-2 chữ cái]-[3-5 số]',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.all(Radius.circular(20)),
                ),
              ),
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'Vui lòng nhập biển số xe';
                }

                // Check plate number format using regex
                final plateRegex = RegExp(r'^[0-9]{2}[A-Z]{1,2}-[0-9]{3,5}$');
                if (!plateRegex.hasMatch(value.trim().toUpperCase())) {
                  return 'Biển số xe không đúng định dạng\nVí dụ đúng: 30A-12345, 51BC-67890';
                }

                return null;
              },
              textCapitalization: TextCapitalization.characters,
            ),
          ],
        ),
      ),
    );
  }

  String _getVehicleTypeDisplayName(VehicleType type) {
    return type.displayName;
  }
}
