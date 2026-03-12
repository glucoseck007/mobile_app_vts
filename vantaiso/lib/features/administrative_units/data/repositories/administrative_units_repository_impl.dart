import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../domain/entities/province.dart';
import '../../domain/entities/district.dart';
import '../../domain/entities/ward.dart';
import '../../domain/entities/search_result.dart';
import '../../domain/repositories/administrative_units_repository.dart';
import '../datasources/administrative_units_api.dart';

class AdministrativeUnitsRepositoryImpl
    implements AdministrativeUnitsRepository {
  final AdministrativeUnitsApi api;

  AdministrativeUnitsRepositoryImpl(this.api);

  @override
  Future<List<Province>> getProvinces() async {
    try {
      final dtos = await api.getProvinces();
      return dtos
          .map((dto) => Province(name: dto.name, code: dto.code))
          .toList();
    } catch (e) {
      rethrow;
    }
  }

  @override
  Future<List<District>> getDistricts(String province) async {
    try {
      final dtos = await api.getDistricts(province);
      return dtos
          .map(
            (dto) => District(
              name: dto.name,
              code: dto.code,
              province: dto.province,
            ),
          )
          .toList();
    } catch (e) {
      rethrow;
    }
  }

  @override
  Future<List<Ward>> getWards(String province, String district) async {
    try {
      final dtos = await api.getWards(province, district);
      return dtos
          .map(
            (dto) => Ward(
              name: dto.name,
              code: dto.code,
              province: dto.province,
              district: dto.district,
            ),
          )
          .toList();
    } catch (e) {
      rethrow;
    }
  }

  @override
  Future<List<SearchResult>> searchByOldInfo({
    String? oldProvince,
    String? oldDistrict,
    String? oldWard,
  }) async {
    try {
      final dtos = await api.searchByOldInfo(
        oldProvince: oldProvince,
        oldDistrict: oldDistrict,
        oldWard: oldWard,
      );
      return dtos
          .map(
            (dto) => SearchResult(
              oldProvince: dto.oldProvince,
              oldDistrict: dto.oldDistrict,
              oldWard: dto.oldWard,
              newProvince: dto.newProvince,
              newDistrict: dto.newDistrict,
              newWard: dto.newWard,
            ),
          )
          .toList();
    } catch (e) {
      rethrow;
    }
  }

  @override
  Future<List<dynamic>> getAllAdministrativeUnits() async {
    try {
      return await api.getAllAdministrativeUnits();
    } catch (e) {
      rethrow;
    }
  }
}

/// Provider for AdministrativeUnitsRepository
final administrativeUnitsRepositoryProvider =
    Provider<AdministrativeUnitsRepository>((ref) {
      final api = ref.watch(administrativeUnitsApiProvider);
      return AdministrativeUnitsRepositoryImpl(api);
    });
