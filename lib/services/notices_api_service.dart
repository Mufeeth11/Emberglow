import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/notice_model.dart';

/// Exception thrown when fetching school notices fails.
class NoticesApiException implements Exception {
  const NoticesApiException(this.message);

  final String message;

  @override
  String toString() => message;
}

/// Fetches school notices and circulars from the remote REST API.
class NoticesApiService {
  NoticesApiService({http.Client? client}) : _client = client ?? http.Client();

  static const String endpointUrl =
      'https://jsonplaceholder.typicode.com/posts?_limit=6';

  final http.Client _client;

  /// Requests the latest notices from [endpointUrl] and parses them into
  /// [NoticeModel] instances.
  Future<List<NoticeModel>> fetchNotices() async {
    try {
      final response = await _client
          .get(
            Uri.parse(endpointUrl),
            headers: const <String, String>{
              'Accept': 'application/json',
            },
          )
          .timeout(const Duration(seconds: 10));

      if (response.statusCode != 200) {
        throw NoticesApiException(
          'Unable to load notices (server returned ${response.statusCode}).',
        );
      }

      final decoded = jsonDecode(response.body);
      if (decoded is! List) {
        throw const NoticesApiException(
          'Received an unexpected response format from the notices server.',
        );
      }

      return decoded
          .whereType<Map<String, dynamic>>()
          .map(NoticeModel.fromJson)
          .toList();
    } on NoticesApiException {
      rethrow;
    } on TimeoutException {
      throw const NoticesApiException(
        'Connection timed out. Please check your internet connection and retry.',
      );
    } on http.ClientException {
      throw const NoticesApiException(
        'No network connection. Turn off airplane mode or check Wi-Fi and retry.',
      );
    } on FormatException {
      throw const NoticesApiException(
        'Could not parse school notices data from the server.',
      );
    } catch (_) {
      throw const NoticesApiException(
        'Could not reach the school notices server. Please try again.',
      );
    }
  }
}

