import '../entities/vehicle_insurance_detail.dart';
import '../repositories/vehicles_repository.dart';

class GetVehicleInsuranceDetailUsecase {
  final VehiclesRepository repository;

  GetVehicleInsuranceDetailUsecase(this.repository);

  Future<VehicleInsuranceDetail?> execute(int vehicleId) async {
    try {
      return await repository.getVehicleInsuranceDetail(vehicleId);
    } catch (e) {
      rethrow;
    }
  }
}
