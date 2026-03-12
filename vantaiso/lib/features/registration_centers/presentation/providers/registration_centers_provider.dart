import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../domain/entities/registration_center.dart';
import '../../domain/entities/province.dart';
import '../../domain/usecases/get_registration_centers_use_case.dart';
import '../../domain/usecases/search_registration_centers_use_case.dart';
import '../../domain/usecases/get_provinces_use_case.dart';
import '../../data/repositories/registration_centers_repository_impl.dart';

class RegistrationCentersState {
  final List<RegistrationCenter> centers;
  final List<Province> provinces;
  final String? selectedProvince;
  final bool isLoading;
  final bool isLoadingProvinces;
  final String? errorMessage;
  final bool hasError;

  const RegistrationCentersState({
    this.centers = const [],
    this.provinces = const [],
    this.selectedProvince,
    this.isLoading = false,
    this.isLoadingProvinces = false,
    this.errorMessage,
    this.hasError = false,
  });

  RegistrationCentersState copyWith({
    List<RegistrationCenter>? centers,
    List<Province>? provinces,
    String? selectedProvince,
    bool clearSelectedProvince = false,
    bool? isLoading,
    bool? isLoadingProvinces,
    String? errorMessage,
    bool? hasError,
    bool clearError = false,
  }) {
    return RegistrationCentersState(
      centers: centers ?? this.centers,
      provinces: provinces ?? this.provinces,
      selectedProvince: clearSelectedProvince
          ? null
          : (selectedProvince ?? this.selectedProvince),
      isLoading: isLoading ?? this.isLoading,
      isLoadingProvinces: isLoadingProvinces ?? this.isLoadingProvinces,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
      hasError: clearError ? false : (hasError ?? this.hasError),
    );
  }
}

class RegistrationCentersNotifier
    extends StateNotifier<RegistrationCentersState> {
  final GetRegistrationCentersUseCase getRegistrationCentersUseCase;
  final SearchRegistrationCentersUseCase searchRegistrationCentersUseCase;
  final GetProvincesUseCase getProvincesUseCase;

  RegistrationCentersNotifier(
    this.getRegistrationCentersUseCase,
    this.searchRegistrationCentersUseCase,
    this.getProvincesUseCase,
  ) : super(const RegistrationCentersState());

  Future<void> loadRegistrationCenters() async {
    if (state.isLoading) return;

    state = state.copyWith(isLoading: true, clearError: true);

    try {
      final centers = await getRegistrationCentersUseCase();
      state = state.copyWith(centers: centers, isLoading: false);
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        hasError: true,
        errorMessage: e.toString(),
      );
    }
  }

  Future<void> loadProvinces() async {
    if (state.isLoadingProvinces) return;

    state = state.copyWith(isLoadingProvinces: true);

    try {
      final provinces = await getProvincesUseCase();

      // Sort provinces with "Thái Nguyên" and "Hà Nội" first
      final sortedProvinces = List<Province>.from(provinces);
      sortedProvinces.sort((a, b) {
        if (a.name == 'Thái Nguyên') return -1;
        if (b.name == 'Thái Nguyên') return 1;
        if (a.name == 'Hà Nội') return -1;
        if (b.name == 'Hà Nội') return 1;
        return a.name.compareTo(b.name);
      });

      state = state.copyWith(
        provinces: sortedProvinces,
        isLoadingProvinces: false,
      );
    } catch (e) {
      state = state.copyWith(isLoadingProvinces: false);
    }
  }

  Future<void> filterByProvince(String? province) async {
    state = state.copyWith(
      selectedProvince: province,
      isLoading: true,
      clearError: true,
      clearSelectedProvince: province == null,
    );

    try {
      final centers = await searchRegistrationCentersUseCase(
        province: province,
      );
      state = state.copyWith(centers: centers, isLoading: false);
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        hasError: true,
        errorMessage: e.toString(),
      );
    }
  }

  Future<void> searchCenters({String? query, String? province}) async {
    state = state.copyWith(isLoading: true, clearError: true);

    try {
      final centers = await searchRegistrationCentersUseCase(
        query: query,
        province: province,
      );
      state = state.copyWith(centers: centers, isLoading: false);
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        hasError: true,
        errorMessage: e.toString(),
      );
    }
  }

  void clearFilter() {
    loadRegistrationCenters();
    state = state.copyWith(clearSelectedProvince: true);
  }

  void clearError() {
    state = state.copyWith(clearError: true);
  }
}

// Provider for use case
final getRegistrationCentersUseCaseProvider =
    Provider<GetRegistrationCentersUseCase>((ref) {
      final repository = ref.watch(registrationCentersRepositoryProvider);
      return GetRegistrationCentersUseCase(repository);
    });

final searchRegistrationCentersUseCaseProvider =
    Provider<SearchRegistrationCentersUseCase>((ref) {
      final repository = ref.watch(registrationCentersRepositoryProvider);
      return SearchRegistrationCentersUseCase(repository);
    });

final getProvincesUseCaseProvider = Provider<GetProvincesUseCase>((ref) {
  final repository = ref.watch(registrationCentersRepositoryProvider);
  return GetProvincesUseCase(repository);
});

// Provider for state notifier
final registrationCentersProvider =
    StateNotifierProvider<
      RegistrationCentersNotifier,
      RegistrationCentersState
    >((ref) {
      final getUseCase = ref.watch(getRegistrationCentersUseCaseProvider);
      final searchUseCase = ref.watch(searchRegistrationCentersUseCaseProvider);
      final provincesUseCase = ref.watch(getProvincesUseCaseProvider);
      return RegistrationCentersNotifier(
        getUseCase,
        searchUseCase,
        provincesUseCase,
      );
    });
