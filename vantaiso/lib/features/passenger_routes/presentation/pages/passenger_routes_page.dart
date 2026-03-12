import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:vantaiso/features/passenger_routes/presentation/pages/station_routes_page.dart';
import 'package:vantaiso/features/passenger_routes/presentation/pages/route_details_page.dart';
import '../../../../core/theme/color_schemes.dart';
import '../../domain/models/station.dart';
import '../controllers/passenger_routes_controller.dart';
import '../controllers/passenger_stations_controller.dart';

class PassengerRoutesPage extends ConsumerStatefulWidget {
  const PassengerRoutesPage({super.key});

  @override
  ConsumerState<PassengerRoutesPage> createState() =>
      _PassengerRoutesPageState();
}

class _PassengerRoutesPageState extends ConsumerState<PassengerRoutesPage> {
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';

  // Advanced filter state
  final TextEditingController _startPointController = TextEditingController();
  final TextEditingController _endPointController = TextEditingController();
  final TextEditingController _routeNameController = TextEditingController();
  final TextEditingController _provinceController = TextEditingController();
  bool _isFilterExpanded = false;

  // Province expansion state
  bool _isProvinceExpanded = false;

  // Province filter - moved to enhanced search

  @override
  void initState() {
    super.initState();
    // Load passenger routes and stations when page is opened
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref
          .read(passengerRoutesControllerProvider.notifier)
          .loadPassengerRoutes();
      ref.read(passengerStationsControllerProvider.notifier).loadBusStations();
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    _startPointController.dispose();
    _endPointController.dispose();
    _routeNameController.dispose();
    _provinceController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final routesState = ref.watch(passengerRoutesControllerProvider);
    final stationsState = ref.watch(passengerStationsControllerProvider);

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () {
            if (Navigator.canPop(context)) {
              Navigator.of(context).pop();
            } else {
              context.go('/');
            }
          },
        ),
        title: const Text('Tuyến xe khách & Bến xe'),
        centerTitle: true,
        backgroundColor: Theme.of(context).colorScheme.surface,
        elevation: 0,
      ),
      body: RefreshIndicator(
        onRefresh: () async {
          await Future.wait([
            ref
                .read(passengerRoutesControllerProvider.notifier)
                .loadPassengerRoutes(),
            ref
                .read(passengerStationsControllerProvider.notifier)
                .loadBusStations(),
          ]);
        },
        child: Column(
          children: [
            _buildSearchField(),
            const SizedBox(height: 8),
            Expanded(child: _buildContent(routesState, stationsState)),
          ],
        ),
      ),
    );
  }

  Widget _buildSearchField() {
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        border: Border(
          bottom: BorderSide(
            color: Theme.of(context).colorScheme.outline.withOpacity(0.2),
            width: 1,
          ),
        ),
      ),
      child: Column(
        children: [
          // Main search row - hidden when enhanced search is expanded
          if (!_isFilterExpanded) ...[
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _searchController,
                    onChanged: (value) {
                      setState(() {
                        _searchQuery = value;
                      });
                      _performStationSearch();
                    },
                    decoration: InputDecoration(
                      hintText: 'Tìm kiếm bến xe khách...',
                      prefixIcon: const Icon(Icons.search, size: 20),
                      suffixIcon: _searchQuery.isNotEmpty
                          ? IconButton(
                              icon: const Icon(Icons.clear, size: 20),
                              onPressed: () {
                                _searchController.clear();
                                setState(() {
                                  _searchQuery = '';
                                });
                                _performStationSearch();
                              },
                            )
                          : null,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(16),
                        borderSide: BorderSide(
                          color: Theme.of(
                            context,
                          ).colorScheme.outline.withOpacity(0.5),
                        ),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(16),
                        borderSide: BorderSide(
                          color: Theme.of(
                            context,
                          ).colorScheme.outline.withOpacity(0.5),
                        ),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(16),
                        borderSide: BorderSide(
                          color: Theme.of(context).colorScheme.primary,
                          width: 2,
                        ),
                      ),
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 8,
                      ),
                      isDense: true,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                IconButton(
                  icon: Icon(
                    _isFilterExpanded ? Icons.expand_less : Icons.tune,
                  ),
                  onPressed: () {
                    setState(() {
                      _isFilterExpanded = !_isFilterExpanded;
                    });
                  },
                  style: IconButton.styleFrom(
                    backgroundColor: _isFilterExpanded
                        ? Theme.of(context).colorScheme.primary.withOpacity(0.2)
                        : Theme.of(
                            context,
                          ).colorScheme.primaryContainer.withOpacity(0.3),
                    foregroundColor: Theme.of(context).colorScheme.primary,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
              ],
            ),
          ] else ...[
            // Enhanced search button when expanded
            Row(
              children: [
                const Spacer(),
                IconButton(
                  icon: Icon(
                    _isFilterExpanded ? Icons.expand_less : Icons.tune,
                  ),
                  onPressed: () {
                    setState(() {
                      _isFilterExpanded = !_isFilterExpanded;
                    });
                  },
                  style: IconButton.styleFrom(
                    backgroundColor: _isFilterExpanded
                        ? Theme.of(context).colorScheme.primary.withOpacity(0.2)
                        : Theme.of(
                            context,
                          ).colorScheme.primaryContainer.withOpacity(0.3),
                    foregroundColor: Theme.of(context).colorScheme.primary,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
              ],
            ),
          ],

          // Expanded filter fields
          AnimatedSize(
            duration: const Duration(milliseconds: 400),
            curve: Curves.easeInOutCubic,
            child: ClipRect(
              child: AnimatedOpacity(
                duration: const Duration(milliseconds: 300),
                opacity: _isFilterExpanded ? 1.0 : 0.0,
                child: _isFilterExpanded
                    ? Padding(
                        padding: const EdgeInsets.only(top: 16),
                        child: Column(
                          children: [
                            // Filter fields row 1
                            Row(
                              children: [
                                Expanded(
                                  child: TextField(
                                    controller: _startPointController,
                                    onChanged: (value) =>
                                        _performRoutesSearch(),
                                    decoration: InputDecoration(
                                      hintText: 'Nhập điểm đi',
                                      prefixIcon: const Icon(
                                        Icons.location_on,
                                        size: 20,
                                      ),
                                      border: OutlineInputBorder(
                                        borderRadius: BorderRadius.circular(16),
                                        borderSide: BorderSide(
                                          color: Theme.of(context)
                                              .colorScheme
                                              .outline
                                              .withOpacity(0.5),
                                        ),
                                      ),
                                      enabledBorder: OutlineInputBorder(
                                        borderRadius: BorderRadius.circular(16),
                                        borderSide: BorderSide(
                                          color: Theme.of(context)
                                              .colorScheme
                                              .outline
                                              .withOpacity(0.5),
                                        ),
                                      ),
                                      focusedBorder: OutlineInputBorder(
                                        borderRadius: BorderRadius.circular(16),
                                        borderSide: BorderSide(
                                          color: Theme.of(
                                            context,
                                          ).colorScheme.primary,
                                          width: 2,
                                        ),
                                      ),
                                      contentPadding:
                                          const EdgeInsets.symmetric(
                                            horizontal: 12,
                                            vertical: 8,
                                          ),
                                      isDense: true,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: TextField(
                                    controller: _endPointController,
                                    onChanged: (value) =>
                                        _performRoutesSearch(),
                                    decoration: InputDecoration(
                                      hintText: 'Nhập điểm đến',
                                      prefixIcon: const Icon(
                                        Icons.flag,
                                        size: 20,
                                      ),
                                      border: OutlineInputBorder(
                                        borderRadius: BorderRadius.circular(16),
                                        borderSide: BorderSide(
                                          color: Theme.of(context)
                                              .colorScheme
                                              .outline
                                              .withOpacity(0.5),
                                        ),
                                      ),
                                      enabledBorder: OutlineInputBorder(
                                        borderRadius: BorderRadius.circular(16),
                                        borderSide: BorderSide(
                                          color: Theme.of(context)
                                              .colorScheme
                                              .outline
                                              .withOpacity(0.5),
                                        ),
                                      ),
                                      focusedBorder: OutlineInputBorder(
                                        borderRadius: BorderRadius.circular(16),
                                        borderSide: BorderSide(
                                          color: Theme.of(
                                            context,
                                          ).colorScheme.primary,
                                          width: 2,
                                        ),
                                      ),
                                      contentPadding:
                                          const EdgeInsets.symmetric(
                                            horizontal: 12,
                                            vertical: 8,
                                          ),
                                      isDense: true,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 12),
                            // Route name field
                            TextField(
                              controller: _routeNameController,
                              onChanged: (value) => _performRoutesSearch(),
                              decoration: InputDecoration(
                                hintText: 'Nhập tên tuyến đường...',
                                prefixIcon: const Icon(Icons.route, size: 20),
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(16),
                                  borderSide: BorderSide(
                                    color: Theme.of(
                                      context,
                                    ).colorScheme.outline.withOpacity(0.5),
                                  ),
                                ),
                                enabledBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(16),
                                  borderSide: BorderSide(
                                    color: Theme.of(
                                      context,
                                    ).colorScheme.outline.withOpacity(0.5),
                                  ),
                                ),
                                focusedBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(16),
                                  borderSide: BorderSide(
                                    color: Theme.of(
                                      context,
                                    ).colorScheme.primary,
                                    width: 2,
                                  ),
                                ),
                                contentPadding: const EdgeInsets.symmetric(
                                  horizontal: 12,
                                  vertical: 8,
                                ),
                                isDense: true,
                              ),
                            ),
                            const SizedBox(height: 12),
                            // Province field
                            TextField(
                              controller: _provinceController,
                              onChanged: (value) => _performRoutesSearch(),
                              decoration: InputDecoration(
                                hintText: 'Nhập tỉnh...',
                                prefixIcon: const Icon(Icons.map, size: 20),
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(16),
                                  borderSide: BorderSide(
                                    color: Theme.of(
                                      context,
                                    ).colorScheme.outline.withOpacity(0.5),
                                  ),
                                ),
                                enabledBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(16),
                                  borderSide: BorderSide(
                                    color: Theme.of(
                                      context,
                                    ).colorScheme.outline.withOpacity(0.5),
                                  ),
                                ),
                                focusedBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(16),
                                  borderSide: BorderSide(
                                    color: Theme.of(
                                      context,
                                    ).colorScheme.primary,
                                    width: 2,
                                  ),
                                ),
                                contentPadding: const EdgeInsets.symmetric(
                                  horizontal: 12,
                                  vertical: 8,
                                ),
                                isDense: true,
                              ),
                            ),
                            const SizedBox(height: 12),
                            // Clear filters button
                            Row(
                              children: [
                                Expanded(
                                  child: OutlinedButton.icon(
                                    onPressed: _clearAllFilters,
                                    icon: const Icon(Icons.clear_all, size: 16),
                                    label: const Text('Xóa bộ lọc'),
                                    style: OutlinedButton.styleFrom(
                                      foregroundColor: Theme.of(
                                        context,
                                      ).colorScheme.error,
                                      side: BorderSide(
                                        color: Theme.of(
                                          context,
                                        ).colorScheme.error.withOpacity(0.5),
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      )
                    : const SizedBox.shrink(),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // Station search for default search bar
  void _performStationSearch() {
    final searchQuery = _searchController.text.trim();

    if (searchQuery.isNotEmpty) {
      ref
          .read(passengerStationsControllerProvider.notifier)
          .searchStations(searchQuery);
    } else {
      ref.read(passengerStationsControllerProvider.notifier).clearFilters();
    }
  }

  // Routes search for enhanced search (calls passenger-routes/search API)
  void _performRoutesSearch() {
    final departure = _startPointController.text.trim();
    final arrival = _endPointController.text.trim();
    final province = _provinceController.text.trim();
    final routeName = _routeNameController.text.trim();

    // Call passenger-routes/search API with keyword, province, etc.
    ref
        .read(passengerRoutesControllerProvider.notifier)
        .searchWithAdvancedFilters(
          query: departure.isNotEmpty ? departure : null,
          startPoint: departure.isNotEmpty ? departure : null,
          endPoint: arrival.isNotEmpty ? arrival : null,
          routeName: routeName.isNotEmpty ? routeName : null,
          province: province.isNotEmpty ? province : null,
          activeOnly: false,
        );
  }

  void _clearAllFilters() {
    setState(() {
      _searchController.clear();
      _startPointController.clear();
      _endPointController.clear();
      _routeNameController.clear();
      _provinceController.clear();
      _searchQuery = '';
    });
    if (_isFilterExpanded) {
      _performRoutesSearch();
    } else {
      _performStationSearch();
    }
  }

  Widget _buildStationsSection(PassengerStationsState stationsState) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Province Card - Thái Nguyên
          _buildProvinceCard(stationsState),

          // Expanded list of stations
          if (_isProvinceExpanded) ...[
            const SizedBox(height: 16),
            _buildStationsListSection(stationsState),
          ],
        ],
      ),
    );
  }

  Widget _buildProvinceCard(PassengerStationsState stationsState) {
    return Card(
      margin: EdgeInsets.zero,
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: lightColorScheme.primary, width: 1),
      ),
      child: InkWell(
        onTap: () {
          setState(() {
            _isProvinceExpanded = !_isProvinceExpanded;
          });
        },
        borderRadius: BorderRadius.circular(16),
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(borderRadius: BorderRadius.circular(16)),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: lightColorScheme.primary,
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  Icons.location_city,
                  color: lightColorScheme.onPrimary,
                  size: 24,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Thái Nguyên',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: lightColorScheme.primary,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${stationsState.displayedStations.length} bến xe khả dụng',
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: lightColorScheme.onSurface.withOpacity(0.7),
                      ),
                    ),
                  ],
                ),
              ),
              Icon(
                _isProvinceExpanded ? Icons.expand_less : Icons.expand_more,
                color: lightColorScheme.primary,
                size: 28,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStationsListSection(PassengerStationsState stationsState) {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: lightColorScheme.primary, width: 1),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: lightColorScheme.primary,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    Icons.location_on,
                    color: lightColorScheme.onPrimary,
                    size: 20,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    'Các bến xe khách',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: lightColorScheme.onPrimaryContainer,
                    ),
                  ),
                ),
              ],
            ),
          ),
          ListView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
            itemCount: stationsState.displayedStations.length,
            itemBuilder: (context, index) {
              final station = stationsState.displayedStations[index];
              return _buildHighlightedStationCard(station, index);
            },
          ),
        ],
      ),
    );
  }

  Widget _buildContent(
    PassengerRoutesState routesState,
    PassengerStationsState stationsState,
  ) {
    // When enhanced search is expanded, show routes instead of stations
    if (_isFilterExpanded) {
      return _buildRoutesContent(routesState);
    }

    // Default behavior: show stations
    final isLoading = stationsState.isLoading;
    final hasData = stationsState.displayedStations.isNotEmpty;
    final hasError = stationsState.errorMessage != null;

    if (isLoading && !hasData) {
      return const Center(child: CircularProgressIndicator());
    }

    if (hasError && !hasData) {
      return _buildErrorView(stationsState.errorMessage!);
    }

    if (!hasData) {
      return _buildEmptyView();
    }

    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Stations Section
          _buildStationsSection(stationsState),
          const SizedBox(height: 16),

          // Loading indicator at bottom if refreshing
          if (isLoading && hasData) ...[
            const Padding(
              padding: EdgeInsets.all(16),
              child: Center(child: CircularProgressIndicator()),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildRoutesContent(PassengerRoutesState routesState) {
    final isLoading = routesState.isLoading;
    final hasData = routesState.displayedRoutes.isNotEmpty;
    final hasError = routesState.errorMessage != null;

    if (isLoading && !hasData) {
      return const Center(child: CircularProgressIndicator());
    }

    if (hasError && !hasData) {
      return _buildErrorView(routesState.errorMessage!);
    }

    if (!hasData) {
      return _buildEmptyRoutesView();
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
          _buildRoutesHeader(routesState),
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
              itemCount: routesState.displayedRoutes.length,
              itemBuilder: (context, index) {
                final route = routesState.displayedRoutes[index];
                return _buildRouteCard(route);
              },
            ),
          ),
        ],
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
              'Không thể tải danh sách tuyến xe khách',
              style: Theme.of(context).textTheme.titleMedium,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Text(
              'Vui lòng kiểm tra kết nối mạng và thử lại',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: () {
                ref
                    .read(passengerRoutesControllerProvider.notifier)
                    .loadPassengerRoutes();
              },
              child: const Text('Thử lại'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyView() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.location_city_outlined,
              size: 64,
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
            const SizedBox(height: 16),
            Text(
              _searchQuery.isNotEmpty
                  ? 'Không tìm thấy bến xe nào'
                  : 'Hiện tại chưa có thông tin bến xe',
              style: Theme.of(context).textTheme.titleMedium,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Text(
              _searchQuery.isNotEmpty
                  ? 'Thử tìm kiếm với từ khóa khác'
                  : 'Vui lòng thử lại sau',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyRoutesView() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.directions_bus_outlined,
              size: 64,
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
            const SizedBox(height: 16),
            Text(
              'Không tìm thấy tuyến xe nào',
              style: Theme.of(context).textTheme.titleMedium,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Text(
              'Thử thay đổi từ khóa tìm kiếm',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRoutesHeader(PassengerRoutesState routesState) {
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
              children: [
                Text(
                  'Các tuyến xe khách',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: lightColorScheme.primary,
                  ),
                ),
                Text(
                  '${routesState.displayedRoutes.length} tuyến tìm thấy',
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: lightColorScheme.onSurface.withValues(alpha: 0.7),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  String getProvincePrefix(String province) {
    const specialCities = ['Hà Nội', 'Hải Phòng', 'Hồ Chí Minh'];
    return specialCities.contains(province) ? 'Thành phố' : 'Tỉnh';
  }

  Widget _buildRouteCard(route) {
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
                      route.routeName ?? 'Tuyến xe khách',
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
                    route.departureStation ?? 'Điểm đi',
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
                    route.arrivalStation ?? 'Điểm đến',
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),

              // Distance and province
              if (route.province != null) ...[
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
                    '${getProvincePrefix(route.province)}: ${route.province}',
                    style: TextStyle(
                      color: lightColorScheme.onTertiaryContainer,
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHighlightedStationCard(Station station, int index) {
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: lightColorScheme.primary, width: 1),
      ),
      child: InkWell(
        onTap: () => _navigateToStationRoutes(station),
        borderRadius: BorderRadius.circular(12),
        child: Container(
          decoration: BoxDecoration(borderRadius: BorderRadius.circular(12)),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Station header with highlighting
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(6),
                      decoration: BoxDecoration(
                        color: lightColorScheme.primary,
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        Icons.location_on,
                        color: lightColorScheme.onPrimary,
                        size: 16,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        station.name,
                        style: Theme.of(context).textTheme.titleMedium
                            ?.copyWith(
                              fontWeight: FontWeight.bold,
                              color: lightColorScheme.primary,
                            ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),

                // Station details (without ID)
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(
                      Icons.place,
                      size: 16,
                      color: lightColorScheme.primary,
                    ),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        station.address,
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: lightColorScheme.onSurface,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),

                Row(
                  children: [
                    Icon(
                      Icons.route,
                      size: 16,
                      color: lightColorScheme.primary,
                    ),
                    const SizedBox(width: 6),
                    Text(
                      'Số tuyến: ${station.totalRoutes}',
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: lightColorScheme.onSurface,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _navigateToStationRoutes(Station station) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => StationRoutesPage(station: station),
      ),
    );
  }

  void _navigateToRouteDetails(route) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => RouteDetailsPage(route: route)),
    );
  }
}
