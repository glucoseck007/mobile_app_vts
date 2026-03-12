import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:http_parser/http_parser.dart';
import '../session/session_controller.dart';
import '../session/session_provider.dart';
import '../error/api_error.dart';
import '../../app/app_bootstrap.dart';

/// HTTP Client wrapper for making API requests
/// Replaces Dio to avoid late initialization errors in release builds
class HttpClient {
  final String baseUrl;
  final SessionController sessionController;

  HttpClient(this.baseUrl, this.sessionController);

  /// Get headers with optional authorization token
  Map<String, String> _getHeaders({String? token, String? contentType}) {
    final headers = <String, String>{};

    if (contentType != null) {
      headers['Content-Type'] = contentType;
    } else {
      headers['Content-Type'] = 'application/json';
    }

    // Add auth token if available
    final authToken = token ?? sessionController.currentSession?.accessToken;
    if (authToken != null) {
      headers['Authorization'] = 'Bearer $authToken';
    }

    return headers;
  }

  /// Build full URL from path
  Uri _buildUrl(String path, [Map<String, dynamic>? queryParameters]) {
    final normalizedBaseUrl = baseUrl.endsWith('/')
        ? baseUrl.substring(0, baseUrl.length - 1)
        : baseUrl;
    final normalizedPath = path.startsWith('/') ? path : '/$path';
    final fullUrl = '$normalizedBaseUrl$normalizedPath';

    return queryParameters != null && queryParameters.isNotEmpty
        ? Uri.parse(fullUrl).replace(
            queryParameters: queryParameters.map(
              (key, value) => MapEntry(key, value.toString()),
            ),
          )
        : Uri.parse(fullUrl);
  }

  /// Handle HTTP response and convert to JSON
  Future<Map<String, dynamic>> _handleResponse(
    http.Response response,
    String method,
    String url,
  ) async {
    print('🌐 HTTP $method: $url');
    print('🌐 HTTP Response Status: ${response.statusCode}');
    print('🌐 HTTP Response Body: ${response.body}');

    if (response.statusCode >= 200 && response.statusCode < 300) {
      if (response.body.isEmpty) {
        return {};
      }
      try {
        return json.decode(response.body) as Map<String, dynamic>;
      } catch (e) {
        throw ApiError.unknownError(message: 'Failed to parse response: $e');
      }
    } else {
      // Handle error responses
      await _handleErrorResponse(response);
      // This line should never be reached
      throw const ApiError.unknownError(message: 'Unexpected error');
    }
  }

  /// Handle error responses
  Future<void> _handleErrorResponse(http.Response response) async {
    // Handle 401 - clear session
    if (response.statusCode == 401) {
      sessionController.clearSession();
    }

    // Try to parse error from response
    try {
      final errorBody = json.decode(response.body) as Map<String, dynamic>;

      // Check for nested status object (API structure: {status: {code, errorCode, message}})
      final statusObj = errorBody['status'] as Map<String, dynamic>?;

      // Extract message from nested structure or root level
      final message =
          statusObj?['message'] as String? ??
          errorBody['message'] as String? ??
          errorBody['error'] as String? ??
          'HTTP Error ${response.statusCode}';

      // Extract error code from nested structure or root level
      final errorCode =
          statusObj?['errorCode'] as String? ??
          statusObj?['error_code'] as String? ??
          errorBody['errorCode'] as String? ??
          errorBody['error_code'] as String? ??
          errorBody['code'] as String?;

      // Map to appropriate ApiError type
      switch (response.statusCode) {
        case 400:
          // If we have an error code, use specificError for mapping
          if (errorCode != null) {
            throw ApiError.specificError(
              message: message,
              errorCode: errorCode,
            );
          }
          throw ApiError.validationError(
            message: message,
            fieldErrors: errorBody['errors'] as Map<String, List<String>>?,
          );
        case 401:
          if (errorCode != null) {
            throw ApiError.specificError(
              message: message,
              errorCode: errorCode,
            );
          }
          throw ApiError.authenticationError(message: message);
        case 403:
          if (errorCode != null) {
            throw ApiError.specificError(
              message: message,
              errorCode: errorCode,
            );
          }
          throw ApiError.authenticationError(message: message);
        case 404:
          if (errorCode != null) {
            throw ApiError.specificError(
              message: message,
              errorCode: errorCode,
            );
          }
          throw ApiError.unknownError(message: message);
        case 422:
          throw ApiError.validationError(
            message: message,
            fieldErrors: errorBody['errors'] as Map<String, List<String>>?,
          );
        case 500:
        case 502:
        case 503:
          throw ApiError.serverError(
            message: message,
            statusCode: response.statusCode,
          );
        default:
          throw ApiError.unknownError(message: message);
      }
    } catch (e) {
      if (e is ApiError) rethrow;

      // If parsing fails, throw generic error
      throw ApiError.serverError(
        message: 'HTTP Error ${response.statusCode}: ${response.body}',
        statusCode: response.statusCode,
      );
    }
  }

