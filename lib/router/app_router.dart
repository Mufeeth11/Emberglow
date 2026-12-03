import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../providers/role_provider.dart';
import '../screens/attendance_screen.dart';
import '../screens/fee_defaulters_screen.dart';
import '../screens/home_shell_screen.dart';
import '../screens/notices_screen.dart';
import '../widgets/access_denied_dialog.dart';

/// Named route paths used across the HiSkool application.
abstract final class AppRoutes {
  static const String attendance = '/attendance';
  static const String notices = '/notices';
  static const String feeDefaulters = '/fee-defaulters';
}

/// Builds the application's [GoRouter] with a role-based redirect guard
/// protecting admin-only routes.
GoRouter createAppRouter({
  required RoleProvider roleProvider,
  GlobalKey<NavigatorState>? navigatorKey,
}) {
  final rootNavigatorKey = navigatorKey ?? GlobalKey<NavigatorState>();
  var isDialogScheduled = false;

  return GoRouter(
    navigatorKey: rootNavigatorKey,
    initialLocation: AppRoutes.attendance,
    refreshListenable: roleProvider,
    redirect: (BuildContext context, GoRouterState state) {
      final location = state.matchedLocation;

      if (location == '/' || location.isEmpty) {
        return AppRoutes.attendance;
      }

      if (location == AppRoutes.feeDefaulters && !roleProvider.isAdmin) {
        if (!isDialogScheduled) {
          isDialogScheduled = true;
          WidgetsBinding.instance.addPostFrameCallback((_) {
            isDialogScheduled = false;
            final dialogContext = rootNavigatorKey.currentContext;
            if (dialogContext != null && dialogContext.mounted) {
              showAccessDeniedDialog(dialogContext);
            }
          });
        }
        return AppRoutes.attendance;
      }

      return null;
    },
    routes: <RouteBase>[
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) {
          return HomeShellScreen(navigationShell: navigationShell);
        },
        branches: <StatefulShellBranch>[
          StatefulShellBranch(
            routes: <RouteBase>[
              GoRoute(
                path: AppRoutes.attendance,
                name: 'attendance',
                builder: (context, state) => const AttendanceScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: <RouteBase>[
              GoRoute(
                path: AppRoutes.notices,
                name: 'notices',
                builder: (context, state) => const NoticesScreen(),
              ),
            ],
          ),
        ],
      ),
      GoRoute(
        parentNavigatorKey: rootNavigatorKey,
        path: AppRoutes.feeDefaulters,
        name: 'fee-defaulters',
        builder: (context, state) => const FeeDefaultersScreen(),
      ),
    ],
  );
}

