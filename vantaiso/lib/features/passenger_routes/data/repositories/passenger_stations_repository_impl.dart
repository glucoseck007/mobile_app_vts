import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../domain/models/station.dart';
import '../../domain/repositories/passenger_stations_repository.dart';
import '../datasources/passenger_routes_api.dart';
import '../dtos/station_dto.dart';

class PassengerStationsRepositoryImpl implements PassengerStationsRepository {
  final PassengerRoutesApi api;

  PassengerStationsRepositoryImpl(this.api);

  @override
  Future<List<Station>> getBusStations() async {
    final dtos = await api.getBusStations();
    return dtos.map((dto) => _mapDtoToModel(dto)).toList();
  }

  @override
  Future<List<Station>> searchStations(String query) async {
    if (query.isEmpty) {
      // If query is empty, return all stations
      return getBusStations();
    }

    // Use server-side search API
    final dtos = await api.searchBusStations(query);
    return dtos.map((dto) => _mapDtoToModel(dto)).toList();
  }

  Station _mapDtoToModel(StationDto dto) {
    return Station(
      id: dto.id,
      name: dto.name,
      stationType: dto.stationType,
      operator: dto.operator,
      address: dto.address,
      totalRoutes: dto.totalRoutes,
    );
  }
}

// Provider for PassengerStationsRepository
final passengerStationsRepositoryProvider =
    Provider<PassengerStationsRepository>((ref) {
      final api = ref.watch(passengerRoutesApiProvider);
      return PassengerStationsRepositoryImpl(api);
    });