  /// GET request
  Future<Map<String, dynamic>> get(
    String path, {
    Map<String, dynamic>? queryParameters,
    String? token,
  }) async {
    try {
      final url = _buildUrl(path, queryParameters);
      print('🌐 HTTP GET: $url');

      final response = await http.get(url, headers: _getHeaders(token: token));
      return await _handleResponse(response, 'GET', url.toString());
    } on SocketException catch (e) {
      print('❌ Socket Exception in GET: ${e.message}');
      throw ApiError.networkError(message: 'Network error: ${e.message}');
    } on ApiError {
      rethrow;
    } catch (e, stackTrace) {
      print('❌ Unexpected error in GET: $e');
      print('❌ Stack trace: $stackTrace');
      throw ApiError.unknownError(message: 'Request failed: $e');
    }
  }

  /// POST request
  Future<Map<String, dynamic>> post(
    String path, {
    Map<String, dynamic>? body,
    Map<String, dynamic>? queryParameters,
    String? token,
  }) async {
    try {
      final url = _buildUrl(path, queryParameters);
      print('🌐 HTTP POST: $url');
      if (body != null) {
        print('🌐 HTTP Request Body: ${json.encode(body)}');
      }

      final response = await http.post(
        url,
        headers: _getHeaders(token: token),
        body: body != null ? json.encode(body) : null,
      );
      return await _handleResponse(response, 'POST', url.toString());
    } on SocketException catch (e) {
      print('❌ Socket Exception in POST: ${e.message}');
      throw ApiError.networkError(message: 'Network error: ${e.message}');
    } on ApiError {
      rethrow;
    } catch (e, stackTrace) {
      print('❌ Unexpected error in POST: $e');
      print('❌ Stack trace: $stackTrace');
      throw ApiError.unknownError(message: 'Request failed: $e');
    }
  }

  /// PUT request
  Future<Map<String, dynamic>> put(
    String path, {
    Map<String, dynamic>? body,
    Map<String, dynamic>? queryParameters,
    String? token,
  }) async {
    try {
      final url = _buildUrl(path, queryParameters);
      print('🌐 HTTP PUT: $url');
      if (body != null) {
        print('🌐 HTTP Request Body: ${json.encode(body)}');
      }

      final response = await http.put(
        url,
        headers: _getHeaders(token: token),
        body: body != null ? json.encode(body) : null,
      );
      return await _handleResponse(response, 'PUT', url.toString());
    } on SocketException catch (e) {
      print('❌ Socket Exception in PUT: ${e.message}');
      throw ApiError.networkError(message: 'Network error: ${e.message}');
    } on ApiError {
      rethrow;
    } catch (e, stackTrace) {
      print('❌ Unexpected error in PUT: $e');
      print('❌ Stack trace: $stackTrace');
      throw ApiError.unknownError(message: 'Request failed: $e');
    }
  }

