import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../models/user_role.dart';
import '../providers/role_provider.dart';
import '../router/app_router.dart';

/// Responsive application shell providing navigation between Attendance,
/// Notices, the Role Switcher, and the admin-guarded Fee Defaulters Report.
class HomeShellScreen extends StatelessWidget {
  const HomeShellScreen({
    super.key,
    required this.navigationShell,
  });

  final StatefulNavigationShell navigationShell;

  void _onSelectBranch(int index) {
    navigationShell.goBranch(
      index,
      initialLocation: index == navigationShell.currentIndex,
    );
  }

  void _openFeeDefaultersReport(BuildContext context) {
    context.push(AppRoutes.feeDefaulters);
  }

  @override
  Widget build(BuildContext context) {
    final roleProvider = context.watch<RoleProvider>();
    final colorScheme = Theme.of(context).colorScheme;

    return LayoutBuilder(
      builder: (context, constraints) {
        final isWide = constraints.maxWidth >= 600;
        final hasWideAppBarActions = constraints.maxWidth >= 760;

        return Scaffold(
          appBar: AppBar(
            titleSpacing: isWide ? 16 : 4,
            title: Row(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                Icon(
                  Icons.school_rounded,
                  color: colorScheme.primary,
                ),
                const SizedBox(width: 8),
                const Flexible(
                  child: Text(
                    'HiSkool',
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(fontWeight: FontWeight.w700),
                  ),
                ),
              ],
            ),
            actions: <Widget>[
              if (hasWideAppBarActions) ...<Widget>[
                _WideRoleSwitcher(
                  activeRole: roleProvider.role,
                  onChanged: roleProvider.setRole,
                ),
                const SizedBox(width: 8),
                Padding(
                  padding: const EdgeInsets.only(right: 12),
                  child: FilledButton.tonalIcon(
                    key: const ValueKey<String>('fee_defaulters_button'),
                    onPressed: () => _openFeeDefaultersReport(context),
                    icon: Icon(
                      roleProvider.isAdmin
                          ? Icons.receipt_long_rounded
                          : Icons.lock_outline_rounded,
                      size: 18,
                    ),
                    label: const Text('Fee Defaulters Report'),
                  ),
                ),
              ] else ...<Widget>[
                _CompactRoleChip(
                  activeRole: roleProvider.role,
                  onTap: roleProvider.toggleRole,
                ),
                IconButton(
                  key: const ValueKey<String>('fee_defaulters_icon_button'),
                  tooltip: 'Fee Defaulters Report',
                  onPressed: () => _openFeeDefaultersReport(context),
                  icon: Icon(
                    roleProvider.isAdmin
                        ? Icons.receipt_long_rounded
                        : Icons.lock_outline_rounded,
                  ),
                ),
              ],
            ],
          ),
          drawer: _AppNavigationDrawer(
            currentIndex: navigationShell.currentIndex,
            activeRole: roleProvider.role,
            onSelectRole: roleProvider.setRole,
            onSelectDestination: (index) {
              Navigator.of(context).pop();
              _onSelectBranch(index);
            },
            onOpenFeeDefaulters: () {
              Navigator.of(context).pop();
              _openFeeDefaultersReport(context);
            },
          ),
          body: Row(
            children: <Widget>[
              if (isWide) ...<Widget>[
                NavigationRail(
                  selectedIndex: navigationShell.currentIndex,
                  onDestinationSelected: _onSelectBranch,
                  labelType: NavigationRailLabelType.all,
                  destinations: const <NavigationRailDestination>[
                    NavigationRailDestination(
                      icon: Icon(Icons.fact_check_outlined),
                      selectedIcon: Icon(Icons.fact_check_rounded),
                      label: Text('Attendance'),
                    ),
                    NavigationRailDestination(
                      icon: Icon(Icons.campaign_outlined),
                      selectedIcon: Icon(Icons.campaign_rounded),
                      label: Text('Notices'),
                    ),
                  ],
                  trailing: Expanded(
                    child: Align(
                      alignment: Alignment.bottomCenter,
                      child: Padding(
                        padding: const EdgeInsets.only(bottom: 16),
                        child: IconButton.filledTonal(
                          tooltip: 'Fee Defaulters Report',
                          onPressed: () => _openFeeDefaultersReport(context),
                          icon: Icon(
                            roleProvider.isAdmin
                                ? Icons.receipt_long_rounded
                                : Icons.lock_outline_rounded,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
                const VerticalDivider(width: 1),
              ],
              Expanded(child: navigationShell),
            ],
          ),
          bottomNavigationBar: isWide
              ? null
              : NavigationBar(
                  selectedIndex: navigationShell.currentIndex,
                  onDestinationSelected: _onSelectBranch,
                  destinations: const <NavigationDestination>[
                    NavigationDestination(
                      icon: Icon(Icons.fact_check_outlined),
                      selectedIcon: Icon(Icons.fact_check_rounded),
                      label: 'Attendance',
                    ),
                    NavigationDestination(
                      icon: Icon(Icons.campaign_outlined),
                      selectedIcon: Icon(Icons.campaign_rounded),
                      label: 'Notices',
                    ),
                  ],
                ),
        );
      },
    );
  }
}

class _WideRoleSwitcher extends StatelessWidget {
  const _WideRoleSwitcher({
    required this.activeRole,
    required this.onChanged,
  });

  final UserRole activeRole;
  final ValueChanged<UserRole> onChanged;

  @override
  Widget build(BuildContext context) {
    return SegmentedButton<UserRole>(
      key: const ValueKey<String>('role_switcher_segmented'),
      showSelectedIcon: false,
      segments: const <ButtonSegment<UserRole>>[
        ButtonSegment<UserRole>(
          value: UserRole.teacher,
          icon: Icon(Icons.person_outline_rounded, size: 16),
          label: Text('Teacher'),
        ),
        ButtonSegment<UserRole>(
          value: UserRole.schoolAdmin,
          icon: Icon(Icons.admin_panel_settings_outlined, size: 16),
          label: Text('School Admin'),
        ),
      ],
      selected: <UserRole>{activeRole},
      onSelectionChanged: (selection) {
        if (selection.isNotEmpty) {
          onChanged(selection.first);
        }
      },
    );
  }
}

class _CompactRoleChip extends StatelessWidget {
  const _CompactRoleChip({
    required this.activeRole,
    required this.onTap,
  });

  final UserRole activeRole;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final isAdmin = activeRole.isAdmin;

    return ActionChip(
      key: const ValueKey<String>('role_switcher_chip'),
      avatar: Icon(
        isAdmin
            ? Icons.admin_panel_settings_rounded
            : Icons.person_outline_rounded,
        size: 16,
        color: isAdmin
            ? colorScheme.onPrimaryContainer
            : colorScheme.onSurfaceVariant,
      ),
      label: Text(
        activeRole.label,
        style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 12),
      ),
      backgroundColor: isAdmin
          ? colorScheme.primaryContainer
          : colorScheme.surfaceContainerHighest,
      side: BorderSide.none,
      tooltip: 'Switch role (Teacher / School Admin)',
      onPressed: onTap,
    );
  }
}

class _AppNavigationDrawer extends StatelessWidget {
  const _AppNavigationDrawer({
    required this.currentIndex,
    required this.activeRole,
    required this.onSelectRole,
    required this.onSelectDestination,
    required this.onOpenFeeDefaulters,
  });

  final int currentIndex;
  final UserRole activeRole;
  final ValueChanged<UserRole> onSelectRole;
  final ValueChanged<int> onSelectDestination;
  final VoidCallback onOpenFeeDefaulters;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Drawer(
      child: SafeArea(
        child: ListView(
          padding: const EdgeInsets.symmetric(vertical: 12),
          children: <Widget>[
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
              child: Row(
                children: <Widget>[
                  CircleAvatar(
                    backgroundColor: colorScheme.primaryContainer,
                    child: Icon(
                      Icons.school_rounded,
                      color: colorScheme.onPrimaryContainer,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text(
                          'HiSkool Portal',
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        Text(
                          'Active Role: ${activeRole.label}',
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: colorScheme.primary,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const Divider(height: 1),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
              child: Text(
                'SWITCH ROLE',
                style: theme.textTheme.labelSmall?.copyWith(
                  color: colorScheme.onSurfaceVariant,
                  letterSpacing: 0.8,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: SegmentedButton<UserRole>(
                segments: const <ButtonSegment<UserRole>>[
                  ButtonSegment<UserRole>(
                    value: UserRole.teacher,
                    label: Text('Teacher'),
                  ),
                  ButtonSegment<UserRole>(
                    value: UserRole.schoolAdmin,
                    label: Text('School Admin'),
                  ),
                ],
                selected: <UserRole>{activeRole},
                onSelectionChanged: (selection) {
                  if (selection.isNotEmpty) {
                    onSelectRole(selection.first);
                  }
                },
              ),
            ),
            const SizedBox(height: 16),
            const Divider(height: 1),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 4),
              child: Text(
                'MODULES',
                style: theme.textTheme.labelSmall?.copyWith(
                  color: colorScheme.onSurfaceVariant,
                  letterSpacing: 0.8,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            ListTile(
              leading: const Icon(Icons.fact_check_rounded),
              title: const Text('Attendance Marking'),
              selected: currentIndex == 0,
              onTap: () => onSelectDestination(0),
            ),
            ListTile(
              leading: const Icon(Icons.campaign_rounded),
              title: const Text('School Notices'),
              selected: currentIndex == 1,
              onTap: () => onSelectDestination(1),
            ),
            const Divider(height: 16),
            ListTile(
              key: const ValueKey<String>('drawer_fee_defaulters_button'),
              leading: Icon(
                activeRole.isAdmin
                    ? Icons.receipt_long_rounded
                    : Icons.lock_outline_rounded,
                color: activeRole.isAdmin
                    ? colorScheme.primary
                    : colorScheme.error,
              ),
              title: const Text('Fee Defaulters Report'),
              subtitle: Text(
                activeRole.isAdmin
                    ? 'Admin access unlocked'
                    : 'School Admin role required',
              ),
              onTap: onOpenFeeDefaulters,
            ),
          ],
        ),
      ),
    );
  }
}

