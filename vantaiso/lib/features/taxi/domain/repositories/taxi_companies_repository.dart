import '../models/taxi_company.dart';

abstract class TaxiCompaniesRepository {
  Future<List<TaxiCompany>> getTaxiCompanies();
}
