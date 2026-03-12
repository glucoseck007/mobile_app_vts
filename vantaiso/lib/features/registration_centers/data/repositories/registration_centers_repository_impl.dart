import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../domain/entities/registration_center.dart';
import '../../domain/entities/province.dart';
import '../../domain/repositories/registration_centers_repository.dart';
import '../datasources/registration_centers_api.dart';
import '../dtos/registration_center_dto.dart';
import '../dtos/province_dto.dart';

class RegistrationCentersRepositoryImpl
    implements RegistrationCentersRepository {
  final RegistrationCentersApi registrationCentersApi;

  RegistrationCentersRepositoryImpl(this.registrationCentersApi);

  @override
  Future<List<RegistrationCenter>> getRegistrationCenters({
    int page = 0,
    int size = 1000,
  }) async {
    final centerDtos = await registrationCentersApi.getRegistrationCenters(
      page: page,
      size: size,
    );
    return centerDtos.map(_mapCenterDtoToEntity).toList();
  }

  @override
  Future<RegistrationCenter> getRegistrationCenterById(int id) async {
    final centerDto = await registrationCentersApi.getRegistrationCenterById(
      id,
    );
    return _mapCenterDtoToEntity(centerDto);
  }

  @override
  Future<List<Province>> getProvinces() async {
    final provinceDtos = await registrationCentersApi.getProvinces();
    return provinceDtos.map(_mapProvinceDtoToEntity).toList();
  }

  @override
  Future<List<Province>> searchProvinces(String keyword) async {
    final provinceDtos = await registrationCentersApi.searchProvinces(keyword);
    return provinceDtos.map(_mapProvinceDtoToEntity).toList();
  }

  @override
  Future<List<RegistrationCenter>> searchRegistrationCenters({
    String? query,
    String? province,
  }) async {
    final centerDtos = await registrationCentersApi.searchRegistrationCenters(
      query: query,
      province: province,
    );
    return centerDtos.map(_mapCenterDtoToEntity).toList();
  }

  RegistrationCenter _mapCenterDtoToEntity(RegistrationCenterDto dto) {
    return RegistrationCenter(
      id: dto.id,
      name: dto.name,
      address: dto.address,
      phone: dto.phone,
      email: dto.email,
      province: dto.province,
    );
  }

  Province _mapProvinceDtoToEntity(ProvinceDto dto) {
    return Province(name: dto.name);
  }
}

// Provider for RegistrationCentersRepository
final registrationCentersRepositoryProvider =
    Provider<RegistrationCentersRepository>((ref) {
      final api = ref.watch(registrationCentersApiProvider);
      return RegistrationCentersRepositoryImpl(api);
    });
