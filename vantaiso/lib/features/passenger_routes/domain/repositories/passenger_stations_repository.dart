import '../models/station.dart';

abstract class PassengerStationsRepository {
  Future<List<Station>> getBusStations();
  Future<List<Station>> searchStations(String query);
}
