import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../repositories/vehicles_repository.dart';
import '../../data/repositories/vehicles_repository_impl.dart';

class DeleteMaintenanceRecordUsecase {
  final VehiclesRepository repository;

  DeleteMaintenanceRecordUsecase(this.repository);

  Future<void> call(int vehicleId, int maintenanceId) async {
    return await repository.deleteMaintenanceRecord(vehicleId, maintenanceId);
  }
}

final deleteMaintenanceRecordUsecaseProvider = Provider((ref) {
  final repository = ref.watch(vehiclesRepositoryProvider);
  return DeleteMaintenanceRecordUsecase(repository);
});
