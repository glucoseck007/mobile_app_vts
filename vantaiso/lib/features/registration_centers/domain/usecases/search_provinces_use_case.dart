import '../entities/province.dart';
import '../repositories/registration_centers_repository.dart';

class SearchProvincesUseCase {
  final RegistrationCentersRepository repository;

  SearchProvincesUseCase(this.repository);

  Future<List<Province>> call(String keyword) async {
    return await repository.searchProvinces(keyword);
  }
}
