import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/administrative_units_provider.dart';
import '../widgets/search_mode_tabs.dart';
import '../widgets/dropdown_search_section.dart';
import '../widgets/text_search_section.dart';
import '../widgets/search_results_section.dart';
import '../widgets/loading_overlay.dart';

class AdministrativeUnitsPage extends ConsumerStatefulWidget {
  const AdministrativeUnitsPage({super.key});

  @override
  ConsumerState<AdministrativeUnitsPage> createState() =>
      _AdministrativeUnitsPageState();
}

class _AdministrativeUnitsPageState
    extends ConsumerState<AdministrativeUnitsPage> {
  int _selectedTabIndex = 0;
  final TextEditingController _oldProvinceController = TextEditingController();
  final TextEditingController _oldDistrictController = TextEditingController();
  final TextEditingController _oldWardController = TextEditingController();

  @override
  void initState() {
    super.initState();
    // Load provinces when page initializes
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(administrativeUnitsControllerProvider.notifier).loadProvinces();
    });
  }

  @override
  void dispose() {
    _oldProvinceController.dispose();
    _oldDistrictController.dispose();
    _oldWardController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(administrativeUnitsControllerProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Tra cứu đơn vị hành chính'),
        centerTitle: true,
        elevation: 0,
        backgroundColor: Theme.of(context).colorScheme.surface,
        foregroundColor: Theme.of(context).colorScheme.onSurface,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _refreshData,
            tooltip: 'Làm mới dữ liệu',
          ),
        ],
      ),
      body: LoadingOverlay(
        isLoading: state.isLoadingProvinces && state.provinces.isEmpty,
        child: Column(
          children: [
            // Search mode tabs
            SearchModeTabs(
              selectedIndex: _selectedTabIndex,
              onTabChanged: _onTabChanged,
            ),

            // Content based on selected tab
            Expanded(
              child: _selectedTabIndex == 0
                  ? _buildDropdownSearchTab(state)
                  : _buildTextSearchTab(state),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDropdownSearchTab(AdministrativeUnitsState state) {
    return Column(
      children: [
        // Dropdown search section
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                DropdownSearchSection(
                  state: state,
                  onSearch: _performDropdownSearch,
                ),
                const SizedBox(height: 24),
                // Results section
                SearchResultsSection(
                  searchResults: state.searchResults,
                  isSearching: state.isSearching,
                  hasError: state.hasError,
                  errorMessage: state.errorMessage,
                  onClearResults: _clearResults,
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildTextSearchTab(AdministrativeUnitsState state) {
    return Column(
      children: [
        // Text search section
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                TextSearchSection(
                  oldProvinceController: _oldProvinceController,
                  oldDistrictController: _oldDistrictController,
                  oldWardController: _oldWardController,
                  onSearch: _performTextSearch,
                  isSearching: state.isSearching,
                ),
                const SizedBox(height: 24),
                // Results section
                SearchResultsSection(
                  searchResults: state.searchResults,
                  isSearching: state.isSearching,
                  hasError: state.hasError,
                  errorMessage: state.errorMessage,
                  onClearResults: _clearResults,
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  void _onTabChanged(int index) {
    setState(() {
      _selectedTabIndex = index;
    });

    // Clear results when switching tabs
    ref
        .read(administrativeUnitsControllerProvider.notifier)
        .clearSearchResults();
    ref.read(administrativeUnitsControllerProvider.notifier).clearSelections();

    // Clear text controllers when switching to dropdown tab
    if (index == 0) {
      _oldProvinceController.clear();
      _oldDistrictController.clear();
      _oldWardController.clear();
    }
  }

  void _performDropdownSearch() {
    final state = ref.read(administrativeUnitsControllerProvider);
    final controller = ref.read(administrativeUnitsControllerProvider.notifier);

    // Perform search with current selections
    controller.searchByOldInfo(
      oldProvince: state.selectedProvince?.name,
      oldDistrict: state.selectedDistrict?.name,
      oldWard: state.selectedWard?.name,
    );
  }

  void _performTextSearch() {
    final controller = ref.read(administrativeUnitsControllerProvider.notifier);

    // Get text from controllers
    final oldProvince = _oldProvinceController.text.trim();
    final oldDistrict = _oldDistrictController.text.trim();
    final oldWard = _oldWardController.text.trim();

    // Validate that at least one field is filled
    if (oldProvince.isEmpty && oldDistrict.isEmpty && oldWard.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Vui lòng nhập ít nhất một thông tin để tìm kiếm'),
          backgroundColor: Colors.orange,
        ),
      );
      return;
    }

    // Perform search
    controller.searchByOldInfo(
      oldProvince: oldProvince.isNotEmpty ? oldProvince : null,
      oldDistrict: oldDistrict.isNotEmpty ? oldDistrict : null,
      oldWard: oldWard.isNotEmpty ? oldWard : null,
    );
  }

  void _clearResults() {
    ref
        .read(administrativeUnitsControllerProvider.notifier)
        .clearSearchResults();
  }

  void _refreshData() {
    final controller = ref.read(administrativeUnitsControllerProvider.notifier);
    controller.clearSelections();
    controller.clearSearchResults();
    controller.loadProvinces();

    // Clear text controllers
    _oldProvinceController.clear();
    _oldDistrictController.clear();
    _oldWardController.clear();

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Đã làm mới dữ liệu'),
        duration: Duration(seconds: 2),
      ),
    );
  }
}
