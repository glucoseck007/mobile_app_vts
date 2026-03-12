import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/network/http_client.dart';
import '../../../../core/data/dtos/api_response_dto.dart';
import '../dtos/passenger_route_dto.dart';
import '../dtos/station_dto.dart';

class PassengerRoutesApi {
  final HttpClient httpClient;

  PassengerRoutesApi(this.httpClient);

  Future<List<StationDto>> getBusStations() async {
    final response = await httpClient.get('/passenger-bus-stations');

    // Parse the wrapped API response
    final apiResponse = ApiResponseDto<List<dynamic>>.fromJson(
      response,
      (json) => json as List<dynamic>,
    );

    // Extract the data and convert to list of StationDto
    final stationsData = apiResponse.data ?? [];
    return stationsData
        .map(
          (stationJson) =>
              StationDto.fromJson(stationJson as Map<String, dynamic>),
        )
        .toList();
  }

  Future<List<PassengerRouteDto>> getPassengerRoutes() async {
    // Temporarily using bus stations endpoint until proper passenger routes API is available
    final response = await httpClient.get('/passenger-bus-stations');

    // Parse the wrapped API response
    final apiResponse = ApiResponseDto<List<dynamic>>.fromJson(
      response,
      (json) => json as List<dynamic>,
    );

    // Extract the data and convert to list of StationDto first
    final stationsData = apiResponse.data ?? [];
    final stations = stationsData
        .map(
          (stationJson) =>
              StationDto.fromJson(stationJson as Map<String, dynamic>),
        )
        .toList();

    // Convert stations to mock passenger routes for display
    return stations.map((station) {
      return PassengerRouteDto(
        id: station.id,
        routeName: station.name,
        departureStation: station.name,
        arrivalStation: "Điểm đến", // Mock destination
        province: "Thái Nguyên", // Mock province
        departureSchedule: null,
        distance: 0, // Mock distance
        routeDetails: "${station.operator} - ${station.address}",
        departureStationId: station.id,
        arrivalStationId: null,
        departureStationObj: station,
        arrivalStationObj: null,
        schedules: [], // Empty schedules for now
      );
    }).toList();
  }

  Future<List<PassengerRouteDto>> searchPassengerRoutes(String query) async {
    // Temporarily using bus stations search endpoint until proper passenger routes API is available
    final response = await httpClient.get(
      '/passenger-bus-stations/search?keyword=${Uri.encodeComponent(query)}',
    );

    // Parse the wrapped API response
    final apiResponse = ApiResponseDto<List<dynamic>>.fromJson(
      response,
      (json) => json as List<dynamic>,
    );

    // Extract the data and convert to list of StationDto first
    final stationsData = apiResponse.data ?? [];
    final stations = stationsData
        .map(
          (stationJson) =>
              StationDto.fromJson(stationJson as Map<String, dynamic>),
        )
        .toList();

    // Convert stations to mock passenger routes for display
    return stations.map((station) {
      return PassengerRouteDto(
        id: station.id,
        routeName: station.name,
        departureStation: station.name,
        arrivalStation: "Điểm đến", // Mock destination
        province: "Thái Nguyên", // Mock province
        departureSchedule: null,
        distance: 0, // Mock distance
        routeDetails: "${station.operator} - ${station.address}",
        departureStationId: station.id,
        arrivalStationId: null,
        departureStationObj: station,
        arrivalStationObj: null,
        schedules: [], // Empty schedules for now
      );
    }).toList();
  }

  Future<List<StationDto>> searchBusStations(String query) async {
    final response = await httpClient.get(
      '/passenger-bus-stations/search?keyword=${Uri.encodeComponent(query)}',
    );

    // Parse the wrapped API response
    final apiResponse = ApiResponseDto<List<dynamic>>.fromJson(
      response,
      (json) => json as List<dynamic>,
    );

    // Extract the data and convert to list of StationDto
    final stationsData = apiResponse.data ?? [];
    return stationsData
        .map(
          (stationJson) =>
              StationDto.fromJson(stationJson as Map<String, dynamic>),
        )
        .toList();
  }

