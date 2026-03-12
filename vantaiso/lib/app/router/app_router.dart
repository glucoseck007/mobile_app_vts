import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:vantaiso/core/session/session_provider.dart';
import 'package:vantaiso/core/utils/navigation_service.dart';
import 'package:vantaiso/features/auth/presentation/pages/login_page.dart';
import 'package:vantaiso/features/auth/presentation/pages/register_page.dart';
import 'package:vantaiso/features/auth/presentation/pages/forgot_password_page.dart';
import 'package:vantaiso/features/auth/presentation/pages/verify_otp_page.dart';
import 'package:vantaiso/features/home/presentation/home_page.dart';
import 'package:vantaiso/features/profile/presentation/pages/profile_page.dart';
import 'package:vantaiso/features/profile/presentation/pages/driver_license_page.dart';
import 'package:vantaiso/features/profile/presentation/pages/driver_license_list_page.dart';
import 'package:vantaiso/features/profile/presentation/pages/driver_license_detail_page.dart';
import 'package:vantaiso/features/profile/presentation/pages/driver_license_edit_page.dart';
import 'package:vantaiso/features/profile/presentation/pages/vehicle_registration_list_page.dart';
import 'package:vantaiso/features/profile/presentation/pages/vehicle_registration_upload_page.dart';
import 'package:vantaiso/features/profile/presentation/pages/vehicle_registration_detail_page.dart'
    as profile_reg_detail;
import 'package:vantaiso/features/profile/presentation/pages/vehicle_registration_edit_page.dart';
import 'package:vantaiso/features/profile/domain/entities/my_vehicle_registration.dart';
import 'package:vantaiso/features/profile/domain/entities/driver_license.dart';
import 'package:vantaiso/features/vehicles/domain/entities/vehicle.dart';
import 'package:vantaiso/features/vehicles/domain/entities/vehicle_registration.dart';
import 'package:vantaiso/features/vehicles/presentation/pages/vehicles_page.dart';
import 'package:vantaiso/features/vehicles/presentation/pages/vehicle_detail_page.dart';
import 'package:vantaiso/features/vehicles/presentation/pages/add_vehicle_page.dart';
import 'package:vantaiso/features/vehicles/presentation/pages/vehicle_registration_detail_page.dart';
import 'package:vantaiso/features/vehicles/presentation/pages/vehicle_registration_update_page.dart';
import 'package:vantaiso/features/vehicles/presentation/pages/vehicle_insurance_detail_page.dart';
import 'package:vantaiso/features/vehicles/presentation/pages/vehicle_maintenance_detail_page.dart';
import 'package:vantaiso/features/registration_centers/presentation/pages/registration_centers_page.dart';
import 'package:vantaiso/features/registration_plans/presentation/pages/my_registration_plans_page.dart';
import 'package:vantaiso/features/lookup/presentation/pages/lookup_page.dart';
import 'package:vantaiso/features/bus_routes/presentation/pages/bus_routes_page.dart';
import 'package:vantaiso/features/bus_routes/presentation/pages/bus_route_detail_page.dart';
import 'package:vantaiso/features/bus_routes/presentation/pages/bus_schedules_page.dart';
import 'package:vantaiso/features/bus_routes/domain/models/bus_route.dart';
import 'package:vantaiso/features/taxi/presentation/pages/taxi_companies_page.dart';
import 'package:vantaiso/features/passenger_routes/presentation/pages/passenger_routes_page.dart';
import 'package:vantaiso/features/administrative_units/presentation/pages/administrative_units_page.dart';
import 'package:vantaiso/features/administrative_guides/presentation/pages/administrative_guides_page.dart';
import 'package:vantaiso/features/notifications/presentation/pages/notification_settings_page.dart';
import 'package:vantaiso/features/notifications/presentation/pages/notifications_list_page.dart';
import 'package:vantaiso/features/payment/presentation/screens/premium_upgrade_screen.dart';
import 'package:vantaiso/app/widgets/app_drawer.dart';
import 'package:vantaiso/core/widgets/banner_ad_widget.dart';

// Bottom Navigation Shell
class BottomNavigationShell extends StatefulWidget {
  final Widget child;
  final GoRouterState state;

  const BottomNavigationShell({
    super.key,
    required this.child,
    required this.state,
  });

  @override
  State<BottomNavigationShell> createState() => _BottomNavigationShellState();
}

