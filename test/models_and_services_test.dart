import 'dart:convert';

import 'package:emberglow/models/notice_model.dart';
import 'package:emberglow/models/student_model.dart';
import 'package:emberglow/services/attendance_storage_service.dart';
import 'package:emberglow/services/notices_api_service.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  group('StudentModel', () {
    test('defaults isPresent to true and includes null guardianPhone samples',
        () {
      const student = StudentModel(
        id: 'S1',
        rollNo: 1,
        name: 'Test Student',
      );
      expect(student.isPresent, isTrue);
      expect(student.guardianPhone, isNull);

      final samples = StudentModel.sampleStudents();
      expect(samples.length, greaterThanOrEqualTo(8));
      final missingPhoneCount =
          samples.where((s) => s.guardianPhone == null).length;
      expect(missingPhoneCount, greaterThanOrEqualTo(2));
    });

    test('serializes and deserializes JSON cleanly', () {
      const original = StudentModel(
        id: 'STU-200',
        rollNo: 12,
        name: 'Kiran Rao',
        guardianPhone: null,
        isPresent: false,
      );

      final restored = StudentModel.fromJson(original.toJson());
      expect(restored.id, 'STU-200');
      expect(restored.rollNo, 12);
      expect(restored.name, 'Kiran Rao');
      expect(restored.guardianPhone, isNull);
      expect(restored.isPresent, isFalse);
    });
  });

  group('AttendanceStorageService', () {
    test('persists and reloads attendance list via SharedPreferences',
        () async {
      SharedPreferences.setMockInitialValues(<String, Object>{});
      final service = AttendanceStorageService();

      final listToSave = <StudentModel>[
        const StudentModel(
          id: 'STU-101',
          rollNo: 1,
          name: 'Aarav Sharma',
          guardianPhone: '+91 98765 43210',
          isPresent: false,
        ),
        const StudentModel(
          id: 'STU-102',
          rollNo: 2,
          name: 'Diya Nair',
          guardianPhone: null,
          isPresent: true,
        ),
      ];

      await service.saveAttendance(listToSave);

      final freshService = AttendanceStorageService();
      final loaded = await freshService.loadAttendance();
      expect(loaded, isNotNull);
      expect(loaded!.length, 2);
      expect(loaded[0].id, 'STU-101');
      expect(loaded[0].isPresent, isFalse);
      expect(loaded[1].guardianPhone, isNull);
      expect(loaded[1].isPresent, isTrue);
    });

    test('builds sync JSON payload containing only absent student IDs', () {
      final service = AttendanceStorageService();
      final students = <StudentModel>[
        const StudentModel(id: 'STU-1', rollNo: 1, name: 'A', isPresent: true),
        const StudentModel(id: 'STU-2', rollNo: 2, name: 'B', isPresent: false),
        const StudentModel(id: 'STU-3', rollNo: 3, name: 'C', isPresent: false),
      ];

      final rawJson = service.buildAbsentSyncPayload(
        students,
        date: DateTime(2026, 12, 3),
      );
      final decoded = jsonDecode(rawJson) as Map<String, dynamic>;

      expect(decoded['date'], '2026-12-03');
      expect(decoded['absent_ids'], <String>['STU-2', 'STU-3']);
    });
  });

  group('NoticesApiService', () {
    test('fetches and maps NoticeModel list from endpoint', () async {
      final mockClient = MockClient((request) async {
        expect(request.url.toString(), NoticesApiService.endpointUrl);
        return http.Response(
          jsonEncode(<Map<String, dynamic>>[
            <String, dynamic>{
              'id': 1,
              'title': 'Annual Sports Day',
              'body': 'Scheduled for Friday morning.',
            },
            <String, dynamic>{
              'id': 2,
              'title': 'PTM Circular',
              'body': 'Parents are invited at 10 AM.',
            },
          ]),
          200,
        );
      });

      final api = NoticesApiService(client: mockClient);
      final notices = await api.fetchNotices();

      expect(notices, hasLength(2));
      expect(notices.first, isA<NoticeModel>());
      expect(notices.first.id, 1);
      expect(notices.first.title, 'Annual Sports Day');
      expect(notices.first.body, 'Scheduled for Friday morning.');
    });

    test('throws NoticesApiException on network failure', () async {
      final mockClient = MockClient((request) async {
        throw http.ClientException('Network unreachable');
      });

      final api = NoticesApiService(client: mockClient);
      expect(api.fetchNotices, throwsA(isA<NoticesApiException>()));
    });
  });
}
