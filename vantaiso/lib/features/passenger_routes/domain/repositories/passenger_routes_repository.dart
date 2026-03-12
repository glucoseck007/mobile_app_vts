import '../models/passenger_route.dart';
import '../models/passenger_routes_page.dart';

abstract class PassengerRoutesRepository {
  Future<List<PassengerRoute>> getPassengerRoutes();
  Future<List<PassengerRoute>> searchPassengerRoutes(String query);
  Future<List<PassengerRoute>> searchPassengerRoutesWithFilters({
    String? query,
    String? startPoint,
    String? endPoint,
    String? routeName,
    String? province,
    bool activeOnly = false,
  });
  Future<List<PassengerRoute>> getRoutesByDepartureStation(int stationId);
  Future<List<PassengerRoute>> getAllRoutesByDepartureStation(int stationId);
  Future<PassengerRoutesPage> searchRoutesByDepartureStation({
    required int departureStationId,
    String? arrival,
    String? province,
    String? keyword,
    int page = 0,
    int size = 10,
  });
  Future<List<dynamic>> getRouteSchedules(int routeId);
}
