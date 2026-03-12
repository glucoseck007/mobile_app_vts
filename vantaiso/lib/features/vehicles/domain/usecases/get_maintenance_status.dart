import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../entities/vehicle_maintenance_detail.dart';
import '../repositories/vehicles_repository.dart';
import '../../data/repositories/vehicles_repository_impl.dart';

class GetMaintenanceStatusUsecase {
  final VehiclesRepository vehiclesRepository;

  GetMaintenanceStatusUsecase(this.vehiclesRepository);

  Future<List<VehicleMaintenanceDetail>> call(int vehicleId) async {
    return await vehiclesRepository.getMaintenanceStatus(vehicleId);
  }
}

final getMaintenanceStatusUsecaseProvider =
    Provider<GetMaintenanceStatusUsecase>(
      (ref) =>
          GetMaintenanceStatusUsecase(ref.watch(vehiclesRepositoryProvider)),
    );
