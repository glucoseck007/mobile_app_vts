import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../domain/models/bus_route.dart';
import '../../domain/repositories/bus_routes_repository.dart';
import '../../data/repositories/bus_routes_repository_impl.dart';

// State class for bus routes
class BusRoutesState {
  final List<BusRoute> busRoutes;
  final List<BusRoute> displayedRoutes;
  final bool isLoading;
  final bool isSearching;
  final String? errorMessage;
  final String currentSearchQuery;
  final Map<String, String> activeFilters;

  const BusRoutesState({
    this.busRoutes = const [],
    this.displayedRoutes = const [],
    this.isLoading = false,
    this.isSearching = false,
    this.errorMessage,
    this.currentSearchQuery = '',
    this.activeFilters = const {},
  });

  BusRoutesState copyWith({
    List<BusRoute>? busRoutes,
    List<BusRoute>? displayedRoutes,
    bool? isLoading,
    bool? isSearching,
    String? errorMessage,
    String? currentSearchQuery,
    Map<String, String>? activeFilters,
  }) {
    return BusRoutesState(
      busRoutes: busRoutes ?? this.busRoutes,
      displayedRoutes: displayedRoutes ?? this.displayedRoutes,
      isLoading: isLoading ?? this.isLoading,
      isSearching: isSearching ?? this.isSearching,
      errorMessage: errorMessage,
      currentSearchQuery: currentSearchQuery ?? this.currentSearchQuery,
      activeFilters: activeFilters ?? this.activeFilters,
    );
  }

  bool get hasActiveFilters {
    return currentSearchQuery.isNotEmpty || activeFilters.isNotEmpty;
  }
}

// Controller class
class BusRoutesController extends StateNotifier<BusRoutesState> {
  final BusRoutesRepository _repository;
  Timer? _searchDebounceTimer;

  BusRoutesController(this._repository) : super(const BusRoutesState());

  @override
  void dispose() {
    _searchDebounceTimer?.cancel();
    super.dispose();
  }

  Future<void> loadBusRoutes() async {
    state = state.copyWith(isLoading: true, errorMessage: null);

    try {
      final busRoutes = await _repository.getBusRoutes();
      state = state.copyWith(
        busRoutes: busRoutes,
        displayedRoutes: busRoutes,
        isLoading: false,
      );
    } catch (e) {
      state = state.copyWith(isLoading: false, errorMessage: e.toString());
    }
  }

  void searchBusRoutes(String query) {
    // Cancel previous timer if it exists
    _searchDebounceTimer?.cancel();

    // Update the current search query immediately
    state = state.copyWith(currentSearchQuery: query);

    if (query.trim().isEmpty) {
      // If query is empty, show all routes
      state = state.copyWith(
        displayedRoutes: state.busRoutes,
        isSearching: false,
        errorMessage: null,
        activeFilters: {},
      );
      return;
    }

    // Set up debounced search with 2-tier logic
    _searchDebounceTimer = Timer(const Duration(milliseconds: 500), () {
      _performSmartSearch(query.trim());
    });
  }

  /// Smart search with 2-tier approach:
  /// 1. First 3 seconds: Use basic search API (/bus-routes/search)
  /// 2. If no results after 3s: Try location-based search (/bus-locations/suggest-routes)
  Future<void> _performSmartSearch(String query) async {
    if (query.isEmpty) return;

    state = state.copyWith(isSearching: true, errorMessage: null);

    try {
      // Tier 1: Basic search (immediate)
      final basicResults = await _repository.searchBusRoutes(query);

      if (basicResults.isNotEmpty) {
        // Found results with basic search - display immediately
        state = state.copyWith(
          displayedRoutes: basicResults,
          isSearching: false,
        );
        return;
      }

      // Tier 2: Location-based search if no results from basic search
      // Wait a brief moment to give user feedback that we're trying another search
      await Future.delayed(const Duration(milliseconds: 500));

      final locationResults = await _repository.suggestRoutesByLocation(query);

      state = state.copyWith(
        displayedRoutes: locationResults,
        isSearching: false,
      );
    } catch (e) {
      state = state.copyWith(isSearching: false, errorMessage: e.toString());
    }
  }

  void clearSearch() {
    _searchDebounceTimer?.cancel();
    state = state.copyWith(
      currentSearchQuery: '',
      displayedRoutes: state.busRoutes,
      isSearching: false,
      errorMessage: null,
      activeFilters: {},
    );
  }