  Future<List<PassengerRouteDto>> searchPassengerRoutesWithFilters({
    String? query,
    String? startPoint,
    String? endPoint,
    String? routeName,
    String? province,
    bool activeOnly = false,
  }) async {
    // Build query parameters
    final queryParamsStr = <String>[];

    if (query != null && query.isNotEmpty) {
      queryParamsStr.add('keyword=${Uri.encodeComponent(query)}');
    }
    if (province != null && province.isNotEmpty) {
      queryParamsStr.add('province=${Uri.encodeComponent(province)}');
    }
    if (startPoint != null && startPoint.isNotEmpty) {
      queryParamsStr.add('startPoint=${Uri.encodeComponent(startPoint)}');
    }
    if (endPoint != null && endPoint.isNotEmpty) {
      queryParamsStr.add('endPoint=${Uri.encodeComponent(endPoint)}');
    }
    if (routeName != null && routeName.isNotEmpty) {
      queryParamsStr.add('routeName=${Uri.encodeComponent(routeName)}');
    }
    if (activeOnly) {
      queryParamsStr.add('activeOnly=true');
    }

    // For now, use the search endpoint (will be updated to proper passenger routes search later)
    final queryString = queryParamsStr.isNotEmpty
        ? '?${queryParamsStr.join('&')}'
        : '';
    final response = await httpClient.get(
      '/passenger-routes/search$queryString',
    );

    // Parse the wrapped API response
    final apiResponse = ApiResponseDto<List<dynamic>>.fromJson(
      response,
      (json) => json as List<dynamic>,
    );

    // Extract the data and convert to list of PassengerRouteDto
    final routesData = apiResponse.data ?? [];
    return routesData
        .map(
          (routeJson) =>
              PassengerRouteDto.fromJson(routeJson as Map<String, dynamic>),
        )
        .toList();
  }

  Future<List<PassengerRouteDto>> getRoutesByDepartureStation(
    int stationId, {
    int page = 0,
    int size = 10,
  }) async {
    try {
      final response = await httpClient.get(
        '/passenger-routes/departure-station/$stationId?page=$page&size=$size',
      );

      return _parseRoutesResponse(response);
    } catch (e) {
      print('Error fetching routes by departure station: $e');
      return [];
    }
  }

  Future<List<PassengerRouteDto>> getAllRoutesByDepartureStation(
    int stationId,
  ) async {
    try {
      print('Fetching all routes for station $stationId...');

      final response = await httpClient.get(
        '/passenger-routes/departure-station/$stationId',
      );

      print('Raw response data: $response');

      // Parse the wrapped API response
      final apiResponse = ApiResponseDto<List<dynamic>>.fromJson(
        response,
        (json) => json as List<dynamic>,
      );

      print('API Response status: ${apiResponse.status}');
      print('API Response data length: ${apiResponse.data?.length ?? 0}');

      // Extract the data and convert to list of PassengerRouteDto
      final routesData = apiResponse.data ?? [];
      final routes = routesData
          .map(
            (routeJson) =>
                PassengerRouteDto.fromJson(routeJson as Map<String, dynamic>),
          )
          .toList();

      print('Finished loading all routes. Total: ${routes.length}');
      return routes;
    } catch (e) {
      print('Error fetching all routes by departure station: $e');
      print('Error details: ${e.toString()}');
      return [];
    }
  }

  List<PassengerRouteDto> _parseRoutesResponse(dynamic responseData) {
    try {
      if (responseData == null) {
        return [];
      }

      // Check if response.data is already a List (simple response)
      if (responseData is List<dynamic>) {
        return responseData
            .map(
              (routeJson) =>
                  PassengerRouteDto.fromJson(routeJson as Map<String, dynamic>),
            )
            .toList();
      }

      // Handle paginated response structure
      if (responseData is Map<String, dynamic>) {
        final data = responseData['data'] as List<dynamic>? ?? [];
        return data
            .map(
              (routeJson) =>
                  PassengerRouteDto.fromJson(routeJson as Map<String, dynamic>),
            )
            .toList();
      }

      // Try to parse as wrapped API response (fallback)
      final apiResponse = ApiResponseDto<List<dynamic>>.fromJson(
        responseData,
        (json) => (json as List<dynamic>?) ?? [],
      );

      final routesData = apiResponse.data ?? [];
      return routesData
          .map(
            (routeJson) =>
                PassengerRouteDto.fromJson(routeJson as Map<String, dynamic>),
          )
          .toList();
    } catch (e) {
      print('Failed to parse routes response: $e');
      return [];
    }
  }