  /// DELETE request
  Future<Map<String, dynamic>> delete(
    String path, {
    Map<String, dynamic>? queryParameters,
    String? token,
  }) async {
    try {
      final url = _buildUrl(path, queryParameters);
      print('🌐 HTTP DELETE: $url');

      final response = await http.delete(
        url,
        headers: _getHeaders(token: token),
      );
      return await _handleResponse(response, 'DELETE', url.toString());
    } on SocketException catch (e) {
      print('❌ Socket Exception in DELETE: ${e.message}');
      throw ApiError.networkError(message: 'Network error: ${e.message}');
    } on ApiError {
      rethrow;
    } catch (e, stackTrace) {
      print('❌ Unexpected error in DELETE: $e');
      print('❌ Stack trace: $stackTrace');
      throw ApiError.unknownError(message: 'Request failed: $e');
    }
  }

  /// POST multipart request (for file uploads)
  Future<Map<String, dynamic>> postMultipart(
    String path,
    Map<String, dynamic> fields, {
    Map<String, File>? files,
    String? token,
    Function(int sent, int total)? onProgress,
  }) async {
    try {
      final url = _buildUrl(path);
      print('🌐 HTTP POST (multipart): $url');
      print('🌐 HTTP Request Fields: $fields');
      if (files != null) {
        print('🌐 HTTP Request Files: ${files.keys.join(', ')}');
      }

      final request = http.MultipartRequest('POST', url);

      // Add headers (do NOT manually set Content-Type, let http package handle boundary)
      final headers = _getHeaders(token: token);
      headers.remove('Content-Type'); // Remove to let MultipartRequest set it
      request.headers.addAll(headers);

      // Add fields
      fields.forEach((key, value) {
        request.fields[key] = value.toString();
      });

      // Add files
      if (files != null) {
        for (final entry in files.entries) {
          final file = entry.value;
          final filename = file.path.split('/').last;
          final mimeType = _getMimeType(filename);

          request.files.add(
            await http.MultipartFile.fromPath(
              entry.key,
              file.path,
              filename: filename,
              contentType: mimeType,
            ),
          );
        }
      }

      // Send request
      final streamedResponse = await request.send();
      final response = await http.Response.fromStream(streamedResponse);

      return await _handleResponse(
        response,
        'POST (multipart)',
        url.toString(),
      );
    } on SocketException catch (e) {
      print('❌ Socket Exception in POST multipart: ${e.message}');
      throw ApiError.networkError(message: 'Network error: ${e.message}');
    } on ApiError {
      rethrow;
    } catch (e, stackTrace) {
      print('❌ Unexpected error in POST multipart: $e');
      print('❌ Stack trace: $stackTrace');
      throw ApiError.unknownError(message: 'Request failed: $e');
    }
  }

