import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../domain/models/passenger_route.dart';
import '../../domain/models/passenger_routes_page.dart';
import '../../domain/models/station.dart';
import '../../domain/models/schedule.dart';
import '../../domain/repositories/passenger_routes_repository.dart';
import '../datasources/passenger_routes_api.dart';
import '../dtos/passenger_route_dto.dart';

class PassengerRoutesRepositoryImpl implements PassengerRoutesRepository {
  final PassengerRoutesApi api;

  PassengerRoutesRepositoryImpl(this.api);

  @override
  Future<List<PassengerRoute>> getPassengerRoutes() async {
    final dtos = await api.getPassengerRoutes();
    return dtos.map((dto) => _mapDtoToModel(dto)).toList();
  }

  @override
  Future<List<PassengerRoute>> searchPassengerRoutes(String query) async {
    final dtos = await api.searchPassengerRoutes(query);
    return dtos.map((dto) => _mapDtoToModel(dto)).toList();
  }

  @override
  Future<List<PassengerRoute>> searchPassengerRoutesWithFilters({
    String? query,
    String? startPoint,
    String? endPoint,
    String? routeName,
    String? province,
    bool activeOnly = false,
  }) async {
    final dtos = await api.searchPassengerRoutesWithFilters(
      query: query,
      startPoint: startPoint,
      endPoint: endPoint,
      routeName: routeName,
      province: province,
      activeOnly: activeOnly,
    );
    return dtos.map((dto) => _mapDtoToModel(dto)).toList();
  }

  PassengerRoute _mapDtoToModel(PassengerRouteDto dto) {
    return PassengerRoute(
      id: dto.id,
      routeName: dto.routeName,
      departureStation: dto.departureStation,
      arrivalStation: dto.arrivalStation,
      province: dto.province,
      plateNumber: dto.plateNumber, // Added
      phoneNumber: dto.phoneNumber, // Added
      departureSchedule: dto.departureSchedule, // Already nullable
      distance: dto.distance,
      routeDetails: dto.routeDetails,
      departureStationId: dto.departureStationId, // Already nullable
      arrivalStationId: dto.arrivalStationId, // Already nullable
      departureStationObj: dto.departureStationObj != null
          ? Station(
              id: dto.departureStationObj!.id,
              name: dto.departureStationObj!.name,
              stationType: dto.departureStationObj!.stationType,
              operator: dto.departureStationObj!.operator,
              address: dto.departureStationObj!.address,
              totalRoutes: dto.departureStationObj!.totalRoutes,
            )
          : null, // Handle null case
      arrivalStationObj: dto.arrivalStationObj != null
          ? Station(
              id: dto.arrivalStationObj!.id,
              name: dto.arrivalStationObj!.name,
              stationType: dto.arrivalStationObj!.stationType,
              operator: dto.arrivalStationObj!.operator,
              address: dto.arrivalStationObj!.address,
              totalRoutes: dto.arrivalStationObj!.totalRoutes,
            )
          : null, // Handle null case
      schedules: dto.schedules.map((scheduleDto) {
        return Schedule(
          id: scheduleDto.id,
          departureTime: scheduleDto.departureTime, // Now it's already a string
          note: scheduleDto.note, // Already nullable
          passengerRouteId: scheduleDto.passengerRouteId,
        );
      }).toList(),
    );
  }

  @override
  Future<List<PassengerRoute>> getRoutesByDepartureStation(
    int stationId,
  ) async {
    final dtos = await api.getRoutesByDepartureStation(stationId);
    return dtos.map((dto) => _mapDtoToModel(dto)).toList();
  }

  @override
  Future<List<PassengerRoute>> getAllRoutesByDepartureStation(
    int stationId,
  ) async {
    final dtos = await api.getAllRoutesByDepartureStation(stationId);
    return dtos.map((dto) => _mapDtoToModel(dto)).toList();
  }

  @override
  Future<PassengerRoutesPage> searchRoutesByDepartureStation({
    required int departureStationId,
    String? arrival,
    String? province,
    String? keyword,
    int page = 1,
    int size = 10,
  }) async {
    final response = await api.searchRoutesByDepartureStation(
      departureStationId: departureStationId,
      arrival: arrival,
      province: province,
      keyword: keyword,
      page: page,
      size: size,
    );

    final routes = response.routes.map((dto) => _mapDtoToModel(dto)).toList();

    return PassengerRoutesPage(
      routes: routes,
      totalElements: response.totalElements,
      totalPages: response.totalPages,
      currentPage: response.currentPage,
      pageSize: response.pageSize,
      hasNext: response.hasNext,
      hasPrevious: response.hasPrevious,
    );
  }

  @override
  Future<List<dynamic>> getRouteSchedules(int routeId) async {
    return await api.getRouteSchedules(routeId);
  }
}

// Provider for PassengerRoutesRepository
final passengerRoutesRepositoryProvider = Provider<PassengerRoutesRepository>((
  ref,
) {
  final api = ref.watch(passengerRoutesApiProvider);
  return PassengerRoutesRepositoryImpl(api);
});
