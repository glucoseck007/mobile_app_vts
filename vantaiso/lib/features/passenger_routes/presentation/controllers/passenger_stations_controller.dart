import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../domain/models/station.dart';
import '../../domain/repositories/passenger_stations_repository.dart';
import '../../data/repositories/passenger_stations_repository_impl.dart';

class PassengerStationsState {
  final List<Station> stations;
  final List<Station> displayedStations;
  final bool isLoading;
  final String? errorMessage;

  const PassengerStationsState({
    this.stations = const [],
    this.displayedStations = const [],
    this.isLoading = false,
    this.errorMessage,
  });

  PassengerStationsState copyWith({
    List<Station>? stations,
    List<Station>? displayedStations,
    bool? isLoading,
    String? errorMessage,
  }) {
    return PassengerStationsState(
      stations: stations ?? this.stations,
      displayedStations: displayedStations ?? this.displayedStations,
      isLoading: isLoading ?? this.isLoading,
      errorMessage: errorMessage,
    );
  }
}

class PassengerStationsController
    extends StateNotifier<PassengerStationsState> {
  final PassengerStationsRepository _repository;
  Timer? _debounceTimer;

  PassengerStationsController(this._repository)
    : super(const PassengerStationsState());

  Future<void> loadBusStations() async {
    try {
      state = state.copyWith(isLoading: true, errorMessage: null);
      final stations = await _repository.getBusStations();

      state = state.copyWith(
        stations: stations,
        displayedStations: stations,
        isLoading: false,
      );
    } catch (e) {
      state = state.copyWith(isLoading: false, errorMessage: e.toString());
    }
  }

  Future<void> searchStations(String query) async {
    // Cancel previous debounce timer
    _debounceTimer?.cancel();

    if (query.isEmpty) {
      // If query is empty, show all stations
      state = state.copyWith(displayedStations: state.stations);
      return;
    }

    // Debounce the search
    _debounceTimer = Timer(const Duration(milliseconds: 500), () async {
      try {
        state = state.copyWith(isLoading: true, errorMessage: null);
        final filteredStations = await _repository.searchStations(query);

        state = state.copyWith(
          displayedStations: filteredStations,
          isLoading: false,
        );
      } catch (e) {
        state = state.copyWith(isLoading: false, errorMessage: e.toString());
      }
    });
  }

  Future<void> filterStationsByType(String? stationType) async {
    try {
      state = state.copyWith(isLoading: true, errorMessage: null);

      List<Station> filteredStations;

      if (stationType == null || stationType.isEmpty) {
        // Show all stations
        filteredStations = state.stations;
      } else {
        // Filter by station type
        filteredStations = state.stations.where((station) {
          return station.stationType.toLowerCase() == stationType.toLowerCase();
        }).toList();
      }

      state = state.copyWith(
        displayedStations: filteredStations,
        isLoading: false,
      );
    } catch (e) {
      state = state.copyWith(isLoading: false, errorMessage: e.toString());
    }
  }

  Future<void> filterStationsByOperator(String? operator) async {
    try {
      state = state.copyWith(isLoading: true, errorMessage: null);

      List<Station> filteredStations;

      if (operator == null || operator.isEmpty) {
        // Show all stations
        filteredStations = state.stations;
      } else {
        // Filter by operator
        filteredStations = state.stations.where((station) {
          return station.operator.toLowerCase().contains(
            operator.toLowerCase(),
          );
        }).toList();
      }

      state = state.copyWith(
        displayedStations: filteredStations,
        isLoading: false,
      );
    } catch (e) {
      state = state.copyWith(isLoading: false, errorMessage: e.toString());
    }
  }

  void clearFilters() {
    _debounceTimer?.cancel();
    state = state.copyWith(displayedStations: state.stations);
  }

  @override
  void dispose() {
    _debounceTimer?.cancel();
    super.dispose();
  }
}

// Provider for PassengerStationsController
final passengerStationsControllerProvider =
    StateNotifierProvider<PassengerStationsController, PassengerStationsState>((
      ref,
    ) {
      final repository = ref.watch(passengerStationsRepositoryProvider);
      return PassengerStationsController(repository);
    });
