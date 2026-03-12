import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/error/api_error.dart';
import '../../../../core/error/error_code_mapper.dart';
import '../../../vehicles/presentation/providers/vehicles_provider.dart';
import '../providers/registration_plans_provider.dart';
import '../../../registration_centers/domain/entities/registration_center.dart';

class CreateRegistrationPlanPage extends ConsumerStatefulWidget {
  final RegistrationCenter? center;

  const CreateRegistrationPlanPage({super.key, this.center});

  @override
  ConsumerState<CreateRegistrationPlanPage> createState() =>
      _CreateRegistrationPlanPageState();
}

class _CreateRegistrationPlanPageState
    extends ConsumerState<CreateRegistrationPlanPage> {
  int? selectedVehicleId;
  DateTime? selectedDate;
  bool isSubmitting = false;

  @override
  void initState() {
    super.initState();
    // Load vehicles
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(vehiclesControllerProvider.notifier).loadVehicles();
    });
  }

  Future<void> _selectDate() async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now().add(const Duration(days: 1)),
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 365)),
      locale: const Locale('vi', 'VN'),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: Theme.of(context).colorScheme.copyWith(
              primary: Theme.of(context).colorScheme.primary,
            ),
          ),
          child: child!,
        );
      },
    );

    if (picked != null) {
      setState(() {
        selectedDate = picked;
      });
    }
  }

  Future<void> _submitPlan() async {
    if (selectedVehicleId == null) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Vui lòng chọn xe')));
      return;
    }

    if (selectedDate == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Vui lòng chọn ngày đăng kiểm')),
      );
      return;
    }

    setState(() => isSubmitting = true);

    try {
      await ref
          .read(registrationPlansProvider.notifier)
          .createPlan(
            vehicleId: selectedVehicleId!,
            plannedDate: selectedDate!,
            centerId: widget.center?.id,
          );

      if (mounted) {
        // Show success dialog with option to view plans
        final viewPlans = await showDialog<bool>(
          context: context,
          builder: (context) => AlertDialog(
            icon: const Icon(Icons.check_circle, color: Colors.green, size: 64),
            title: const Text(
              'Đặt lịch thành công!',
              textAlign: TextAlign.center,
            ),
            content: const Text(
              'Lịch hẹn của bạn đã được gửi đến Moderator để xem xét. Bạn sẽ nhận được thông báo khi lịch được duyệt.',
              textAlign: TextAlign.center,
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(context).pop(false),
                child: const Text('Đóng'),
              ),
              ElevatedButton(
                onPressed: () => Navigator.of(context).pop(true),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Theme.of(context).colorScheme.primary,
                  foregroundColor: Colors.white,
                ),
                child: const Text('Xem lịch hẹn'),
              ),
            ],
          ),
        );

        if (viewPlans == true && mounted) {
          // Navigate to my plans page
          context.go('/home/my-registration-plans');
        } else if (mounted) {
          Navigator.of(context).pop(true); // Return to previous page
        }
      }
    } catch (e) {
      if (mounted) {
        var errorMessage = 'Đã xảy ra lỗi';
        if (e is ApiError) {
          errorMessage = e.when(
            networkError: (message) => message,
            serverError: (message, _) => message,
            validationError: (message, _) => message,
            authenticationError: (message) => message,
            accountNotActivated: (message) => message,
            specificError: (message, errorCode) =>
                ErrorCodeMapper.getUserMessage(errorCode, message),
            unknownError: (message) => message,
          );
        } else {
          errorMessage = e.toString();
        }

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(errorMessage),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() => isSubmitting = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final vehiclesState = ref.watch(vehiclesControllerProvider);
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(title: const Text('Đặt lịch đăng kiểm'), elevation: 0),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Center info (if provided)
            if (widget.center != null) ...[
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(
                            Icons.location_on,
                            color: theme.colorScheme.primary,
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              widget.center!.name,
                              style: theme.textTheme.titleMedium?.copyWith(
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Text(
                        widget.center!.address,
                        style: theme.textTheme.bodySmall,
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 24),
            ],

            // Vehicle selection
            Text(
              'Chọn xe cần đăng kiểm',
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 12),
            if (vehiclesState.isLoading)
              const Center(child: CircularProgressIndicator())
            else if (vehiclesState.vehicles.isEmpty)
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Text(
                    'Bạn chưa có xe nào. Vui lòng thêm xe trước.',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: Colors.grey[600]),
                  ),
                ),
              )
            else
              ...vehiclesState.vehicles.map((vehicle) {
                final isSelected = selectedVehicleId == vehicle.id;
                return Card(
                  elevation: isSelected ? 4 : 1,
                  color: isSelected ? theme.colorScheme.primaryContainer : null,
                  child: InkWell(
                    onTap: () {
                      setState(() {
                        selectedVehicleId = vehicle.id;
                      });
                    },
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Row(
                        children: [
                          Icon(
                            Icons.directions_car,
                            color: isSelected
                                ? theme.colorScheme.primary
                                : Colors.grey,
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  vehicle.plateNumber,
                                  style: theme.textTheme.titleMedium?.copyWith(
                                    fontWeight: FontWeight.bold,
                                    color: isSelected
                                        ? theme.colorScheme.primary
                                        : null,
                                  ),
                                ),
                                Text(
                                  vehicle.vehicleType.displayName,
                                  style: theme.textTheme.bodySmall,
                                ),
                              ],
                            ),
                          ),
                          if (isSelected)
                            Icon(
                              Icons.check_circle,
                              color: theme.colorScheme.primary,
                            ),
                        ],
                      ),
                    ),
                  ),
                );
              }),

            const SizedBox(height: 24),

            // Date selection
            Text(
              'Chọn ngày dự kiến',
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 12),
            Card(
              child: InkWell(
                onTap: _selectDate,
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    children: [
                      Icon(
                        Icons.calendar_today,
                        color: theme.colorScheme.primary,
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          selectedDate == null
                              ? 'Chọn ngày đăng kiểm'
                              : '${selectedDate!.day}/${selectedDate!.month}/${selectedDate!.year}',
                          style: theme.textTheme.titleMedium?.copyWith(
                            color: selectedDate == null
                                ? Colors.grey
                                : theme.colorScheme.primary,
                            fontWeight: selectedDate == null
                                ? FontWeight.normal
                                : FontWeight.bold,
                          ),
                        ),
                      ),
                      Icon(
                        Icons.arrow_forward_ios,
                        size: 16,
                        color: Colors.grey,
                      ),
                    ],
                  ),
                ),
              ),
            ),

            const SizedBox(height: 32),

            // Info box
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: theme.colorScheme.surfaceContainerHighest,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(
                    Icons.info_outline,
                    color: theme.colorScheme.primary,
                    size: 20,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      'Lịch đăng kiểm của bạn sẽ được gửi đến Moderator để xem xét. Bạn sẽ nhận được thông báo khi lịch được duyệt.',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 24),

            // Submit button
            ElevatedButton(
              onPressed: isSubmitting ? null : _submitPlan,
              style: ElevatedButton.styleFrom(
                backgroundColor: theme.colorScheme.primary,
                foregroundColor: Colors.white,
                disabledBackgroundColor:
                    theme.colorScheme.surfaceContainerHighest,
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
                elevation: 2,
              ),
              child: isSubmitting
                  ? const SizedBox(
                      height: 20,
                      width: 20,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.white,
                      ),
                    )
                  : const Text(
                      'Đặt lịch',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
