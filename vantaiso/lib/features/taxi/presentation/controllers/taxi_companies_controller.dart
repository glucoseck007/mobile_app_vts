import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../domain/models/taxi_company.dart';
import '../../domain/repositories/taxi_companies_repository.dart';
import '../../data/repositories/taxi_companies_repository_impl.dart';

// State class for taxi companies
class TaxiCompaniesState {
  final List<TaxiCompany> taxiCompanies;
  final bool isLoading;
  final String? errorMessage;

  const TaxiCompaniesState({
    this.taxiCompanies = const [],
    this.isLoading = false,
    this.errorMessage,
  });

  TaxiCompaniesState copyWith({
    List<TaxiCompany>? taxiCompanies,
    bool? isLoading,
    String? errorMessage,
  }) {
    return TaxiCompaniesState(
      taxiCompanies: taxiCompanies ?? this.taxiCompanies,
      isLoading: isLoading ?? this.isLoading,
      errorMessage: errorMessage,
    );
  }
}

// Controller class
class TaxiCompaniesController extends StateNotifier<TaxiCompaniesState> {
  final TaxiCompaniesRepository _repository;

  TaxiCompaniesController(this._repository) : super(const TaxiCompaniesState());

  Future<void> loadTaxiCompanies() async {
    state = state.copyWith(isLoading: true, errorMessage: null);

    try {
      final taxiCompanies = await _repository.getTaxiCompanies();
      state = state.copyWith(taxiCompanies: taxiCompanies, isLoading: false);
    } catch (e) {
      state = state.copyWith(isLoading: false, errorMessage: e.toString());
    }
  }

  void clearError() {
    state = state.copyWith(errorMessage: null);
  }
}

// Provider for the controller
final taxiCompaniesControllerProvider =
    StateNotifierProvider<TaxiCompaniesController, TaxiCompaniesState>((ref) {
      final repository = ref.watch(taxiCompaniesRepositoryProvider);
      return TaxiCompaniesController(repository);
    });
