import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/student_model.dart';

/// Persists and restores student attendance records locally as JSON.
class AttendanceStorageService {
  factory AttendanceStorageService({SharedPreferences? preferences}) {
    return AttendanceStorageService._(preferences);
  }

  AttendanceStorageService._(this._preferences);

  static const String _attendanceKey = 'hiskool_attendance_students_v1';
  static const String _lastSavedKey = 'hiskool_attendance_last_saved_v1';

  SharedPreferences? _preferences;

  Future<SharedPreferences> _getPrefs() async {
    return _preferences ??= await SharedPreferences.getInstance();
  }

  /// Loads previously saved attendance records, or returns `null` if none
  /// have been saved yet or the stored payload cannot be parsed.
  Future<List<StudentModel>?> loadAttendance() async {
    final prefs = await _getPrefs();
    final rawJson = prefs.getString(_attendanceKey);
    if (rawJson == null || rawJson.isEmpty) {
      return null;
    }

    try {
      final decoded = jsonDecode(rawJson);
      if (decoded is! List) {
        return null;
      }
      return decoded
          .whereType<Map<String, dynamic>>()
          .map(StudentModel.fromJson)
          .toList();
    } on FormatException {
      return null;
    } on TypeError {
      return null;
    }
  }

  /// Loads the timestamp of the most recent offline save, if available.
  Future<DateTime?> loadLastSavedAt() async {
    final prefs = await _getPrefs();
    final iso = prefs.getString(_lastSavedKey);
    if (iso == null || iso.isEmpty) {
      return null;
    }
    return DateTime.tryParse(iso);
  }

  /// Serializes [students] to JSON and stores them in [SharedPreferences].
  Future<DateTime> saveAttendance(List<StudentModel> students) async {
    final prefs = await _getPrefs();
    final encoded = jsonEncode(
      students.map((student) => student.toJson()).toList(),
    );
    final savedAt = DateTime.now();
    await prefs.setString(_attendanceKey, encoded);
    await prefs.setString(_lastSavedKey, savedAt.toIso8601String());
    return savedAt;
  }

  /// Formats absent students into the server sync JSON payload:
  /// `{"date": "YYYY-MM-DD", "absent_ids": [...]}`.
  String buildAbsentSyncPayload(
    List<StudentModel> students, {
    DateTime? date,
  }) {
    final targetDate = date ?? DateTime.now();
    final formattedDate =
        '${targetDate.year.toString().padLeft(4, '0')}-'
        '${targetDate.month.toString().padLeft(2, '0')}-'
        '${targetDate.day.toString().padLeft(2, '0')}';

    final absentIds = students
        .where((student) => !student.isPresent)
        .map((student) => student.id)
        .toList();

    final payload = <String, dynamic>{
      'date': formattedDate,
      'absent_ids': absentIds,
    };

    return const JsonEncoder.withIndent('  ').convert(payload);
  }
}

