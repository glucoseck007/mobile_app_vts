import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../entities/vehicle.dart';
import '../repositories/vehicles_repository.dart';
import '../../data/repositories/vehicles_repository_impl.dart';

class GetVehiclesUsecase {
  final VehiclesRepository repository;

  GetVehiclesUsecase(this.repository);

  Future<List<Vehicle>> execute() async {
    return await repository.getVehicles();
  }
}

final getVehiclesUsecaseProvider = Provider<GetVehiclesUsecase>((ref) {
  final repository = ref.watch(vehiclesRepositoryProvider);
  return GetVehiclesUsecase(repository);
});
