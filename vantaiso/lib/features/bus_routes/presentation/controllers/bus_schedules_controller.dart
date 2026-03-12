import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../domain/models/bus_route.dart';
import '../../domain/models/bus_schedule.dart';
import '../../domain/repositories/bus_routes_repository.dart';
import '../../data/repositories/bus_routes_repository_impl.dart';

enum ScheduleDirection { outbound, inbound }

// State class for bus schedules
class BusSchedulesState {
  final BusRoute? busRoute;
  final List<BusSchedule> outboundSchedules;
  final List<BusSchedule> inboundSchedules;
  final ScheduleDirection selectedDirection;
  final int selectedDay;
  final bool isLoadingOutbound;
  final bool isLoadingInbound;
  final bool hasLoadedInbound;
  final String? errorMessage;

  const BusSchedulesState({
    this.busRoute,
    this.outboundSchedules = const [],
    this.inboundSchedules = const [],
    this.selectedDirection = ScheduleDirection.outbound,
    this.selectedDay = 1, // Monday
    this.isLoadingOutbound = false,
    this.isLoadingInbound = false,
    this.hasLoadedInbound = false,
    this.errorMessage,
  });

  BusSchedulesState copyWith({
    BusRoute? busRoute,
    List<BusSchedule>? outboundSchedules,
    List<BusSchedule>? inboundSchedules,
    ScheduleDirection? selectedDirection,
    int? selectedDay,
    bool? isLoadingOutbound,
    bool? isLoadingInbound,
    bool? hasLoadedInbound,
    String? errorMessage,
  }) {
    return BusSchedulesState(
      busRoute: busRoute ?? this.busRoute,
      outboundSchedules: outboundSchedules ?? this.outboundSchedules,
      inboundSchedules: inboundSchedules ?? this.inboundSchedules,
      selectedDirection: selectedDirection ?? this.selectedDirection,
      selectedDay: selectedDay ?? this.selectedDay,
      isLoadingOutbound: isLoadingOutbound ?? this.isLoadingOutbound,
      isLoadingInbound: isLoadingInbound ?? this.isLoadingInbound,
      hasLoadedInbound: hasLoadedInbound ?? this.hasLoadedInbound,
      errorMessage: errorMessage,
    );
  }

  /// Get the currently selected schedules based on direction
  List<BusSchedule> get currentSchedules {
    return selectedDirection == ScheduleDirection.outbound
        ? outboundSchedules
        : inboundSchedules;
  }

  /// Get schedules for the selected day
  List<BusSchedule> get schedulesForSelectedDay {
    return currentSchedules
        .where((schedule) => schedule.appliesToDay(selectedDay))
        .toList()
      ..sort((a, b) => a.departureMinutes.compareTo(b.departureMinutes));
  }

  /// Check if currently loading
  bool get isLoading {
    return (selectedDirection == ScheduleDirection.outbound &&
            isLoadingOutbound) ||
        (selectedDirection == ScheduleDirection.inbound && isLoadingInbound);
  }

  /// Check if there are schedules for selected day
  bool get hasScheduleForSelectedDay {
    return schedulesForSelectedDay.isNotEmpty;
  }

  /// Days of the week mapping
  static const Map<int, String> dayNames = {
    1: 'Thứ 2',
    2: 'Thứ 3',
    3: 'Thứ 4',
    4: 'Thứ 5',
    5: 'Thứ 6',
    6: 'Thứ 7',
    7: 'CN',
  };
}

// Controller for bus schedules
class BusSchedulesController extends StateNotifier<BusSchedulesState> {
  final BusRoutesRepository _repository;

  BusSchedulesController(this._repository) : super(const BusSchedulesState());

  // Initialize with bus route and load outbound schedules first
  void initialize(BusRoute busRoute) {
    print(
      'BusSchedulesController: Initializing with route ${busRoute.routeCode}',
    );
    state = state.copyWith(busRoute: busRoute);
    _loadOutboundSchedules(busRoute.routeCode);
  }

  // Load outbound schedules (called initially)
  Future<void> _loadOutboundSchedules(String routeCode) async {
    print('BusSchedulesController: Loading outbound schedules for $routeCode');
    state = state.copyWith(isLoadingOutbound: true, errorMessage: null);

    try {
      final schedules = await _repository.getOutboundSchedules(routeCode);
      print(
        'BusSchedulesController: Loaded ${schedules.length} outbound schedules',
      );
      state = state.copyWith(
        outboundSchedules: schedules,
        isLoadingOutbound: false,
      );
    } catch (error) {
      print('BusSchedulesController: Error loading outbound schedules: $error');
      state = state.copyWith(
        isLoadingOutbound: false,
        errorMessage: 'Không thể tải lịch trình chiều đi: ${error.toString()}',
      );
    }
  }

  // Load inbound schedules (lazy loading when user switches to inbound)
  Future<void> _loadInboundSchedules(String routeCode) async {
    state = state.copyWith(isLoadingInbound: true, errorMessage: null);

    try {
      final schedules = await _repository.getInboundSchedules(routeCode);
      state = state.copyWith(
        inboundSchedules: schedules,
        isLoadingInbound: false,
        hasLoadedInbound: true,
      );
    } catch (error) {
      state = state.copyWith(
        isLoadingInbound: false,
        errorMessage: 'Không thể tải lịch trình chiều về: ${error.toString()}',
      );
    }
  }

  // Change direction with lazy loading
  void changeDirection(ScheduleDirection direction) {
    print('BusSchedulesController: Changing direction to $direction');
    if (direction == ScheduleDirection.inbound &&
        !state.hasLoadedInbound &&
        !state.isLoadingInbound &&
        state.busRoute != null) {
      // Load inbound schedules if not loaded yet
      print('BusSchedulesController: Loading inbound schedules for first time');
      _loadInboundSchedules(state.busRoute!.routeCode);
    }

    state = state.copyWith(selectedDirection: direction);
  }

  // Change selected day
  void changeSelectedDay(int day) {
    state = state.copyWith(selectedDay: day);
  }

  // Refresh schedules for current direction
  Future<void> refresh() async {
    if (state.busRoute != null) {
      if (state.selectedDirection == ScheduleDirection.outbound) {
        await _loadOutboundSchedules(state.busRoute!.routeCode);
      } else {
        await _loadInboundSchedules(state.busRoute!.routeCode);
      }
    }
  }

  // Clear error message
  void clearError() {
    state = state.copyWith(errorMessage: null);
  }
}

// Provider for BusSchedulesController
final busSchedulesControllerProvider =
    StateNotifierProvider.autoDispose<
      BusSchedulesController,
      BusSchedulesState
    >((ref) {
      final repository = ref.watch(busRoutesRepositoryProvider);
      return BusSchedulesController(repository);
    });
