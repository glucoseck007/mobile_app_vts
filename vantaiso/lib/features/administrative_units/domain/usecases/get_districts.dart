import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../entities/district.dart';
import '../repositories/administrative_units_repository.dart';
import '../../data/repositories/administrative_units_repository_impl.dart';

class GetDistrictsUsecase {
  final AdministrativeUnitsRepository repository;

  GetDistrictsUsecase(this.repository);

  Future<List<District>> execute(String province) async {
    return await repository.getDistricts(province);
  }
}

final getDistrictsUsecaseProvider = Provider<GetDistrictsUsecase>((ref) {
  final repository = ref.watch(administrativeUnitsRepositoryProvider);
  return GetDistrictsUsecase(repository);
});
