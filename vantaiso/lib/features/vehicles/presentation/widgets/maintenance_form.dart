import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class MaintenanceForm extends StatefulWidget {
  final int vehicleId;
  final int? maintenanceId;
  final DateTime initialServiceDate;
  final int? initialOdometerKm;
  final String initialNote;
  final Function(
    DateTime serviceDate,
    int odometerKm,
    String note,
    DateTime? nextServiceDate,
  )
  onSubmit;
  final VoidCallback onCancel;

  const MaintenanceForm({
    super.key,
    required this.vehicleId,
    this.maintenanceId,
    required this.initialServiceDate,
    this.initialOdometerKm,
    this.initialNote = '',
    required this.onSubmit,
    required this.onCancel,
  });

  @override
  State<MaintenanceForm> createState() => _MaintenanceFormState();
}

class _MaintenanceFormState extends State<MaintenanceForm> {
  final _formKey = GlobalKey<FormState>();
  final _odometerController = TextEditingController();
  late DateTime _serviceDate;
  late int _odometerKm;
  late String _note;
  String? _reminderPeriod;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _serviceDate = widget.initialServiceDate;
    _odometerKm = widget.initialOdometerKm ?? 0;
    _note = widget.initialNote;

    // Set initial value for odometer, or empty if it's 0 or null
    _odometerController.text = _odometerKm == 0 ? '' : _odometerKm.toString();
  }

  @override
  void dispose() {
    _odometerController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Form(
      key: _formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Service Date Field
          TextFormField(
            initialValue: DateFormat('dd/MM/yyyy').format(_serviceDate),
            decoration: const InputDecoration(
              labelText: 'Ngày bảo dưỡng gần nhất *',
              hintText: 'dd/MM/yyyy',
              border: OutlineInputBorder(
                borderRadius: BorderRadius.all(Radius.circular(18)),
              ),
              prefixIcon: Icon(Icons.calendar_today),
            ),
            readOnly: true,
            onTap: () async {
              final DateTime? picked = await showDatePicker(
                context: context,
                initialDate: _serviceDate,
                firstDate: DateTime(2000),
                lastDate: DateTime.now(),
              );
              if (picked != null && picked != _serviceDate) {
                setState(() {
                  _serviceDate = picked;
                });
              }
            },
            validator: (value) {
              if (value == null || value.isEmpty) {
                return 'Vui lòng chọn ngày bảo dưỡng';
              }
              return null;
            },
          ),
          const SizedBox(height: 16),

          // Odometer Field
          TextFormField(
            controller: _odometerController,
            decoration: const InputDecoration(
              labelText: 'Số km bảo dưỡng gần nhất *',
              hintText: 'Nhập số km',
              border: OutlineInputBorder(
                borderRadius: BorderRadius.all(Radius.circular(18)),
              ),
              prefixIcon: Icon(Icons.speed),
              suffixText: 'km',
            ),
            keyboardType: TextInputType.number,
            onTap: () {
              // Clear the field if it's showing '0'
              if (_odometerController.text == '0') {
                _odometerController.clear();
              }
            },
            onChanged: (value) {
              _odometerKm = int.tryParse(value) ?? 0;
            },
            validator: (value) {
              if (value == null || value.isEmpty) {
                return 'Vui lòng nhập số km';
              }
              final km = int.tryParse(value);
              if (km == null || km < 0) {
                return 'Số km phải là số dương';
              }
              return null;
            },
          ),
          const SizedBox(height: 16),

          // Note Field
          TextFormField(
            initialValue: _note,
            decoration: const InputDecoration(
              labelText: 'Ghi chú',
              hintText: 'Nhập ghi chú về bảo dưỡng',
              border: OutlineInputBorder(
                borderRadius: BorderRadius.all(Radius.circular(18)),
              ),
              prefixIcon: Icon(Icons.note),
            ),
            maxLines: 3,
            onChanged: (value) {
              _note = value;
            },
          ),
          const SizedBox(height: 16),

          // Reminder Field
          DropdownButtonFormField<String>(
            initialValue: _reminderPeriod,
            decoration: const InputDecoration(
              labelText: 'Nhắc nhở bảo dưỡng tiếp theo',
              hintText: 'Chọn thời gian nhắc nhở',
              border: OutlineInputBorder(
                borderRadius: BorderRadius.all(Radius.circular(18)),
              ),
              prefixIcon: Icon(Icons.notifications_outlined),
            ),
            items: const [
              DropdownMenuItem(value: null, child: Text('Không nhắc nhở')),
              DropdownMenuItem(value: '6', child: Text('Sau 6 tháng')),
              DropdownMenuItem(value: '12', child: Text('Sau 12 tháng')),
            ],
            onChanged: (value) {
              setState(() {
                _reminderPeriod = value;
              });
            },
          ),
          const SizedBox(height: 24),

          // Action Buttons
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              TextButton(
                onPressed: _isLoading ? null : widget.onCancel,
                child: const Text('Hủy'),
              ),
              const SizedBox(width: 16),
              ElevatedButton(
                onPressed: _isLoading ? null : _submitForm,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Theme.of(context).colorScheme.primary,
                  foregroundColor: Theme.of(context).colorScheme.onPrimary,
                ),
                child: _isLoading
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Text('Lưu'),
              ),
            ],
          ),
        ],
      ),
    );
  }

  void _submitForm() {
    if (_formKey.currentState!.validate()) {
      setState(() {
        _isLoading = true;
      });

      try {
        // Calculate next service date based on reminder period
        DateTime? nextServiceDate;
        if (_reminderPeriod != null) {
          final months = int.parse(_reminderPeriod!);
          nextServiceDate = DateTime(
            _serviceDate.year,
            _serviceDate.month + months,
            _serviceDate.day,
          );
        }

        widget.onSubmit(_serviceDate, _odometerKm, _note, nextServiceDate);
      } finally {
        if (mounted) {
          setState(() {
            _isLoading = false;
          });
        }
      }
    }
  }
}