  /// POST multipart request with bytes (for base64 decoded images)
  Future<Map<String, dynamic>> postMultipartWithBytes(
    String path,
    Map<String, dynamic> fields, {
    Map<String, List<int>>? filesBytes,
    String? token,
  }) async {
    try {
      final url = _buildUrl(path);
      print('🌐 HTTP POST (multipart with bytes): $url');
      print('🌐 HTTP Request Fields: $fields');
      if (filesBytes != null && filesBytes.isNotEmpty) {
        print('🌐 HTTP Request Files (bytes): ${filesBytes.keys.join(', ')}');
      } else {
        print('⚠️ HTTP Request: No files provided');
      }

      final request = http.MultipartRequest('POST', url);

      // Add headers (do NOT manually set Content-Type, let http package handle boundary)
      final headers = _getHeaders(token: token);
      headers.remove('Content-Type'); // Remove to let MultipartRequest set it
      request.headers.addAll(headers);

      // Add fields
      fields.forEach((key, value) {
        request.fields[key] = value.toString();
      });

      // Add files from bytes (only if map is not empty)
      if (filesBytes != null && filesBytes.isNotEmpty) {
        for (final entry in filesBytes.entries) {
          final filename =
              '${entry.key}_${DateTime.now().millisecondsSinceEpoch}.jpg';
          request.files.add(
            http.MultipartFile.fromBytes(
              entry.key,
              entry.value,
              filename: filename,
              contentType: MediaType('image', 'jpeg'),
            ),
          );
          print(
            '✅ Added ${entry.key}: ${entry.value.length} bytes as $filename',
          );
        }
      }

      print(
        '📤 Sending multipart request with ${request.files.length} file(s)...',
      );
      print('📄 Request fields: ${request.fields.keys.join(', ')}');
      print(
        '📄 Request files: ${request.files.map((f) => '${f.field}(${f.length} bytes)').join(', ')}',
      );

      // 🔍 DEBUG: Print full request structure
      print('🔍 === MULTIPART REQUEST DEBUG ===');
      print('🔍 URL: ${request.url}');
      print('🔍 Method: ${request.method}');
      print('🔍 Headers: ${request.headers}');
      print('🔍 Fields:');
      request.fields.forEach((key, value) {
        print(
          '🔍   - $key: ${value.length > 100 ? '${value.substring(0, 100)}...' : value}',
        );
      });
      print('🔍 Files:');
      for (final file in request.files) {
        print(
          '🔍   - ${file.field}: ${file.filename} (${file.length} bytes, ${file.contentType})',
        );
      }
      print('🔍 === END DEBUG ===');

      // Send request
      final streamedResponse = await request.send();
      final response = await http.Response.fromStream(streamedResponse);

      print('📥 Response status: ${response.statusCode}');
      print(
        '📥 Response body: ${response.body.length > 200 ? '${response.body.substring(0, 200)}...' : response.body}',
      );

      return await _handleResponse(
        response,
        'POST (multipart with bytes)',
        url.toString(),
      );
    } on SocketException catch (e) {
      print('❌ Socket Exception in POST multipart: ${e.message}');
      throw ApiError.networkError(message: 'Network error: ${e.message}');
    } on ApiError {
      rethrow;
    } catch (e, stackTrace) {
      print('❌ Unexpected error in POST multipart: $e');
      print('❌ Stack trace: $stackTrace');
      throw ApiError.unknownError(message: 'Request failed: $e');
    }
  }

  /// PUT multipart request (for file uploads)
  Future<Map<String, dynamic>> putMultipart(
    String path,
    Map<String, dynamic> fields, {
    Map<String, File>? files,
    String? token,
    Function(int sent, int total)? onProgress,
  }) async {
    try {
      final url = _buildUrl(path);
      print('🌐 HTTP PUT (multipart): $url');
      print('🌐 HTTP Request Fields: $fields');
      if (files != null) {
        print('🌐 HTTP Request Files: ${files.keys.join(', ')}');
      }

      final request = http.MultipartRequest('PUT', url);

      // Add headers (do NOT manually set Content-Type, let http package handle boundary)
      final headers = _getHeaders(token: token);
      headers.remove('Content-Type');
      request.headers.addAll(headers);

      // Add fields
      fields.forEach((key, value) {
        request.fields[key] = value.toString();
      });

      // Add files
      if (files != null) {
        for (final entry in files.entries) {
          final file = entry.value;
          final filename = file.path.split('/').last;
          final mimeType = _getMimeType(filename);

          request.files.add(
            await http.MultipartFile.fromPath(
              entry.key,
              file.path,
              filename: filename,
              contentType: mimeType,
            ),
          );
        }
      }

      // Send request
      final streamedResponse = await request.send();
      final response = await http.Response.fromStream(streamedResponse);

      return await _handleResponse(response, 'PUT (multipart)', url.toString());
    } on SocketException catch (e) {
      print('❌ Socket Exception in PUT multipart: ${e.message}');
      throw ApiError.networkError(message: 'Network error: ${e.message}');
    } on ApiError {
      rethrow;
    } catch (e, stackTrace) {
      print('❌ Unexpected error in PUT multipart: $e');
      print('❌ Stack trace: $stackTrace');
      throw ApiError.unknownError(message: 'Request failed: $e');
    }
  }

