import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../entities/vehicle_maintenance_detail.dart';
import '../repositories/vehicles_repository.dart';
import '../../data/repositories/vehicles_repository_impl.dart';

class GetMaintenanceDetailUsecase {
  final VehiclesRepository vehiclesRepository;

  GetMaintenanceDetailUsecase(this.vehiclesRepository);

  Future<VehicleMaintenanceDetail?> call(
    int vehicleId,
    int maintenanceId,
  ) async {
    return await vehiclesRepository.getMaintenanceDetail(
      vehicleId,
      maintenanceId,
    );
  }
}

final getMaintenanceDetailUsecaseProvider =
    Provider<GetMaintenanceDetailUsecase>(
      (ref) =>
          GetMaintenanceDetailUsecase(ref.watch(vehiclesRepositoryProvider)),
    );

// Note: vehiclesRepositoryProvider should be imported from providers.dart
// This is a temporary reference - make sure to import it properly
