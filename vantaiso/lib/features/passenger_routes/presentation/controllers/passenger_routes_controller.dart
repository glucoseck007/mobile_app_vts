import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../domain/models/passenger_route.dart';
import '../../domain/models/passenger_routes_page.dart';
import '../../domain/repositories/passenger_routes_repository.dart';
import '../../data/repositories/passenger_routes_repository_impl.dart';

class PassengerRoutesState {
  final List<PassengerRoute> routes;
  final List<PassengerRoute> displayedRoutes;
  final bool isLoading;
  final String? errorMessage;

  const PassengerRoutesState({
    this.routes = const [],
    this.displayedRoutes = const [],
    this.isLoading = false,
    this.errorMessage,
  });

  PassengerRoutesState copyWith({
    List<PassengerRoute>? routes,
    List<PassengerRoute>? displayedRoutes,
    bool? isLoading,
    String? errorMessage,
  }) {
    return PassengerRoutesState(
      routes: routes ?? this.routes,
      displayedRoutes: displayedRoutes ?? this.displayedRoutes,
      isLoading: isLoading ?? this.isLoading,
      errorMessage: errorMessage,
    );
  }
}

class PassengerRoutesController extends StateNotifier<PassengerRoutesState> {
  final PassengerRoutesRepository _repository;
  Timer? _debounceTimer;

  PassengerRoutesController(this._repository)
    : super(const PassengerRoutesState());

  Future<void> loadPassengerRoutes() async {
    try {
      state = state.copyWith(isLoading: true, errorMessage: null);
      final routes = await _repository.getPassengerRoutes();
      state = state.copyWith(
        routes: routes,
        displayedRoutes: routes,
        isLoading: false,
      );
    } catch (e) {
      state = state.copyWith(isLoading: false, errorMessage: e.toString());
    }
  }

  Future<void> searchPassengerRoutes(String query) async {
    // Cancel previous debounce timer
    _debounceTimer?.cancel();

    if (query.isEmpty) {
      // If query is empty, show all routes
      state = state.copyWith(displayedRoutes: state.routes);
      return;
    }

    // Debounce the search
    _debounceTimer = Timer(const Duration(milliseconds: 500), () async {
      try {
        state = state.copyWith(isLoading: true, errorMessage: null);
        final routes = await _repository.searchPassengerRoutes(query);
        state = state.copyWith(displayedRoutes: routes, isLoading: false);
      } catch (e) {
        state = state.copyWith(isLoading: false, errorMessage: e.toString());
      }
    });
  }

  Future<void> searchWithAdvancedFilters({
    String? query,
    String? startPoint,
    String? endPoint,
    String? routeName,
    String? province,
    bool activeOnly = false,
  }) async {
    // Cancel previous debounce timer
    _debounceTimer?.cancel();

    // Debounce the search
    _debounceTimer = Timer(const Duration(milliseconds: 500), () async {
      try {
        state = state.copyWith(isLoading: true, errorMessage: null);

        // Use advanced search API when filters are applied
        List<PassengerRoute> routes;

        // Check if we have any filters beyond just the basic query
        final hasAdvancedFilters =
            (startPoint != null && startPoint.isNotEmpty) ||
            (endPoint != null && endPoint.isNotEmpty) ||
            (routeName != null && routeName.isNotEmpty) ||
            (province != null && province.isNotEmpty) ||
            activeOnly;

        if (hasAdvancedFilters) {
          // Use the advanced search API
          routes = await _repository.searchPassengerRoutesWithFilters(
            query: query,
            startPoint: startPoint,
            endPoint: endPoint,
            routeName: routeName,
            province: province,
            activeOnly: activeOnly,
          );
        } else if (query != null && query.isNotEmpty) {
          // Use basic search for simple query
          routes = await _repository.searchPassengerRoutes(query);
        } else {
          // No filters, get all routes
          routes = state.routes.isNotEmpty
              ? state.routes
              : await _repository.getPassengerRoutes();
        }

        // If we used advanced search API, no need for additional local filtering
        // Otherwise, apply filters locally for basic search or all routes
        List<PassengerRoute> filteredRoutes;

        if (hasAdvancedFilters) {
          // API already filtered, use results as-is
          filteredRoutes = routes;
        } else {
          // Apply local filters if any
          filteredRoutes = routes.where((route) {
            bool matches = true;

            if (startPoint != null && startPoint.isNotEmpty) {
              matches =
                  matches &&
                  route.departureStation.toLowerCase().contains(
                    startPoint.toLowerCase(),
                  );
            }

            if (endPoint != null && endPoint.isNotEmpty) {
              matches =
                  matches &&
                  route.arrivalStation.toLowerCase().contains(
                    endPoint.toLowerCase(),
                  );
            }

            if (routeName != null && routeName.isNotEmpty) {
              matches =
                  matches &&
                  route.routeName.toLowerCase().contains(
                    routeName.toLowerCase(),
                  );
            }

            if (province != null && province.isNotEmpty) {
              matches =
                  matches &&
                  route.province.toLowerCase().contains(province.toLowerCase());
            }

            return matches;
          }).toList();
        }

        state = state.copyWith(
          displayedRoutes: filteredRoutes,
          isLoading: false,
        );
      } catch (e) {
        state = state.copyWith(isLoading: false, errorMessage: e.toString());
      }
    });
  }

  Future<List<PassengerRoute>> loadRoutesByDepartureStation(
    int stationId,
  ) async {
    try {
      return await _repository.getAllRoutesByDepartureStation(stationId);
    } catch (e) {
      throw Exception('Failed to load routes for station: ${e.toString()}');
    }
  }

  Future<PassengerRoutesPage> searchRoutesByDepartureStation({
    required int departureStationId,
    String? arrival,
    String? province,
    String? keyword,
    int page = 0,
    int size = 10,
  }) async {
    try {
      return await _repository.searchRoutesByDepartureStation(
        departureStationId: departureStationId,
        arrival: arrival,
        province: province,
        keyword: keyword,
        page: page,
        size: size,
      );
    } catch (e) {
      throw Exception('Failed to search routes for station: ${e.toString()}');
    }
  }

  Future<List<dynamic>> getRouteSchedules(int routeId) async {
    try {
      return await _repository.getRouteSchedules(routeId);
    } catch (e) {
      throw Exception('Failed to load route schedules: ${e.toString()}');
    }
  }

  @override
  void dispose() {
    _debounceTimer?.cancel();
    super.dispose();
  }
}

// Provider for PassengerRoutesController
final passengerRoutesControllerProvider =
    StateNotifierProvider<PassengerRoutesController, PassengerRoutesState>((
      ref,
    ) {
      final repository = ref.watch(passengerRoutesRepositoryProvider);
      return PassengerRoutesController(repository);
    });
