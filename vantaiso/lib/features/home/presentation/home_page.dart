import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:vantaiso/core/utils/app_logger.dart';
import 'package:vantaiso/core/widgets/responsive_widgets.dart';
import '../../profile/presentation/pages/profile_page.dart';
import '../../profile/presentation/providers/profile_provider.dart';
import '../../vehicles/presentation/providers/vehicles_provider.dart';
import '../../../core/services/vehicle_registration_status_service.dart';
import '../../vehicles/domain/entities/vehicle.dart';
import '../../notifications/presentation/pages/notifications_list_page.dart';
import '../../../core/services/premium_feature_service.dart';

// State provider for current tab index
final currentTabIndexProvider = StateProvider<int>((ref) => 0);

// State provider for previous tab index to determine slide direction
final previousTabIndexProvider = StateProvider<int>((ref) => 0);

// Method to reset home page state - useful when user logs in again
void resetHomePageState(WidgetRef ref) {
  ref.read(currentTabIndexProvider.notifier).state = 0;
  ref.read(previousTabIndexProvider.notifier).state = 0;
}

class HomePage extends ConsumerWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final currentTabIndex = ref.watch(currentTabIndexProvider);

    // Keep previousTabIndex in sync whenever the tab changes,
    // so that _buildBody can compute the correct slide direction.
    ref.listen<int>(currentTabIndexProvider, (previous, next) {
      if (previous != null && previous != next) {
        ref.read(previousTabIndexProvider.notifier).state = previous;
      }
    });

    return Scaffold(
      appBar: _buildAppBar(context, ref),
      body: SafeArea(child: _buildBody(currentTabIndex, ref)),
      resizeToAvoidBottomInset: true, // Important for handling keyboard
    );
  }

  AppBar _buildAppBar(BuildContext context, WidgetRef ref) {
    return AppBar(
      leading: IconButton(
        icon: const Icon(Icons.menu),
        onPressed: () {
          Scaffold.of(context).openDrawer();
        },
      ),
      title: const Text(
        'Vận tải số',
        style: TextStyle(fontWeight: FontWeight.bold),
      ),
      centerTitle: true,
      elevation: 0,
      backgroundColor: Theme.of(context).colorScheme.surface,
      foregroundColor: Theme.of(context).colorScheme.primary,
      actions: [
        Padding(
          padding: const EdgeInsets.all(8.0),
          child: Consumer(
            builder: (context, ref, child) {
              final unreadCount = ref.watch(unreadCountProvider);

              return IconButton(
                icon: Badge(
                  label: unreadCount.when(
                    data: (count) => count > 0 ? Text('$count') : null,
                    loading: () => null,
                    error: (_, __) => null,
                  ),
                  isLabelVisible: unreadCount.maybeWhen(
                    data: (count) => count > 0,
                    orElse: () => false,
                  ),
                  child: const Icon(Icons.notifications_outlined),
                ),
                onPressed: () => context.go('/notifications'),
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildBody(int currentTabIndex, WidgetRef ref) {
    final previousTabIndex = ref.watch(previousTabIndexProvider);

    // Use AnimatedSwitcher with slide transition for smooth tab switching
    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 300),
      transitionBuilder: (Widget child, Animation<double> animation) {
        // Determine slide direction based on tab index change
        late Offset beginOffset;
        if (currentTabIndex > previousTabIndex) {
          // Sliding to right tab (left to right direction)
          beginOffset = const Offset(1.0, 0.0);
        } else if (currentTabIndex < previousTabIndex) {
          // Sliding to left tab (right to left direction)
          beginOffset = const Offset(-1.0, 0.0);
        } else {
          // Same tab, no slide
          beginOffset = Offset.zero;
        }

        return SlideTransition(
          position: Tween<Offset>(begin: beginOffset, end: Offset.zero).animate(
            CurvedAnimation(parent: animation, curve: Curves.easeInOut),
          ),
          child: child,
        );
      },
      child: _getTabContent(currentTabIndex),
    );
  }

  Widget _getTabContent(int tabIndex) {
    switch (tabIndex) {
      case 0:
        return const HomeTabContent(key: ValueKey('home'));
      case 1:
        return const VehiclesTabContent(key: ValueKey('vehicles'));
      case 2:
        return const TransportServicesTabContent(key: ValueKey('transport'));
      case 3:
        return const ProfileTabContent(key: ValueKey('profile'));
      default:
        return const HomeTabContent(key: ValueKey('home'));
    }
  }
}

// Home Tab Content Widget
class HomeTabContent extends ConsumerStatefulWidget {
  const HomeTabContent({super.key});

  @override
  ConsumerState<HomeTabContent> createState() => _HomeTabContentState();
}

class _HomeTabContentState extends ConsumerState<HomeTabContent>
    with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    // Load vehicles when home tab is displayed
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _refreshVehicles();
      _checkAndShowRegistrationNotification();
    });
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    super.didChangeAppLifecycleState(state);
    // Refresh vehicles when app resumes from background
    if (state == AppLifecycleState.resumed && mounted) {
      _refreshVehicles();
    }
  }

  Future<void> _refreshVehicles() async {
    try {
      await ref.read(vehiclesControllerProvider.notifier).loadVehicles();
    } catch (e) {
      AppLogger.e('Error loading vehicles on home page', e);
    }
  }

  /// Check and show registration notification popup for vehicles with issues.
  /// Shows every time the app launches until the user resolves all issues.
  Future<void> _checkAndShowRegistrationNotification() async {
    AppLogger.d('Starting registration notification check...');

    if (!mounted) return;

    // Wait a bit for vehicles to load
    await Future.delayed(const Duration(milliseconds: 800));

    if (!mounted) return;

    final vehiclesState = ref.read(vehiclesControllerProvider);
    AppLogger.d('Total vehicles loaded: ${vehiclesState.vehicles.length}');

    final statusService = ref.read(vehicleRegistrationStatusServiceProvider);
    final now = DateTime.now();

    // Collect all issues across all vehicles
    final List<Map<String, dynamic>> allIssues = [];
    for (final vehicle in vehiclesState.vehicles) {
      try {
        final issues = await statusService.getVehicleRegistrationIssues(
          vehicle,
          now,
        );
        allIssues.addAll(issues);
      } catch (e) {
        AppLogger.w('Error checking vehicle ${vehicle.plateNumber}: $e');
      }
    }

    // Categorize issues
    final expiredIssues = allIssues
        .where((i) => i['type'] == 'expired')
        .toList();
    final warningIssues = allIssues
        .where((i) => i['type'] == 'warning')
        .toList();
    final missingIssues = allIssues
        .where((i) => i['type'] == 'missing')
        .toList();
    final notifyMissingIssues = allIssues
        .where((i) => i['type'] == 'notify_missing')
        .toList();

    AppLogger.d(
      'Issues — expired: ${expiredIssues.length}, '
      'warning: ${warningIssues.length}, '
      'missing: ${missingIssues.length}, '
      'notifyMissing: ${notifyMissingIssues.length}',
    );

    final hasIssues =
        expiredIssues.isNotEmpty ||
        warningIssues.isNotEmpty ||
        missingIssues.isNotEmpty ||
        notifyMissingIssues.isNotEmpty;

    if (hasIssues && mounted) {
      AppLogger.d('Showing registration notification dialog');
      _showRegistrationNotificationDialog(
        expiredIssues,
        warningIssues,
        missingIssues,
        notifyMissingIssues,
        vehiclesState.vehicles,
      );
    } else {
      AppLogger.d(
        hasIssues
            ? 'Widget unmounted — skipping dialog'
            : 'All vehicles have valid registration 🎉',
      );
    }
  }

  void _showRegistrationNotificationDialog(
    List<Map<String, dynamic>> expiredIssues,
    List<Map<String, dynamic>> warningIssues,
    List<Map<String, dynamic>> missingIssues,
    List<Map<String, dynamic>> notifyMissingIssues,
    List<Vehicle> allVehicles,
  ) {
    if (!mounted) return;

    final totalIssues =
        expiredIssues.length +
        warningIssues.length +
        missingIssues.length +
        notifyMissingIssues.length;

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          title: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: Colors.orange[100],
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  Icons.warning_amber_rounded,
                  color: Colors.orange[700],
                  size: 28,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  'Nhắc nhở lịch đăng kiểm',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: Colors.orange[700],
                  ),
                ),
              ),
            ],
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Bạn có $totalIssues vấn đề cần xử lý:',
                style: Theme.of(
                  context,
                ).textTheme.bodyLarge?.copyWith(fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 12),
              Container(
                constraints: const BoxConstraints(maxHeight: 300),
                child: SingleChildScrollView(
                  child: Column(
                    children: [
                      // Expired registrations (highest priority)
                      if (expiredIssues.isNotEmpty) ...[
                        _buildSectionHeader(
                          context,
                          'Đã hết hạn (${expiredIssues.length})',
                          Colors.red,
                        ),
                        ...expiredIssues.map(
                          (issue) => _buildIssueItem(
                            context,
                            issue['plateNumber'] as String,
                            issue['message'] as String,
                            Colors.red,
                            vehicleId: issue['vehicleId'] as int,
                          ),
                        ),
                        const SizedBox(height: 12),
                      ],
                      // Expiring soon
                      if (warningIssues.isNotEmpty) ...[
                        _buildSectionHeader(
                          context,
                          'Sắp hết hạn (${warningIssues.length})',
                          Colors.orange,
                        ),
                        ...warningIssues.map(
                          (issue) => _buildIssueItem(
                            context,
                            issue['plateNumber'] as String,
                            issue['message'] as String,
                            Colors.orange,
                            vehicleId: issue['vehicleId'] as int,
                          ),
                        ),
                        const SizedBox(height: 12),
                      ],
                      // Missing registration info
                      if (missingIssues.isNotEmpty) ...[
                        _buildSectionHeader(
                          context,
                          'Chưa cập nhật (${missingIssues.length})',
                          Colors.grey,
                        ),
                        ...missingIssues.map(
                          (issue) => _buildIssueItem(
                            context,
                            issue['plateNumber'] as String,
                            issue['message'] as String,
                            Colors.grey,
                            vehicleId: issue['vehicleId'] as int,
                          ),
                        ),
                      ],
                      // Need notification setup
                      if (notifyMissingIssues.isNotEmpty) ...[
                        _buildSectionHeader(
                          context,
                          'Cần thiết lập nhắc nhở (${notifyMissingIssues.length})',
                          Colors.orange,
                        ),
                        ...notifyMissingIssues.map(
                          (issue) => _buildIssueItem(
                            context,
                            issue['plateNumber'] as String,
                            issue['message'] as String,
                            Colors.orange,
                            vehicleId: issue['vehicleId'] as int,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.orange[50],
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: Colors.orange[300]!, width: 1),
                ),
                child: Row(
                  children: [
                    Icon(
                      Icons.info_outline,
                      color: Colors.orange[700],
                      size: 20,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'Thông báo này sẽ xuất hiện mỗi khi mở ứng dụng cho đến khi bạn cập nhật đầy đủ thông tin.',
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: Colors.orange[900],
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: Text(
                'Để sau',
                style: TextStyle(
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
              ),
            ),
            ElevatedButton.icon(
              onPressed: () {
                Navigator.of(context).pop();
                // Navigate to vehicles page
                context.go('/vehicles');
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.orange[700],
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 12,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              icon: const Icon(Icons.upload_file, size: 18),
              label: const Text('Cập nhật ngay'),
            ),
          ],
        );
      },
    );
  }

  Widget _buildSectionHeader(
    BuildContext context,
    String title,
    MaterialColor color,
  ) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        children: [
          Container(
            width: 4,
            height: 20,
            decoration: BoxDecoration(
              color: color,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          const SizedBox(width: 8),
          Text(
            title,
            style: Theme.of(context).textTheme.titleSmall?.copyWith(
              fontWeight: FontWeight.bold,
              color: color[700],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildIssueItem(
    BuildContext context,
    String plateNumber,
    String message,
    MaterialColor color, {
    required int vehicleId,
  }) {
    return InkWell(
      onTap: () {
        // Close the dialog first
        Navigator.of(context).pop();
        // Navigate to vehicle detail page using go to update bottom nav
        context.go('/vehicles/$vehicleId');
      },
      borderRadius: BorderRadius.circular(8),
      child: Container(
        margin: const EdgeInsets.only(bottom: 8),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: color[50],
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: color[200]!),
        ),
        child: Row(
          children: [
            Icon(Icons.directions_car, color: color[700], size: 20),
            const SizedBox(width: 8),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    plateNumber,
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Text(
                    message,
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: color[700],
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
            Icon(Icons.arrow_forward_ios, color: color[400], size: 16),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final screenHeight = MediaQuery.of(context).size.height;
    final safeAreaTop = MediaQuery.of(context).padding.top;
    final safeAreaBottom = MediaQuery.of(context).padding.bottom;
    final appBarHeight = AppBar().preferredSize.height;
    final availableHeight =
        screenHeight - safeAreaTop - safeAreaBottom - appBarHeight;

    // Adaptive spacing based on available screen height
    final verticalSpacing = _getAdaptiveVerticalSpacing(
      context,
      availableHeight,
    );

    return RefreshIndicator(
      onRefresh: _refreshVehicles,
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: EdgeInsets.only(
          bottom:
              safeAreaBottom +
              16, // Ensure bottom padding accounts for safe area
        ),
        child: Column(
          children: [
            const WelcomeHeader(),
            SizedBox(height: verticalSpacing),
            const PremiumBanner(),
            SizedBox(height: verticalSpacing),
            const PartnerBanner(),
            SizedBox(height: verticalSpacing),
            const NotificationArea(),
            SizedBox(height: verticalSpacing),
            const QuickActionsGrid(),
            SizedBox(height: verticalSpacing),
            const ProfileQuickAccess(),
            SizedBox(height: verticalSpacing * 0.5), // Reduced bottom spacing
          ],
        ),
      ),
    );
  }

  // Adaptive vertical spacing based on screen height
  double _getAdaptiveVerticalSpacing(
    BuildContext context,
    double availableHeight,
  ) {
    if (availableHeight < 600) {
      // Small screens (e.g., old phones): minimal spacing
      return 12.0;
    } else if (availableHeight < 700) {
      // Medium screens: reduced spacing
      return 16.0;
    } else if (availableHeight < 800) {
      // Large screens: normal spacing
      return 20.0;
    } else {
      // Very large screens: generous spacing
      return 24.0;
    }
  }
}

// Welcome Header Widget
class WelcomeHeader extends StatelessWidget {
  const WelcomeHeader({super.key});

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;

    // Adaptive padding based on screen size
    final horizontalPadding = screenWidth < 360 ? 16.0 : 24.0;

    // Adaptive avatar size
    final avatarSize = screenWidth < 360 ? 50.0 : 60.0;
    final iconSize = screenWidth < 360 ? 24.0 : 28.0;

    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(horizontalPadding),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.bottomRight,
          end: Alignment.topLeft,
          colors: [
            Theme.of(context).colorScheme.primary,
            Theme.of(context).colorScheme.primaryContainer,
          ],
        ),
      ),
      child: SafeArea(
        bottom: false,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: avatarSize,
                  height: avatarSize,
                  decoration: const BoxDecoration(shape: BoxShape.circle),
                  child: ClipOval(
                    child: Image.asset(
                      'assets/logo.png',
                      width: avatarSize,
                      height: avatarSize,
                      fit: BoxFit.contain,
                      errorBuilder: (context, error, stackTrace) {
                        // Fallback to icon if image fails to load
                        return Icon(
                          Icons.local_shipping,
                          size: iconSize,
                          color: Theme.of(context).colorScheme.primary,
                        );
                      },
                    ),
                  ),
                ),
                SizedBox(width: screenWidth < 360 ? 16 : 24),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Chào mừng bạn!',
                        style: Theme.of(context).textTheme.headlineSmall
                            ?.copyWith(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                              fontSize: screenWidth < 360 ? 18 : null,
                            ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Hệ thống vận tải thông minh',
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: Colors.white.withValues(alpha: 0.9),
                          fontSize: screenWidth < 360 ? 13 : null,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

// Notification Area Widget
class NotificationArea extends ConsumerWidget {
  const NotificationArea({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final horizontalPadding = Responsive.getHorizontalPadding(context);
    final vehiclesState = ref.watch(vehiclesControllerProvider);

    // Use the new registration status service
    final urgentIssueAsync = ref.watch(
      mostUrgentRegistrationIssueProvider(vehiclesState.vehicles),
    );

    return urgentIssueAsync.when(
      data: (urgentIssue) =>
          _buildNotificationContent(context, urgentIssue, horizontalPadding),
      loading: () => _buildLoadingContent(context, horizontalPadding),
      error: (error, stack) => _buildErrorContent(context, horizontalPadding),
    );
  }

  Widget _buildNotificationContent(
    BuildContext context,
    Map<String, dynamic>? urgentIssue,
    double horizontalPadding,
  ) {
    return Consumer(
      builder: (context, ref, child) {
        final vehiclesState = ref.watch(vehiclesControllerProvider);

        // If no vehicles, show app introduction dialog trigger
        if (vehiclesState.vehicles.isEmpty && !vehiclesState.isLoading) {
          return Padding(
            padding: EdgeInsets.symmetric(horizontal: horizontalPadding),
            child: AnimatedCard(
              margin: EdgeInsets.zero,
              useAdaptiveMargin: false,
              borderRadius: BorderRadius.circular(16),
              onTap: () => _showAppIntroDialog(context),
              child: Row(
                children: [
                  Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: Theme.of(context).colorScheme.primaryContainer,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Icon(
                      Icons.info_outline,
                      color: Theme.of(context).colorScheme.primary,
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Tình trạng Đăng kiểm',
                          style: Theme.of(context).textTheme.titleMedium
                              ?.copyWith(fontWeight: FontWeight.w600),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Chưa có phương tiện nào để theo dõi',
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
          );
        }

        // If no urgent issues but have vehicles, show positive message
        if (urgentIssue == null) {
          return Padding(
            padding: EdgeInsets.symmetric(horizontal: horizontalPadding),
            child: AnimatedCard(
              margin: EdgeInsets.zero,
              useAdaptiveMargin: false,
              borderRadius: BorderRadius.circular(16),
              onTap: () => context.go('/vehicles'),
              child: Row(
                children: [
                  Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: Colors.green[100],
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Icon(
                      Icons.check_circle_outline,
                      color: Colors.green[600],
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Tình trạng đăng kiểm',
                          style: Theme.of(context).textTheme.titleMedium
                              ?.copyWith(fontWeight: FontWeight.w600),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Tất cả phương tiện đều trong tình trạng tốt',
                          style: Theme.of(context).textTheme.bodyMedium
                              ?.copyWith(color: Colors.green[600]),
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
          );
        }

        // If we reach here, there are urgent issues, continue with existing logic
        return _buildUrgentIssueContent(
          context,
          urgentIssue,
          horizontalPadding,
        );
      },
    );
  }

  Widget _buildUrgentIssueContent(
    BuildContext context,
    Map<String, dynamic> urgentIssue,
    double horizontalPadding,
  ) {
    // Show the urgent issue
    Color iconColor;
    Color backgroundColor;
    IconData icon;
    String titleText;

    switch (urgentIssue['type']) {
      case 'expired':
        iconColor = Colors.red[600]!;
        backgroundColor = Colors.red[100]!;
        icon = Icons.error_outline;
        titleText = 'Đã hết hạn';
        break;
      case 'warning':
        iconColor = Colors.red[600]!;
        backgroundColor = Colors.red[100]!;
        icon = Icons.error_outline;
        titleText = 'Tình trạng đăng kiểm';
        break;
      case 'error':
        iconColor = Colors.red[600]!;
        backgroundColor = Colors.red[100]!;
        icon = Icons.error_outline;
        titleText = 'Tình trạng đăng kiểm';
        break;
      default:
        iconColor = Colors.orange[600]!;
        backgroundColor = Colors.white;
        icon = Icons.info_outline;
        titleText = 'Tình trạng đăng kiểm';
    }

    return Padding(
      padding: EdgeInsets.symmetric(horizontal: horizontalPadding),
      child: AnimatedCard(
        margin: EdgeInsets.zero,
        useAdaptiveMargin: false,
        borderRadius: BorderRadius.circular(16),
        onTap: () => context.go('/home/registration-centers'),
        child: Row(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: backgroundColor,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Icon(icon, color: iconColor),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    titleText,
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 4),
                  _buildFormattedMessage(
                    urgentIssue['message'] as String,
                    iconColor,
                    context,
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
    );
  }

  Widget _buildLoadingContent(BuildContext context, double horizontalPadding) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: horizontalPadding),
      child: AnimatedCard(
        margin: EdgeInsets.zero,
        useAdaptiveMargin: false,
        borderRadius: BorderRadius.circular(16),
        child: Row(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: Colors.grey[100],
                borderRadius: BorderRadius.circular(20),
              ),
              child: const SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(strokeWidth: 2),
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Tình trạng đăng kiểm',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Đang kiểm tra trạng thái...',
                    style: Theme.of(
                      context,
                    ).textTheme.bodyMedium?.copyWith(color: Colors.grey[600]),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildErrorContent(BuildContext context, double horizontalPadding) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: horizontalPadding),
      child: AnimatedCard(
        margin: EdgeInsets.zero,
        useAdaptiveMargin: false,
        borderRadius: BorderRadius.circular(16),
        onTap: () => context.go('/home/registration-centers'),
        child: Row(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: Colors.grey[100],
                borderRadius: BorderRadius.circular(20),
              ),
              child: Icon(Icons.info_outline, color: Colors.grey[600]),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Tình trạng đăng kiểm',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Nhấn để đặt lịch đăng kiểm ngay',
                    style: Theme.of(
                      context,
                    ).textTheme.bodyMedium?.copyWith(color: Colors.grey[600]),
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
    );
  }

  Widget _buildFormattedMessage(
    String message,
    Color iconColor,
    BuildContext context,
  ) {
    // Check if message contains time information in parentheses
    final regex = RegExp(r'^(.*?)(\([^)]*\))$');
    final match = regex.firstMatch(message);

    if (match != null) {
      // Split the message into main part and time part
      final mainMessage = match.group(1)?.trim() ?? message;
      final timeInfo = match.group(2) ?? '';

      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            mainMessage,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: iconColor,
              fontSize: 14,
              fontWeight: FontWeight.w600,
            ),
          ),
          if (timeInfo.isNotEmpty) ...[
            const SizedBox(height: 2),
            Text(
              timeInfo,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: iconColor.withValues(alpha: 0.8),
                fontSize: 15,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ],
      );
    } else {
      // If no parentheses found, show as single line
      return Text(
        message,
        style: Theme.of(
          context,
        ).textTheme.bodyMedium?.copyWith(color: iconColor, fontSize: 16),
      );
    }
  }

  void _showAppIntroDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          title: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.primaryContainer,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  Icons.directions_car,
                  color: Theme.of(context).colorScheme.primary,
                  size: 24,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  'Vận tải số',
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: Theme.of(context).colorScheme.primary,
                  ),
                ),
              ),
            ],
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Ứng dụng hỗ trợ thông báo đăng kiểm tiện lợi',
                style: Theme.of(
                  context,
                ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 16),
              _buildFeatureItem(
                context,
                Icons.notification_important,
                'Nhắc nhở trước hạn đăng kiểm',
                'Không bao giờ quên hạn đăng kiểm xe',
              ),
              const SizedBox(height: 12),
              _buildFeatureItem(
                context,
                Icons.security,
                'Quản lý bảo hiểm xe',
                'Theo dõi hạn bảo hiểm dễ dàng',
              ),
              const SizedBox(height: 12),
              _buildFeatureItem(
                context,
                Icons.assignment,
                'Lưu trữ giấy tờ số',
                'Giấy chứng nhận luôn sẵn sàng',
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: Text(
                'Đóng',
                style: TextStyle(
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
              ),
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.of(context).pop();
                context.push('/vehicles/add');
              },
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(
                  horizontal: 24,
                  vertical: 12,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              child: const Text('Thêm xe ngay'),
            ),
          ],
        );
      },
    );
  }

  Widget _buildFeatureItem(
    BuildContext context,
    IconData icon,
    String title,
    String description,
  ) {
    return Row(
      children: [
        Container(
          width: 32,
          height: 32,
          decoration: BoxDecoration(
            color: Theme.of(
              context,
            ).colorScheme.primaryContainer.withValues(alpha: 0.5),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(
            icon,
            size: 18,
            color: Theme.of(context).colorScheme.primary,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: Theme.of(
                  context,
                ).textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 2),
              Text(
                description,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

// Quick Actions Grid Widget
class QuickActionsGrid extends StatelessWidget {
  const QuickActionsGrid({super.key});

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final screenHeight = MediaQuery.of(context).size.height;

    final horizontalPadding = Responsive.getHorizontalPadding(context);
    final crossAxisCount = Responsive.getGridCrossAxisCount(context);

    // Ultra-conservative spacing and higher aspect ratio to prevent overflow
    final crossAxisSpacing = screenWidth < 360
        ? 6.0
        : (screenWidth < 400 ? 8.0 : 12.0);
    final mainAxisSpacing = screenHeight < 600
        ? 6.0
        : (screenHeight < 700 ? 8.0 : 12.0);

    // Adjusted aspect ratio to make cards larger and allow multiline subtitles
    final childAspectRatio = screenHeight < 600
        ? 1.2
        : (screenHeight < 700 ? 1.3 : 1.4);

    return Padding(
      padding: EdgeInsets.symmetric(horizontal: horizontalPadding),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Dịch vụ nhanh',
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.bold,
              fontSize: screenWidth < 360 ? 18 : null,
            ),
          ),
          SizedBox(height: screenHeight < 600 ? 12 : 16),
          GridView.count(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            crossAxisCount: crossAxisCount,
            crossAxisSpacing: crossAxisSpacing,
            mainAxisSpacing: mainAxisSpacing,
            childAspectRatio: childAspectRatio,
            children: [
              _buildQuickActionCard(
                context,
                icon: Icons.directions_car,
                title: 'Quản lý phương tiện',
                subtitle: 'Nhắc lịch đăng kiểm, bảo dưỡng, bảo hiểm',
                color: Theme.of(context).colorScheme.primary,
                onTap: () => context.go('/vehicles'),
              ),
              _buildQuickActionCard(
                context,
                icon: Icons.directions_bus,
                title: 'Tuyến xe buýt',
                subtitle: 'Tra cứu lộ trình',
                color: Theme.of(context).colorScheme.secondary,
                onTap: () => context.go('/bus-routes'),
              ),
              _buildQuickActionCard(
                context,
                icon: Icons.directions_bus,
                title: 'Xe khách',
                subtitle: 'Tuyến xe khách',
                color: Theme.of(context).colorScheme.tertiary,
                onTap: () => context.go('/passenger-routes'),
              ),
              _buildQuickActionCard(
                context,
                icon: Icons.local_taxi,
                title: 'Gọi taxi',
                subtitle: 'Đặt xe nhanh',
                color: Colors.purple,
                onTap: () => context.go('/taxi-companies'),
              ),
              _buildQuickActionCard(
                context,
                icon: Icons.event_available,
                title: 'Đặt lịch đăng kiểm',
                subtitle: 'Đặt lịch nhanh',
                color: Colors.green,
                onTap: () => context.go('/home/registration-centers'),
              ),
              _buildQuickActionCard(
                context,
                icon: Icons.schedule,
                title: 'Lịch hẹn của tôi',
                subtitle: 'Xem lịch đã đặt',
                color: Colors.teal,
                onTap: () => context.go('/home/my-registration-plans'),
              ),
              if (crossAxisCount > 2) ...[
                _buildQuickActionCard(
                  context,
                  icon: Icons.location_on,
                  title: 'Trung tâm đăng kiểm',
                  subtitle: 'Tìm địa điểm',
                  color: Colors.orange,
                  onTap: () => context.go('/home/registration-centers'),
                ),
                _buildQuickActionCard(
                  context,
                  icon: Icons.receipt_long,
                  title: 'Tra cứu phạt',
                  subtitle: 'Kiểm tra vi phạm',
                  color: Colors.red,
                  onTap: () => _showFeatureDialog(context, 'Tra cứu phạt'),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildQuickActionCard(
    BuildContext context, {
    required IconData icon,
    required String title,
    required String subtitle,
    required Color color,
    required VoidCallback onTap,
  }) {
    final screenWidth = MediaQuery.of(context).size.width;
    final screenHeight = MediaQuery.of(context).size.height;

    // Increased sizes to make widgets larger and more prominent
    final iconContainerSize = screenWidth < 360
        ? 36.0
        : (screenWidth < 400 ? 42.0 : 48.0);
    final iconSize = screenWidth < 360
        ? 20.0
        : (screenWidth < 400 ? 24.0 : 28.0);
    final titleFontSize = screenWidth < 360
        ? 12.0
        : (screenWidth < 400 ? 13.0 : 14.0);
    final subtitleFontSize = screenWidth < 360
        ? 10.0
        : (screenWidth < 400 ? 11.0 : 12.0);

    // Increased spacing to make widgets feel more spacious
    final primarySpacing = screenHeight < 600
        ? 6.0
        : (screenHeight < 700 ? 8.0 : 10.0);
    final secondarySpacing = screenHeight < 600 ? 3.0 : 4.0;
    final cardPadding = screenWidth < 360 ? 6.0 : 8.0;

    return AnimatedCard(
      onTap: onTap,
      useAdaptiveMargin: false, // Disable adaptive margin to prevent overflow
      useAdaptivePadding: false, // Disable adaptive padding to prevent overflow
      margin: EdgeInsets.zero, // No margin for grid items
      padding: EdgeInsets.all(cardPadding), // Use only our custom padding
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: iconContainerSize,
            height: iconContainerSize,
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(iconContainerSize / 2),
            ),
            child: Icon(icon, size: iconSize, color: color),
          ),
          SizedBox(height: primarySpacing),
          Text(
            title,
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w600,
              fontSize: titleFontSize,
              height: 1.0, // Tighter line height
            ),
            textAlign: TextAlign.center,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          SizedBox(height: secondarySpacing),
          Text(
            subtitle,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
              color: Theme.of(context).colorScheme.onSurfaceVariant,
              fontSize: subtitleFontSize,
              height: 1.2, // Slightly more line height for readability
            ),
            textAlign: TextAlign.center,
            maxLines: 2, // Allow 2 lines for subtitle
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }

  void _showFeatureDialog(BuildContext context, String feature) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(feature),
        content: Text('Tính năng $feature đang được phát triển.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }
}

// Placeholder Tab Content Widgets
class VehiclesTabContent extends StatelessWidget {
  const VehiclesTabContent({super.key});

  @override
  Widget build(BuildContext context) {
    return const Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.directions_car, size: 64, color: Colors.grey),
          SizedBox(height: 16),
          Text('Quản lý phương tiện', style: TextStyle(fontSize: 18)),
          SizedBox(height: 8),
          Text(
            'Tính năng đang phát triển',
            style: TextStyle(color: Colors.grey),
          ),
        ],
      ),
    );
  }
}

class TransportServicesTabContent extends StatelessWidget {
  const TransportServicesTabContent({super.key});

  @override
  Widget build(BuildContext context) {
    return const Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.directions_bus, size: 64, color: Colors.grey),
          SizedBox(height: 16),
          Text('Dịch vụ vận tải', style: TextStyle(fontSize: 18)),
          SizedBox(height: 8),
          Text(
            'Tính năng đang phát triển',
            style: TextStyle(color: Colors.grey),
          ),
        ],
      ),
    );
  }
}

// Profile Quick Access Widget
class ProfileQuickAccess extends ConsumerStatefulWidget {
  const ProfileQuickAccess({super.key});

  @override
  ConsumerState<ProfileQuickAccess> createState() => _ProfileQuickAccessState();
}

class _ProfileQuickAccessState extends ConsumerState<ProfileQuickAccess> {
  @override
  void initState() {
    super.initState();
    // Load profile data when widget initializes
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        ref.read(profileControllerProvider.notifier).loadProfile();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final horizontalPadding = Responsive.getHorizontalPadding(context);
    final profileState = ref.watch(profileControllerProvider);

    return Padding(
      padding: EdgeInsets.symmetric(horizontal: horizontalPadding),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Giấy tờ cá nhân',
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.bold,
              fontSize: screenWidth < 360 ? 18 : null,
            ),
          ),
          SizedBox(height: screenWidth < 360 ? 12 : 16),
          _buildProfileCard(context, profileState),
        ],
      ),
    );
  }

  Widget _buildProfileCard(BuildContext context, ProfileState profileState) {
    final screenWidth = MediaQuery.of(context).size.width;
    final screenHeight = MediaQuery.of(context).size.height;

    // Adaptive sizes
    final avatarSize = screenWidth < 360 ? 50.0 : 60.0;
    final horizontalSpacing = screenWidth < 360 ? 12.0 : 16.0;
    final verticalSpacing = screenHeight < 600 ? 16.0 : 20.0;
    final buttonSpacing = screenWidth < 360 ? 8.0 : 12.0;

    return AnimatedCard(
      onTap: () => context.push('/profile'),
      child: profileState.isLoading
          ? Padding(
              padding: EdgeInsets.all(screenWidth < 360 ? 16 : 20),
              child: const Center(child: CircularProgressIndicator()),
            )
          : profileState.hasError
          ? Padding(
              padding: EdgeInsets.all(screenWidth < 360 ? 16 : 20),
              child: Column(
                children: [
                  Icon(
                    Icons.error_outline,
                    color: Theme.of(context).colorScheme.error,
                    size: screenWidth < 360 ? 28 : 32,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Không thể tải thông tin hồ sơ',
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      fontSize: screenWidth < 360 ? 13 : null,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 8),
                  TextButton(
                    onPressed: () => ref
                        .read(profileControllerProvider.notifier)
                        .loadProfile(),
                    child: const Text('Thử lại'),
                  ),
                ],
              ),
            )
          : Column(
              children: [
                // Profile header with avatar and basic info
                Row(
                  children: [
                    Container(
                      width: avatarSize,
                      height: avatarSize,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: LinearGradient(
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                          colors: [
                            Theme.of(context).colorScheme.primary,
                            Theme.of(context).colorScheme.primaryContainer,
                          ],
                        ),
                      ),
                      child: Icon(
                        Icons.person,
                        color: Colors.white,
                        size: avatarSize * 0.53, // Proportional icon size
                      ),
                    ),
                    SizedBox(width: horizontalSpacing),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            profileState.profile?.fullName ?? 'Chưa cập nhật',
                            style: Theme.of(context).textTheme.titleMedium
                                ?.copyWith(
                                  fontWeight: FontWeight.w600,
                                  fontSize: screenWidth < 360 ? 14 : null,
                                ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          const SizedBox(height: 4),
                          Text(
                            profileState.profile?.phone ??
                                'Chưa có số điện thoại',
                            style: Theme.of(context).textTheme.bodyMedium
                                ?.copyWith(
                                  color: Theme.of(
                                    context,
                                  ).colorScheme.onSurfaceVariant,
                                  fontSize: screenWidth < 360 ? 12 : null,
                                ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ),
                    ),
                    Icon(
                      Icons.arrow_forward_ios,
                      size: screenWidth < 360 ? 14 : 16,
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                    ),
                  ],
                ),
                SizedBox(height: verticalSpacing),
                // Quick action buttons
                Row(
                  children: [
                    Expanded(
                      child: _buildQuickActionButton(
                        context,
                        icon: Icons.person_outline,
                        label: 'Thông tin',
                        onTap: () => context.push('/profile'),
                      ),
                    ),
                    SizedBox(width: buttonSpacing),
                    Expanded(
                      child: _buildQuickActionButton(
                        context,
                        icon: Icons.credit_card,
                        label: 'Giấy phép',
                        onTap: () =>
                            context.push('/profile/driver-license/list'),
                      ),
                    ),
                  ],
                ),
              ],
            ),
    );
  }

  Widget _buildQuickActionButton(
    BuildContext context, {
    required IconData icon,
    required String label,
    required VoidCallback onTap,
  }) {
    final screenWidth = MediaQuery.of(context).size.width;
    final screenHeight = MediaQuery.of(context).size.height;

    // Adaptive sizes
    final verticalPadding = screenHeight < 600 ? 12.0 : 16.0;
    final horizontalPadding = screenWidth < 360 ? 6.0 : 8.0;
    final iconSize = screenWidth < 360 ? 20.0 : 24.0;
    final fontSize = screenWidth < 360 ? 11.0 : null;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: EdgeInsets.symmetric(
          vertical: verticalPadding,
          horizontal: horizontalPadding,
        ),
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.surfaceContainerHighest,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              color: Theme.of(context).colorScheme.primary,
              size: iconSize,
            ),
            const SizedBox(height: 8),
            Text(
              label,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                fontWeight: FontWeight.w500,
                fontSize: fontSize,
              ),
              textAlign: TextAlign.center,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }
}

class ProfileTabContent extends StatelessWidget {
  const ProfileTabContent({super.key});

  @override
  Widget build(BuildContext context) {
    // Return the actual ProfilePage without the AppBar
    return const ProfilePage();
  }
}

// Partner Banner Widget - Displays promotional banner for partners
class PartnerBanner extends StatelessWidget {
  const PartnerBanner({super.key});

  @override
  Widget build(BuildContext context) {
    final horizontalPadding = Responsive.getHorizontalPadding(context);
    final screenWidth = MediaQuery.of(context).size.width;

    return Padding(
      padding: EdgeInsets.symmetric(horizontal: horizontalPadding),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(16),
        child: InkWell(
          onTap: () {
            _showPartnerDialog(context);
          },
          child: Container(
            width: double.infinity,
            constraints: BoxConstraints(
              minHeight: screenWidth < 360 ? 100 : 110,
            ),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [Colors.orange.shade400, Colors.orange.shade600],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
            ),
            child: Stack(
              children: [
                // Background pattern
                Positioned(
                  right: -20,
                  top: -20,
                  child: Container(
                    width: 150,
                    height: 150,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: Colors.white.withAlpha(25),
                    ),
                  ),
                ),
                Positioned(
                  right: 60,
                  bottom: -30,
                  child: Container(
                    width: 100,
                    height: 100,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: Colors.white.withAlpha(25),
                    ),
                  ),
                ),
                // Content
                Padding(
                  padding: EdgeInsets.symmetric(
                    horizontal: screenWidth < 360 ? 16 : 20,
                    vertical: screenWidth < 360 ? 10 : 12,
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisAlignment: MainAxisAlignment.center,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 4,
                              ),
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(4),
                              ),
                              child: Text(
                                'ĐỐI TÁC',
                                style: TextStyle(
                                  color: Colors.orange.shade800,
                                  fontSize: screenWidth < 360 ? 9 : 10,
                                  fontWeight: FontWeight.bold,
                                  letterSpacing: 0.5,
                                ),
                              ),
                            ),
                            SizedBox(height: screenWidth < 360 ? 6 : 8),
                            Flexible(
                              child: Text(
                                'Hãy liên hệ với chúng tôi để trở thành đối tác ngay hôm nay',
                                style: Theme.of(context).textTheme.titleMedium
                                    ?.copyWith(
                                      color: Colors.white,
                                      fontWeight: FontWeight.bold,
                                      fontSize: screenWidth < 360
                                          ? 11
                                          : (screenWidth < 400 ? 12 : 14),
                                      height: 1.2,
                                    ),
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                            SizedBox(height: screenWidth < 360 ? 4 : 6),
                            Container(
                              padding: EdgeInsets.symmetric(
                                horizontal: screenWidth < 360 ? 6 : 8,
                                vertical: screenWidth < 360 ? 3 : 4,
                              ),
                              decoration: BoxDecoration(
                                color: Colors.white.withAlpha(200),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(
                                    Icons.touch_app,
                                    size: screenWidth < 360 ? 12 : 14,
                                    color: Colors.orange.shade800,
                                  ),
                                  SizedBox(width: screenWidth < 360 ? 3 : 4),
                                  Text(
                                    'Click ngay',
                                    style: TextStyle(
                                      color: Colors.orange.shade800,
                                      fontSize: screenWidth < 360 ? 10 : 11,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                      SizedBox(width: screenWidth < 360 ? 10 : 12),
                      // Partner icon
                      Container(
                        width: screenWidth < 360
                            ? 55
                            : (screenWidth < 400 ? 60 : 70),
                        height: screenWidth < 360
                            ? 55
                            : (screenWidth < 400 ? 60 : 70),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(12),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withAlpha(25),
                              blurRadius: 8,
                              offset: const Offset(0, 2),
                            ),
                          ],
                        ),
                        child: Center(
                          child: Icon(
                            Icons.handshake,
                            size: screenWidth < 360 ? 32 : 38,
                            color: Colors.orange.shade700,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _showPartnerDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (BuildContext dialogContext) {
        return Dialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          child: Container(
            constraints: const BoxConstraints(maxWidth: 500),
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Colors.orange.shade50,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Icon(
                        Icons.handshake,
                        color: Colors.orange.shade700,
                        size: 28,
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Text(
                        'Liên hệ hợp tác',
                        style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.bold,
                          color: Colors.orange.shade800,
                        ),
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.close),
                      onPressed: () => Navigator.of(dialogContext).pop(),
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                Text(
                  'Đội ngũ "Vận tải số" luôn hoan nghênh, trân trọng mọi đóng góp, hợp tác và đồng hành cùng các bạn.',
                  style: Theme.of(
                    context,
                  ).textTheme.bodyLarge?.copyWith(height: 1.5),
                ),
                const SizedBox(height: 16),
                Text(
                  'Sự hợp tác này không chỉ giúp chúng tôi nâng cao chất lượng dịch vụ, phát triển hệ thống mà còn góp phần quan trọng vào sự an toàn giao thông & bảo vệ môi trường chung cho đô thị. Chúng tôi cần bạn để cùng xây dựng mối quan hệ hợp tác bền vững.',
                  style: Theme.of(
                    context,
                  ).textTheme.bodyLarge?.copyWith(height: 1.5),
                ),
                const SizedBox(height: 24),
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.orange.shade50,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: Colors.orange.shade200, width: 1),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Mọi thông tin xin liên hệ:',
                        style: Theme.of(context).textTheme.titleMedium
                            ?.copyWith(
                              fontWeight: FontWeight.bold,
                              color: Colors.orange.shade900,
                            ),
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Icon(
                            Icons.email,
                            size: 20,
                            color: Colors.orange.shade700,
                          ),
                          const SizedBox(width: 8),
                          Text(
                            'Email:',
                            style: Theme.of(context).textTheme.bodyMedium
                                ?.copyWith(fontWeight: FontWeight.w600),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: SelectableText(
                              'vantaiso.app@gmail.com',
                              style: Theme.of(context).textTheme.bodyMedium
                                  ?.copyWith(
                                    color: Colors.blue.shade700,
                                    decoration: TextDecoration.underline,
                                  ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () => Navigator.of(dialogContext).pop(),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.orange.shade600,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: const Text(
                      'Đóng',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

// Premium Banner Widget
class PremiumBanner extends ConsumerWidget {
  const PremiumBanner({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isPremiumAsync = ref.watch(isPremiumUserProvider);

    return isPremiumAsync.when(
      data: (isPremium) {
        // Don't show banner if user is already premium
        if (isPremium) return const SizedBox.shrink();

        return _buildBanner(context);
      },
      loading: () => const SizedBox.shrink(),
      error: (_, __) => const SizedBox.shrink(),
    );
  }

  Widget _buildBanner(BuildContext context) {
    final horizontalPadding = Responsive.getHorizontalPadding(context);
    final theme = Theme.of(context);

    return Padding(
      padding: EdgeInsets.symmetric(horizontal: horizontalPadding),
      child: InkWell(
        onTap: () {
          context.push('/profile/premium');
        },
        borderRadius: BorderRadius.circular(12),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                theme.colorScheme.primaryContainer,
                theme.colorScheme.tertiaryContainer,
              ],
            ),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: Colors.amber.shade700,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Icon(
                  Icons.workspace_premium,
                  color: Colors.white,
                  size: 20,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  'Nâng cấp Premium',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              const SizedBox(width: 8),
              Icon(
                Icons.arrow_forward_ios,
                size: 16,
                color: theme.colorScheme.onSurface.withValues(alpha: 0.5),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
