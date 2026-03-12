import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../domain/entities/province.dart';
import '../../domain/entities/district.dart';
import '../../domain/entities/ward.dart';
import '../../domain/entities/search_result.dart';
import '../../domain/usecases/get_provinces.dart';
import '../../domain/usecases/get_districts.dart';
import '../../domain/usecases/get_wards.dart';
import '../../domain/usecases/search_by_old_info.dart';

// State classes
class AdministrativeUnitsState {
  final List<Province> provinces;
  final List<District> districts;
  final List<Ward> wards;
  final List<SearchResult> searchResults;
  final bool isLoadingProvinces;
  final bool isLoadingDistricts;
  final bool isLoadingWards;
  final bool isSearching;
  final String? errorMessage;
  final bool hasError;
  final Province? selectedProvince;
  final District? selectedDistrict;
  final Ward? selectedWard;

  const AdministrativeUnitsState({
    this.provinces = const [],
    this.districts = const [],
    this.wards = const [],
    this.searchResults = const [],
    this.isLoadingProvinces = false,
    this.isLoadingDistricts = false,
    this.isLoadingWards = false,
    this.isSearching = false,
    this.errorMessage,
    this.hasError = false,
    this.selectedProvince,
    this.selectedDistrict,
    this.selectedWard,
  });

  AdministrativeUnitsState copyWith({
    List<Province>? provinces,
    List<District>? districts,
    List<Ward>? wards,
    List<SearchResult>? searchResults,
    bool? isLoadingProvinces,
    bool? isLoadingDistricts,
    bool? isLoadingWards,
    bool? isSearching,
    String? errorMessage,
    bool? hasError,
    Province? selectedProvince,
    District? selectedDistrict,
    Ward? selectedWard,
    bool clearError = false,
    bool clearSelectedProvince = false,
    bool clearSelectedDistrict = false,
    bool clearSelectedWard = false,
  }) {
    return AdministrativeUnitsState(
      provinces: provinces ?? this.provinces,
      districts: districts ?? this.districts,
      wards: wards ?? this.wards,
      searchResults: searchResults ?? this.searchResults,
      isLoadingProvinces: isLoadingProvinces ?? this.isLoadingProvinces,
      isLoadingDistricts: isLoadingDistricts ?? this.isLoadingDistricts,
      isLoadingWards: isLoadingWards ?? this.isLoadingWards,
      isSearching: isSearching ?? this.isSearching,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
      hasError: clearError ? false : (hasError ?? this.hasError),
      selectedProvince: clearSelectedProvince
          ? null
          : (selectedProvince ?? this.selectedProvince),
      selectedDistrict: clearSelectedDistrict
          ? null
          : (selectedDistrict ?? this.selectedDistrict),
      selectedWard: clearSelectedWard
          ? null
          : (selectedWard ?? this.selectedWard),
    );
  }
}

