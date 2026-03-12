import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../domain/entities/registration_center.dart';
import '../../domain/entities/province.dart';
import '../providers/registration_centers_provider.dart';
import '../../../registration_plans/presentation/pages/create_registration_plan_page.dart';

class RegistrationCentersPage extends ConsumerStatefulWidget {
  const RegistrationCentersPage({super.key});

  @override
  ConsumerState<RegistrationCentersPage> createState() =>
      _RegistrationCentersPageState();
}

class _RegistrationCentersPageState
    extends ConsumerState<RegistrationCentersPage> {
  String? _selectedProvince;
  final TextEditingController _searchController = TextEditingController();
  final TextEditingController _provinceSearchController =
      TextEditingController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(registrationCentersProvider.notifier).loadProvinces();
    });
    _provinceSearchController.addListener(_filterProvinces);
  }

  @override
  void dispose() {
    _searchController.dispose();
    _provinceSearchController.removeListener(_filterProvinces);
    _provinceSearchController.dispose();
    super.dispose();
  }

  void _filterProvinces() {
    setState(() {
      // This will trigger a rebuild with filtered provinces
    });
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(registrationCentersProvider);

    // If a province is selected, show centers for that province
    if (_selectedProvince != null) {
      return _buildCentersForProvince(state);
    }

    // Otherwise, show list of provinces
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Trung tâm đăng kiểm',
          style: TextStyle(fontWeight: FontWeight.normal),
        ),
        centerTitle: true,
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      body: state.isLoadingProvinces
          ? const Center(child: CircularProgressIndicator())
          : state.provinces.isEmpty
          ? _buildEmptyView()
          : Column(
              children: [
                _buildProvinceSearchField(),
                Expanded(child: _buildProvincesList(state.provinces)),
              ],
            ),
    );
  }

  Widget _buildProvinceSearchField() {
    return Container(
      padding: const EdgeInsets.all(16.0),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.1),
            spreadRadius: 1,
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: TextField(
        controller: _provinceSearchController,
        decoration: InputDecoration(
          hintText: 'Tìm kiếm tỉnh thành...',
          prefixIcon: Icon(
            Icons.search,
            color: Theme.of(context).colorScheme.primary,
          ),
          suffixIcon: _provinceSearchController.text.isNotEmpty
              ? IconButton(
                  icon: Icon(
                    Icons.clear,
                    color: Theme.of(context).colorScheme.primary,
                  ),
                  onPressed: () {
                    _provinceSearchController.clear();
                  },
                )
              : null,
          filled: true,
          fillColor: Theme.of(context).colorScheme.surface,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide(
              color: Theme.of(context).colorScheme.outline,
            ),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide(
              color: Theme.of(context).colorScheme.outline,
            ),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide(
              color: Theme.of(context).colorScheme.primary,
              width: 2,
            ),
          ),
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 16,
            vertical: 12,
          ),
        ),
      ),
    );
  }

  Widget _buildProvincesList(List<Province> provinces) {
    // Filter provinces based on search query
    final searchQuery = _provinceSearchController.text.toLowerCase().trim();
    List<Province> filteredProvinces = provinces;

    if (searchQuery.isNotEmpty) {
      filteredProvinces = provinces.where((province) {
        return province.name.toLowerCase().contains(searchQuery);
      }).toList();
    }

    // Sort provinces with Thái Nguyên and Hà Nội at the top
    final sortedProvinces = List<Province>.from(filteredProvinces);
    sortedProvinces.sort((a, b) {
      if (a.name == 'Thái Nguyên') return -1;
      if (b.name == 'Thái Nguyên') return 1;
      if (a.name == 'Hà Nội') return -1;
      if (b.name == 'Hà Nội') return 1;
      return a.name.compareTo(b.name);
    });

    // If no results after filtering
    if (sortedProvinces.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.search_off, size: 64, color: Colors.grey[400]),
              const SizedBox(height: 16),
              Text(
                'Không tìm thấy tỉnh thành',
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  color: Colors.grey[600],
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Thử tìm kiếm với từ khóa khác',
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: Colors.grey[600],
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: () async {
        await ref.read(registrationCentersProvider.notifier).loadProvinces();
      },
      child: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: sortedProvinces.length,
        itemBuilder: (context, index) {
          final province = sortedProvinces[index];
          final isHighlighted =
              province.name == 'Thái Nguyên' || province.name == 'Hà Nội';

          return Card(
            margin: const EdgeInsets.only(bottom: 12),
            elevation: isHighlighted ? 3 : 1,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
              side: BorderSide(
                color: isHighlighted
                    ? Theme.of(context).colorScheme.primary.withOpacity(0.3)
                    : Colors.transparent,
                width: isHighlighted ? 2 : 0,
              ),
            ),
            child: InkWell(
              borderRadius: BorderRadius.circular(12),
              onTap: () {
                setState(() {
                  _selectedProvince = province.name;
                });
                // Load centers for this province
                ref
                    .read(registrationCentersProvider.notifier)
                    .filterByProvince(province.name);
              },
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: isHighlighted
                            ? Theme.of(
                                context,
                              ).colorScheme.primary.withOpacity(0.1)
                            : Theme.of(context).colorScheme.surfaceContainerHighest,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Icon(
                        Icons.location_city,
                        color: isHighlighted
                            ? Theme.of(context).colorScheme.primary
                            : Theme.of(context).colorScheme.onSurfaceVariant,
                        size: 28,
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            province.name,
                            style: Theme.of(context).textTheme.titleMedium
                                ?.copyWith(
                                  fontWeight: isHighlighted
                                      ? FontWeight.bold
                                      : FontWeight.w600,
                                  color: isHighlighted
                                      ? Theme.of(context).colorScheme.primary
                                      : null,
                                ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'Xem danh sách trung tâm đăng kiểm',
                            style: Theme.of(context).textTheme.bodyMedium
                                ?.copyWith(
                                  color: Theme.of(
                                    context,
                                  ).colorScheme.onSurfaceVariant,
                                ),
                          ),
                        ],
                      ),
                    ),
                    Icon(
                      Icons.chevron_right,
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildCentersForProvince(RegistrationCentersState state) {
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () {
            setState(() {
              _selectedProvince = null;
              _searchController.clear();
            });
            ref.read(registrationCentersProvider.notifier).clearFilter();
          },
        ),
        title: Text(
          _selectedProvince ?? 'Trung tâm đăng kiểm',
          style: const TextStyle(fontWeight: FontWeight.normal),
        ),
        centerTitle: true,
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      body: Column(
        children: [
          _buildSearchField(),
          Expanded(
            child: state.isLoading
                ? const Center(child: CircularProgressIndicator())
                : state.hasError
                ? _buildErrorView(state.errorMessage)
                : state.centers.isEmpty
                ? _buildEmptyView()
                : _buildCentersList(state.centers),
          ),
        ],
      ),
    );
  }

  Widget _buildSearchField() {
    return Container(
      padding: const EdgeInsets.all(16.0),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.1),
            spreadRadius: 1,
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: TextField(
        controller: _searchController,
        decoration: InputDecoration(
          hintText: 'Tìm kiếm trung tâm đăng kiểm...',
          prefixIcon: Icon(
            Icons.search,
            color: Theme.of(context).colorScheme.primary,
          ),
          suffixIcon: _searchController.text.isNotEmpty
              ? IconButton(
                  icon: Icon(
                    Icons.clear,
                    color: Theme.of(context).colorScheme.primary,
                  ),
                  onPressed: () {
                    _searchController.clear();
                    // Search with empty query (show all centers for province)
                    ref
                        .read(registrationCentersProvider.notifier)
                        .searchCenters(query: '', province: _selectedProvince);
                  },
                )
              : null,
          filled: true,
          fillColor: Theme.of(context).colorScheme.surface,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide(
              color: Theme.of(context).colorScheme.outline,
            ),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide(
              color: Theme.of(context).colorScheme.outline,
            ),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide(
              color: Theme.of(context).colorScheme.primary,
              width: 2,
            ),
          ),
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 16,
            vertical: 12,
          ),
        ),
        onChanged: (value) {
          // Debounce search
          Future.delayed(const Duration(milliseconds: 500), () {
            if (value == _searchController.text) {
              ref
                  .read(registrationCentersProvider.notifier)
                  .searchCenters(query: value, province: _selectedProvince);
            }
          });
        },
        onSubmitted: (value) {
          ref
              .read(registrationCentersProvider.notifier)
              .searchCenters(query: value, province: _selectedProvince);
        },
      ),
    );
  }

  Widget _buildCentersList(List<RegistrationCenter> centers) {
    return RefreshIndicator(
      onRefresh: () async {
        await ref
            .read(registrationCentersProvider.notifier)
            .filterByProvince(_selectedProvince);
      },
      child: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: centers.length,
        itemBuilder: (context, index) {
          final center = centers[index];
          return _buildCenterCard(center, index);
        },
      ),
    );
  }

  Widget _buildCenterCard(RegistrationCenter center, int index) {
    // Alternating card styling: different background colors for even/odd indices
    final isEven = index % 2 == 0;

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      elevation: 1,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(
          color: isEven
              ? Theme.of(context).colorScheme.primary.withOpacity(0.2)
              : Theme.of(context).colorScheme.secondary.withOpacity(0.2),
          width: 1,
        ),
      ),
      child: InkWell(
        onTap: () {
          // Navigate to create registration plan page
          Navigator.of(context).push(
            MaterialPageRoute(
              builder: (context) => CreateRegistrationPlanPage(center: center),
            ),
          );
        },
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: isEven
                      ? Theme.of(context).colorScheme.primary.withOpacity(0.1)
                      : Theme.of(
                          context,
                        ).colorScheme.secondary.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(
                  Icons.location_city,
                  color: isEven
                      ? Theme.of(context).colorScheme.primary
                      : Theme.of(context).colorScheme.secondary,
                  size: 28,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      center.name,
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    if (center.address.isNotEmpty) ...[
                      const SizedBox(height: 4),
                      Text(
                        center.address,
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: Theme.of(context).colorScheme.onSurfaceVariant,
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ],
                ),
              ),
              Icon(
                Icons.chevron_right,
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildErrorView(String? errorMessage) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.error_outline, size: 64, color: Colors.grey[400]),
            const SizedBox(height: 16),
            Text(
              'Đã xảy ra lỗi',
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                color: Colors.grey[600],
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              errorMessage ?? 'Không thể tải danh sách trung tâm đăng kiểm',
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: Colors.grey[600],
                fontWeight: FontWeight.w500,
              ),
            ),
            const SizedBox(height: 24),
            ElevatedButton.icon(
              onPressed: () {
                if (_selectedProvince != null) {
                  ref
                      .read(registrationCentersProvider.notifier)
                      .filterByProvince(_selectedProvince);
                } else {
                  ref
                      .read(registrationCentersProvider.notifier)
                      .loadProvinces();
                }
              },
              icon: const Icon(Icons.refresh),
              label: const Text('Thử lại'),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.blue,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(
                  horizontal: 24,
                  vertical: 12,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyView() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.location_off_outlined,
              size: 64,
              color: Colors.grey[400],
            ),
            const SizedBox(height: 16),
            Text(
              _selectedProvince != null
                  ? 'Không có trung tâm đăng kiểm'
                  : 'Không có tỉnh thành',
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                color: Colors.grey[600],
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              _selectedProvince != null
                  ? 'Hiện tại chưa có trung tâm đăng kiểm nào tại $_selectedProvince'
                  : 'Hiện tại chưa có dữ liệu tỉnh thành',
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: Colors.grey[600],
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
