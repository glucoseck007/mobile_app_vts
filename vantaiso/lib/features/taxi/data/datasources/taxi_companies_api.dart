import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/network/http_client.dart';
import '../../../../core/data/dtos/api_response_dto.dart';
import '../dtos/taxi_company_dto.dart';

class TaxiCompaniesApi {
  final HttpClient httpClient;

  TaxiCompaniesApi(this.httpClient);

  Future<List<TaxiCompanyDto>> getTaxiCompanies() async {
    final response = await httpClient.get('/taxi-companies');

    // Parse the wrapped API response
    final apiResponse = ApiResponseDto<List<dynamic>>.fromJson(
      response,
      (json) => json as List<dynamic>,
    );

    // Extract the data and convert to list of TaxiCompanyDto
    final companiesData = apiResponse.data ?? [];
    return companiesData
        .map(
          (companyJson) =>
              TaxiCompanyDto.fromJson(companyJson as Map<String, dynamic>),
        )
        .toList();
  }
}

// Provider for TaxiCompaniesApi
final taxiCompaniesApiProvider = Provider<TaxiCompaniesApi>((ref) {
  final httpClient = ref.watch(httpClientProvider);
  return TaxiCompaniesApi(httpClient);
});
