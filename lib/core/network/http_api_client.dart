import 'dart:convert';
import 'dart:typed_data';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../constants/api_constants.dart';
import '../errors/exceptions.dart';

class HttpApiClient {
  final http.Client _client;
  final SharedPreferences _sharedPreferences;

  HttpApiClient(this._client, this._sharedPreferences);

  Map<String, String> _buildHeaders({bool isJson = true}) {
    final headers = <String, String>{};
    if (isJson) headers['Content-Type'] = 'application/json';
    final token = _sharedPreferences.getString('token');
    if (token != null) headers['Authorization'] = 'Bearer $token';
    return headers;
  }

  Uri _buildUri(String path, {Map<String, dynamic>? queryParameters}) {
    final qp = queryParameters?.map((k, v) => MapEntry(k, v.toString()));
    return Uri.parse('${ApiConstants.baseUrl}$path').replace(queryParameters: qp);
  }

  dynamic _handleResponse(http.Response response) {
    if (response.statusCode >= 200 && response.statusCode < 300) {
      if (response.body.isEmpty) return null;
      return jsonDecode(response.body);
    }
    String message = 'حدث خطأ غير معروف';
    String errorType = 'ServerError';
    try {
      final errorData = jsonDecode(response.body);
      if (errorData is Map<String, dynamic>) {
        final raw = errorData['details'] ?? errorData['message'] ?? errorData['error'];
        if (raw is String) message = raw;
        else if (raw != null) message = raw.toString();
        if (errorData['error'] is String) errorType = errorData['error'];
      }
    } catch (_) {} 
    if (message == 'Incorrect email or password.') {
      message = 'البريد الإلكتروني أو كلمة المرور غير صحيحة';
    } else if (message == 'Please provide email and password.') {
      message = 'الرجاء إدخال البريد الإلكتروني وكلمة المرور';
    }
    throw ServerException(error: errorType, details: message);
  }

  Future<dynamic> get(String path, {Map<String, dynamic>? queryParameters}) async {
    try {
      final response = await _client.get(_buildUri(path, queryParameters: queryParameters),
          headers: _buildHeaders());
      return _handleResponse(response);
    } on ServerException { rethrow; }
    catch (_) {
      throw ServerException(
        error: 'ConnectionError',
        details: 'تعذر الاتصال بالخادم، يرجى التحقق من اتصالك بالإنترنت',
      );
    }
  }

  Future<dynamic> post(String path, {Object? body}) async {
    try {
      final response = await _client.post(_buildUri(path),
          headers: _buildHeaders(), body: body != null ? jsonEncode(body) : null);
      return _handleResponse(response);
    } on ServerException { rethrow; }
    catch (_) {
      throw ServerException(
        error: 'ConnectionError',
        details: 'تعذر الاتصال بالخادم، يرجى التحقق من اتصالك بالإنترنت',
      );
    }
  }

  Future<dynamic> patch(String path, {Object? body}) async {
    try {
      final response = await _client.patch(_buildUri(path),
          headers: _buildHeaders(), body: body != null ? jsonEncode(body) : null);
      return _handleResponse(response);
    } on ServerException { rethrow; }
    catch (_) {
      throw ServerException(
        error: 'ConnectionError',
        details: 'تعذر الاتصال بالخادم، يرجى التحقق من اتصالك بالإنترنت',
      );
    }
  }

  Future<dynamic> delete(String path) async {
    try {
      final response = await _client.delete(_buildUri(path), headers: _buildHeaders());
      return _handleResponse(response);
    } on ServerException { rethrow; }
    catch (_) {
      throw ServerException(
        error: 'ConnectionError',
        details: 'تعذر الاتصال بالخادم، يرجى التحقق من اتصالك بالإنترنت',
      );
    }
  }

  Future<dynamic> multipartPatch(String path, {
    required String fieldName,
    required Uint8List fileBytes,
    required String fileName,
  }) async {
    try {
      final request = http.MultipartRequest('PATCH', _buildUri(path));
      final token = _sharedPreferences.getString('token');
      if (token != null) request.headers['Authorization'] = 'Bearer $token';

      request.files.add(http.MultipartFile.fromBytes(fieldName, fileBytes, filename: fileName));
      final streamed = await _client.send(request);
      final response = await http.Response.fromStream(streamed);
      return _handleResponse(response);
    } on ServerException { rethrow; }
    catch (_) {
      throw ServerException(
        error: 'ConnectionError',
        details: 'تعذر الاتصال بالخادم، يرجى التحقق من اتصالك بالإنترنت',
      );
    }
  }
}
