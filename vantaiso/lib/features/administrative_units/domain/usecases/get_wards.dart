import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../entities/ward.dart';
import '../repositories/administrative_units_repository.dart';
import '../../data/repositories/administrative_units_repository_impl.dart';

class GetWardsUsecase {
  final AdministrativeUnitsRepository repository;

  GetWardsUsecase(this.repository);

  Future<List<Ward>> execute(String province, String district) async {
    return await repository.getWards(province, district);
  }
}

final getWardsUsecaseProvider = Provider<GetWardsUsecase>((ref) {
  final repository = ref.watch(administrativeUnitsRepositoryProvider);
  return GetWardsUsecase(repository);
});
