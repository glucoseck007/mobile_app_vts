import '../entities/registration_center.dart';
import '../repositories/registration_centers_repository.dart';

class GetRegistrationCentersUseCase {
  final RegistrationCentersRepository repository;

  GetRegistrationCentersUseCase(this.repository);

  Future<List<RegistrationCenter>> call({int page = 0, int size = 1000}) async {
    return await repository.getRegistrationCenters(page: page, size: size);
  }
}
