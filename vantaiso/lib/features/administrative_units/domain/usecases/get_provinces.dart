import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../entities/province.dart';
import '../repositories/administrative_units_repository.dart';
import '../../data/repositories/administrative_units_repository_impl.dart';

class GetProvincesUsecase {
  final AdministrativeUnitsRepository repository;

  GetProvincesUsecase(this.repository);

  Future<List<Province>> execute() async {
    return await repository.getProvinces();
  }
}

final getProvincesUsecaseProvider = Provider<GetProvincesUsecase>((ref) {
  final repository = ref.watch(administrativeUnitsRepositoryProvider);
  return GetProvincesUsecase(repository);
});
