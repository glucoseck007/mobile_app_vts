import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../repositories/vehicles_repository.dart';
import '../../data/repositories/vehicles_repository_impl.dart';

class DeleteVehicleUsecase {
  final VehiclesRepository repository;

  DeleteVehicleUsecase(this.repository);

  Future<void> call(int vehicleId) async {
    return await repository.deleteVehicle(vehicleId);
  }
}

final deleteVehicleUsecaseProvider = Provider<DeleteVehicleUsecase>((ref) {
  final repository = ref.watch(vehiclesRepositoryProvider);
  return DeleteVehicleUsecase(repository);
});
