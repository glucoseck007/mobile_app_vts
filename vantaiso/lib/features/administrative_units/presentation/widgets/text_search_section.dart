import 'package:flutter/material.dart';

class TextSearchSection extends StatelessWidget {
  final TextEditingController oldProvinceController;
  final TextEditingController oldDistrictController;
  final TextEditingController oldWardController;
  final VoidCallback onSearch;
  final bool isSearching;

  const TextSearchSection({
    super.key,
    required this.oldProvinceController,
    required this.oldDistrictController,
    required this.oldWardController,
    required this.onSearch,
    required this.isSearching,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Tìm kiếm theo tên cũ',
              style: Theme.of(
                context,
              ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Text(
              'Nhập tên cũ của tỉnh/thành phố, quận/huyện hoặc phường/xã để tìm kiếm thông tin sáp nhập',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 16),

            // Old Province field
            _buildTextField(
              context,
              controller: oldProvinceController,
              label: 'Tên tỉnh/thành phố cũ',
              hint: 'Ví dụ: Hà Tây, Cao Bằng...',
              icon: Icons.location_city,
            ),
            const SizedBox(height: 16),

            // Old District field
            _buildTextField(
              context,
              controller: oldDistrictController,
              label: 'Tên quận/huyện cũ',
              hint: 'Ví dụ: Sơn Tây, Ba Vì...',
              icon: Icons.location_on,
            ),
            const SizedBox(height: 16),

            // Old Ward field
            _buildTextField(
              context,
              controller: oldWardController,
              label: 'Tên phường/xã cũ',
              hint: 'Ví dụ: Xuân Hòa, Minh Châu...',
              icon: Icons.home,
            ),
            const SizedBox(height: 24),

            // Search button
            SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                onPressed: isSearching ? null : onSearch,
                icon: isSearching
                    ? const SizedBox(
                        width: 16,
                        height: 16,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(Icons.search),
                label: Text(isSearching ? 'Đang tìm kiếm...' : 'Tìm kiếm'),
              ),
            ),

            const SizedBox(height: 16),

            // Clear button
            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                onPressed: isSearching ? null : _clearFields,
                icon: const Icon(Icons.clear),
                label: const Text('Xóa tất cả'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTextField(
    BuildContext context, {
    required TextEditingController controller,
    required String label,
    required String hint,
    required IconData icon,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: Theme.of(
            context,
          ).textTheme.labelMedium?.copyWith(fontWeight: FontWeight.w500),
        ),
        const SizedBox(height: 8),
        TextFormField(
          controller: controller,
          decoration: InputDecoration(
            hintText: hint,
            prefixIcon: Icon(icon),
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
          ),
          textInputAction: TextInputAction.next,
          onFieldSubmitted: (_) => onSearch,
        ),
      ],
    );
  }

  void _clearFields() {
    oldProvinceController.clear();
    oldDistrictController.clear();
    oldWardController.clear();
  }
}
