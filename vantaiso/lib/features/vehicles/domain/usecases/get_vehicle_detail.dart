import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../entities/vehicle_detail.dart';
import '../repositories/vehicles_repository.dart';
import '../../data/repositories/vehicles_repository_impl.dart';

class GetVehicleDetailUsecase {
  final VehiclesRepository repository;

  GetVehicleDetailUsecase(this.repository);

  Future<VehicleDetail> execute(int vehicleId) async {
    return await repository.getVehicleDetail(vehicleId);
  }
}

final getVehicleDetailUsecaseProvider = Provider<GetVehicleDetailUsecase>((
  ref,
) {
  final repository = ref.watch(vehiclesRepositoryProvider);
  return GetVehicleDetailUsecase(repository);
});