  Future<PassengerRoutesPageResponse> searchRoutesByDepartureStation({
    required int departureStationId,
    String? arrival,
    String? province,
    String? keyword,
    int page = 0,
    int size = 10, // Backend default is 10
  }) async {
    try {
      // Build query parameters
      final queryParamsStr = <String>[
        'departureStationId=$departureStationId',
        'page=$page',
        'size=$size',
        'sort=id',
        'sortDirection=asc',
      ];

      if (arrival != null && arrival.isNotEmpty) {
        queryParamsStr.add('arrival=${Uri.encodeComponent(arrival)}');
      }
      if (province != null && province.isNotEmpty) {
        queryParamsStr.add('province=${Uri.encodeComponent(province)}');
      }
      if (keyword != null && keyword.isNotEmpty) {
        queryParamsStr.add('keyword=${Uri.encodeComponent(keyword)}');
      }

      final queryString = '?${queryParamsStr.join('&')}';
      print('Searching routes with query: $queryString');

      final response = await httpClient.get(
        '/passenger-routes/search$queryString',
      );

      print('Search response data: $response');

      // Parse the wrapped API response with metadata
      final apiResponse = ApiResponseDto<List<dynamic>>.fromJson(
        response,
        (json) => json as List<dynamic>,
      );

      // Extract the data and convert to list of PassengerRouteDto
      final routesData = apiResponse.data ?? [];
      final routes = routesData
          .map(
            (routeJson) =>
                PassengerRouteDto.fromJson(routeJson as Map<String, dynamic>),
          )
          .toList();

      // Extract pagination metadata
      final meta = apiResponse.meta;
      final currentPage = meta?.page ?? page;
      final pageSize = meta?.size ?? size;
      final totalElements = meta?.totalElements ?? 0;
      final totalPages = meta?.totalPages ?? 0;

      print(
        'Found ${routes.length} routes for page $currentPage/$totalPages (total: $totalElements)',
      );

      return PassengerRoutesPageResponse(
        routes: routes,
        currentPage: currentPage,
        pageSize: pageSize,
        totalElements: totalElements,
        totalPages: totalPages,
        hasNext: currentPage < totalPages - 1,
        hasPrevious: currentPage > 0,
      );
    } catch (e) {
      print('Error searching routes by departure station: $e');
      return PassengerRoutesPageResponse(
        routes: [],
        currentPage: page,
        pageSize: size,
        totalElements: 0,
        totalPages: 0,
        hasNext: false,
        hasPrevious: false,
      );
    }
  }

  Future<List<dynamic>> getRouteSchedules(int routeId) async {
    try {
      final response = await httpClient.get(
        '/passenger-routes/$routeId/schedules',
      );

      // Parse the wrapped API response
      final apiResponse = ApiResponseDto<List<dynamic>>.fromJson(
        response,
        (json) => json as List<dynamic>,
      );

      // Extract the data and return as list
      return apiResponse.data ?? [];
    } catch (e) {
      print('Error fetching route schedules: $e');
      return [];
    }
  }
}

// Response model for paginated routes
class PassengerRoutesPageResponse {
  final List<PassengerRouteDto> routes;
  final int currentPage;
  final int pageSize;
  final int totalElements;
  final int totalPages;
  final bool hasNext;
  final bool hasPrevious;

  const PassengerRoutesPageResponse({
    required this.routes,
    required this.currentPage,
    required this.pageSize,
    required this.totalElements,
    required this.totalPages,
    required this.hasNext,
    required this.hasPrevious,
  });
}

// Provider for PassengerRoutesApi
final passengerRoutesApiProvider = Provider<PassengerRoutesApi>((ref) {
  final httpClient = ref.watch(httpClientProvider);
  return PassengerRoutesApi(httpClient);
});
