import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/administrative_units_provider.dart';
import '../../domain/entities/province.dart';
import '../../domain/entities/district.dart';
import '../../domain/entities/ward.dart';

class DropdownSearchSection extends ConsumerWidget {
  final AdministrativeUnitsState state;
  final VoidCallback onSearch;

  const DropdownSearchSection({
    super.key,
    required this.state,
    required this.onSearch,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Chọn đơn vị hành chính',
              style: Theme.of(
                context,
              ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Text(
              'Lựa chọn tỉnh/thành phố, quận/huyện và phường/xã để tìm kiếm',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 16),

            // Province dropdown
            _buildProvinceDropdown(context, ref),
            const SizedBox(height: 16),

            // District dropdown
            _buildDistrictDropdown(context, ref),
            const SizedBox(height: 16),

            // Ward dropdown
            _buildWardDropdown(context, ref),
            const SizedBox(height: 24),

            // Search button
            SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                onPressed: _canSearch() ? onSearch : null,
                icon: state.isSearching
                    ? const SizedBox(
                        width: 16,
                        height: 16,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(Icons.search),
                label: Text(
                  state.isSearching ? 'Đang tìm kiếm...' : 'Tìm kiếm',
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildProvinceDropdown(BuildContext context, WidgetRef ref) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Tỉnh/Thành phố',
          style: Theme.of(
            context,
          ).textTheme.labelMedium?.copyWith(fontWeight: FontWeight.w500),
        ),
        const SizedBox(height: 8),
        DropdownButtonFormField<Province>(
          initialValue: state.selectedProvince,
          decoration: InputDecoration(
            hintText: 'Chọn tỉnh/thành phố',
            prefixIcon: const Icon(Icons.location_city),
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
            suffixIcon: state.isLoadingProvinces
                ? const Padding(
                    padding: EdgeInsets.all(12),
                    child: SizedBox(
                      width: 16,
                      height: 16,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    ),
                  )
                : null,
          ),
          isExpanded: true,
          menuMaxHeight: 400,
          items: state.provinces.map((province) {
            return DropdownMenuItem<Province>(
              value: province,
              child: Text(
                province.name,
                overflow: TextOverflow.ellipsis,
                maxLines: 2,
              ),
            );
          }).toList(),
          onChanged: state.isLoadingProvinces
              ? null
              : (province) {
                  ref
                      .read(administrativeUnitsControllerProvider.notifier)
                      .setSelectedProvince(province);
                },
        ),
      ],
    );
  }

  Widget _buildDistrictDropdown(BuildContext context, WidgetRef ref) {
    // Note: The new API doesn't support districts
    // This dropdown is now disabled/hidden
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Quận/Huyện',
          style: Theme.of(
            context,
          ).textTheme.labelMedium?.copyWith(fontWeight: FontWeight.w500),
        ),
        const SizedBox(height: 8),
        DropdownButtonFormField<District>(
          initialValue: state.selectedDistrict,
          decoration: InputDecoration(
            hintText: 'Không khả dụng trong phiên bản hiện tại',
            prefixIcon: const Icon(Icons.location_on),
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
            enabled: false,
            helperText: 'API mới không hỗ trợ phân cấp quận/huyện',
            helperMaxLines: 2,
          ),
          isExpanded: true,
          menuMaxHeight: 400,
          items: state.districts.map((district) {
            return DropdownMenuItem<District>(
              value: district,
              child: Text(
                district.name,
                overflow: TextOverflow.ellipsis,
                maxLines: 2,
              ),
            );
          }).toList(),
          onChanged: null, // Disabled
        ),
      ],
    );
  }

  Widget _buildWardDropdown(BuildContext context, WidgetRef ref) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Phường/Xã/Thị trấn',
          style: Theme.of(
            context,
          ).textTheme.labelMedium?.copyWith(fontWeight: FontWeight.w500),
        ),
        const SizedBox(height: 8),
        DropdownButtonFormField<Ward>(
          initialValue: state.selectedWard,
          decoration: InputDecoration(
            hintText: state.selectedProvince == null
                ? 'Vui lòng chọn tỉnh/thành phố trước'
                : 'Chọn phường/xã/thị trấn',
            prefixIcon: const Icon(Icons.home),
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
            suffixIcon: state.isLoadingWards
                ? const Padding(
                    padding: EdgeInsets.all(12),
                    child: SizedBox(
                      width: 16,
                      height: 16,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    ),
                  )
                : null,
          ),
          isExpanded: true,
          menuMaxHeight: 400,
          items: state.wards.map((ward) {
            return DropdownMenuItem<Ward>(
              value: ward,
              child: Text(
                ward.name,
                overflow: TextOverflow.ellipsis,
                maxLines: 2,
              ),
            );
          }).toList(),
          onChanged: (state.selectedProvince == null || state.isLoadingWards)
              ? null
              : (ward) {
                  ref
                      .read(administrativeUnitsControllerProvider.notifier)
                      .setSelectedWard(ward);
                },
        ),
      ],
    );
  }

  bool _canSearch() {
    return !state.isSearching &&
        (state.selectedProvince != null ||
            state.selectedDistrict != null ||
            state.selectedWard != null);
  }
}
