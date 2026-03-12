import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/domain/entities/registration_center.dart';
import '../../core/providers/shared_registration_centers_provider.dart';
import '../../features/registration_centers/presentation/providers/registration_centers_provider.dart';

class RegistrationCenterDropdown extends ConsumerStatefulWidget {
  final RegistrationCenter? selectedCenter;
  final ValueChanged<RegistrationCenter?> onChanged;
  final String? hintText;
  final String? errorText;

  const RegistrationCenterDropdown({
    super.key,
    this.selectedCenter,
    required this.onChanged,
    this.hintText,
    this.errorText,
  });

  @override
  ConsumerState<RegistrationCenterDropdown> createState() =>
      _RegistrationCenterDropdownState();
}

class _RegistrationCenterDropdownState
    extends ConsumerState<RegistrationCenterDropdown> {
  @override
  void initState() {
    super.initState();
    // Load registration centers when widget is first created
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(registrationCentersProvider.notifier).loadRegistrationCenters();
    });
  }

  @override
  Widget build(BuildContext context) {
    final registrationCentersAsync = ref.watch(
      sharedRegistrationCentersProvider,
    );

    return registrationCentersAsync.when(
      data: (centers) => DropdownButtonFormField<RegistrationCenter>(
        initialValue: widget.selectedCenter,
        onChanged: widget.onChanged,
        decoration: InputDecoration(
          labelText: 'Trung tâm đăng kiểm *',
          hintText: widget.hintText ?? 'Chọn trung tâm đăng kiểm',
          errorText: widget.errorText,
          border: const OutlineInputBorder(
            borderRadius: BorderRadius.all(Radius.circular(20)),
          ),
        ),
        selectedItemBuilder: (BuildContext context) {
          return centers.map<Widget>((RegistrationCenter center) {
            return Container(
              alignment: Alignment.centerLeft,
              child: Text(
                center.name,
                style: Theme.of(context).textTheme.bodyMedium,
                overflow: TextOverflow.ellipsis,
                maxLines: 1,
              ),
            );
          }).toList();
        },
        items: centers.map((RegistrationCenter center) {
          return DropdownMenuItem<RegistrationCenter>(
            value: center,
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 4.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    center.name,
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      fontWeight: FontWeight.w500,
                    ),
                    overflow: TextOverflow.ellipsis,
                    maxLines: 1,
                  ),
                  if (center.address.isNotEmpty) ...[
                    const SizedBox(height: 2),
                    Text(
                      center.address,
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: Theme.of(context).colorScheme.onSurfaceVariant,
                      ),
                      overflow: TextOverflow.ellipsis,
                      maxLines: 1,
                    ),
                  ],
                ],
              ),
            ),
          );
        }).toList(),
        validator: (value) {
          if (value == null) {
            return 'Vui lòng chọn trung tâm đăng kiểm';
          }
          return null;
        },
        isExpanded: true,
        menuMaxHeight: 200,
      ),
      loading: () => DropdownButtonFormField<RegistrationCenter>(
        initialValue: null,
        onChanged: null,
        decoration: InputDecoration(
          labelText: 'Trung tâm đăng kiểm *',
          hintText: 'Đang tải danh sách...',
          errorText: widget.errorText,
          border: const OutlineInputBorder(
            borderRadius: BorderRadius.all(Radius.circular(20)),
          ),
        ),
        items: const [],
      ),
      error: (error, stack) => DropdownButtonFormField<RegistrationCenter>(
        initialValue: null,
        onChanged: null,
        decoration: InputDecoration(
          labelText: 'Trung tâm đăng kiểm *',
          hintText: 'Lỗi khi tải danh sách',
          errorText: widget.errorText ?? 'Không thể tải danh sách trung tâm',
          border: const OutlineInputBorder(
            borderRadius: BorderRadius.all(Radius.circular(20)),
          ),
        ),
        items: const [],
      ),
    );
  }
}
