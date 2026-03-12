import '../entities/registration_center.dart';
import '../entities/province.dart';

abstract class RegistrationCentersRepository {
  Future<List<RegistrationCenter>> getRegistrationCenters({
    int page = 0,
    int size = 1000,
  });
  Future<RegistrationCenter> getRegistrationCenterById(int id);
  Future<List<Province>> getProvinces();
  Future<List<Province>> searchProvinces(String keyword);
  Future<List<RegistrationCenter>> searchRegistrationCenters({
    String? query,
    String? province,
  });
}