class _BottomNavigationShellState extends State<BottomNavigationShell> {
  DateTime? _lastNavigationTime;
  static const _navigationDebounceTime = Duration(milliseconds: 500);

  bool _isDeepNavigationReturn(
    String currentLocation,
    String targetRoute,
    int index,
  ) {
    // Check if we're coming from a deep nested route (3+ levels) back to a main tab
    final currentSegments = currentLocation
        .split('/')
        .where((s) => s.isNotEmpty)
        .toList();
    final targetSegments = targetRoute
        .split('/')
        .where((s) => s.isNotEmpty)
        .toList();

    // If current route has 3+ segments and target is main tab, it's a deep navigation return
    if (currentSegments.length >= 3 && targetSegments.length <= 1) {
      return true;
    }

    // If navigating from any detail page (contains 'detail', 'registration', 'insurance', 'maintenance')
    // back to main tabs
    final isFromDetailPage =
        currentLocation.contains('/detail') ||
        currentLocation.contains('/registration') ||
        currentLocation.contains('/insurance') ||
        currentLocation.contains('/maintenance') ||
        currentLocation.contains('/upload');

    return isFromDetailPage && targetSegments.length <= 1;
  }

  void _handleNavigation(int index) {
    final now = DateTime.now();

    // Debounce navigation to prevent rapid navigation issues
    if (_lastNavigationTime != null &&
        now.difference(_lastNavigationTime!) < _navigationDebounceTime) {
      return;
    }

    _lastNavigationTime = now;

    // Only navigate if not already on the target route
    final currentLocation = widget.state.matchedLocation;
    String targetRoute;

    switch (index) {
      case 0:
        targetRoute = '/home';
        break;
      case 1:
        targetRoute = '/vehicles';
        break;
      case 2:
        targetRoute = '/profile';
        break;
      default:
        return;
    }

    // Check if we're navigating from a deep nested route back to a main tab
    final isDeepNavigationReturn = _isDeepNavigationReturn(
      currentLocation,
      targetRoute,
      index,
    );

    // Don't navigate if already on the exact target route (not sub-routes)
    if (currentLocation == targetRoute && _calculateSelectedIndex() == index) {
      return;
    }

    // For deep navigation returns, ensure clean navigation
    if (mounted) {
      if (isDeepNavigationReturn) {
        // Clear any potential navigation conflicts by using go with replacement
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted) {
            context.go(targetRoute);
          }
        });
      } else {
        context.go(targetRoute);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      drawer: const AppDrawer(),
      body: Column(
        children: [
          // Main content takes remaining space
          Expanded(child: widget.child),
          // Persistent banner ad above bottom navigation
          const BannerAdWidget(),
        ],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _calculateSelectedIndex(),
        onDestinationSelected: _handleNavigation,
        elevation: 8,
        backgroundColor: Theme.of(context).colorScheme.surface,
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home),
            label: 'Trang chủ',
          ),
          NavigationDestination(
            icon: Icon(Icons.directions_car_outlined),
            selectedIcon: Icon(Icons.directions_car),
            label: 'Phương tiện',
          ),
          NavigationDestination(
            icon: Icon(Icons.person_outline),
            selectedIcon: Icon(Icons.person),
            label: 'Hồ sơ',
          ),
        ],
      ),
    );
  }

  int _calculateSelectedIndex() {
    final location = widget.state.matchedLocation;
    if (location.startsWith('/home') || location == '/') return 0;
    if (location.startsWith('/vehicles')) return 1;
    if (location.startsWith('/profile')) return 2;
    return 0;
  }
}

/// Custom slide transition for all pages
Page<T> _buildSlideTransitionPage<T extends Object?>(
  BuildContext context,
  GoRouterState state,
  Widget child,
) {
  return CustomTransitionPage<T>(
    key: state.pageKey,
    child: child,
    transitionDuration: const Duration(milliseconds: 300),
    reverseTransitionDuration: const Duration(milliseconds: 300),
    transitionsBuilder: (context, animation, secondaryAnimation, child) {
      // Slide from right to left for forward navigation
      // The reverse animation automatically handles backward navigation

      const forwardBegin = Offset(1.0, 0.0); // Start from right
      const end = Offset.zero;
      const curve = Curves.easeInOut;

      // For the main animation (the page being shown)
      var tween = Tween(
        begin: forwardBegin,
        end: end,
      ).chain(CurveTween(curve: curve));

      var slideAnimation = animation.drive(tween);

      return SlideTransition(position: slideAnimation, child: child);
    },
  );
}

