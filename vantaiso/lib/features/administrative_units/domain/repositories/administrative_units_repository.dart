import '../entities/province.dart';
import '../entities/district.dart';
import '../entities/ward.dart';
import '../entities/search_result.dart';

abstract class AdministrativeUnitsRepository {
  /// Get all provinces
  Future<List<Province>> getProvinces();

  /// Get districts by province
  Future<List<District>> getDistricts(String province);

  /// Get wards by province and district
  Future<List<Ward>> getWards(String province, String district);

  /// Search by old administrative information
  Future<List<SearchResult>> searchByOldInfo({
    String? oldProvince,
    String? oldDistrict,
    String? oldWard,
  });

  /// Get all administrative units (optional)
  Future<List<dynamic>> getAllAdministrativeUnits();
}
