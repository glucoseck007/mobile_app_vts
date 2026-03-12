import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/widgets/loading_overlay.dart';
import '../../../../core/utils/error_toast.dart';
import '../../../vehicles/presentation/providers/vehicles_provider.dart';
import '../../../vehicles/domain/entities/vehicle.dart';
import '../providers/vehicle_registration_provider.dart';
import '../../domain/entities/my_vehicle_registration.dart';

class VehicleRegistrationListPage extends ConsumerStatefulWidget {
  const VehicleRegistrationListPage({super.key});

  @override
  ConsumerState<VehicleRegistrationListPage> createState() =>
      _VehicleRegistrationListPageState();
}

class _VehicleRegistrationListPageState
    extends ConsumerState<VehicleRegistrationListPage> {
  @override
  void initState() {
    super.initState();
    // Load vehicles and registrations when page initializes
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(vehiclesControllerProvider.notifier).loadVehicles();
    });
  }

  @override
  Widget build(BuildContext context) {
    final vehiclesState = ref.watch(vehiclesControllerProvider);
    final registrationsAsync = ref.watch(myVehicleRegistrationsProvider);

    ref.listen(vehiclesControllerProvider, (previous, next) {
      if (next.hasError && next.errorMessage != null) {
        ErrorToast.show(context, next.errorMessage!);
      }
    });

    return LoadingOverlay(
      isLoading: vehiclesState.isLoading || registrationsAsync.isLoading,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Đăng ký xe'),
          centerTitle: true,
          elevation: 0,
        ),
        body: registrationsAsync.when(
          data: (registrations) {
            return vehiclesState.vehicles.isEmpty && !vehiclesState.isLoading
                ? _buildEmptyState()
                : _buildVehiclesList(vehiclesState.vehicles, registrations);
          },
          loading: () =>
              const SizedBox.shrink(), // Loading handled by LoadingOverlay
          error: (error, stack) {
            return vehiclesState.vehicles.isEmpty && !vehiclesState.isLoading
                ? _buildEmptyState()
                : _buildVehiclesList(vehiclesState.vehicles, []);
          },
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.directions_car_outlined,
              size: 80,
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
            const SizedBox(height: 24),
            Text(
              'Chưa có phương tiện nào',
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 12),
            Text(
              'Bạn cần thêm phương tiện trước khi đăng ký giấy chứng nhận.',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 32),
            ElevatedButton.icon(
              onPressed: () {
                context.go('/vehicles/add');
              },
              icon: const Icon(Icons.add),
              label: const Text('Thêm phương tiện'),
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(
                  horizontal: 32,
                  vertical: 16,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildVehiclesList(
    List<Vehicle> vehicles,
    List<MyVehicleRegistration> registrations,
  ) {
    return RefreshIndicator(
      onRefresh: () async {
        await ref.read(vehiclesControllerProvider.notifier).loadVehicles();
        ref.invalidate(myVehicleRegistrationsProvider);
      },
      child: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: vehicles.length,
        itemBuilder: (context, index) {
          final vehicle = vehicles[index];
          // Find registration for this vehicle by plateNumber
          MyVehicleRegistration? registration;
          try {
            registration = registrations.firstWhere(
              (reg) => reg.plateNumber == vehicle.plateNumber,
            );
          } catch (e) {
            registration = null;
          }
          return _buildVehicleCard(vehicle, registration);
        },
      ),
    );
  }

  Widget _buildVehicleCard(
    Vehicle vehicle,
    MyVehicleRegistration? registration,
  ) {
    final bool hasRegistration = registration != null;
    final bool hasCompleteRegistration =
        registration != null &&
        registration.registrationImageFront.isNotEmpty &&
        registration.registrationImageBack.isNotEmpty;

    return Card(
      elevation: 2,
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: InkWell(
        onTap: () => hasRegistration
            ? _navigateToRegistrationDetail(registration)
            : _navigateToRegistrationUpload(vehicle),
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              // Vehicle icon
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: _getVehicleTypeColor(
                    vehicle.vehicleType,
                  ).withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(
                  _getVehicleTypeIcon(vehicle.vehicleType),
                  color: _getVehicleTypeColor(vehicle.vehicleType),
                  size: 24,
                ),
              ),
              const SizedBox(width: 16),

              // Vehicle information
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      vehicle.plateNumber,
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      vehicle.vehicleType.displayName,
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: Theme.of(context).colorScheme.onSurfaceVariant,
                      ),
                    ),
                    if (hasCompleteRegistration) ...[
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          Icon(
                            Icons.check_circle,
                            color: Colors.green[600],
                            size: 16,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            'Đã tải đăng ký',
                            style: Theme.of(context).textTheme.bodySmall
                                ?.copyWith(
                                  color: Colors.green[600],
                                  fontWeight: FontWeight.w500,
                                ),
                          ),
                        ],
                      ),
                    ],
                    if (vehicle.color?.isNotEmpty == true) ...[
                      const SizedBox(height: 2),
                      Text(
                        'Màu: ${vehicle.color}',
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: Theme.of(context).colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ],
                ),
              ),

              // Registration images (if available)
              if (hasCompleteRegistration) ...[
                const SizedBox(width: 12),
                Container(
                  width: 60,
                  height: 40,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: Colors.grey[300]!),
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: Image.network(
                      registration.registrationImageFront,
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) {
                        return Container(
                          color: Colors.grey[100],
                          child: const Icon(
                            Icons.image_not_supported,
                            color: Colors.grey,
                            size: 20,
                          ),
                        );
                      },
                    ),
                  ),
                ),
              ],

              const SizedBox(width: 12),
              Icon(
                Icons.arrow_forward_ios,
                size: 16,
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _navigateToRegistrationUpload(Vehicle vehicle) {
    context.push('/profile/vehicle-registration/upload', extra: vehicle);
  }

  void _navigateToRegistrationDetail(MyVehicleRegistration registration) {
    context.push('/profile/vehicle-registration/detail', extra: registration);
  }

  IconData _getVehicleTypeIcon(VehicleType type) {
    switch (type) {
      case VehicleType.car:
        return Icons.directions_car;
      case VehicleType.truck:
        return Icons.local_shipping;
      case VehicleType.bus:
        return Icons.directions_bus;
      case VehicleType.motorbike:
        return Icons.two_wheeler;
    }
  }

  Color _getVehicleTypeColor(VehicleType type) {
    switch (type) {
      case VehicleType.car:
        return Colors.blue;
      case VehicleType.truck:
        return Colors.orange;
      case VehicleType.bus:
        return Colors.green;
      case VehicleType.motorbike:
        return Colors.teal;
    }
  }
}
