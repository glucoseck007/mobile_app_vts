import 'package:flutter/material.dart';
import '../../domain/entities/search_result.dart';

class SearchResultsSection extends StatelessWidget {
  final List<SearchResult> searchResults;
  final bool isSearching;
  final bool hasError;
  final String? errorMessage;
  final VoidCallback onClearResults;

  const SearchResultsSection({
    super.key,
    required this.searchResults,
    required this.isSearching,
    required this.hasError,
    this.errorMessage,
    required this.onClearResults,
  });

  @override
  Widget build(BuildContext context) {
    if (isSearching) {
      return _buildLoadingState(context);
    }

    if (hasError) {
      return _buildErrorState(context);
    }

    if (searchResults.isEmpty) {
      return const SizedBox.shrink();
    }

    return _buildResultsList(context);
  }

  Widget _buildLoadingState(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            const CircularProgressIndicator(),
            const SizedBox(height: 16),
            Text(
              'Đang tìm kiếm...',
              style: Theme.of(context).textTheme.bodyMedium,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildErrorState(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Icon(
              Icons.error_outline,
              size: 48,
              color: Theme.of(context).colorScheme.error,
            ),
            const SizedBox(height: 16),
            Text(
              'Có lỗi xảy ra',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                color: Theme.of(context).colorScheme.error,
                fontWeight: FontWeight.bold,
              ),
            ),
            if (errorMessage != null) ...[
              const SizedBox(height: 8),
              Text(
                errorMessage!,
                style: Theme.of(context).textTheme.bodyMedium,
                textAlign: TextAlign.center,
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildResultsList(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Kết quả tìm kiếm (${searchResults.length})',
              style: Theme.of(
                context,
              ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
            ),
            TextButton.icon(
              onPressed: onClearResults,
              icon: const Icon(Icons.clear),
              label: const Text('Xóa'),
            ),
          ],
        ),
        const SizedBox(height: 16),

        if (searchResults.isEmpty)
          _buildNoResultsState(context)
        else
          ..._buildResultCards(context),
      ],
    );
  }

  Widget _buildNoResultsState(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            Icon(
              Icons.search_off,
              size: 48,
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
            const SizedBox(height: 16),
            Text(
              'Không tìm thấy kết quả',
              style: Theme.of(
                context,
              ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Text(
              'Vui lòng thử lại với thông tin khác',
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

  List<Widget> _buildResultCards(BuildContext context) {
    return searchResults.map((result) {
      return Padding(
        padding: const EdgeInsets.only(bottom: 12),
        child: Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Old information section
                _buildInfoSection(
                  context,
                  title: 'Thông tin cũ',
                  icon: Icons.history,
                  province: result.oldProvince,
                  district: result.oldDistrict,
                  ward: result.oldWard,
                  isOld: true,
                ),

                // Arrow divider
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  child: Row(
                    children: [
                      const Expanded(child: Divider()),
                      Container(
                        margin: const EdgeInsets.symmetric(horizontal: 12),
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: Theme.of(context).colorScheme.primaryContainer,
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          Icons.arrow_downward,
                          size: 16,
                          color: Theme.of(
                            context,
                          ).colorScheme.onPrimaryContainer,
                        ),
                      ),
                      const Expanded(child: Divider()),
                    ],
                  ),
                ),

                // New information section
                _buildInfoSection(
                  context,
                  title: 'Thông tin mới',
                  icon: Icons.update,
                  province: result.newProvince,
                  district: result.newDistrict,
                  ward: result.newWard,
                  isOld: false,
                ),
              ],
            ),
          ),
        ),
      );
    }).toList();
  }

  Widget _buildInfoSection(
    BuildContext context, {
    required String title,
    required IconData icon,
    String? province,
    String? district,
    String? ward,
    required bool isOld,
  }) {
    final color = isOld
        ? Theme.of(context).colorScheme.outline
        : Theme.of(context).colorScheme.primary;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(icon, size: 16, color: color),
            const SizedBox(width: 8),
            Text(
              title,
              style: Theme.of(context).textTheme.labelMedium?.copyWith(
                color: color,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),

        if (province != null) _buildInfoRow(context, 'Tỉnh/TP:', province),
        if (district != null) _buildInfoRow(context, 'Quận/Huyện:', district),
        if (ward != null) _buildInfoRow(context, 'Phường/Xã:', ward),

        if (province == null && district == null && ward == null)
          Text(
            'Không có thông tin',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: Theme.of(context).colorScheme.onSurfaceVariant,
              fontStyle: FontStyle.italic,
            ),
          ),
      ],
    );
  }

  Widget _buildInfoRow(BuildContext context, String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 100,
            child: Text(
              label,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: Theme.of(
                context,
              ).textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w500),
            ),
          ),
        ],
      ),
    );
  }
}
