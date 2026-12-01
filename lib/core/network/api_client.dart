import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../config/app_config.dart';
import '../errors/failure.dart';

final apiClientProvider = Provider<ApiClient>((ref) => ApiClient());

/// Cliente HTTP único para la API FastAPI. El token de Supabase se inyecta
/// como `Authorization: Bearer ...` antes de cada petición.
class ApiClient {
  ApiClient({Dio? dio})
      : _dio = dio ??
            Dio(BaseOptions(
              baseUrl: AppConfig.apiBaseUrl,
              connectTimeout: const Duration(seconds: 8),
              receiveTimeout: const Duration(seconds: 12),
              headers: const {'Accept': 'application/json'},
            ));

  final Dio _dio;
  Dio get dio => _dio;
  bool get isDemo => AppConfig.demoMode;

  String? get token {
    final auth = _dio.options.headers['Authorization'] as String?;
    if (auth == null || !auth.startsWith('Bearer ')) return null;
    return auth.substring(7);
  }

  void setToken(String? token) {
    if (token == null || token.isEmpty) {
      _dio.options.headers.remove('Authorization');
    } else {
      _dio.options.headers['Authorization'] = 'Bearer $token';
    }
  }

  Future<Map<String, dynamic>> getMap(
    String path, {
    Map<String, dynamic>? query,
  }) =>
      _request(
        'GET',
        path,
        query: query,
        parser: _asMap,
      );

  Future<List<Map<String, dynamic>>> getList(
    String path, {
    Map<String, dynamic>? query,
  }) =>
      _request(
        'GET',
        path,
        query: query,
        parser: _asMapList,
      );

  Future<Map<String, dynamic>> postMap(
    String path, {
    Object? body,
  }) =>
      _request('POST', path, body: body, parser: _asMap);

  Future<Map<String, dynamic>> putMap(
    String path, {
    Object? body,
  }) =>
      _request('PUT', path, body: body, parser: _asMap);

  Future<Map<String, dynamic>> patchMap(
    String path, {
    Object? body,
  }) =>
      _request('PATCH', path, body: body, parser: _asMap);

  Future<Map<String, dynamic>> deleteMap(
    String path, {
    Object? body,
  }) =>
      _request('DELETE', path, body: body, parser: _asMap);

  Future<T> _request<T>(
    String method,
    String path, {
    Object? body,
    Map<String, dynamic>? query,
    required T Function(dynamic) parser,
  }) async {
    try {
      final response = await _dio.request<dynamic>(
        path,
        data: body,
        queryParameters: query,
        options: Options(method: method),
      );
      if (response.statusCode != null &&
          response.statusCode! >= 400 &&
          response.statusCode! < 600) {
        throw ServerFailure(
          _messageFrom(response.data),
          statusCode: response.statusCode,
        );
      }
      return parser(response.data);
    } on Failure {
      rethrow;
    } on DioException catch (error) {
      throw _mapDioError(error);
    } catch (error) {
      throw UnknownFailure(error.toString());
    }
  }

  static Map<String, dynamic> _asMap(dynamic value) {
    if (value is Map<String, dynamic>) return value;
    if (value is Map) return Map<String, dynamic>.from(value);
    throw const ServerFailure('Respuesta inesperada del servidor');
  }

  static List<Map<String, dynamic>> _asMapList(dynamic value) {
    final source = value is Map && value['items'] is List
        ? value['items'] as List
        : value;
    if (source is! List) {
      throw const ServerFailure('Respuesta inesperada del servidor');
    }
    return source
        .whereType<Map>()
        .map((item) => Map<String, dynamic>.from(item))
        .toList();
  }

  static String _messageFrom(dynamic data) {
    if (data is Map) {
      final message = data['message'] ?? data['detail'] ?? data['error'];
      if (message is String) return message;
      if (message is List && message.isNotEmpty) return message.first.toString();
    }
    if (data is String && data.isNotEmpty) return data;
    return 'Error del servidor';
  }

  static Failure _mapDioError(DioException error) {
    switch (error.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
      case DioExceptionType.connectionError:
        return const NetworkFailure('No se pudo conectar con DashPay');
      case DioExceptionType.cancel:
        return const NetworkFailure('Petición cancelada');
      case DioExceptionType.badResponse:
        final status = error.response?.statusCode;
        final message = _messageFrom(error.response?.data);
        if (status == 401 || status == 403) {
          return AuthFailure(message, code: status.toString());
        }
        if (status == 404) return NotFoundFailure(message);
        return ServerFailure(message, statusCode: status);
      case DioExceptionType.badCertificate:
        return const NetworkFailure('Certificado TLS inválido');
      case DioExceptionType.unknown:
        return NetworkFailure(error.message ?? 'Error de red');
      default:
        return NetworkFailure(error.message ?? 'Error de red');
    }
  }
}
