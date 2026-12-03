import 'dart:async';
import 'dart:convert';

import 'package:emberglow/main.dart';
import 'package:emberglow/models/student_model.dart';
import 'package:emberglow/providers/attendance_provider.dart';
import 'package:emberglow/providers/notices_provider.dart';
import 'package:emberglow/providers/role_provider.dart';
import 'package:emberglow/services/attendance_storage_service.dart';
import 'package:emberglow/services/notices_api_service.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues(<String, Object>{});
  });

  List<StudentModel> buildTestStudents() {
    return const <StudentModel>[
      StudentModel(
        id: 'STU-101',
        rollNo: 1,
        name: 'Aarav Sharma',
        guardianPhone: '+91 98765 43210',
      ),
      StudentModel(
        id: 'STU-102',
        rollNo: 2,
        name: 'Diya Nair',
        guardianPhone: null,
      ),
      StudentModel(
        id: 'STU-103',
        rollNo: 3,
        name: 'Kabir Verma',
        guardianPhone: null,
      ),
    ];
  }

  testWidgets(
      'AttendanceScreen adapts between ListView (<600px) and GridView (>=600px)',
      (WidgetTester tester) async {
    final attendanceProvider = AttendanceProvider(
      initialStudents: buildTestStudents(),
    );
    final noticesProvider = NoticesProvider(
      apiService: NoticesApiService(
        client: MockClient((_) async => http.Response('[]', 200)),
      ),
    );

    tester.view.physicalSize = const Size(420, 840);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      HiSkoolApp(
        attendanceProvider: attendanceProvider,
        noticesProvider: noticesProvider,
      ),
    );
    await tester.pumpAndSettle();

    expect(
      find.byKey(const ValueKey<String>('attendance_list_view')),
      findsOneWidget,
    );
    expect(
      find.byKey(const ValueKey<String>('attendance_grid_view')),
      findsNothing,
    );
    expect(find.text('Phone Not Updated'), findsNWidgets(2));

    // Switch to tablet/desktop viewport (>= 600px).
    tester.view.physicalSize = const Size(900, 840);
    await tester.pumpAndSettle();

    expect(
      find.byKey(const ValueKey<String>('attendance_grid_view')),
      findsOneWidget,
    );
    expect(
      find.byKey(const ValueKey<String>('attendance_list_view')),
      findsNothing,
    );
  });

  testWidgets(
      'Toggling attendance updates summary bar and search preserves toggled state',
      (WidgetTester tester) async {
    final attendanceProvider = AttendanceProvider(
      initialStudents: buildTestStudents(),
    );

    tester.view.physicalSize = const Size(900, 840);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      HiSkoolApp(attendanceProvider: attendanceProvider),
    );
    await tester.pumpAndSettle();

    // Initially: 3 total, 3 present, 0 absent.
    expect(attendanceProvider.totalCount, 3);
    expect(attendanceProvider.presentCount, 3);
    expect(attendanceProvider.absentCount, 0);

    // Filter by roll number 2 (Diya Nair).
    await tester.enterText(
      find.byKey(const ValueKey<String>('attendance_search_field')),
      '2',
    );
    await tester.pumpAndSettle();

    expect(find.text('Diya Nair'), findsOneWidget);
    expect(find.text('Aarav Sharma'), findsNothing);

    // Toggle Diya Nair absent.
    await tester.tap(find.byType(Switch));
    await tester.pumpAndSettle();

    expect(attendanceProvider.presentCount, 2);
    expect(attendanceProvider.absentCount, 1);

    // Clear search and verify Diya Nair remains absent.
    await tester.enterText(
      find.byKey(const ValueKey<String>('attendance_search_field')),
      '',
    );
    await tester.pumpAndSettle();

    expect(find.text('Aarav Sharma'), findsOneWidget);
    expect(find.text('Diya Nair'), findsOneWidget);
    expect(attendanceProvider.absentCount, 1);

    // Sync to server and check SnackBar feedback.
    await tester.tap(
      find.byKey(const ValueKey<String>('sync_to_server_button')),
    );
    await tester.pumpAndSettle();

    expect(
      find.text('Synced 1 absent student record to server.'),
      findsOneWidget,
    );

    // Save offline and verify a new AttendanceProvider reloads saved state.
    await tester.tap(
      find.byKey(const ValueKey<String>('save_offline_button')),
    );
    await tester.pumpAndSettle();

    final reloadedProvider = AttendanceProvider(
      storageService: AttendanceStorageService(),
      initialStudents: buildTestStudents(),
    );
    await reloadedProvider.loadSavedAttendance();
    expect(reloadedProvider.absentCount, 1);
    expect(
      reloadedProvider.allStudents
          .firstWhere((s) => s.id == 'STU-102')
          .isPresent,
      isFalse,
    );
  });

  testWidgets('NoticesScreen renders Loading, Error+Retry, and Success states',
      (WidgetTester tester) async {
    var shouldFail = true;
    final completer = Completer<http.Response>();

    final mockClient = MockClient((request) async {
      if (shouldFail) {
        return completer.future;
      }
      return http.Response(
        jsonEncode(<Map<String, dynamic>>[
          <String, dynamic>{
            'id': 1,
            'title': 'midterm timetable',
            'body': 'Exams begin next Monday.',
          },
        ]),
        200,
      );
    });

    final noticesProvider = NoticesProvider(
      apiService: NoticesApiService(client: mockClient),
    );

    tester.view.physicalSize = const Size(900, 840);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      HiSkoolApp(noticesProvider: noticesProvider),
    );
    await tester.pumpAndSettle();

    // Navigate to Notices tab.
    await tester.tap(find.text('Notices'));
    await tester.pump();
    await tester.pump();

    // Loading indicator is displayed while waiting on API response.
    expect(find.byType(CircularProgressIndicator), findsOneWidget);

    // Complete with error to verify Error state + Retry button.
    completer.completeError(http.ClientException('Airplane mode'));
    await tester.pumpAndSettle();

    expect(find.text('Could Not Load Notices'), findsOneWidget);
    expect(
      find.byKey(const ValueKey<String>('notices_retry_button')),
      findsOneWidget,
    );

    // Retry with working network.
    shouldFail = false;
    await tester.tap(
      find.byKey(const ValueKey<String>('notices_retry_button')),
    );
    await tester.pumpAndSettle();

    expect(find.text('Midterm timetable'), findsOneWidget);
    expect(find.text('Exams begin next Monday.'), findsOneWidget);
  });

  testWidgets(
      'GoRouter role guard blocks Teacher and allows School Admin to Fee Defaulters Report',
      (WidgetTester tester) async {
    final roleProvider = RoleProvider();

    tester.view.physicalSize = const Size(900, 840);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      HiSkoolApp(roleProvider: roleProvider),
    );
    await tester.pumpAndSettle();

    // Role defaults to Teacher: tapping Fee Defaulters Report shows Access Denied dialog.
    await tester.tap(
      find.byKey(const ValueKey<String>('fee_defaulters_button')),
    );
    await tester.pumpAndSettle();

    expect(
      find.text('Access Denied: Admin Privileges Required'),
      findsOneWidget,
    );

    // Dismiss dialog.
    await tester.tap(find.text('OK'));
    await tester.pumpAndSettle();

    // Switch role to School Admin.
    await tester.tap(find.text('School Admin'));
    await tester.pumpAndSettle();

    // Now Fee Defaulters Report opens cleanly.
    await tester.tap(
      find.byKey(const ValueKey<String>('fee_defaulters_button')),
    );
    await tester.pumpAndSettle();

    expect(find.text('Fee Defaulters Report'), findsOneWidget);
    expect(find.text('Total Overdue Fees (4 Students)'), findsOneWidget);
  });
}
