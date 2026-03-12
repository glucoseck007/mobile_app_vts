import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:vantaiso/core/utils/navigation_utils.dart';
import 'package:vantaiso/features/auth/presentation/controller/auth_controller.dart';

class AppDrawer extends ConsumerWidget {
  const AppDrawer({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Drawer(
      child: ListView(
        padding: EdgeInsets.zero,
        children: [
          DrawerHeader(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.bottomCenter,
                end: Alignment.topCenter,
                colors: [
                  Theme.of(context).colorScheme.primary,
                  Theme.of(context).colorScheme.primaryContainer,
                ],
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 60,
                  height: 60,
                  decoration: const BoxDecoration(shape: BoxShape.circle),
                  child: ClipOval(
                    child: Image.asset(
                      'assets/logo.png',
                      width: 60,
                      height: 60,
                      fit: BoxFit.contain,
                      errorBuilder: (context, error, stackTrace) {
                        // Fallback to icon if image fails to load
                        return Container(
                          width: 60,
                          height: 60,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(30),
                          ),
                          child: Icon(
                            Icons.local_shipping,
                            size: 30,
                            color: Theme.of(context).colorScheme.primary,
                          ),
                        );
                      },
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  'Vận tải số',
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  'Giao thông số - Kết nối số',
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: Colors.white.withOpacity(0.8),
                  ),
                ),
              ],
            ),
          ),
          _buildDrawerItem(
            context,
            icon: Icons.description_outlined,
            title: 'Thủ tục hành chính',
            subtitle: 'Hướng dẫn TTHC',
            onTap: () => _navigateToAdministrativeGuides(context),
          ),
          _buildDrawerItem(
            context,
            icon: Icons.search_outlined,
            title: 'Dịch vụ tra cứu',
            subtitle: 'Phạt nguội, sáp nhập xã...',
            onTap: () => _navigateToLookupServices(context),
          ),
          _buildDrawerItem(
            context,
            icon: Icons.location_on_outlined,
            title: 'Trung tâm đăng kiểm',
            subtitle: 'Danh sách trung tâm',
            onTap: () => _navigateToInspectionCenters(context),
          ),
          _buildDrawerItem(
            context,
            icon: Icons.support_agent_outlined,
            title: 'Hỗ trợ khách hàng',
            subtitle: 'Liên hệ & trợ giúp',
            onTap: () => _navigateToSupport(context),
          ),
          const Divider(height: 32),
          _buildDrawerItem(
            context,
            icon: Icons.notifications_outlined,
            title: 'Cài đặt thông báo',
            subtitle: 'Nhắc nhở đăng kiểm, bảo hiểm',
            onTap: () => _navigateToNotificationSettings(context),
          ),
          _buildDrawerItem(
            context,
            icon: Icons.logout_outlined,
            title: 'Đăng xuất',
            subtitle: 'Thoát khỏi tài khoản',
            onTap: () => _handleLogout(context, ref),
          ),
          _buildDrawerItem(
            context,
            icon: Icons.info_outline,
            title: 'Về ứng dụng',
            onTap: () => _showAboutDialog(context),
          ),
        ],
      ),
    );
  }

  Widget _buildDrawerItem(
    BuildContext context, {
    required IconData icon,
    required String title,
    String? subtitle,
    required VoidCallback onTap,
  }) {
    return ListTile(
      leading: Icon(icon, color: Theme.of(context).colorScheme.primary),
      title: Text(
        title,
        style: Theme.of(
          context,
        ).textTheme.bodyLarge?.copyWith(fontWeight: FontWeight.w500),
      ),
      subtitle: subtitle != null
          ? Text(
              subtitle,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
            )
          : null,
      onTap: onTap,
      contentPadding: const EdgeInsets.symmetric(horizontal: 24, vertical: 4),
    );
  }

  void _navigateToAdministrativeGuides(BuildContext context) {
    NavigationUtils.pop(context);
    context.push('/administrative-guides');
  }

  void _navigateToLookupServices(BuildContext context) {
    NavigationUtils.pop(context);
    context.go('/home/lookup');
  }

  void _navigateToInspectionCenters(BuildContext context) {
    NavigationUtils.pop(context);
    context.go('/home/registration-centers');
  }

  void _navigateToSupport(BuildContext context) {
    NavigationUtils.pop(context);

    // Show contact information dialog
    NavigationUtils.showSmoothDialog(
      context: context,
      dialog: Builder(
        builder: (BuildContext dialogContext) => AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          title: Row(
            children: [
              Icon(
                Icons.support_agent,
                color: Theme.of(dialogContext).colorScheme.primary,
              ),
              const SizedBox(width: 12),
              const Text('Hỗ trợ khách hàng'),
            ],
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Liên hệ với chúng tôi qua:',
                style: Theme.of(
                  dialogContext,
                ).textTheme.bodyLarge?.copyWith(fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 16),
              _buildContactInfo(
                dialogContext,
                icon: Icons.email_outlined,
                label: 'Email',
                value: 'vantaiso.app@gmail.com',
              ),
              const SizedBox(height: 12),
              _buildContactInfo(
                dialogContext,
                icon: Icons.phone_outlined,
                label: 'Hotline',
                value: '1900-xxxx',
              ),
              const SizedBox(height: 12),
              _buildContactInfo(
                dialogContext,
                icon: Icons.access_time_outlined,
                label: 'Giờ làm việc',
                value: 'Thứ 2 - Thứ 6: 8:00 - 17:00',
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(),
              child: const Text('Đóng'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildContactInfo(
    BuildContext context, {
    required IconData icon,
    required String label,
    required String value,
  }) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 20, color: Theme.of(context).colorScheme.primary),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                value,
                style: Theme.of(
                  context,
                ).textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w500),
              ),
            ],
          ),
        ),
      ],
    );
  }

  void _navigateToNotificationSettings(BuildContext context) {
    NavigationUtils.pop(context);
    context.push('/profile/notifications');
  }

  void _handleLogout(BuildContext context, WidgetRef ref) {
    NavigationUtils.pop(context); // Close the drawer first

    // Capture the auth controller reference before showing dialog
    final authController = ref.read(authControllerProvider.notifier);

    // Show smooth confirmation dialog
    NavigationUtils.showSmoothDialog(
      context: context,
      dialog: AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text('Xác nhận đăng xuất'),
        content: const Text('Bạn có chắc chắn muốn đăng xuất khỏi ứng dụng?'),
        actions: [
          TextButton(
            onPressed: () => NavigationUtils.pop(context),
            child: Text(
              'Hủy',
              style: TextStyle(color: Theme.of(context).colorScheme.outline),
            ),
          ),
          FilledButton(
            onPressed: () async {
              NavigationUtils.pop(context); // Close dialog
              await authController.logout(context);
            },
            style: FilledButton.styleFrom(
              backgroundColor: Theme.of(context).colorScheme.error,
              foregroundColor: Theme.of(context).colorScheme.onError,
            ),
            child: const Text('Đăng xuất'),
          ),
        ],
      ),
    );
  }

  void _showAboutDialog(BuildContext context) {
    Navigator.pop(context);
    showAboutDialog(
      context: context,
      applicationName: 'Vận tải số',
      applicationVersion: '1.0.0',
      applicationIcon: SizedBox(
        width: 48,
        height: 48,
        child: ClipOval(
          child: Image.asset(
            'assets/logo.png',
            width: 48,
            height: 48,
            fit: BoxFit.contain,
            errorBuilder: (context, error, stackTrace) {
              // Fallback to icon if image fails to load
              return Icon(
                Icons.local_shipping,
                size: 48,
                color: Theme.of(context).colorScheme.primary,
              );
            },
          ),
        ),
      ),
      children: [const Text('Ứng dụng quản lý vận tải thông minh')],
    );
  }
}
