import 'package:flutter/foundation.dart';

import '../models/student_model.dart';
import '../services/attendance_storage_service.dart';

/// Result returned when simulating an attendance sync to the server.
class SyncPayloadResult {
  const SyncPayloadResult({
    required this.absentCount,
    required this.jsonPayload,
  });

  final int absentCount;
  final String jsonPayload;
}

/// Manages attendance list state, search filtering, offline persistence,
/// and absent-student sync payload generation.
class AttendanceProvider extends ChangeNotifier {
  AttendanceProvider({
    AttendanceStorageService? storageService,
    List<StudentModel>? initialStudents,
  })  : _storageService = storageService ?? AttendanceStorageService(),
        _students = List<StudentModel>.from(
          initialStudents ?? StudentModel.sampleStudents(),
        );

  final AttendanceStorageService _storageService;

  List<StudentModel> _students;
  String _searchQuery = '';
  bool _isInitialized = false;
  bool _isSaving = false;
  bool _hasUnsavedChanges = false;
  DateTime? _lastSavedAt;

  List<StudentModel> get allStudents => List<StudentModel>.unmodifiable(_students);

  String get searchQuery => _searchQuery;
  bool get isInitialized => _isInitialized;
  bool get isSaving => _isSaving;
  bool get hasUnsavedChanges => _hasUnsavedChanges;
  DateTime? get lastSavedAt => _lastSavedAt;

  int get totalCount => _students.length;
  int get presentCount => _students.where((s) => s.isPresent).length;
  int get absentCount => _students.where((s) => !s.isPresent).length;

  /// Returns students matching the current [searchQuery] by name or roll number
  /// while preserving each student's toggled attendance state.
  List<StudentModel> get filteredStudents {
    final query = _searchQuery.trim().toLowerCase();
    if (query.isEmpty) {
      return allStudents;
    }
    return _students.where((student) {
      final matchesName = student.name.toLowerCase().contains(query);
      final matchesRoll = student.rollNo.toString().contains(query);
      return matchesName || matchesRoll;
    }).toList(growable: false);
  }

  /// Loads any locally persisted attendance records into state.
  Future<void> loadSavedAttendance() async {
    final savedStudents = await _storageService.loadAttendance();
    final savedAt = await _storageService.loadLastSavedAt();
    if (savedStudents != null && savedStudents.isNotEmpty) {
      _students = savedStudents;
      _lastSavedAt = savedAt;
      _hasUnsavedChanges = false;
    }
    _isInitialized = true;
    notifyListeners();
  }

  /// Updates the present/absent status of the student matching [studentId].
  void toggleAttendance(String studentId, bool isPresent) {
    final index = _students.indexWhere((s) => s.id == studentId);
    if (index == -1 || _students[index].isPresent == isPresent) {
      return;
    }
    _students[index] = _students[index].copyWith(isPresent: isPresent);
    _hasUnsavedChanges = true;
    notifyListeners();
  }

  /// Updates the active search filter query.
  void updateSearchQuery(String query) {
    if (_searchQuery == query) {
      return;
    }
    _searchQuery = query;
    notifyListeners();
  }

  /// Persists the current attendance list to local storage as JSON.
  Future<void> saveOffline() async {
    if (_isSaving) {
      return;
    }
    _isSaving = true;
    notifyListeners();

    try {
      _lastSavedAt = await _storageService.saveAttendance(_students);
      _hasUnsavedChanges = false;
    } finally {
      _isSaving = false;
      notifyListeners();
    }
  }

  /// Formats only absent students into JSON, prints the payload to the debug
  /// console, and returns summary metadata for user feedback.
  SyncPayloadResult syncAbsentToServer({DateTime? date}) {
    final jsonPayload = _storageService.buildAbsentSyncPayload(
      _students,
      date: date,
    );
    debugPrint('HiSkool Attendance Sync Payload:\n$jsonPayload');
    return SyncPayloadResult(
      absentCount: absentCount,
      jsonPayload: jsonPayload,
    );
  }
}

