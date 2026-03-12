import '../entities/province.dart';
import '../repositories/registration_centers_repository.dart';

class GetProvincesUseCase {
  final RegistrationCentersRepository repository;

  GetProvincesUseCase(this.repository);

  Future<List<Province>> call() async {
    return await repository.getProvinces();
  }
}
