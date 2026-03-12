import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:marquee/marquee.dart';
import 'dart:async';
import '../../../../core/domain/entities/registration_center.dart' as core;
import '../../domain/entities/registration_center.dart' as feature;
import '../../domain/entities/province.dart';
import '../providers/advanced_registration_centers_provider.dart';

class AdvancedRegistrationCenterSelector extends ConsumerStatefulWidget {
  final core.RegistrationCenter? selectedCenter;
  final ValueChanged<core.RegistrationCenter?> onChanged;
  final String? errorText;

  const AdvancedRegistrationCenterSelector({
    super.key,
    this.selectedCenter,
    required this.onChanged,
    this.errorText,
  });

  @override
  ConsumerState<AdvancedRegistrationCenterSelector> createState() =>
      _AdvancedRegistrationCenterSelectorState();
}

class _AdvancedRegistrationCenterSelectorState
    extends ConsumerState<AdvancedRegistrationCenterSelector> {
  final TextEditingController _provinceSearchController =
      TextEditingController();
  final TextEditingController _centerSearchController = TextEditingController();

  Province? _selectedProvince;
  Timer? _debounceTimer;
  bool _isProvinceDropdownOpen = false;
  bool _isCenterDropdownOpen = false;

  final FocusNode _provinceSearchFocusNode = FocusNode();
  final FocusNode _centerSearchFocusNode = FocusNode();

  // Overlay entries and layer links for dropdown positioning
  OverlayEntry? _provinceOverlayEntry;
  OverlayEntry? _centerOverlayEntry;
  final LayerLink _provinceLayerLink = LayerLink();
  final LayerLink _centerLayerLink = LayerLink();

  @override
  void initState() {
    super.initState();

    // Initialize with selectedCenter if provided
    if (widget.selectedCenter != null) {
      _centerSearchController.text = widget.selectedCenter!.name;

      // Set province if available
      if (widget.selectedCenter!.province != null) {
        _provinceSearchController.text = widget.selectedCenter!.province!;
        _selectedProvince = Province(name: widget.selectedCenter!.province!);
      }
    }

    // Load initial data
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(advancedRegistrationCenterProvider.notifier).loadProvinces();

      // Load centers for province if we have selectedCenter with province
      if (widget.selectedCenter?.province != null) {
        ref
            .read(advancedRegistrationCenterProvider.notifier)
            .searchRegistrationCenters(
              province: widget.selectedCenter!.province!,
            );
      }
    });

    // Setup search listeners with debouncing
    _provinceSearchController.addListener(_onProvinceSearchChanged);
    _centerSearchController.addListener(_onCenterSearchChanged);

    // Setup focus listeners
    _provinceSearchFocusNode.addListener(() {
      if (_provinceSearchFocusNode.hasFocus && !_isProvinceDropdownOpen) {
        _showProvinceDropdown();
      } else if (!_provinceSearchFocusNode.hasFocus &&
          _isProvinceDropdownOpen) {
        // Close dropdown when focus is lost
        Future.delayed(const Duration(milliseconds: 100), () {
          if (!_provinceSearchFocusNode.hasFocus) {
            _hideProvinceDropdown();
          }
        });
      }
    });

    _centerSearchFocusNode.addListener(() {
      if (_centerSearchFocusNode.hasFocus && !_isCenterDropdownOpen) {
        _showCenterDropdown();
      } else if (!_centerSearchFocusNode.hasFocus && _isCenterDropdownOpen) {
        // Close dropdown when focus is lost
        Future.delayed(const Duration(milliseconds: 100), () {
          if (!_centerSearchFocusNode.hasFocus) {
            _hideCenterDropdown();
          }
        });
      }
    });
  }

  @override
  void dispose() {
    _debounceTimer?.cancel();
    _hideProvinceDropdown();
    _hideCenterDropdown();
    _provinceSearchController.removeListener(_onProvinceSearchChanged);
    _centerSearchController.removeListener(_onCenterSearchChanged);
    _provinceSearchController.dispose();
    _centerSearchController.dispose();
    _provinceSearchFocusNode.dispose();
    _centerSearchFocusNode.dispose();
    super.dispose();
  }

  void _onProvinceSearchChanged() {
    final query = _provinceSearchController.text.trim();

    _debounceTimer?.cancel();
    _debounceTimer = Timer(const Duration(milliseconds: 300), () {
      if (query.isNotEmpty) {
        // Try API search first
        ref
            .read(advancedRegistrationCenterProvider.notifier)
            .searchProvinces(query);
      } else {
        ref.read(advancedRegistrationCenterProvider.notifier).loadProvinces();
      }

      // Update overlay if it's open
      if (_isProvinceDropdownOpen) {
        _updateProvinceOverlay();
      }
    });
  }

  void _updateProvinceOverlay() {
    if (_provinceOverlayEntry != null) {
      _provinceOverlayEntry!.markNeedsBuild();
    }
  }

  void _updateCenterOverlay() {
    if (_centerOverlayEntry != null) {
      _centerOverlayEntry!.markNeedsBuild();
    }
  }

  void _onCenterSearchChanged() {
    final query = _centerSearchController.text.trim();

    _debounceTimer?.cancel();
    _debounceTimer = Timer(const Duration(milliseconds: 300), () {
      if (query.isNotEmpty && _selectedProvince != null) {
        ref
            .read(advancedRegistrationCenterProvider.notifier)
            .searchRegistrationCenters(
              query: query,
              province: _selectedProvince?.name,
            );
      } else if (query.isEmpty && _selectedProvince != null) {
        // Load centers for selected province
        ref
            .read(advancedRegistrationCenterProvider.notifier)
            .searchRegistrationCenters(province: _selectedProvince!.name);
      }

      // Update overlay if it's open
      if (_isCenterDropdownOpen) {
        _updateCenterOverlay();
      }
    });
  }

  void _selectProvince(Province province) {
    setState(() {
      _selectedProvince = province;
      _provinceSearchController.text = province.name;

      // Clear center selection when province changes
      widget.onChanged(null);
      _centerSearchController.clear();
    });

    // Load centers for selected province
    ref
        .read(advancedRegistrationCenterProvider.notifier)
        .searchRegistrationCenters(province: province.name);

    // Close dropdown
    _hideProvinceDropdown();
  }

  void _showProvinceDropdown() {
    if (_isProvinceDropdownOpen) return;

    setState(() {
      _isProvinceDropdownOpen = true;
    });

    _provinceOverlayEntry = _createProvinceOverlayEntry();
    Overlay.of(context).insert(_provinceOverlayEntry!);
  }

  void _hideProvinceDropdown() {
    if (!_isProvinceDropdownOpen) return;

    setState(() {
      _isProvinceDropdownOpen = false;
    });

    _provinceOverlayEntry?.remove();
    _provinceOverlayEntry = null;
    _provinceSearchFocusNode.unfocus();
  }

  void _toggleProvinceDropdown() {
    if (_isProvinceDropdownOpen) {
      _hideProvinceDropdown();
    } else {
      _showProvinceDropdown();
    }
  }

  OverlayEntry _createProvinceOverlayEntry() {
    return OverlayEntry(
      builder: (context) {
        final state = ref.watch(advancedRegistrationCenterProvider);
        return Positioned(
          width: MediaQuery.of(context).size.width - 72, // Account for padding
          child: CompositedTransformFollower(
            link: _provinceLayerLink,
            showWhenUnlinked: false,
            offset: const Offset(0.0, 56.0), // Position below the text field
            child: Material(
              elevation: 8.0,
              borderRadius: BorderRadius.circular(8.0),
              child: Container(
                constraints: const BoxConstraints(maxHeight: 200),
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.surface,
                  borderRadius: BorderRadius.circular(8.0),
                  border: Border.all(
                    color: Theme.of(context).colorScheme.outline,
                  ),
                ),
                child: state.filteredProvinces.isEmpty
                    ? const Padding(
                        padding: EdgeInsets.all(16.0),
                        child: Text('Không tìm thấy tỉnh/thành phố'),
                      )
                    : ListView.builder(
                        shrinkWrap: true,
                        padding: EdgeInsets.zero,
                        itemCount: state.filteredProvinces.length,
                        itemBuilder: (context, index) {
                          final province = state.filteredProvinces[index];
                          return InkWell(
                            onTap: () => _selectProvince(province),
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 16.0,
                                vertical: 10.0,
                              ),
                              decoration: BoxDecoration(
                                border:
                                    index < state.filteredProvinces.length - 1
                                    ? Border(
                                        bottom: BorderSide(
                                          color: Theme.of(context)
                                              .colorScheme
                                              .outline
                                              .withOpacity(0.2),
                                          width: 0.5,
                                        ),
                                      )
                                    : null,
                              ),
                              child: Text(
                                province.name,
                                style: Theme.of(context).textTheme.bodyMedium,
                              ),
                            ),
                          );
                        },
                      ),
              ),
            ),
          ),
        );
      },
    );
  }

  void _selectCenter(feature.RegistrationCenter center) {
    setState(() {
      _centerSearchController.text = center.name;
    });

    // Convert to core RegistrationCenter entity
    final coreCenter = _convertToCoreEntity(center);
    widget.onChanged(coreCenter);

    // Close dropdown
    _hideCenterDropdown();
  }

  void _showCenterDropdown() {
    if (_isCenterDropdownOpen) return;

    setState(() {
      _isCenterDropdownOpen = true;
    });

    _centerOverlayEntry = _createCenterOverlayEntry();
    Overlay.of(context).insert(_centerOverlayEntry!);
  }

  void _hideCenterDropdown() {
    if (!_isCenterDropdownOpen) return;

    setState(() {
      _isCenterDropdownOpen = false;
    });

    _centerOverlayEntry?.remove();
    _centerOverlayEntry = null;
    _centerSearchFocusNode.unfocus();
  }

  OverlayEntry _createCenterOverlayEntry() {
    return OverlayEntry(
      builder: (context) {
        final state = ref.watch(advancedRegistrationCenterProvider);
        return Positioned(
          width: MediaQuery.of(context).size.width - 72, // Account for padding
          child: CompositedTransformFollower(
            link: _centerLayerLink,
            showWhenUnlinked: false,
            offset: const Offset(0.0, 56.0), // Position below the text field
            child: Material(
              elevation: 8.0,
              borderRadius: BorderRadius.circular(8.0),
              child: Container(
                constraints: const BoxConstraints(maxHeight: 200),
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.surface,
                  borderRadius: BorderRadius.circular(8.0),
                  border: Border.all(
                    color: Theme.of(context).colorScheme.outline,
                  ),
                ),
                child: state.filteredCenters.isEmpty
                    ? const Padding(
                        padding: EdgeInsets.all(16.0),
                        child: Text('Không tìm thấy trung tâm đăng kiểm'),
                      )
                    : ListView.builder(
                        shrinkWrap: true,
                        padding: EdgeInsets.zero,
                        itemCount: state.filteredCenters.length,
                        itemBuilder: (context, index) {
                          final center = state.filteredCenters[index];
                          return InkWell(
                            onTap: () => _selectCenter(center),
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 16.0,
                                vertical: 10.0,
                              ),
                              decoration: BoxDecoration(
                                border: index < state.filteredCenters.length - 1
                                    ? Border(
                                        bottom: BorderSide(
                                          color: Theme.of(context)
                                              .colorScheme
                                              .outline
                                              .withOpacity(0.2),
                                          width: 0.5,
                                        ),
                                      )
                                    : null,
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Text(
                                    center.name,
                                    style: Theme.of(
                                      context,
                                    ).textTheme.bodyMedium,
                                  ),
                                  if (center.address.isNotEmpty) ...[
                                    const SizedBox(height: 2),
                                    Text(
                                      center.address,
                                      style: Theme.of(context)
                                          .textTheme
                                          .bodySmall
                                          ?.copyWith(
                                            color: Theme.of(
                                              context,
                                            ).colorScheme.onSurfaceVariant,
                                          ),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ],
                                ],
                              ),
                            ),
                          );
                        },
                      ),
              ),
            ),
          ),
        );
      },
    );
  }

  // Convert features RegistrationCenter to core RegistrationCenter
  core.RegistrationCenter _convertToCoreEntity(
    feature.RegistrationCenter featureCenter,
  ) {
    return core.RegistrationCenter(
      id: featureCenter.id,
      name: featureCenter.name,
      address: featureCenter.address,
      phone: featureCenter.phone,
      email: featureCenter.email,
      province: featureCenter.province,
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(advancedRegistrationCenterProvider);

    // Listen for state changes to update overlays
    ref.listen<AdvancedRegistrationCenterState>(
      advancedRegistrationCenterProvider,
      (previous, next) {
        // Update overlays when search results change
        if (previous?.filteredProvinces != next.filteredProvinces &&
            _isProvinceDropdownOpen) {
          _updateProvinceOverlay();
        }
        if (previous?.filteredCenters != next.filteredCenters &&
            _isCenterDropdownOpen) {
          _updateCenterOverlay();
        }
      },
    );

    print(
      'Widget build - provinces: ${state.provinces.length}, filtered: ${state.filteredProvinces.length}, loading: ${state.isLoadingProvinces}',
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Province selection
        _buildProvinceSelector(state),
        const SizedBox(height: 16),

        // Registration center selection
        _buildCenterSelector(state),

        // Show error if any
        if (widget.errorText != null) ...[
          const SizedBox(height: 4),
          Text(
            widget.errorText!,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
              color: Theme.of(context).colorScheme.error,
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildProvinceSelector(AdvancedRegistrationCenterState state) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Tỉnh/Thành phố *',
          style: Theme.of(
            context,
          ).textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w500),
        ),
        const SizedBox(height: 8),
        CompositedTransformTarget(
          link: _provinceLayerLink,
          child: TextFormField(
            controller: _provinceSearchController,
            focusNode: _provinceSearchFocusNode,
            decoration: InputDecoration(
              hintText: 'Chọn hoặc tìm tỉnh/thành phố',
              border: const OutlineInputBorder(
                borderRadius: BorderRadius.all(Radius.circular(20)),
              ),
              suffixIcon: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (state.isLoadingProvinces)
                    const Padding(
                      padding: EdgeInsets.all(12.0),
                      child: SizedBox(
                        width: 16,
                        height: 16,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      ),
                    )
                  else
                    IconButton(
                      icon: Icon(
                        _isProvinceDropdownOpen
                            ? Icons.keyboard_arrow_up
                            : Icons.keyboard_arrow_down,
                      ),
                      onPressed: () {
                        _toggleProvinceDropdown();
                      },
                    ),
                ],
              ),
            ),
            onTap: () {
              if (!_isProvinceDropdownOpen) {
                _showProvinceDropdown();
              }
            },
          ),
        ),
      ],
    );
  }

  Widget _buildCenterSelector(AdvancedRegistrationCenterState state) {
    final centerText = _centerSearchController.text;
    final hasLongText = centerText.length > 30; // Check if text is too long

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Trung tâm đăng kiểm *',
          style: Theme.of(
            context,
          ).textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w500),
        ),
        const SizedBox(height: 8),
        CompositedTransformTarget(
          link: _centerLayerLink,
          child: InkWell(
            onTap: _selectedProvince != null
                ? () {
                    if (!_isCenterDropdownOpen) {
                      _showCenterDropdown();
                    }
                  }
                : null,
            child: Container(
              height: 56,
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(
                border: Border.all(
                  color: Theme.of(context).colorScheme.outline,
                ),
                borderRadius: BorderRadius.circular(20),
                color: _selectedProvince == null
                    ? Theme.of(context).disabledColor.withOpacity(0.1)
                    : null,
              ),
              child: Row(
                children: [
                  Expanded(
                    child: centerText.isEmpty
                        ? Text(
                            _selectedProvince == null
                                ? 'Vui lòng chọn tỉnh/thành phố trước'
                                : 'Chọn hoặc tìm trung tâm đăng kiểm',
                            style: Theme.of(context).textTheme.bodyLarge
                                ?.copyWith(color: Theme.of(context).hintColor),
                          )
                        : hasLongText
                        ? SizedBox(
                            height: 40,
                            child: Marquee(
                              text: centerText,
                              style:
                                  Theme.of(context).textTheme.bodyLarge ??
                                  const TextStyle(),
                              scrollAxis: Axis.horizontal,
                              crossAxisAlignment: CrossAxisAlignment.center,
                              blankSpace: 50.0,
                              velocity: 30.0,
                              pauseAfterRound: const Duration(seconds: 1),
                              startPadding: 0.0,
                              accelerationDuration: const Duration(seconds: 1),
                              accelerationCurve: Curves.linear,
                              decelerationDuration: const Duration(
                                milliseconds: 500,
                              ),
                              decelerationCurve: Curves.easeOut,
                            ),
                          )
                        : Text(
                            centerText,
                            style: Theme.of(context).textTheme.bodyLarge,
                            overflow: TextOverflow.ellipsis,
                          ),
                  ),
                  if (state.isLoadingCenters)
                    const Padding(
                      padding: EdgeInsets.only(left: 8.0),
                      child: SizedBox(
                        width: 16,
                        height: 16,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      ),
                    )
                  else if (_selectedProvince != null)
                    Icon(
                      _isCenterDropdownOpen
                          ? Icons.keyboard_arrow_up
                          : Icons.keyboard_arrow_down,
                    ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}
