import '../entities/vehicle_registration.dart';
import '../repositories/vehicles_repository.dart';

class GetVehicleRegistrationUsecase {
  final VehiclesRepository repository;

  GetVehicleRegistrationUsecase(this.repository);

  Future<VehicleRegistration?> execute(int vehicleId) async {
    try {
      return await repository.getVehicleRegistration(vehicleId);
    } catch (e) {
      rethrow;
    }
  }
}
