import 'package:flutter/material.dart';

import '../models/student_model.dart';

/// Card displaying a student's details, null-safe guardian phone number,
/// and interactive Present/Absent toggle switch.
class StudentAttendanceCard extends StatelessWidget {
  const StudentAttendanceCard({
    super.key,
    required this.student,
    required this.onToggle,
  });

  final StudentModel student;
  final ValueChanged<bool> onToggle;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final hasPhone =
        student.guardianPhone != null && student.guardianPhone!.trim().isNotEmpty;

    final statusColor =
        student.isPresent ? const Color(0xFF157347) : const Color(0xFFB42318);
    final statusBg =
        student.isPresent ? const Color(0xFFD1F2DF) : const Color(0xFFFEE4E2);

    return Card(
      elevation: 0,
      margin: EdgeInsets.zero,
      color: colorScheme.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: BorderSide(
          color: student.isPresent
              ? colorScheme.outlineVariant
              : const Color(0xFFFDA29B),
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        child: Row(
          children: <Widget>[
            CircleAvatar(
              radius: 22,
              backgroundColor: colorScheme.primaryContainer,
              child: Text(
                student.rollNo.toString().padLeft(2, '0'),
                style: theme.textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.w700,
                  color: colorScheme.onPrimaryContainer,
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    student.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    'Roll #${student.rollNo} • ${student.id}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: colorScheme.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Row(
                    children: <Widget>[
                      Icon(
                        hasPhone
                            ? Icons.phone_outlined
                            : Icons.phone_disabled_outlined,
                        size: 15,
                        color: hasPhone
                            ? colorScheme.onSurfaceVariant
                            : const Color(0xFFB54708),
                      ),
                      const SizedBox(width: 4),
                      Expanded(
                        child: Text(
                          hasPhone
                              ? student.guardianPhone!
                              : 'Phone Not Updated',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: hasPhone
                                ? colorScheme.onSurfaceVariant
                                : const Color(0xFFB54708),
                            fontStyle:
                                hasPhone ? FontStyle.normal : FontStyle.italic,
                            fontWeight:
                                hasPhone ? FontWeight.normal : FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.end,
              children: <Widget>[
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 3,
                  ),
                  decoration: BoxDecoration(
                    color: statusBg,
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Text(
                    student.isPresent ? 'Present' : 'Absent',
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: statusColor,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                const SizedBox(height: 2),
                Switch.adaptive(
                  value: student.isPresent,
                  onChanged: onToggle,
                  activeTrackColor: const Color(0xFF157347),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

