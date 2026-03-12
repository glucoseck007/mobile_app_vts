import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/network/http_client.dart';
import '../../../../core/data/dtos/api_response_dto.dart';
import '../dtos/bus_route_dto.dart';
import '../dtos/bus_stop_dto.dart';
import '../dtos/bus_schedule_dto.dart';

class BusRoutesApi {
  final HttpClient httpClient;

  BusRoutesApi(this.httpClient);

  Future<List<BusRouteDto>> getBusRoutes() async {
    final response = await httpClient.get('/bus-routes');

    // Parse the wrapped API response
    final apiResponse = ApiResponseDto<List<dynamic>>.fromJson(
      response,
      (json) => json as List<dynamic>,
    );

    // Extract the data and convert to list of BusRouteDto
    final routesData = apiResponse.data ?? [];
    return routesData
        .map(
          (routeJson) =>
              BusRouteDto.fromJson(routeJson as Map<String, dynamic>),
        )
        .toList();
  }

  Future<List<BusRouteDto>> searchBusRoutes(String query) async {
    final response = await httpClient.get(
      '/bus-routes/search?keyword=${Uri.encodeComponent(query)}',
    );

    // Parse the wrapped API response
    final apiResponse = ApiResponseDto<List<dynamic>>.fromJson(
      response,
      (json) => json as List<dynamic>,
    );

    // Extract the data and convert to list of BusRouteDto
    final routesData = apiResponse.data ?? [];
    return routesData
        .map(
          (routeJson) =>
              BusRouteDto.fromJson(routeJson as Map<String, dynamic>),
        )
        .toList();
  }

  Future<List<BusStopDto>> getBusStops(int routeId) async {
    final response = await httpClient.get('/route-stops/bus-route/$routeId');

    // Parse the wrapped API response
    final apiResponse = ApiResponseDto<List<dynamic>>.fromJson(
      response,
      (json) => json as List<dynamic>,
    );

    // Extract the data and convert to list of BusStopDto
    final stopsData = apiResponse.data ?? [];
    return stopsData
        .map(
          (stopJson) => BusStopDto.fromJson(stopJson as Map<String, dynamic>),
        )
        .toList();
  }

  Future<List<BusScheduleDto>> getOutboundSchedules(String routeCode) async {
    final response = await httpClient.get(
      '/outbound-schedules/route-code/$routeCode',
    );

    // Parse the wrapped API response for list of schedules
    final apiResponse = ApiResponseDto<List<dynamic>>.fromJson(
      response,
      (json) => json as List<dynamic>,
    );

    // Extract the data and convert to list of BusScheduleDto
    final schedulesData = apiResponse.data ?? [];
    return schedulesData
        .map(
          (scheduleJson) =>
              BusScheduleDto.fromJson(scheduleJson as Map<String, dynamic>),
        )
        .toList();
  }

  Future<List<BusScheduleDto>> getInboundSchedules(String routeCode) async {
    final response = await httpClient.get(
      '/inbound-schedules/route-code/$routeCode',
    );

    // Parse the wrapped API response for list of schedules
    final apiResponse = ApiResponseDto<List<dynamic>>.fromJson(
      response,
      (json) => json as List<dynamic>,
    );

    // Extract the data and convert to list of BusScheduleDto
    final schedulesData = apiResponse.data ?? [];
    return schedulesData
        .map(
          (scheduleJson) =>
              BusScheduleDto.fromJson(scheduleJson as Map<String, dynamic>),
        )
        .toList();
  }

  /// Suggest bus routes based on a location that the route passes through
  /// This is useful for finding routes by intermediate stops/locations
  Future<List<BusRouteDto>> suggestRoutesByLocation(String location) async {
    final response = await httpClient.get(
      '/bus-locations/suggest-routes?keyword=${Uri.encodeComponent(location)}',
    );

    // Parse the wrapped API response
    final apiResponse = ApiResponseDto<List<dynamic>>.fromJson(
      response,
      (json) => json as List<dynamic>,
    );

    // Extract the data and convert to list of BusRouteDto
    final routesData = apiResponse.data ?? [];
    return routesData
        .map(
          (routeJson) =>
              BusRouteDto.fromJson(routeJson as Map<String, dynamic>),
        )
        .toList();
  }
}

// Provider for BusRoutesApi
final busRoutesApiProvider = Provider<BusRoutesApi>((ref) {
  final httpClient = ref.watch(httpClientProvider);
  return BusRoutesApi(httpClient);
});
