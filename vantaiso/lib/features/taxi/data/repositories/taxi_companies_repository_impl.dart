import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../domain/models/taxi_company.dart';
import '../../domain/repositories/taxi_companies_repository.dart';
import '../datasources/taxi_companies_api.dart';

class TaxiCompaniesRepositoryImpl implements TaxiCompaniesRepository {
  final TaxiCompaniesApi api;

  TaxiCompaniesRepositoryImpl(this.api);

  @override
  Future<List<TaxiCompany>> getTaxiCompanies() async {
    final dtos = await api.getTaxiCompanies();
    return dtos.map(_mapDtoToModel).toList();
  }

  TaxiCompany _mapDtoToModel(companyDto) {
    return TaxiCompany(
      id: companyDto.id,
      name: companyDto.name,
      fleetSize: companyDto.fleetSize,
      hotline: companyDto.hotline,
    );
  }
}

// Provider for TaxiCompaniesRepository
final taxiCompaniesRepositoryProvider = Provider<TaxiCompaniesRepository>((
  ref,
) {
  final api = ref.watch(taxiCompaniesApiProvider);
  return TaxiCompaniesRepositoryImpl(api);
});
