import 'package:flutter/foundation.dart';

import '../models/notice_model.dart';
import '../services/notices_api_service.dart';

/// UI states for loading school notices from the REST API.
enum NoticesLoadState {
  initial,
  loading,
  success,
  error,
}

/// Manages fetching and retrying school notices from the remote endpoint.
class NoticesProvider extends ChangeNotifier {
  NoticesProvider({NoticesApiService? apiService})
      : _apiService = apiService ?? NoticesApiService();

  final NoticesApiService _apiService;

  NoticesLoadState _state = NoticesLoadState.initial;
  List<NoticeModel> _notices = const <NoticeModel>[];
  String? _errorMessage;

  NoticesLoadState get state => _state;
  List<NoticeModel> get notices => List<NoticeModel>.unmodifiable(_notices);
  String? get errorMessage => _errorMessage;

  /// Fetches notices from the API and transitions through loading, success,
  /// or error states.
  Future<void> fetchNotices() async {
    _state = NoticesLoadState.loading;
    _errorMessage = null;
    notifyListeners();

    try {
      final results = await _apiService.fetchNotices();
      _notices = results;
      _state = NoticesLoadState.success;
    } on NoticesApiException catch (error) {
      _errorMessage = error.message;
      _state = NoticesLoadState.error;
    } catch (_) {
      _errorMessage =
          'Something went wrong while fetching notices. Please try again.';
      _state = NoticesLoadState.error;
    }

    notifyListeners();
  }
}