  Future<void> searchWithAdvancedFilters({
    String? query,
    String? startPoint,
    String? endPoint,
    String? routeName,
    bool activeOnly = false,
  }) async {
    // Cancel previous debounce timer
    _searchDebounceTimer?.cancel();

    // Update current search query
    state = state.copyWith(currentSearchQuery: query ?? '');

    // Set up debounced search
    _searchDebounceTimer = Timer(const Duration(milliseconds: 500), () async {
      try {
        state = state.copyWith(isSearching: true, errorMessage: null);

        // Start with all routes or search results
        List<BusRoute> routes;

        if (query != null && query.isNotEmpty) {
          // If there's a search query, use the search API
          routes = await _repository.searchBusRoutes(query);
        } else {
          // If no search query, start with all routes
          routes = state.busRoutes.isNotEmpty
              ? state.busRoutes
              : await _repository.getBusRoutes();
        }

        // Apply advanced filters
        List<BusRoute> filteredRoutes = _applyAdvancedFilters(
          routes,
          startPoint: startPoint,
          endPoint: endPoint,
          routeName: routeName,
          activeOnly: activeOnly,
        );

        // Apply fuzzy search if needed
        if (query != null && query.isNotEmpty && filteredRoutes.isEmpty) {
          filteredRoutes = _performFuzzySearch(state.busRoutes, query);
        }

        state = state.copyWith(
          displayedRoutes: filteredRoutes,
          isSearching: false,
          activeFilters: {
            if (startPoint != null && startPoint.isNotEmpty)
              'startPoint': startPoint,
            if (endPoint != null && endPoint.isNotEmpty) 'endPoint': endPoint,
            if (routeName != null && routeName.isNotEmpty)
              'routeName': routeName,
            if (activeOnly) 'activeOnly': 'true',
          },
        );
      } catch (e) {
        state = state.copyWith(isSearching: false, errorMessage: e.toString());
      }
    });
  }

  List<BusRoute> _applyAdvancedFilters(
    List<BusRoute> routes, {
    String? startPoint,
    String? endPoint,
    String? routeName,
    bool activeOnly = false,
  }) {
    return routes.where((route) {
      bool matches = true;

      if (startPoint != null && startPoint.isNotEmpty) {
        matches =
            matches &&
            route.startPoint.toLowerCase().contains(startPoint.toLowerCase());
      }

      if (endPoint != null && endPoint.isNotEmpty) {
        matches =
            matches &&
            route.endPoint.toLowerCase().contains(endPoint.toLowerCase());
      }

      if (routeName != null && routeName.isNotEmpty) {
        matches =
            matches &&
            (route.routeName.toLowerCase().contains(routeName.toLowerCase()) ||
                route.routeCode.toLowerCase().contains(
                  routeName.toLowerCase(),
                ));
      }

      if (activeOnly) {
        matches = matches && (route.isActive ?? true);
      }

      return matches;
    }).toList();
  }

  List<BusRoute> _performFuzzySearch(List<BusRoute> routes, String query) {
    final lowerQuery = query.toLowerCase();
    final words = lowerQuery
        .split(' ')
        .where((word) => word.isNotEmpty)
        .toList();

    return routes.where((route) {
      final searchableText = [
        route.routeCode.toLowerCase(),
        route.routeName.toLowerCase(),
        route.startPoint.toLowerCase(),
        route.endPoint.toLowerCase(),
        route.journeyDescription?.toLowerCase() ?? '',
      ].join(' ');

      // Check if any word in the query matches any part of the searchable text
      return words.any((word) => searchableText.contains(word));
    }).toList();
  }

  void resetToAllRoutes() {
    _searchDebounceTimer?.cancel();
    state = state.copyWith(
      currentSearchQuery: '',
      displayedRoutes: state.busRoutes,
      isSearching: false,
      errorMessage: null,
      activeFilters: {},
    );
  }

  void filterByActiveStatus(bool activeOnly) {
    final currentFilters = Map<String, String>.from(state.activeFilters);
    if (activeOnly) {
      currentFilters['activeOnly'] = 'true';
    } else {
      currentFilters.remove('activeOnly');
    }

    final filteredRoutes = _applyAdvancedFilters(
      state.busRoutes,
      startPoint: currentFilters['startPoint'],
      endPoint: currentFilters['endPoint'],
      routeName: currentFilters['routeName'],
      activeOnly: activeOnly,
    );

    state = state.copyWith(
      displayedRoutes: filteredRoutes,
      activeFilters: currentFilters,
    );
  }

  void clearError() {
    state = state.copyWith(errorMessage: null);
  }
}

// Provider for the controller
final busRoutesControllerProvider =
    StateNotifierProvider<BusRoutesController, BusRoutesState>((ref) {
      final repository = ref.watch(busRoutesRepositoryProvider);
      return BusRoutesController(repository);
    });
