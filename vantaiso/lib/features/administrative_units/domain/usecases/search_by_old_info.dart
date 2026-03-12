import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../entities/search_result.dart';
import '../repositories/administrative_units_repository.dart';
import '../../data/repositories/administrative_units_repository_impl.dart';

class SearchByOldInfoUsecase {
  final AdministrativeUnitsRepository repository;

  SearchByOldInfoUsecase(this.repository);

  Future<List<SearchResult>> execute({
    String? oldProvince,
    String? oldDistrict,
    String? oldWard,
  }) async {
    return await repository.searchByOldInfo(
      oldProvince: oldProvince,
      oldDistrict: oldDistrict,
      oldWard: oldWard,
    );
  }
}

final searchByOldInfoUsecaseProvider = Provider<SearchByOldInfoUsecase>((ref) {
  final repository = ref.watch(administrativeUnitsRepositoryProvider);
  return SearchByOldInfoUsecase(repository);
});
