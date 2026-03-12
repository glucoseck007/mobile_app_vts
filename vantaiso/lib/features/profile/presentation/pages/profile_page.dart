import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/widgets/loading_overlay.dart';
import '../../../../core/utils/error_toast.dart';
import '../../../../core/widgets/responsive_widgets.dart';
import '../../../../core/services/premium_feature_service.dart';
import '../../../payment/presentation/widgets/premium_badge.dart';
import '../providers/profile_provider.dart';
import '../../domain/entities/profile.dart';

class ProfilePage extends ConsumerStatefulWidget {
  const ProfilePage({super.key});

  @override
  ConsumerState<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends ConsumerState<ProfilePage> {
  bool _isEditing = false;

  // Text controllers for editable fields
  late TextEditingController _nameController;
  late TextEditingController _dobController;
  late TextEditingController _emailController;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController();
    _dobController = TextEditingController();
    _emailController = TextEditingController();

    // Load profile data when page initializes
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(profileControllerProvider.notifier).loadProfile();
    });
  }

  @override
  void dispose() {
    _nameController.dispose();
    _dobController.dispose();
    _emailController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final profileState = ref.watch(profileControllerProvider);

    ref.listen(profileControllerProvider, (previous, next) {
      if (next.hasError && next.errorMessage != null) {
        ErrorToast.show(context, next.errorMessage!);
      }
      if (previous?.isLoading == true &&
          next.isLoading == false &&
          !next.hasError) {
        // Success feedback
        if (_isEditing) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Cập nhật thông tin thành công'),
              backgroundColor: Colors.green,
            ),
          );
          setState(() => _isEditing = false);
        }
      }
    });

    return Scaffold(
      appBar: const ResponsiveAppBar(title: 'Hồ sơ cá nhân'),
      body: LoadingOverlay(
        isLoading: profileState.isLoading,
        child: _buildResponsiveBody(profileState),
      ),
    );
  }

  Widget _buildResponsiveBody(ProfileState state) {
    final padding = Responsive.getHorizontalPadding(context);
    final maxWidth = Responsive.isDesktop(context)
        ? 800.0
        : Responsive.isTablet(context)
        ? 600.0
        : double.infinity;

    return RefreshIndicator(
      onRefresh: () =>
          ref.read(profileControllerProvider.notifier).loadProfile(),
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: EdgeInsets.symmetric(horizontal: padding),
        child: Center(
          child: ConstrainedBox(
            constraints: BoxConstraints(maxWidth: maxWidth),
            child: _buildContent(state),
          ),
        ),
      ),
    );
  }

  Widget _buildContent(ProfileState state) {
    if (state.profile == null && !state.isLoading) {
      return _buildEmptyState();
    }

    if (state.profile == null) {
      return const SizedBox.shrink();
    }

    final verticalSpacing = Responsive.getVerticalSpacing(context);

    return Column(
      children: [
        _buildProfileHeader(state.profile!),
        SizedBox(height: verticalSpacing),
        _buildPersonalInfoCard(state.profile!),
        SizedBox(height: verticalSpacing),
        _buildPremiumSection(state.profile!),
        SizedBox(height: verticalSpacing),
        _buildLicenseSection(state.profile!),
        SizedBox(height: verticalSpacing),
        _buildVehicleRegistrationSection(state.profile!),
        SizedBox(height: verticalSpacing),
      ],
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.person_outline,
              size: 64,
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
            const SizedBox(height: 16),
            Text(
              'Không thể tải thông tin hồ sơ',
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Vui lòng thử lại sau',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: () =>
                  ref.read(profileControllerProvider.notifier).loadProfile(),
              child: const Text('Thử lại'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildProfileHeader(dynamic profile) {
    return Container(
      margin: const EdgeInsets.all(16),
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Theme.of(context).colorScheme.primary,
            Theme.of(context).colorScheme.primary.withValues(alpha: 0.8),
          ],
        ),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.3),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        children: [
          const SizedBox(height: 16),
          Text(
            profile.fullName?.isNotEmpty == true
                ? profile.fullName!
                : 'Chưa có tên',
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
              color: Colors.white,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            profile.phone?.isNotEmpty == true
                ? profile.phone!
                : 'Chưa có số điện thoại',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: Colors.white.withValues(alpha: 0.9),
            ),
          ),
          // Add update prompt for incomplete profiles
          if (_isIncompleteProfile(profile)) ...[
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: Colors.orange.withValues(alpha: 0.2),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: Colors.orange.withValues(alpha: 0.5)),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.info_outline,
                    size: 16,
                    color: Colors.white.withValues(alpha: 0.9),
                  ),
                  const SizedBox(width: 6),
                  Text(
                    'Hồ sơ chưa hoàn thiện',
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: Colors.white.withValues(alpha: 0.9),
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildPersonalInfoCard(dynamic profile) {
    return Card(
      elevation: 4,
      margin: const EdgeInsets.symmetric(horizontal: 16),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  Icons.person_outline,
                  color: Theme.of(context).colorScheme.primary,
                ),
                const SizedBox(width: 8),
                Text(
                  'Thông tin cá nhân',
                  style: Theme.of(
                    context,
                  ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
                ),
              ],
            ),
            const SizedBox(height: 20),
            _buildEditableInfoRow(
              'Họ và tên',
              profile.fullName ?? 'Chưa cập nhật',
              _nameController,
            ),
            _buildEditableInfoRow(
              'Email',
              profile.email ?? 'Chưa cập nhật',
              _emailController,
              isEmailField: true,
            ),
            _buildInfoRow('Số điện thoại', profile.phone ?? 'Chưa cập nhật'),
            _buildEditableInfoRow(
              'Ngày sinh',
              profile.dob ?? 'Chưa cập nhật',
              _dobController,
              isDateField: true,
            ),

            // Always show update button for better UX
            const SizedBox(height: 20),
            if (_isEditing) ...[
              // Save and Cancel buttons when editing
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () {
                        setState(() {
                          _isEditing = false;
                        });
                      },
                      icon: const Icon(Icons.cancel_outlined),
                      label: const Text('Hủy'),
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: _updatePersonalInfo,
                      icon: const Icon(Icons.save),
                      label: const Text('Lưu thay đổi'),
                      style: ElevatedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ] else ...[
              // Edit button when not editing
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: _updatePersonalInfo,
                  icon: Icon(
                    _isIncompleteProfile(profile)
                        ? Icons.edit
                        : Icons.edit_outlined,
                  ),
                  label: Text(
                    _isIncompleteProfile(profile)
                        ? 'Hoàn thiện thông tin'
                        : 'Chỉnh sửa thông tin',
                  ),
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    backgroundColor: _isIncompleteProfile(profile)
                        ? Theme.of(context).colorScheme.primaryContainer
                        : null,
                    foregroundColor: _isIncompleteProfile(profile)
                        ? Theme.of(context).colorScheme.onPrimaryContainer
                        : null,
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildLicenseSection(dynamic profile) {
    return Card(
      elevation: 2,
      margin: const EdgeInsets.symmetric(horizontal: 16),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        leading: Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: Theme.of(context).colorScheme.primaryContainer,
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(
            Icons.credit_card,
            color: Theme.of(context).colorScheme.onPrimaryContainer,
          ),
        ),
        title: Text(
          'Giấy phép lái xe',
          style: Theme.of(
            context,
          ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
        ),
        trailing: Icon(
          Icons.arrow_forward_ios,
          size: 16,
          color: Theme.of(context).colorScheme.onSurfaceVariant,
        ),
        onTap: () async {
          // Navigate to driver license list page
          context.push('/profile/driver-license/list');
        },
      ),
    );
  }

  Widget _buildPremiumSection(dynamic profile) {
    final isPremiumAsync = ref.watch(isPremiumUserProvider);

    return isPremiumAsync.when(
      data: (isPremium) => Card(
        elevation: 2,
        margin: const EdgeInsets.symmetric(horizontal: 16),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        child: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: isPremium
                  ? [const Color(0xFFFFD700), const Color(0xFFFFA500)]
                  : [
                      Theme.of(context).colorScheme.primaryContainer,
                      Theme.of(context).colorScheme.tertiaryContainer,
                    ],
            ),
            borderRadius: BorderRadius.circular(12),
          ),
          child: ListTile(
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 16,
              vertical: 8,
            ),
            leading: Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: isPremium
                    ? Colors.white.withValues(alpha: 0.3)
                    : Colors.amber.shade700,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(
                Icons.workspace_premium,
                color: isPremium ? Colors.white : Colors.white,
              ),
            ),
            title: Row(
              children: [
                Expanded(
                  child: Text(
                    isPremium ? 'Tài khoản Premium' : 'Nâng cấp Premium',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: isPremium
                          ? Colors.white
                          : Theme.of(context).colorScheme.onPrimaryContainer,
                    ),
                  ),
                ),
                if (isPremium) const PremiumBadge(showText: true),
              ],
            ),
            subtitle: Text(
              isPremium
                  ? 'Đang sử dụng đầy đủ tính năng'
                  : 'Mở khóa tính năng cao cấp',
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: isPremium
                    ? Colors.white.withValues(alpha: 0.9)
                    : Theme.of(
                        context,
                      ).colorScheme.onPrimaryContainer.withValues(alpha: 0.7),
              ),
            ),
            trailing: isPremium
                ? null
                : Icon(
                    Icons.arrow_forward_ios,
                    size: 16,
                    color: Theme.of(context).colorScheme.onPrimaryContainer,
                  ),
            onTap: isPremium ? null : () => context.push('/profile/premium'),
          ),
        ),
      ),
      loading: () => Card(
        elevation: 2,
        margin: const EdgeInsets.symmetric(horizontal: 16),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        child: const ListTile(
          leading: CircularProgressIndicator(),
          title: Text('Đang tải...'),
        ),
      ),
      error: (_, __) => Card(
        elevation: 2,
        margin: const EdgeInsets.symmetric(horizontal: 16),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        child: ListTile(
          leading: const Icon(Icons.workspace_premium),
          title: const Text('Nâng cấp Premium'),
          subtitle: const Text('Mở khóa tính năng cao cấp'),
          trailing: const Icon(Icons.arrow_forward_ios, size: 16),
          onTap: () => context.push('/profile/premium'),
        ),
      ),
    );
  }

  Widget _buildVehicleRegistrationSection(dynamic profile) {
    return Card(
      elevation: 2,
      margin: const EdgeInsets.symmetric(horizontal: 16),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        leading: Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: Theme.of(context).colorScheme.secondaryContainer,
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(
            Icons.directions_car,
            color: Theme.of(context).colorScheme.onSecondaryContainer,
          ),
        ),
        title: Text(
          'Đăng ký xe',
          style: Theme.of(
            context,
          ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
        ),
        trailing: Icon(
          Icons.arrow_forward_ios,
          size: 16,
          color: Theme.of(context).colorScheme.onSurfaceVariant,
        ),
        onTap: () async {
          // Navigate to vehicle registration list page
          context.push('/profile/vehicle-registration/list');
        },
      ),
    );
  }

  Widget _buildInfoRow(String label, String value) {
    final bool isValueMissing = value == 'Chưa cập nhật';

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 120,
            child: Text(
              label,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          Expanded(
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    value,
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      fontWeight: isValueMissing
                          ? FontWeight.w400
                          : FontWeight.w600,
                      color: isValueMissing
                          ? Theme.of(context).colorScheme.onSurfaceVariant
                                .withValues(alpha: 0.6)
                          : null,
                      fontStyle: isValueMissing ? FontStyle.italic : null,
                    ),
                  ),
                ),
                if (isValueMissing)
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 2,
                    ),
                    decoration: BoxDecoration(
                      color: Theme.of(context).colorScheme.errorContainer,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      'Chưa có',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: Theme.of(context).colorScheme.onErrorContainer,
                        fontSize: 10,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEditableInfoRow(
    String label,
    String value,
    TextEditingController controller, {
    bool isDateField = false,
    bool isEmailField = false,
  }) {
    final bool isValueMissing = value == 'Chưa cập nhật';

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 120,
            child: Text(
              label,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          Expanded(
            child: _isEditing
                ? TextFormField(
                    controller: controller,
                    readOnly: isDateField,
                    keyboardType: isEmailField
                        ? TextInputType.emailAddress
                        : TextInputType.text,
                    onTap: isDateField ? () => _selectDate(controller) : null,
                    decoration: InputDecoration(
                      hintText: isDateField
                          ? 'Chọn ngày sinh'
                          : isEmailField
                          ? 'Nhập email'
                          : 'Nhập $label',
                      isDense: true,
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 8,
                      ),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                      errorBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                        borderSide: BorderSide(
                          color: Theme.of(context).colorScheme.error,
                        ),
                      ),
                      suffixIcon: isDateField
                          ? const Icon(Icons.calendar_today)
                          : isEmailField
                          ? const Icon(Icons.email_outlined)
                          : null,
                    ),
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                    validator: (value) {
                      if (label.contains('tên') &&
                          (value == null || value.trim().isEmpty)) {
                        return 'Vui lòng nhập họ và tên';
                      }
                      if (label.contains('sinh') &&
                          (value == null || value.trim().isEmpty)) {
                        return 'Vui lòng chọn ngày sinh';
                      }
                      if (isEmailField &&
                          value != null &&
                          value.trim().isNotEmpty) {
                        final emailRegex = RegExp(
                          r'^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$',
                        );
                        if (!emailRegex.hasMatch(value.trim())) {
                          return 'Email không hợp lệ';
                        }
                      }
                      return null;
                    },
                  )
                : Row(
                    children: [
                      Expanded(
                        child: Text(
                          value,
                          style: Theme.of(context).textTheme.bodyMedium
                              ?.copyWith(
                                fontWeight: isValueMissing
                                    ? FontWeight.w400
                                    : FontWeight.w600,
                                color: isValueMissing
                                    ? Theme.of(context)
                                          .colorScheme
                                          .onSurfaceVariant
                                          .withValues(alpha: 0.6)
                                    : null,
                                fontStyle: isValueMissing
                                    ? FontStyle.italic
                                    : null,
                              ),
                        ),
                      ),
                      if (isValueMissing)
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: Theme.of(context).colorScheme.errorContainer,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            'Chưa có',
                            style: Theme.of(context).textTheme.bodySmall
                                ?.copyWith(
                                  color: Theme.of(
                                    context,
                                  ).colorScheme.onErrorContainer,
                                  fontSize: 10,
                                  fontWeight: FontWeight.w600,
                                ),
                          ),
                        ),
                    ],
                  ),
          ),
        ],
      ),
    );
  }

  void _updatePersonalInfo() {
    if (!_isEditing) {
      // Enter edit mode and initialize controllers with current profile data
      final profileState = ref.read(profileControllerProvider);
      if (profileState.profile != null) {
        _initializeControllers(profileState.profile!);
      }
      setState(() {
        _isEditing = true;
      });
    } else {
      // Save changes and exit edit mode
      _saveProfileChanges();
    }
  }

  Future<void> _saveProfileChanges() async {
    final profileState = ref.read(profileControllerProvider);
    if (profileState.profile == null) return;

    final fullName = _nameController.text.trim();
    final dob = _dobController.text.trim();
    final email = _emailController.text.trim();

    // Validate required fields
    if (fullName.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Vui lòng nhập họ và tên'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    if (dob.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Vui lòng chọn ngày sinh'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    // Validate email format if provided
    if (email.isNotEmpty) {
      final emailRegex = RegExp(
        r'^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$',
      );
      if (!emailRegex.hasMatch(email)) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Email không hợp lệ'),
            backgroundColor: Colors.red,
          ),
        );
        return;
      }
    }

    // Update profile with fullName, email and dob, keeping existing values for other fields
    final success = await ref
        .read(profileControllerProvider.notifier)
        .updateProfile(
          fullName: fullName,
          nickname: profileState.profile?.nickname,
          username: null, // Username might not be available in current profile
          email: email.isNotEmpty ? email : profileState.profile?.email,
          dob: dob,
          phone: profileState.profile?.phone,
          zalo: profileState.profile?.zalo,
        );

    if (success) {
      setState(() {
        _isEditing = false;
      });
      // Show success message
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Cập nhật thông tin thành công'),
            backgroundColor: Colors.green,
          ),
        );
      }
    }
    // Error handling is done by the controller and shown via ErrorToast
  }

  void _initializeControllers(Profile profile) {
    _nameController.text = profile.fullName ?? '';
    _dobController.text = profile.dob ?? '';
    _emailController.text = profile.email ?? '';
  }

  Future<void> _selectDate(TextEditingController controller) async {
    // Calculate the maximum date that ensures the person is at least 18 years old
    final DateTime maxDate = DateTime(
      DateTime.now().year - 18,
      DateTime.now().month,
      DateTime.now().day,
    );

    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: maxDate,
      firstDate: DateTime(1900),
      lastDate: maxDate,
      locale: const Locale('vi', 'VN'),
      helpText: 'Chọn ngày sinh (tối thiểu 18 tuổi)',
    );

    if (picked != null) {
      // Format date as YYYY-MM-DD as expected by API
      final formattedDate =
          '${picked.year.toString().padLeft(4, '0')}-${picked.month.toString().padLeft(2, '0')}-${picked.day.toString().padLeft(2, '0')}';
      controller.text = formattedDate;
    }
  }

  // Helper method to check if profile is incomplete
  bool _isIncompleteProfile(dynamic profile) {
    return profile.fullName?.isEmpty != false || profile.dob?.isEmpty != false;
  }

  // Helper method to build requirement items in dialog
}
