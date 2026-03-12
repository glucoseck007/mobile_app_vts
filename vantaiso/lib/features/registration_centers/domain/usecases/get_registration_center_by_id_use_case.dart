import '../entities/registration_center.dart';
import '../repositories/registration_centers_repository.dart';

class GetRegistrationCenterByIdUseCase {
  final RegistrationCentersRepository repository;

  GetRegistrationCenterByIdUseCase(this.repository);

  Future<RegistrationCenter> call(int id) async {
    return await repository.getRegistrationCenterById(id);
  }
}
