import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../repositories/vehicles_repository.dart';
import '../entities/vehicle.dart';
import '../../data/repositories/vehicles_repository_impl.dart';

class CreateBasicVehicleUsecase {
  final VehiclesRepository repository;

  CreateBasicVehicleUsecase(this.repository);

  Future<Vehicle> execute({
    required String plateNumber,
    required VehicleType vehicleType,
    int? manufactureYear,
    String? chassisNumber,
    String? color,
  }) {
    return repository.createBasicVehicle(
      plateNumber: plateNumber,
      vehicleType: vehicleType,
      manufactureYear: manufactureYear,
      chassisNumber: chassisNumber,
      color: color,
    );
  }
}

final createBasicVehicleUsecaseProvider = Provider<CreateBasicVehicleUsecase>((
  ref,
) {
  final repository = ref.watch(vehiclesRepositoryProvider);
  return CreateBasicVehicleUsecase(repository);
});
