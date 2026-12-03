import 'package:flutter/material.dart';

/// Displays real-time attendance totals: Total Students, Present Count,
/// and Absent Count.
class AttendanceSummaryBar extends StatelessWidget {
  const AttendanceSummaryBar({
    super.key,
    required this.totalCount,
    required this.presentCount,
    required this.absentCount,
    this.hasUnsavedChanges = false,
    this.lastSavedAt,
  });

  final int totalCount;
  final int presentCount;
  final int absentCount;
  final bool hasUnsavedChanges;
  final DateTime? lastSavedAt;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Card(
      elevation: 0,
      color: colorScheme.surfaceContainerLow,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: colorScheme.outlineVariant),
      ),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Row(
              children: <Widget>[
                Expanded(
                  child: Text(
                    'Grade 10 - Section A • Daily Roll Call',
                    style: theme.textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                _SyncStatusBadge(
                  hasUnsavedChanges: hasUnsavedChanges,
                  lastSavedAt: lastSavedAt,
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: <Widget>[
                Expanded(
                  child: _StatTile(
                    label: 'Total Students',
                    count: totalCount,
                    color: colorScheme.primary,
                    backgroundColor: colorScheme.primaryContainer,
                    icon: Icons.groups_rounded,
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _StatTile(
                    label: 'Present Count',
                    count: presentCount,
                    color: const Color(0xFF157347),
                    backgroundColor: const Color(0xFFD1F2DF),
                    icon: Icons.check_circle_rounded,
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _StatTile(
                    label: 'Absent Count',
                    count: absentCount,
                    color: const Color(0xFFB42318),
                    backgroundColor: const Color(0xFFFEE4E2),
                    icon: Icons.cancel_rounded,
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

class _StatTile extends StatelessWidget {
  const _StatTile({
    required this.label,
    required this.count,
    required this.color,
    required this.backgroundColor,
    required this.icon,
  });

  final String label;
  final int count;
  final Color color;
  final Color backgroundColor;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              Icon(icon, size: 16, color: color),
              const Spacer(),
              Text(
                '$count',
                style: theme.textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.w800,
                  color: color,
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: theme.textTheme.labelSmall?.copyWith(
              color: color,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

class _SyncStatusBadge extends StatelessWidget {
  const _SyncStatusBadge({
    required this.hasUnsavedChanges,
    required this.lastSavedAt,
  });

  final bool hasUnsavedChanges;
  final DateTime? lastSavedAt;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final String label;
    final Color fgColor;
    final Color bgColor;

    if (hasUnsavedChanges) {
      label = 'Unsaved';
      fgColor = const Color(0xFF9A3412);
      bgColor = const Color(0xFFFFEDD5);
    } else if (lastSavedAt != null) {
      final hh = lastSavedAt!.hour.toString().padLeft(2, '0');
      final mm = lastSavedAt!.minute.toString().padLeft(2, '0');
      label = 'Saved $hh:$mm';
      fgColor = const Color(0xFF157347);
      bgColor = const Color(0xFFD1F2DF);
    } else {
      label = 'Ready';
      fgColor = theme.colorScheme.onSurfaceVariant;
      bgColor = theme.colorScheme.surfaceContainerHighest;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        label,
        style: theme.textTheme.labelSmall?.copyWith(
          color: fgColor,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}

