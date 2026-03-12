import '../models/bus_route.dart';
import '../models/bus_stop.dart';
import '../models/bus_schedule.dart';

abstract class BusRoutesRepository {
  Future<List<BusRoute>> getBusRoutes();
  Future<List<BusRoute>> searchBusRoutes(String query);
  Future<List<BusRoute>> suggestRoutesByLocation(String location);
  Future<List<BusStop>> getBusStops(int routeId);
  Future<List<BusSchedule>> getOutboundSchedules(String routeCode);
  Future<List<BusSchedule>> getInboundSchedules(String routeCode);
}
