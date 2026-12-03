import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/attendance_provider.dart';
import '../widgets/attendance_summary_bar.dart';
import '../widgets/student_attendance_card.dart';

/// Responsive teacher attendance marking screen supporting real-time search,
/// offline persistence, and absent-record JSON sync simulation.
class AttendanceScreen extends StatefulWidget {
  const AttendanceScreen({super.key});

  @override
  State<AttendanceScreen> createState() => _AttendanceScreenState();
}

class _AttendanceScreenState extends State<AttendanceScreen> {
  late final TextEditingController _searchController;

  @override
  void initState() {
    super.initState();
    _searchController = TextEditingController();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _handleSaveOffline(AttendanceProvider provider) async {
    await provider.saveOffline();
    if (!mounted) {
      return;
    }
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          behavior: SnackBarBehavior.floating,
          content: Text(
            'Attendance saved offline (${provider.presentCount} present, '
            '${provider.absentCount} absent).',
          ),
        ),
      );
  }

  void _handleSyncToServer(AttendanceProvider provider) {
    final result = provider.syncAbsentToServer();
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          behavior: SnackBarBehavior.floating,
          content: Text(
            'Synced ${result.absentCount} absent student '
            '${result.absentCount == 1 ? 'record' : 'records'} to server.',
          ),
        ),
      );
  }

  void _clearSearch(AttendanceProvider provider) {
    _searchController.clear();
    provider.updateSearchQuery('');
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<AttendanceProvider>();
    final students = provider.filteredStudents;
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
      child: Column(
        children: <Widget>[
          AttendanceSummaryBar(
            totalCount: provider.totalCount,
            presentCount: provider.presentCount,
            absentCount: provider.absentCount,
            hasUnsavedChanges: provider.hasUnsavedChanges,
            lastSavedAt: provider.lastSavedAt,
          ),
          const SizedBox(height: 12),
          LayoutBuilder(
            builder: (context, constraints) {
              final isCompact = constraints.maxWidth < 720;
              final searchField = TextField(
                key: const ValueKey<String>('attendance_search_field'),
                controller: _searchController,
                onChanged: provider.updateSearchQuery,
                textInputAction: TextInputAction.search,
                decoration: InputDecoration(
                  hintText: 'Search by student name or roll no...',
                  prefixIcon: const Icon(Icons.search_rounded),
                  suffixIcon: provider.searchQuery.isNotEmpty
                      ? IconButton(
                          tooltip: 'Clear search',
                          onPressed: () => _clearSearch(provider),
                          icon: const Icon(Icons.close_rounded),
                        )
                      : null,
                  filled: true,
                  fillColor: colorScheme.surfaceContainerLow,
                  isDense: true,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide(color: colorScheme.outlineVariant),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide(color: colorScheme.outlineVariant),
                  ),
                ),
              );

              final actionButtons = Wrap(
                spacing: 8,
                runSpacing: 8,
                children: <Widget>[
                  FilledButton.tonalIcon(
                    key: const ValueKey<String>('save_offline_button'),
                    onPressed: provider.isSaving
                        ? null
                        : () => _handleSaveOffline(provider),
                    icon: provider.isSaving
                        ? const SizedBox(
                            width: 16,
                            height: 16,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Icon(Icons.save_alt_rounded, size: 18),
                    label: const Text('Save Offline'),
                  ),
                  FilledButton.icon(
                    key: const ValueKey<String>('sync_to_server_button'),
                    onPressed: () => _handleSyncToServer(provider),
                    icon: const Icon(Icons.cloud_upload_outlined, size: 18),
                    label: const Text('Sync to Server'),
                  ),
                ],
              );

              if (isCompact) {
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: <Widget>[
                    searchField,
                    const SizedBox(height: 10),
                    Align(
                      alignment: Alignment.centerRight,
                      child: actionButtons,
                    ),
                  ],
                );
              }

              return Row(
                children: <Widget>[
                  Expanded(child: searchField),
                  const SizedBox(width: 12),
                  actionButtons,
                ],
              );
            },
          ),
          const SizedBox(height: 12),
          Expanded(
            child: students.isEmpty
                ? _EmptySearchResult(
                    query: provider.searchQuery,
                    onClear: () => _clearSearch(provider),
                  )
                : LayoutBuilder(
                    builder: (context, constraints) {
                      final isTabletOrDesktop = constraints.maxWidth >= 600;

                      if (!isTabletOrDesktop) {
                        return ListView.separated(
                          key: const ValueKey<String>('attendance_list_view'),
                          padding: const EdgeInsets.only(bottom: 20),
                          itemCount: students.length,
                          separatorBuilder: (_, _) =>
                              const SizedBox(height: 10),
                          itemBuilder: (context, index) {
                            final student = students[index];
                            return StudentAttendanceCard(
                              key: ValueKey<String>('student_${student.id}'),
                              student: student,
                              onToggle: (isPresent) =>
                                  provider.toggleAttendance(
                                student.id,
                                isPresent,
                              ),
                            );
                          },
                        );
                      }

                      final crossAxisCount =
                          constraints.maxWidth >= 1024 ? 3 : 2;
                      return GridView.builder(
                        key: const ValueKey<String>('attendance_grid_view'),
                        padding: const EdgeInsets.only(bottom: 20),
                        itemCount: students.length,
                        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: crossAxisCount,
                          mainAxisSpacing: 12,
                          crossAxisSpacing: 12,
                          mainAxisExtent: 128,
                        ),
                        itemBuilder: (context, index) {
                          final student = students[index];
                          return StudentAttendanceCard(
                            key: ValueKey<String>('student_${student.id}'),
                            student: student,
                            onToggle: (isPresent) =>
                                provider.toggleAttendance(
                              student.id,
                              isPresent,
                            ),
                          );
                        },
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}

class _EmptySearchResult extends StatelessWidget {
  const _EmptySearchResult({
    required this.query,
    required this.onClear,
  });

  final String query;
  final VoidCallback onClear;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Icon(
              Icons.person_search_rounded,
              size: 48,
              color: theme.colorScheme.onSurfaceVariant,
            ),
            const SizedBox(height: 12),
            Text(
              'No students matching "$query"',
              textAlign: TextAlign.center,
              style: theme.textTheme.titleMedium,
            ),
            const SizedBox(height: 8),
            TextButton.icon(
              onPressed: onClear,
              icon: const Icon(Icons.clear_rounded),
              label: const Text('Clear filter'),
            ),
          ],
        ),
      ),
    );
  }
}

