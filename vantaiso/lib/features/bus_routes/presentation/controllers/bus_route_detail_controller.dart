import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../domain/models/bus_route.dart';
import '../../domain/models/bus_stop.dart';
import '../../domain/repositories/bus_routes_repository.dart';
import '../../data/repositories/bus_routes_repository_impl.dart';

// State class for bus route detail
class BusRouteDetailState {
  final BusRoute? busRoute;
  final List<BusStop> busStops;
  final bool isLoadingStops;
  final String? errorMessage;

  const BusRouteDetailState({
    this.busRoute,
    this.busStops = const [],
    this.isLoadingStops = false,
    this.errorMessage,
  });

  BusRouteDetailState copyWith({
    BusRoute? busRoute,
    List<BusStop>? busStops,
    bool? isLoadingStops,
    String? errorMessage,
  }) {
    return BusRouteDetailState(
      busRoute: busRoute ?? this.busRoute,
      busStops: busStops ?? this.busStops,
      isLoadingStops: isLoadingStops ?? this.isLoadingStops,
      errorMessage: errorMessage ?? this.errorMessage,
    );
  }

  /// Get bus stops sorted for "Lượt đi" (ascending order)
  List<BusStop> get forwardStops {
    final stops = busStops.where((stop) => stop.isActive).toList();
    stops.sort((a, b) => a.stopOrder.compareTo(b.stopOrder));
    return stops;
  }

  /// Get bus stops sorted for "Lượt về" (descending order)
  List<BusStop> get returnStops {
    final stops = busStops.where((stop) => stop.isActive).toList();
    stops.sort((a, b) => b.stopOrder.compareTo(a.stopOrder));
    return stops;
  }

  /// Get all official stops (first and last)
  List<BusStop> get officialStops {
    return busStops.where((stop) => stop.isOfficialStop).toList();
  }
}

// Controller for bus route detail
class BusRouteDetailController extends StateNotifier<BusRouteDetailState> {
  final BusRoutesRepository _repository;

  BusRouteDetailController(this._repository)
    : super(const BusRouteDetailState());

  // Initialize with bus route
  void initialize(BusRoute busRoute) {
    state = state.copyWith(busRoute: busRoute);
    loadBusStops(busRoute.id);
  }

  // Load bus stops for the route
  Future<void> loadBusStops(int routeId) async {
    state = state.copyWith(isLoadingStops: true, errorMessage: null);

    try {
      final stops = await _repository.getBusStops(routeId);
      state = state.copyWith(busStops: stops, isLoadingStops: false);
    } catch (error) {
      state = state.copyWith(
        isLoadingStops: false,
        errorMessage: 'Không thể tải danh sách điểm dừng: ${error.toString()}',
      );
    }
  }

  // Refresh bus stops
  Future<void> refreshStops() async {
    if (state.busRoute != null) {
      await loadBusStops(state.busRoute!.id);
    }
  }

  // Clear error message
  void clearError() {
    state = state.copyWith(errorMessage: null);
  }
}

// Provider for BusRouteDetailController
final busRouteDetailControllerProvider =
    StateNotifierProvider.autoDispose<
      BusRouteDetailController,
      BusRouteDetailState
    >((ref) {
      final repository = ref.watch(busRoutesRepositoryProvider);
      return BusRouteDetailController(repository);
    });
