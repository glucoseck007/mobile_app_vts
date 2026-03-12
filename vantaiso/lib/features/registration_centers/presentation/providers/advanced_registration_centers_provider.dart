import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../domain/entities/registration_center.dart';
import '../../domain/entities/province.dart';
import '../../domain/usecases/get_provinces_use_case.dart';
import '../../domain/usecases/search_provinces_use_case.dart';
import '../../domain/usecases/search_registration_centers_use_case.dart';
import '../../data/repositories/registration_centers_repository_impl.dart';

class AdvancedRegistrationCenterState {
  final List<Province> provinces;
  final List<Province> filteredProvinces;
  final List<RegistrationCenter> centers;
  final List<RegistrationCenter> filteredCenters;
  final bool isLoadingProvinces;
  final bool isLoadingCenters;
  final String? errorMessage;
  final bool hasError;

  const AdvancedRegistrationCenterState({
    this.provinces = const [],
    this.filteredProvinces = const [],
    this.centers = const [],
    this.filteredCenters = const [],
    this.isLoadingProvinces = false,
    this.isLoadingCenters = false,
    this.errorMessage,
    this.hasError = false,
  });

  AdvancedRegistrationCenterState copyWith({
    List<Province>? provinces,
    List<Province>? filteredProvinces,
    List<RegistrationCenter>? centers,
    List<RegistrationCenter>? filteredCenters,
    bool? isLoadingProvinces,
    bool? isLoadingCenters,
    String? errorMessage,
    bool? hasError,
    bool clearError = false,
  }) {
    return AdvancedRegistrationCenterState(
      provinces: provinces ?? this.provinces,
      filteredProvinces: filteredProvinces ?? this.filteredProvinces,
      centers: centers ?? this.centers,
      filteredCenters: filteredCenters ?? this.filteredCenters,
      isLoadingProvinces: isLoadingProvinces ?? this.isLoadingProvinces,
      isLoadingCenters: isLoadingCenters ?? this.isLoadingCenters,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
      hasError: clearError ? false : (hasError ?? this.hasError),
    );
  }
}

class AdvancedRegistrationCenterNotifier
    extends StateNotifier<AdvancedRegistrationCenterState> {
  final GetProvincesUseCase getProvincesUseCase;
  final SearchProvincesUseCase searchProvincesUseCase;
  final SearchRegistrationCentersUseCase searchRegistrationCentersUseCase;

  AdvancedRegistrationCenterNotifier(
    this.getProvincesUseCase,
    this.searchProvincesUseCase,
    this.searchRegistrationCentersUseCase,
  ) : super(const AdvancedRegistrationCenterState());

  Future<void> loadProvinces() async {
    if (state.isLoadingProvinces) return;

    state = state.copyWith(isLoadingProvinces: true, clearError: true);

    try {
      final provinces = await getProvincesUseCase();
      print(
        'Loaded ${provinces.length} provinces: ${provinces.map((p) => p.name).toList()}',
      );
      state = state.copyWith(
        provinces: provinces,
        filteredProvinces: provinces,
        isLoadingProvinces: false,
      );
      print(
        'State updated - filteredProvinces: ${state.filteredProvinces.length}',
      );
    } catch (e) {
      print('Error loading provinces: $e');
      state = state.copyWith(
        isLoadingProvinces: false,
        hasError: true,
        errorMessage: e.toString(),
      );
    }
  }

  Future<void> searchProvinces(String keyword) async {
    if (state.isLoadingProvinces) return;

    state = state.copyWith(isLoadingProvinces: true, clearError: true);

    try {
      // Try API search first
      final filteredProvinces = await searchProvincesUseCase(keyword);

      // If API search returns empty or few results, fall back to local search
      List<Province> finalResults = filteredProvinces;
      if (filteredProvinces.isEmpty && state.provinces.isNotEmpty) {
        // Perform local search as fallback
        finalResults = state.provinces.where((province) {
          return province.name.toLowerCase().contains(keyword.toLowerCase()) ||
              _removeAccents(
                province.name.toLowerCase(),
              ).contains(_removeAccents(keyword.toLowerCase()));
        }).toList();
      }

      state = state.copyWith(
        filteredProvinces: finalResults,
        isLoadingProvinces: false,
      );
    } catch (e) {
      // If API search fails, try local search
      if (state.provinces.isNotEmpty) {
        final localResults = state.provinces.where((province) {
          return province.name.toLowerCase().contains(keyword.toLowerCase()) ||
              _removeAccents(
                province.name.toLowerCase(),
              ).contains(_removeAccents(keyword.toLowerCase()));
        }).toList();

        state = state.copyWith(
          filteredProvinces: localResults,
          isLoadingProvinces: false,
        );
      } else {
        state = state.copyWith(
          isLoadingProvinces: false,
          hasError: true,
          errorMessage: e.toString(),
        );
      }
    }
  }

  // Helper method to remove Vietnamese accents for better search
  String _removeAccents(String str) {
    const accents =
        'àáạảãâầấậẩẫăằắặẳẵèéẹẻẽêềếệểễìíịỉĩòóọỏõôồốộổỗơờớợởỡùúụủũưừứựửữỳýỵỷỹđ';
    const withoutAccents =
        'aaaaaaaaaaaaaaaaaeeeeeeeeeeeiiiiiooooooooooooooooouuuuuuuuuuuyyyyyd';

    String result = str;
    for (int i = 0; i < accents.length; i++) {
      result = result.replaceAll(accents[i], withoutAccents[i]);
    }
    return result;
  }

  Future<void> searchRegistrationCenters({
    String? query,
    String? province,
  }) async {
    if (state.isLoadingCenters) return;

    state = state.copyWith(isLoadingCenters: true, clearError: true);

    try {
      final centers = await searchRegistrationCentersUseCase(
        query: query,
        province: province,
      );
      state = state.copyWith(
        centers: centers,
        filteredCenters: centers,
        isLoadingCenters: false,
      );
    } catch (e) {
      state = state.copyWith(
        isLoadingCenters: false,
        hasError: true,
        errorMessage: e.toString(),
      );
    }
  }

  void clearError() {
    state = state.copyWith(clearError: true);
  }
}

// Provider for use cases
final getProvincesUseCaseProvider = Provider<GetProvincesUseCase>((ref) {
  final repository = ref.watch(registrationCentersRepositoryProvider);
  return GetProvincesUseCase(repository);
});

final searchProvincesUseCaseProvider = Provider<SearchProvincesUseCase>((ref) {
  final repository = ref.watch(registrationCentersRepositoryProvider);
  return SearchProvincesUseCase(repository);
});

final searchRegistrationCentersUseCaseProvider =
    Provider<SearchRegistrationCentersUseCase>((ref) {
      final repository = ref.watch(registrationCentersRepositoryProvider);
      return SearchRegistrationCentersUseCase(repository);
    });

// Provider for advanced state notifier
final advancedRegistrationCenterProvider =
    StateNotifierProvider<
      AdvancedRegistrationCenterNotifier,
      AdvancedRegistrationCenterState
    >((ref) {
      final getProvincesUseCase = ref.watch(getProvincesUseCaseProvider);
      final searchProvincesUseCase = ref.watch(searchProvincesUseCaseProvider);
      final searchRegistrationCentersUseCase = ref.watch(
        searchRegistrationCentersUseCaseProvider,
      );

      return AdvancedRegistrationCenterNotifier(
        getProvincesUseCase,
        searchProvincesUseCase,
        searchRegistrationCentersUseCase,
      );
    });