/// Expose router as a provider so it reacts to session changes.
final appRouterProvider = Provider<GoRouter>((ref) {
  final session = ref.watch(sessionProvider);

  return GoRouter(
    navigatorKey: NavigationService.navigatorKey,
    initialLocation: '/',
    debugLogDiagnostics: true,
    routes: [
      // Auth routes (without bottom navigation)
      GoRoute(
        path: '/auth/login',
        pageBuilder: (context, state) =>
            _buildSlideTransitionPage(context, state, const LoginPage()),
      ),
      GoRoute(
        path: '/auth/register',
        pageBuilder: (context, state) =>
            _buildSlideTransitionPage(context, state, const RegisterPage()),
      ),
      GoRoute(
        path: '/auth/forgot-password',
        pageBuilder: (context, state) => _buildSlideTransitionPage(
          context,
          state,
          const ForgotPasswordPage(),
        ),
      ),
      GoRoute(
        path: '/auth/verify-otp',
        pageBuilder: (context, state) {
          final email = state.uri.queryParameters['email'] ?? '';
          final autoSendOtp =
              state.uri.queryParameters['autoSendOtp'] == 'true';
          return _buildSlideTransitionPage(
            context,
            state,
            VerifyOtpPage(email: email, autoSendOtp: autoSendOtp),
          );
        },
      ),

      // Administrative guides routes
      GoRoute(
        path: '/administrative-guides',
        pageBuilder: (context, state) => _buildSlideTransitionPage(
          context,
          state,
          const AdministrativeGuidesPage(),
        ),
      ),

      // Registration plans detail route (for notifications)
      GoRoute(
        path: '/plans/:id',
        pageBuilder: (context, state) {
          // For now, redirect to my-registration-plans page
          // You can create a specific plan detail page later
          return _buildSlideTransitionPage(
            context,
            state,
            const MyRegistrationPlansPage(),
          );
        },
      ),

      // Notifications list route (for bell icon)
      GoRoute(
        path: '/notifications',
        pageBuilder: (context, state) => _buildSlideTransitionPage(
          context,
          state,
          const NotificationsListPage(),
        ),
      ),

      // Main app with persistent bottom navigation
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) {
          return BottomNavigationShell(state: state, child: navigationShell);
        },
        branches: [
          // Home branch
          StatefulShellBranch(
            routes: [
              GoRoute(path: '/', redirect: (context, state) => '/home'),
              GoRoute(
                path: '/home',
                pageBuilder: (context, state) =>
                    _buildSlideTransitionPage(context, state, const HomePage()),
                routes: [
                  GoRoute(
                    path: 'registration-centers',
                    pageBuilder: (context, state) => _buildSlideTransitionPage(
                      context,
                      state,
                      const RegistrationCentersPage(),
                    ),
                  ),
                  GoRoute(
                    path: 'my-registration-plans',
                    pageBuilder: (context, state) => _buildSlideTransitionPage(
                      context,
                      state,
                      const MyRegistrationPlansPage(),
                    ),
                  ),
                  GoRoute(
                    path: 'lookup',
                    pageBuilder: (context, state) => _buildSlideTransitionPage(
                      context,
                      state,
                      const LookupPage(),
                    ),
                    routes: [
                      GoRoute(
                        path: 'administrative-units',
                        pageBuilder: (context, state) =>
                            _buildSlideTransitionPage(
                              context,
                              state,
                              const AdministrativeUnitsPage(),
                            ),
                      ),
                    ],
                  ),
                ],
              ),
              GoRoute(
                path: '/bus-routes',
                pageBuilder: (context, state) => _buildSlideTransitionPage(
                  context,
                  state,
                  const BusRoutesPage(),
                ),
                routes: [
                  GoRoute(
                    path: 'detail',
                    pageBuilder: (context, state) {
                      final busRoute = state.extra as BusRoute;
                      return _buildSlideTransitionPage(
                        context,
                        state,
                        BusRouteDetailPage(busRoute: busRoute),
                      );
                    },
                  ),
                  GoRoute(
                    path: 'schedules',
                    pageBuilder: (context, state) {
                      final busRoute = state.extra as BusRoute;
                      return _buildSlideTransitionPage(
                        context,
                        state,
                        BusSchedulesPage(busRoute: busRoute),
                      );
                    },
                  ),
                ],
              ),
              GoRoute(
                path: '/passenger-routes',
                pageBuilder: (context, state) => _buildSlideTransitionPage(
                  context,
                  state,
                  const PassengerRoutesPage(),
                ),
              ),
              GoRoute(
                path: '/taxi-companies',
                pageBuilder: (context, state) => _buildSlideTransitionPage(
                  context,
                  state,
                  const TaxiCompaniesPage(),
                ),
              ),
            ],
          ),

          // Vehicles branch
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/vehicles',
                pageBuilder: (context, state) => _buildSlideTransitionPage(
                  context,
                  state,
                  const VehiclesPage(),
                ),
                routes: [
                  GoRoute(
                    path: 'add',
                    pageBuilder: (context, state) => _buildSlideTransitionPage(
                      context,
                      state,
                      const AddVehiclePage(),
                    ),
                  ),
                  GoRoute(
                    path: ':vehicleId',
                    pageBuilder: (context, state) {
                      final vehicleId =
                          int.tryParse(
                            state.pathParameters['vehicleId'] ?? '0',
                          ) ??
                          0;
                      return _buildSlideTransitionPage(
                        context,
                        state,
                        VehicleDetailPage(vehicleId: vehicleId),
                      );
                    },
                    routes: [
                      GoRoute(
                        path: 'registration',
                        pageBuilder: (context, state) {
                          final vehicleId =
                              int.tryParse(
                                state.pathParameters['vehicleId'] ?? '0',
                              ) ??
                              0;
                          final plateNumber =
                              state.uri.queryParameters['plate'] ?? '';
                          final editMode =
                              state.uri.queryParameters['edit'] == 'true';
                          return _buildSlideTransitionPage(
                            context,
                            state,
                            VehicleRegistrationDetailPage(
                              vehicleId: vehicleId,
                              plateNumber: plateNumber,
                              initialEditMode: editMode,
                            ),
                          );
                        },
                        routes: [
                          GoRoute(
                            path: 'update',
                            pageBuilder: (context, state) {
                              final vehicleId =
                                  state.pathParameters['vehicleId'] ?? '0';
                              final initialRegistration =
                                  state.extra as VehicleRegistration?;
                              return _buildSlideTransitionPage(
                                context,
                                state,
                                VehicleRegistrationUpdatePage(
                                  vehicleId: vehicleId,
                                  initialRegistration: initialRegistration,
                                ),
                              );
                            },
                          ),
                        ],
                      ),
                      GoRoute(
                        path: 'insurance',
                        pageBuilder: (context, state) {
                          final vehicleId =
                              int.tryParse(
                                state.pathParameters['vehicleId'] ?? '0',
                              ) ??
                              0;
                          final plateNumber =
                              state.uri.queryParameters['plate'] ?? '';
                          final editMode =
                              state.uri.queryParameters['edit'] == 'true';
                          return _buildSlideTransitionPage(
                            context,
                            state,
                            VehicleInsuranceDetailPage(
                              vehicleId: vehicleId,
                              plateNumber: plateNumber,
                              initialEditMode: editMode,
                            ),
                          );
                        },
                      ),
                      GoRoute(
                        path: 'maintenance',
                        pageBuilder: (context, state) {
                          final vehicleId =
                              int.tryParse(
                                state.pathParameters['vehicleId'] ?? '0',
                              ) ??
                              0;
                          final plateNumber =
                              state.uri.queryParameters['plate'] ?? '';
                          return _buildSlideTransitionPage(
                            context,
                            state,
                            VehicleMaintenanceDetailPage(
                              vehicleId: vehicleId,
                              plateNumber: plateNumber,
                            ),
                          );
                        },
                      ),
                    ],
                  ),
                ],
              ),
            ],
          ),

          // Transport branch (placeholder)
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/transport',
                pageBuilder: (context, state) => _buildSlideTransitionPage(
                  context,
                  state,
                  const Scaffold(
                    body: Center(child: Text('Transport Page - Coming Soon')),
                  ),
                ),
              ),
            ],
          ),

          // Profile branch
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/profile',
                pageBuilder: (context, state) => _buildSlideTransitionPage(
                  context,
                  state,
                  const ProfilePage(),
                ),
                routes: [
                  GoRoute(
                    path: 'driver-license',
                    pageBuilder: (context, state) => _buildSlideTransitionPage(
                      context,
                      state,
                      const DriverLicensePage(),
                    ),
                    routes: [
                      GoRoute(
                        path: 'list',
                        pageBuilder: (context, state) =>
                            _buildSlideTransitionPage(
                              context,
                              state,
                              const DriverLicenseListPage(),
                            ),
                      ),
                      GoRoute(
                        path: 'detail',
                        pageBuilder: (context, state) {
                          final license = state.extra as DriverLicense?;
                          if (license == null) {
                            return _buildSlideTransitionPage(
                              context,
                              state,
                              const DriverLicenseListPage(),
                            );
                          }
                          return _buildSlideTransitionPage(
                            context,
                            state,
                            DriverLicenseDetailPage(license: license),
                          );
                        },
                      ),
                      GoRoute(
                        path: 'create',
                        pageBuilder: (context, state) =>
                            _buildSlideTransitionPage(
                              context,
                              state,
                              const DriverLicenseEditPage(),
                            ),
                      ),
                      GoRoute(
                        path: 'edit',
                        pageBuilder: (context, state) {
                          final license = state.extra as DriverLicense?;
                          return _buildSlideTransitionPage(
                            context,
                            state,
                            DriverLicenseEditPage(license: license),
                          );
                        },
                      ),
                    ],
                  ),
                  GoRoute(
                    path: 'vehicle-registration',
                    pageBuilder: (context, state) => _buildSlideTransitionPage(
                      context,
                      state,
                      const VehicleRegistrationListPage(),
                    ),
                    routes: [
                      GoRoute(
                        path: 'list',
                        pageBuilder: (context, state) =>
                            _buildSlideTransitionPage(
                              context,
                              state,
                              const VehicleRegistrationListPage(),
                            ),
                      ),
                      GoRoute(
                        path: 'upload',
                        pageBuilder: (context, state) {
                          final vehicle = state.extra as Vehicle?;
                          if (vehicle == null) {
                            return _buildSlideTransitionPage(
                              context,
                              state,
                              const VehicleRegistrationListPage(),
                            );
                          }
                          return _buildSlideTransitionPage(
                            context,
                            state,
                            VehicleRegistrationUploadPage(vehicle: vehicle),
                          );
                        },
                      ),
                      GoRoute(
                        path: 'detail',
                        pageBuilder: (context, state) {
                          final registration =
                              state.extra as MyVehicleRegistration?;
                          if (registration == null) {
                            return _buildSlideTransitionPage(
                              context,
                              state,
                              const VehicleRegistrationListPage(),
                            );
                          }
                          return _buildSlideTransitionPage(
                            context,
                            state,
                            profile_reg_detail.VehicleRegistrationDetailPage(
                              registration: registration,
                            ),
                          );
                        },
                      ),
                      GoRoute(
                        path: 'edit',
                        pageBuilder: (context, state) {
                          final registration =
                              state.extra as MyVehicleRegistration?;
                          if (registration == null) {
                            return _buildSlideTransitionPage(
                              context,
                              state,
                              const VehicleRegistrationListPage(),
                            );
                          }
                          return _buildSlideTransitionPage(
                            context,
                            state,
                            VehicleRegistrationEditPage(
                              registration: registration,
                            ),
                          );
                        },
                      ),
                    ],
                  ),
                  GoRoute(
                    path: 'notifications',
                    pageBuilder: (context, state) => _buildSlideTransitionPage(
                      context,
                      state,
                      const NotificationSettingsPage(),
                    ),
                  ),
                  GoRoute(
                    path: 'premium',
                    pageBuilder: (context, state) => _buildSlideTransitionPage(
                      context,
                      state,
                      const PremiumUpgradeScreen(),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    ],
    redirect: (context, state) {
      final isLoggedIn = session != null;
      final isOnAuthRoute = state.matchedLocation.startsWith('/auth');

      // Not logged in → redirect to login
      if (!isLoggedIn && !isOnAuthRoute) {
        return '/auth/login';
      }

      // Logged in but tries to go to auth routes → redirect to home
      if (isLoggedIn && isOnAuthRoute) {
        return '/home';
      }

      // No redirect needed
      return null;
    },
    errorBuilder: (context, state) =>
        Scaffold(body: Center(child: Text(state.error.toString()))),
  );
});
