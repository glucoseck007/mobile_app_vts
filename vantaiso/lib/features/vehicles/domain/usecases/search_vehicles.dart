import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../entities/vehicle.dart';
import '../repositories/vehicles_repository.dart';
import '../../data/repositories/vehicles_repository_impl.dart';

class SearchVehiclesUsecase {
  final VehiclesRepository repository;

  SearchVehiclesUsecase(this.repository);

  Future<List<Vehicle>> execute({
    String? plateNumber,
    String? chassisNumber,
    int? manufactureYear,
    String? vehicleType,
  }) async {
    return await repository.searchVehicles(
      plateNumber: plateNumber,
      chassisNumber: chassisNumber,
      manufactureYear: manufactureYear,
      vehicleType: vehicleType,
    );
  }
}

final searchVehiclesUsecaseProvider = Provider<SearchVehiclesUsecase>((ref) {
  final repository = ref.watch(vehiclesRepositoryProvider);
  return SearchVehiclesUsecase(repository);
});
