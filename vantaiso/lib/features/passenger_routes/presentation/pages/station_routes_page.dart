import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/theme/color_schemes.dart';
import '../../domain/models/passenger_route.dart';
import '../../domain/models/station.dart';
import '../controllers/passenger_routes_controller.dart';
import 'route_details_page.dart';

class StationRoutesPage extends ConsumerStatefulWidget {
  final Station station;

  const StationRoutesPage({super.key, required this.station});

  @override
  ConsumerState<StationRoutesPage> createState() => _StationRoutesPageState();
}

class _StationRoutesPageState extends ConsumerState<StationRoutesPage> {
  // Core data
  List<PassengerRoute> routes = [];
  bool isLoading = false;
  bool isLoadingMore = false;
  String? errorMessage;

  // Pagination state from meta response
  int currentPage = 0;
  int totalPages = 0;
  int totalElements = 0;
  final int pageSize = 10;

  // Search state
  bool isSearchMode = false;
  final TextEditingController arrivalController = TextEditingController();
  final TextEditingController provinceController = TextEditingController();
  Timer? searchTimer;

  // Scroll handling
  final ScrollController scrollController = ScrollController();
  double lastScrollPosition = 0.0;

  @override
  void initState() {
    super.initState();
    scrollController.addListener(_onScroll);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadInitialRoutes();
    });
  }

  @override
  void dispose() {
    searchTimer?.cancel();
    scrollController.removeListener(_onScroll);
    scrollController.dispose();
    arrivalController.dispose();
    provinceController.dispose();
    super.dispose();
  }

  void _onScroll() {
    final currentPosition = scrollController.position.pixels;
    final maxScrollExtent = scrollController.position.maxScrollExtent;
    final minScrollExtent = scrollController.position.minScrollExtent;

    // Detect scroll direction
    final isScrollingDown = currentPosition > lastScrollPosition;
    final isScrollingUp = currentPosition < lastScrollPosition;

    // Update last position
    lastScrollPosition = currentPosition;

    // Load next page when scrolling down near bottom
    if (isScrollingDown &&
        currentPosition >= maxScrollExtent * 0.8 &&
        !isLoadingMore &&
        currentPage < totalPages - 1) {
      _loadNextPage();
    }

    // Load previous page when scrolling up near top
    if (isScrollingUp &&
        currentPosition <= minScrollExtent + 100 &&
        !isLoadingMore &&
        currentPage > 0) {
      _loadPreviousPage();
    }
  }

  Future<void> _loadInitialRoutes() async {
    setState(() {
      isLoading = true;
      errorMessage = null;
      currentPage = 0;
      routes.clear();
    });

    try {
      final routesPage = await ref
          .read(passengerRoutesControllerProvider.notifier)
          .searchRoutesByDepartureStation(
            departureStationId: widget.station.id,
            page: 0,
            size: pageSize,
          );

      setState(() {
        routes = List.from(routesPage.routes);
        currentPage = routesPage.currentPage;
        totalPages = routesPage.totalPages;
        totalElements = routesPage.totalElements;
        isLoading = false;
      });
    } catch (e) {
      setState(() {
        errorMessage = e.toString();
        isLoading = false;
      });
    }
  }

  Future<void> _loadNextPage() async {
    if (isLoadingMore || currentPage >= totalPages - 1) return;

    setState(() {
      isLoadingMore = true;
    });

    try {
      final nextPage = currentPage + 1;
      final routesPage = await ref
          .read(passengerRoutesControllerProvider.notifier)
          .searchRoutesByDepartureStation(
            departureStationId: widget.station.id,
            arrival: _getSearchArrival(),
            province: _getSearchProvince(),
            page: nextPage,
            size: pageSize,
          );

      setState(() {
        // Add new routes to the end
        final existingIds = routes.map((r) => r.id).toSet();
        final newRoutes = routesPage.routes
            .where((route) => !existingIds.contains(route.id))
            .toList();

        routes.addAll(newRoutes);
        currentPage = routesPage.currentPage;
        totalPages = routesPage.totalPages;
        totalElements = routesPage.totalElements;
        isLoadingMore = false;
      });
    } catch (e) {
      setState(() {
        isLoadingMore = false;
      });
    }
  }

  Future<void> _loadPreviousPage() async {
    if (isLoadingMore || currentPage <= 0) return;

    setState(() {
      isLoadingMore = true;
    });

    try {
      final previousPage = currentPage - 1;
      final routesPage = await ref
          .read(passengerRoutesControllerProvider.notifier)
          .searchRoutesByDepartureStation(
            departureStationId: widget.station.id,
            arrival: _getSearchArrival(),
            province: _getSearchProvince(),
            page: previousPage,
            size: pageSize,
          );

      setState(() {
        // Add new routes to the beginning
        final existingIds = routes.map((r) => r.id).toSet();
        final newRoutes = routesPage.routes
            .where((route) => !existingIds.contains(route.id))
            .toList();

        routes.insertAll(0, newRoutes);
        currentPage = routesPage.currentPage;
        totalPages = routesPage.totalPages;
        totalElements = routesPage.totalElements;
        isLoadingMore = false;
      });
    } catch (e) {
      setState(() {
        isLoadingMore = false;
      });
    }
  }

  String? _getSearchArrival() {
    final arrival = arrivalController.text.trim();
    return arrival.length >= 3 ? arrival : null;
  }

  String? _getSearchProvince() {
    final province = provinceController.text.trim();
    return province.length >= 3 ? province : null;
  }

  void _onSearchChanged(String value) {
    searchTimer?.cancel();

    final arrival = arrivalController.text.trim();
    final province = provinceController.text.trim();

    // If both fields are empty or less than 3 characters, load all routes
    if ((arrival.isEmpty || arrival.length < 3) &&
        (province.isEmpty || province.length < 3)) {
      setState(() {
        isSearchMode = false;
      });
      _loadInitialRoutes();
      return;
    }

    // Search if at least one field has 3+ characters
    if (arrival.length >= 3 || province.length >= 3) {
      searchTimer = Timer(const Duration(milliseconds: 500), () {
        _performSearch();
      });
    }
  }

  Future<void> _performSearch() async {
    setState(() {
      isLoading = true;
      isSearchMode = true;
      errorMessage = null;
      currentPage = 0;
      routes.clear();
    });

    try {
      final routesPage = await ref
          .read(passengerRoutesControllerProvider.notifier)
          .searchRoutesByDepartureStation(
            departureStationId: widget.station.id,
            arrival: _getSearchArrival(),
            province: _getSearchProvince(),
            page: 0,
            size: pageSize,
          );

      setState(() {
        routes = List.from(routesPage.routes);
        currentPage = routesPage.currentPage;
        totalPages = routesPage.totalPages;
        totalElements = routesPage.totalElements;
        isLoading = false;
      });
    } catch (e) {
      setState(() {
        errorMessage = e.toString();
        isLoading = false;
      });
    }
  }

  void _clearSearch() {
    searchTimer?.cancel();
    arrivalController.clear();
    provinceController.clear();
    setState(() {
      isSearchMode = false;
    });
    _loadInitialRoutes();
  }

  bool _isSearchActive() {
    return arrivalController.text.isNotEmpty ||
        provinceController.text.isNotEmpty;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () {
            if (Navigator.canPop(context)) {
              Navigator.of(context).pop();
            } else {
              context.go('/passenger-routes');
            }
          },
        ),
        title: Text(widget.station.name),
        centerTitle: true,
        backgroundColor: Theme.of(context).colorScheme.surface,
        elevation: 0,
      ),
      body: RefreshIndicator(
        onRefresh: () async {
          if (isSearchMode) {
            await _performSearch();
          } else {
            await _loadInitialRoutes();
          }
        },
        child: Column(
          children: [
            _buildSearchSection(),
            const SizedBox(height: 12),
            Expanded(child: _buildContent()),
          ],
        ),
      ),
    );
  }

  Widget _buildSearchSection() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 4),
      padding: const EdgeInsets.all(16),
      child: Row(
        children: [
          Expanded(
            child: TextField(
              controller: arrivalController,
              decoration: InputDecoration(
                labelText: 'Điểm đến',
                prefixIcon: Icon(
                  Icons.location_on,
                  color: lightColorScheme.primary,
                ),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
                isDense: true,
              ),
              onChanged: _onSearchChanged,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: TextField(
              controller: provinceController,
              decoration: InputDecoration(
                labelText: 'Tỉnh',
                prefixIcon: Icon(Icons.map, color: lightColorScheme.primary),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
                isDense: true,
              ),
              onChanged: _onSearchChanged,
            ),
          ),
          IconButton(
            onPressed: _clearSearch,
            icon: Icon(Icons.clear, color: lightColorScheme.primary),
            tooltip: 'Xóa tìm kiếm',
          ),
        ],
      ),
    );
  }

  Widget _buildContent() {
    if (isLoading && routes.isEmpty) {
      return const Center(child: CircularProgressIndicator());
    }

    if (errorMessage != null && routes.isEmpty) {
      return _buildErrorView(errorMessage!);
    }

    if (routes.isEmpty) {
      return _buildEmptyView();
    }

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 12),
      decoration: BoxDecoration(
        color: Colors.grey[50],
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.grey.shade200, width: 1),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildHeader(),
          Expanded(
            child: ListView.builder(
              controller: scrollController,
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
              itemCount: routes.length + (isLoadingMore ? 1 : 0),
              itemBuilder: (context, index) {
                if (index == routes.length) {
                  return const Padding(
                    padding: EdgeInsets.all(16.0),
                    child: Center(child: CircularProgressIndicator()),
                  );
                }
                return _buildRouteCard(routes[index]);
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeader() {
    return Padding(
      padding: const EdgeInsets.all(12),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: lightColorScheme.primary.withValues(alpha: 0.1),
              shape: BoxShape.circle,
            ),
            child: Icon(
              Icons.directions_bus,
              color: lightColorScheme.primary,
              size: 20,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  'Các tuyến xe khách',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: lightColorScheme.primary,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRouteCard(PassengerRoute route) {
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      elevation: 1,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: Colors.grey.shade200, width: 1),
      ),
      child: InkWell(
        onTap: () => _navigateToRouteDetails(route),
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Route header
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: lightColorScheme.primary,
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      route.routeName,
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: lightColorScheme.primary,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),

              // Route details
              Row(
                children: [
                  const Icon(Icons.my_location, size: 16, color: Colors.green),
                  const SizedBox(width: 6),
                  Text(
                    route.departureStation,
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              Row(
                children: [
                  const Icon(Icons.location_on, size: 16, color: Colors.red),
                  const SizedBox(width: 6),
                  Text(
                    route.arrivalStation,
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),

              // Distance and province
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  if (route.distance != null)
                    Row(
                      children: [
                        const Icon(
                          Icons.straighten,
                          size: 16,
                          color: Colors.blue,
                        ),
                        const SizedBox(width: 6),
                        Text(
                          '${route.distance} km',
                          style: Theme.of(context).textTheme.bodySmall
                              ?.copyWith(
                                color: Colors.blue,
                                fontWeight: FontWeight.w500,
                              ),
                        ),
                      ],
                    ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: lightColorScheme.tertiaryContainer,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      'Đi tỉnh: ${route.province}',
                      style: TextStyle(
                        color: lightColorScheme.onTertiaryContainer,
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ],
              ),

              if (route.routeDetails != null &&
                  route.routeDetails!.isNotEmpty) ...[
                const SizedBox(height: 8),
                Text(
                  'Chi tiết tuyến đường:',
                  style: Theme.of(
                    context,
                  ).textTheme.labelSmall?.copyWith(fontWeight: FontWeight.bold),
                ),
                Text(
                  route.routeDetails!,
                  style: Theme.of(
                    context,
                  ).textTheme.bodySmall?.copyWith(color: Colors.grey[600]),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildErrorView(String errorMessage) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.error_outline,
              size: 64,
              color: Theme.of(context).colorScheme.error,
            ),
            const SizedBox(height: 16),
            Text(
              'Không thể tải danh sách tuyến xe',
              style: Theme.of(context).textTheme.titleMedium,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Text(
              errorMessage,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: () {
                if (isSearchMode) {
                  _performSearch();
                } else {
                  _loadInitialRoutes();
                }
              },
              child: const Text('Thử lại'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyView() {
    final isSearching = _isSearchActive();
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              isSearching ? Icons.search_off : Icons.directions_bus_outlined,
              size: 64,
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
            const SizedBox(height: 16),
            Text(
              isSearching
                  ? 'Không tìm thấy tuyến xe nào'
                  : 'Không có tuyến xe nào',
              style: Theme.of(context).textTheme.titleMedium,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Text(
              isSearching
                  ? 'Thử thay đổi từ khóa tìm kiếm hoặc bộ lọc'
                  : 'Hiện tại không có tuyến xe khách nào khởi hành từ bến xe này',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
              textAlign: TextAlign.center,
            ),
            if (isSearching) ...[
              const SizedBox(height: 16),
              ElevatedButton.icon(
                onPressed: _clearSearch,
                icon: const Icon(Icons.clear),
                label: const Text('Xóa bộ lọc'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: lightColorScheme.primary,
                  foregroundColor: lightColorScheme.onPrimary,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  void _navigateToRouteDetails(PassengerRoute route) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => RouteDetailsPage(route: route)),
    );
  }
}
