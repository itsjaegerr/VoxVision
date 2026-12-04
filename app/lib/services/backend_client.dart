import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

class BackendClient {
  BackendClient({http.Client? client}) : _client = client ?? http.Client();

  final http.Client _client;

  Uri? get healthUri {
    const configuredUrl = String.fromEnvironment('VOXVISION_API_URL');
    if (configuredUrl.isNotEmpty) {
      return Uri.parse('${configuredUrl.replaceFirst(RegExp(r'/$'), '')}/api/v1/health');
    }
    if (!kDebugMode) return null;
    if (!kIsWeb && defaultTargetPlatform == TargetPlatform.android) {
      return Uri.parse('http://10.0.2.2:8000/api/v1/health');
    }
    return Uri.parse('http://127.0.0.1:8000/api/v1/health');
  }

  Future<String> checkHealth() async {
    try {
      final uri = healthUri;
      if (uri == null) {
        return 'Backend URL not configured. Set VOXVISION_API_URL to enable it.';
      }
      final response = await _client.get(uri).timeout(const Duration(seconds: 4));
      if (response.statusCode != 200) {
        return 'Backend responded with HTTP ${response.statusCode}.';
      }
      final payload = jsonDecode(response.body);
      if (payload is! Map<String, dynamic> ||
          payload['status'] != 'ok' ||
          payload['service'] != 'voxvision-api') {
        return 'Backend returned an unexpected health response.';
      }
      return 'Backend connected.';
    } on TimeoutException {
      return 'Backend health check timed out after 4 seconds.';
    } on http.ClientException catch (error) {
      return 'Backend request failed: ${error.message}';
    } on FormatException catch (error) {
      return 'Invalid backend URL: ${error.message}';
    }
  }

  void close() => _client.close();
}
