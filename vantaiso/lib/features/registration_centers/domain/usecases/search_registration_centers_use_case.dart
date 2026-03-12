import '../entities/registration_center.dart';
import '../repositories/registration_centers_repository.dart';

class SearchRegistrationCentersUseCase {
  final RegistrationCentersRepository repository;

  SearchRegistrationCentersUseCase(this.repository);

  Future<List<RegistrationCenter>> call({
    String? query,
    String? province,
  }) async {
    return await repository.searchRegistrationCenters(
      query: query,
      province: province,
    );
  }
}