  /// PUT multipart request with bytes (for base64 image uploads)
  Future<Map<String, dynamic>> putMultipartWithBytes(
    String path,
    Map<String, dynamic> fields, {
    Map<String, List<int>>? filesBytes,
    String? token,
  }) async {
    try {
      final url = _buildUrl(path);
      print('🌐 HTTP PUT (multipart with bytes): $url');
      print('🌐 HTTP Request Fields: $fields');
      if (filesBytes != null && filesBytes.isNotEmpty) {
        print('🌐 HTTP Request Files (bytes): ${filesBytes.keys.join(', ')}');
      } else {
        print('⚠️ HTTP Request: No files provided');
      }

      final request = http.MultipartRequest('PUT', url);

      // Add headers (do NOT manually set Content-Type, let http package handle boundary)
      final headers = _getHeaders(token: token);
      headers.remove('Content-Type'); // Remove to let MultipartRequest set it
      request.headers.addAll(headers);

      // Add fields
      fields.forEach((key, value) {
        request.fields[key] = value.toString();
      });

      // Add files from bytes (only if map is not empty)
      if (filesBytes != null && filesBytes.isNotEmpty) {
        for (final entry in filesBytes.entries) {
          final filename =
              '${entry.key}_${DateTime.now().millisecondsSinceEpoch}.jpg';
          request.files.add(
            http.MultipartFile.fromBytes(
              entry.key,
              entry.value,
              filename: filename,
              contentType: MediaType('image', 'jpeg'),
            ),
          );
          print(
            '✅ Added ${entry.key}: ${entry.value.length} bytes as $filename',
          );
        }
      }

      print(
        '📤 Sending multipart request with ${request.files.length} file(s)...',
      );
      print('📄 Request fields: ${request.fields.keys.join(', ')}');
      print(
        '📄 Request files: ${request.files.map((f) => '${f.field}(${f.length} bytes)').join(', ')}',
      );

      // 🔍 DEBUG: Print full request structure
      print('🔍 === MULTIPART REQUEST DEBUG ===');
      print('🔍 URL: ${request.url}');
      print('🔍 Method: ${request.method}');
      print('🔍 Headers: ${request.headers}');
      print('🔍 Fields:');
      request.fields.forEach((key, value) {
        print(
          '🔍   - $key: ${value.length > 100 ? '${value.substring(0, 100)}...' : value}',
        );
      });
      print('🔍 Files:');
      for (final file in request.files) {
        print(
          '🔍   - ${file.field}: ${file.filename} (${file.length} bytes, ${file.contentType})',
        );
      }
      print('🔍 === END DEBUG ===');

      // Send request
      final streamedResponse = await request.send();
      final response = await http.Response.fromStream(streamedResponse);

      print('📥 Response status: ${response.statusCode}');
      print(
        '📥 Response body: ${response.body.length > 200 ? '${response.body.substring(0, 200)}...' : response.body}',
      );

      return await _handleResponse(
        response,
        'PUT (multipart with bytes)',
        url.toString(),
      );
    } on SocketException catch (e) {
      print('❌ Socket Exception in PUT multipart: ${e.message}');
      throw ApiError.networkError(message: 'Network error: ${e.message}');
    } on ApiError {
      rethrow;
    } catch (e, stackTrace) {
      print('❌ Unexpected error in PUT multipart: $e');
      print('❌ Stack trace: $stackTrace');
      throw ApiError.unknownError(message: 'Request failed: $e');
    }
  }

  /// Get MIME type from filename
  MediaType _getMimeType(String filename) {
    final extension = filename.toLowerCase().split('.').last;
    switch (extension) {
      case 'jpg':
      case 'jpeg':
        return MediaType('image', 'jpeg');
      case 'png':
        return MediaType('image', 'png');
      case 'pdf':
        return MediaType('application', 'pdf');
      default:
        return MediaType('application', 'octet-stream');
    }
  }
}

/// Riverpod provider for HttpClient
final httpClientProvider = Provider<HttpClient>((ref) {
  final sessionController = ref.watch(sessionProvider.notifier);
  final config = ref.watch(configProvider);
  return HttpClient(config.apiBaseUrl, sessionController);
});