// State notifier
class AdministrativeUnitsController
    extends StateNotifier<AdministrativeUnitsState> {
  final GetProvincesUsecase getProvincesUsecase;
  final GetDistrictsUsecase getDistrictsUsecase;
  final GetWardsUsecase getWardsUsecase;
  final SearchByOldInfoUsecase searchByOldInfoUsecase;

  AdministrativeUnitsController({
    required this.getProvincesUsecase,
    required this.getDistrictsUsecase,
    required this.getWardsUsecase,
    required this.searchByOldInfoUsecase,
  }) : super(const AdministrativeUnitsState());

  /// Load all provinces
  Future<void> loadProvinces() async {
    state = state.copyWith(isLoadingProvinces: true, clearError: true);

    try {
      final provinces = await getProvincesUsecase.execute();
      state = state.copyWith(provinces: provinces, isLoadingProvinces: false);
    } catch (e) {
      String userFriendlyMessage = 'Không thể tải danh sách tỉnh/thành phố';
      if (e.toString().contains('SocketException') ||
          e.toString().contains('TimeoutException')) {
        userFriendlyMessage =
            'Không thể kết nối đến máy chủ. Vui lòng kiểm tra kết nối mạng.';
      } else if (e.toString().contains('FormatException') ||
          e.toString().contains('type cast')) {
        userFriendlyMessage = 'Dữ liệu trả về từ máy chủ không đúng định dạng';
      }

      state = state.copyWith(
        isLoadingProvinces: false,
        hasError: true,
        errorMessage: userFriendlyMessage,
      );
    }
  }

  /// Load districts for selected province
  Future<void> loadDistricts(String provinceName) async {
    state = state.copyWith(
      isLoadingDistricts: true,
      clearError: true,
      districts: [], // Clear previous districts
      clearSelectedDistrict: true,
      clearSelectedWard: true,
      wards: [], // Clear wards when province changes
    );

    try {
      final districts = await getDistrictsUsecase.execute(provinceName);
      state = state.copyWith(districts: districts, isLoadingDistricts: false);
    } catch (e) {
      String userFriendlyMessage = 'Không thể tải danh sách quận/huyện';
      if (e.toString().contains('SocketException') ||
          e.toString().contains('TimeoutException')) {
        userFriendlyMessage =
            'Không thể kết nối đến máy chủ. Vui lòng kiểm tra kết nối mạng.';
      } else if (e.toString().contains('FormatException') ||
          e.toString().contains('type cast')) {
        userFriendlyMessage = 'Dữ liệu trả về từ máy chủ không đúng định dạng';
      }

      state = state.copyWith(
        isLoadingDistricts: false,
        hasError: true,
        errorMessage: userFriendlyMessage,
      );
    }
  }

  /// Load wards for selected province and district
  Future<void> loadWards(String provinceName, String districtName) async {
    state = state.copyWith(
      isLoadingWards: true,
      clearError: true,
      wards: [], // Clear previous wards
      clearSelectedWard: true,
    );

    try {
      final wards = await getWardsUsecase.execute(provinceName, districtName);
      state = state.copyWith(wards: wards, isLoadingWards: false);
    } catch (e) {
      String userFriendlyMessage = 'Không thể tải danh sách phường/xã';
      if (e.toString().contains('SocketException') ||
          e.toString().contains('TimeoutException')) {
        userFriendlyMessage =
            'Không thể kết nối đến máy chủ. Vui lòng kiểm tra kết nối mạng.';
      } else if (e.toString().contains('FormatException') ||
          e.toString().contains('type cast')) {
        userFriendlyMessage = 'Dữ liệu trả về từ máy chủ không đúng định dạng';
      }

      state = state.copyWith(
        isLoadingWards: false,
        hasError: true,
        errorMessage: userFriendlyMessage,
      );
    }
  }

  /// Search by old administrative information
  Future<void> searchByOldInfo({
    String? oldProvince,
    String? oldDistrict,
    String? oldWard,
  }) async {
    state = state.copyWith(isSearching: true, clearError: true);

    try {
      final results = await searchByOldInfoUsecase.execute(
        oldProvince: oldProvince,
        oldDistrict: oldDistrict,
        oldWard: oldWard,
      );
      state = state.copyWith(searchResults: results, isSearching: false);
    } catch (e) {
      String userFriendlyMessage = 'Không thể tìm kiếm thông tin';
      if (e.toString().contains('SocketException') ||
          e.toString().contains('TimeoutException')) {
        userFriendlyMessage =
            'Không thể kết nối đến máy chủ. Vui lòng kiểm tra kết nối mạng.';
      } else if (e.toString().contains('FormatException') ||
          e.toString().contains('type cast')) {
        userFriendlyMessage = 'Dữ liệu trả về từ máy chủ không đúng định dạng';
      }

      state = state.copyWith(
        isSearching: false,
        hasError: true,
        errorMessage: userFriendlyMessage,
      );
    }
  }

  /// Set selected province
  void setSelectedProvince(Province? province) {
    state = state.copyWith(
      selectedProvince: province,
      clearSelectedDistrict: true,
      clearSelectedWard: true,
      districts: [],
      wards: [],
    );

    if (province != null) {
      // Load districts (will be empty in new API)
      loadDistricts(province.name);
      // Load wards directly since new API doesn't require district
      loadWards(province.name, ''); // Empty district parameter
    }
  }

  /// Set selected district
  void setSelectedDistrict(District? district) {
    state = state.copyWith(
      selectedDistrict: district,
      clearSelectedWard: true,
      wards: [],
    );

    if (district != null && state.selectedProvince != null) {
      loadWards(state.selectedProvince!.name, district.name);
    }
  }

  /// Set selected ward
  void setSelectedWard(Ward? ward) {
    state = state.copyWith(selectedWard: ward);
  }

  /// Clear all selections
  void clearSelections() {
    state = state.copyWith(
      clearSelectedProvince: true,
      clearSelectedDistrict: true,
      clearSelectedWard: true,
      districts: [],
      wards: [],
      searchResults: [],
    );
  }

  /// Clear error
  void clearError() {
    state = state.copyWith(clearError: true);
  }

  /// Clear search results
  void clearSearchResults() {
    state = state.copyWith(searchResults: []);
  }
}

// Provider for the controller
final administrativeUnitsControllerProvider =
    StateNotifierProvider<
      AdministrativeUnitsController,
      AdministrativeUnitsState
    >((ref) {
      final getProvincesUsecase = ref.watch(getProvincesUsecaseProvider);
      final getDistrictsUsecase = ref.watch(getDistrictsUsecaseProvider);
      final getWardsUsecase = ref.watch(getWardsUsecaseProvider);
      final searchByOldInfoUsecase = ref.watch(searchByOldInfoUsecaseProvider);

      return AdministrativeUnitsController(
        getProvincesUsecase: getProvincesUsecase,
        getDistrictsUsecase: getDistrictsUsecase,
        getWardsUsecase: getWardsUsecase,
        searchByOldInfoUsecase: searchByOldInfoUsecase,
      );
    });

// Convenience providers for specific state parts
final provincesProvider = Provider<List<Province>>((ref) {
  return ref.watch(administrativeUnitsControllerProvider).provinces;
});

final districtsProvider = Provider<List<District>>((ref) {
  return ref.watch(administrativeUnitsControllerProvider).districts;
});

final wardsProvider = Provider<List<Ward>>((ref) {
  return ref.watch(administrativeUnitsControllerProvider).wards;
});

final searchResultsProvider = Provider<List<SearchResult>>((ref) {
  return ref.watch(administrativeUnitsControllerProvider).searchResults;
});

final selectedProvinceProvider = Provider<Province?>((ref) {
  return ref.watch(administrativeUnitsControllerProvider).selectedProvince;
});

final selectedDistrictProvider = Provider<District?>((ref) {
  return ref.watch(administrativeUnitsControllerProvider).selectedDistrict;
});

final selectedWardProvider = Provider<Ward?>((ref) {
  return ref.watch(administrativeUnitsControllerProvider).selectedWard;
});
