import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/widgets/loading_overlay.dart';
import '../../domain/entities/vehicle_detail.dart';
import '../providers/vehicles_provider.dart';
import '../../../profile/presentation/providers/vehicle_registration_provider.dart';

class CompleteVehicleInfoForm extends ConsumerStatefulWidget {
  final VehicleDetail vehicleDetail;
  final VoidCallback onCompleted;

  const CompleteVehicleInfoForm({
    super.key,
    required this.vehicleDetail,
    required this.onCompleted,
  });

  @override
  ConsumerState<CompleteVehicleInfoForm> createState() =>
      _CompleteVehicleInfoFormState();
}

class _CompleteVehicleInfoFormState
    extends ConsumerState<CompleteVehicleInfoForm> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _plateNumberController;
  late TextEditingController _manufactureYearController;
  late TextEditingController _chassisNumberController;
  late TextEditingController _engineNumberController;
  late TextEditingController _colorController;

  bool _isSubmitting = false;
  bool _didPrefillFromRegistration = false;
  bool _chassisEdited = false;
  bool _engineEdited = false;

  @override
  void initState() {
    super.initState();
    _plateNumberController = TextEditingController(
      text: widget.vehicleDetail.plateNumber,
    );
    _manufactureYearController = TextEditingController(
      text: widget.vehicleDetail.manufactureYear?.toString() ?? '',
    );
    _chassisNumberController = TextEditingController(
      text: widget.vehicleDetail.chassisNumber ?? '',
    );
    _engineNumberController = TextEditingController(
      text: widget.vehicleDetail.engineNumber ?? '',
    );
    _colorController = TextEditingController(
      text: widget.vehicleDetail.color ?? '',
    );
  }

  @override
  void dispose() {
    _plateNumberController.dispose();
    _manufactureYearController.dispose();
    _chassisNumberController.dispose();
    _engineNumberController.dispose();
    _colorController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final regs = ref.watch(myVehicleRegistrationsProvider).asData?.value;
    if (!_didPrefillFromRegistration && regs != null) {
      _didPrefillFromRegistration = true;

      final normalizedPlate =
          widget.vehicleDetail.plateNumber.trim().toUpperCase();
      final match = regs.cast().firstWhere(
        (r) =>
            (r.vehicleId != null && r.vehicleId == widget.vehicleDetail.id) ||
            r.plateNumber.trim().toUpperCase() == normalizedPlate,
        orElse: () => null,
      );

      if (match != null) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (!mounted) return;

          if (!_chassisEdited &&
              _chassisNumberController.text.trim().isEmpty &&
              match.vinNumber.trim().isNotEmpty) {
            _chassisNumberController.text = match.vinNumber.trim();
          }

          if (!_engineEdited &&
              _engineNumberController.text.trim().isEmpty &&
              match.engineNumber.trim().isNotEmpty) {
            _engineNumberController.text = match.engineNumber.trim();
          }
        });
      }
    }

    return LoadingOverlay(
      isLoading: _isSubmitting,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Bổ sung thông tin xe'),
          centerTitle: true,
          backgroundColor: Colors.transparent,
          elevation: 0,
          actions: [
            TextButton(
              onPressed: _saveVehicleInfo,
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
            child: Column(
              children: [
                // Information message
                Container(
                  padding: const EdgeInsets.all(16),
                  margin: const EdgeInsets.only(bottom: 16),
                  decoration: BoxDecoration(
                    color: Theme.of(context).colorScheme.primaryContainer,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        Icons.info_outline,
                        color: Theme.of(context).colorScheme.primary,
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          'Vui lòng bổ sung đầy đủ thông tin cơ bản của phương tiện để tiếp tục',
                          style: TextStyle(
                            color: Theme.of(
                              context,
                            ).colorScheme.onPrimaryContainer,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                _buildBasicInfoSection(),
              ],
            ),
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

            // Plate Number (Read-only)
            TextFormField(
              controller: _plateNumberController,
              enabled: false,
              decoration: InputDecoration(
                labelText: 'Biển số xe *',
                hintText: 'Ví dụ: 30A-12345',
                helperText: 'Định dạng: [2 số][1-2 chữ cái]-[3-5 số]',
                border: const OutlineInputBorder(
                  borderRadius: BorderRadius.all(Radius.circular(20)),
                ),
                filled: true,
                fillColor: Colors.grey.shade100,
              ),
              textCapitalization: TextCapitalization.characters,
            ),
            const SizedBox(height: 16),

            // Manufacture Year
            TextFormField(
              controller: _manufactureYearController,
              decoration: const InputDecoration(
                labelText: 'Năm sản xuất',
                hintText: 'Ví dụ: 2020 (Tùy chọn)',
                helperText: 'Năm sản xuất từ 1990 đến hiện tại',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.all(Radius.circular(20)),
                ),
              ),
              keyboardType: TextInputType.number,
              validator: (value) {
                if (value != null && value.trim().isNotEmpty) {
                  final year = int.tryParse(value.trim());
                  if (year == null) {
                    return 'Vui lòng nhập năm sản xuất hợp lệ';
                  }
                  if (year < 1990) {
                    return 'Năm sản xuất phải từ 1990 trở lên';
                  }
                  if (year > DateTime.now().year) {
                    return 'Năm sản xuất không được là năm tương lai';
                  }
                }
                return null;
              },
            ),
            const SizedBox(height: 16),

            // Chassis Number
            TextFormField(
              controller: _chassisNumberController,
              onChanged: (_) => _chassisEdited = true,
              decoration: const InputDecoration(
                labelText: 'Số khung',
                hintText: 'Ví dụ: 1HGBH41JXMN109186 (Tùy chọn)',
                helperText: 'Số khung xe phải có 17 ký tự (chữ và số)',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.all(Radius.circular(20)),
                ),
              ),
              textCapitalization: TextCapitalization.characters,
              validator: (value) {
                if (value != null && value.trim().isNotEmpty) {
                  final chassisRegex = RegExp(r'^[A-Z0-9]{17}$');
                  if (!chassisRegex.hasMatch(value.trim().toUpperCase())) {
                    return 'Số khung xe phải có 17 ký tự (chữ cái và số)\nVí dụ: 1HGBH41JXMN109186';
                  }
                }
                return null;
              },
            ),
            const SizedBox(height: 16),

            // Engine Number
            TextFormField(
              controller: _engineNumberController,
              onChanged: (_) => _engineEdited = true,
              decoration: const InputDecoration(
                labelText: 'Số máy',
                hintText: 'Ví dụ: R18A1-1234567 (Tùy chọn)',
                helperText: 'Số máy (chữ và số) theo giấy tờ/đăng ký xe',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.all(Radius.circular(20)),
                ),
              ),
              textCapitalization: TextCapitalization.characters,
            ),
            const SizedBox(height: 16),

            // Color
            TextFormField(
              controller: _colorController,
              decoration: const InputDecoration(
                labelText: 'Màu xe',
                hintText: 'Ví dụ: Trắng, Đen, Xanh (Tùy chọn)',
                helperText: 'Màu sắc chính của xe',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.all(Radius.circular(20)),
                ),
              ),
              textCapitalization: TextCapitalization.words,
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _saveVehicleInfo() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    setState(() {
      _isSubmitting = true;
    });

    try {
      final controller = ref.read(vehiclesControllerProvider.notifier);

      final manufactureYear = _manufactureYearController.text.trim().isNotEmpty
          ? int.tryParse(_manufactureYearController.text.trim())
          : widget.vehicleDetail.manufactureYear;

      final chassis = _chassisNumberController.text.trim();
      final engine = _engineNumberController.text.trim();
      final vehicleColor = _colorController.text.trim();

      await controller.updateVehicleBasicInfo(
        vehicleId: widget.vehicleDetail.id,
        plateNumber: _plateNumberController.text.trim(),
        manufactureYear: manufactureYear,
        chassisNumber: chassis.isNotEmpty ? chassis : null,
        engineNumber: engine.isNotEmpty ? engine : null,
        color: vehicleColor.isNotEmpty ? vehicleColor : null,
      );

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Đã lưu thông tin thành công'),
            backgroundColor: Colors.green,
          ),
        );

        widget.onCompleted();
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Lỗi khi lưu thông tin: ${e.toString()}'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isSubmitting = false;
        });
      }
    }
  }
}
