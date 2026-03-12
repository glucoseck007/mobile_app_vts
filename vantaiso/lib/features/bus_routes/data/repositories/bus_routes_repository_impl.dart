import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../domain/models/bus_route.dart';
import '../../domain/models/bus_stop.dart';
import '../../domain/models/bus_schedule.dart';
import '../../domain/models/schedule_entry.dart';
import '../../domain/repositories/bus_routes_repository.dart';
import '../datasources/bus_routes_api.dart';
import '../dtos/bus_route_dto.dart';
import '../dtos/bus_stop_dto.dart';
import '../dtos/bus_schedule_dto.dart';

class BusRoutesRepositoryImpl implements BusRoutesRepository {
  final BusRoutesApi api;

  BusRoutesRepositoryImpl(this.api);

  @override
  Future<List<BusRoute>> getBusRoutes() async {
    final dtos = await api.getBusRoutes();
    return dtos.map((dto) => _mapDtoToModel(dto)).toList();
  }

  @override
  Future<List<BusRoute>> searchBusRoutes(String query) async {
    final dtos = await api.searchBusRoutes(query);
    return dtos.map((dto) => _mapDtoToModel(dto)).toList();
  }

  @override
  Future<List<BusRoute>> suggestRoutesByLocation(String location) async {
    final dtos = await api.suggestRoutesByLocation(location);
    return dtos.map((dto) => _mapDtoToModel(dto)).toList();
  }

  @override
  Future<List<BusStop>> getBusStops(int routeId) async {
    final dtos = await api.getBusStops(routeId);
    return dtos.map((dto) => _mapBusStopDtoToModel(dto)).toList();
  }

  @override
  Future<List<BusSchedule>> getOutboundSchedules(String routeCode) async {
    final dtos = await api.getOutboundSchedules(routeCode);
    return dtos.map((dto) => _mapBusScheduleDtoToModel(dto)).toList();
  }

  @override
  Future<List<BusSchedule>> getInboundSchedules(String routeCode) async {
    final dtos = await api.getInboundSchedules(routeCode);
    return dtos.map((dto) => _mapBusScheduleDtoToModel(dto)).toList();
  }

  BusRoute _mapDtoToModel(BusRouteDto busRouteDto) {
    return BusRoute(
      id: busRouteDto.id,
      routeCode: busRouteDto.routeCode,
      routeName: busRouteDto.routeName,
      startPoint: busRouteDto.startPoint,
      endPoint: busRouteDto.endPoint,
      distance: busRouteDto.distance,
      dailyTrips: busRouteDto.dailyTrips,
      tripInterval: busRouteDto.tripInterval,
      journeyDescription: busRouteDto.journeyDescription,
      operatingHours: busRouteDto.operatingHours,
      tripDurationMinutes: busRouteDto.tripDurationMinutes,
      isActive: busRouteDto.isActive,
      scheduleEntries: busRouteDto.scheduleEntries.map((entryDto) {
        return ScheduleEntry(
          id: entryDto.id,
          busRouteId: entryDto.busRouteId,
          routeCode: entryDto.routeCode,
          routeName: entryDto.routeName,
          tripNumber: entryDto.tripNumber,
          isStartToEnd: entryDto.isStartToEnd,
          directionName: entryDto.directionName,
          departureTime: entryDto.departureTime,
          arrivalTime: entryDto.arrivalTime,
          applicableDays: entryDto.applicableDays,
          isActive: entryDto.isActive,
          note: entryDto.note,
          departureTimeFormatted: entryDto.departureTimeFormatted,
          arrivalTimeFormatted: entryDto.arrivalTimeFormatted,
        );
      }).toList(),
      totalScheduleEntries: busRouteDto.totalScheduleEntries,
      activeScheduleEntries: busRouteDto.activeScheduleEntries,
    );
  }

  BusStop _mapBusStopDtoToModel(BusStopDto dto) {
    return BusStop(
      id: dto.id,
      stopName: dto.stopName,
      stopOrder: dto.stopOrder,
      description: dto.description,
      busRouteId: dto.busRouteId,
      isOfficialStop: dto.isOfficialStop,
      isActive: dto.isActive,
    );
  }

  BusSchedule _mapBusScheduleDtoToModel(BusScheduleDto dto) {
    return BusSchedule(
      id: dto.id,
      busRouteId: dto.busRouteId,
      routeCode: dto.routeCode,
      routeName: dto.routeName,
      tripNumber: dto.tripNumber,
      departureTime: dto.departureTime,
      arrivalTime: dto.arrivalTime,
      applicableDays: dto.applicableDays,
      isActive: dto.isActive,
      note: dto.note,
      departureTimeFormatted: dto.departureTimeFormatted,
      arrivalTimeFormatted: dto.arrivalTimeFormatted,
      startPoint: dto.startPoint,
      endPoint: dto.endPoint,
    );
  }
}

// Provider for BusRoutesRepository
final busRoutesRepositoryProvider = Provider<BusRoutesRepository>((ref) {
  final api = ref.watch(busRoutesApiProvider);
  return BusRoutesRepositoryImpl(api);
});
