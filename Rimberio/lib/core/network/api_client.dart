import 'package:dio/dio.dart';
import 'package:flutter/widgets.dart';
import 'package:get/get.dart' hide Response;
import 'package:get_storage/get_storage.dart';
import 'package:service_provider/core/error/app_exception.dart';
import 'package:service_provider/core/network/api_config.dart';

class ApiClient {
  ApiClient._() {
    _dio = Dio(
      BaseOptions(
        baseUrl: ApiConfig.baseUrl,
        connectTimeout: const Duration(seconds: 20),
        receiveTimeout: const Duration(seconds: 25),
        sendTimeout: const Duration(seconds: 25),
        headers: const {'Accept': 'application/json'},
      ),
    );
    _dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) {
          options.headers['Accept'] = 'application/json';
          options.headers['Accept-Language'] = _languageCode();
          if (options.extra['skipAuth'] == true) {
            options.headers.remove('Authorization');
          } else if (_shouldAttachToken(options.path)) {
            final token = GetStorage().read('token');
            if (token != null && token.toString().isNotEmpty) {
              options.headers['Authorization'] = 'Bearer $token';
            }
          }
          handler.next(options);
        },
      ),
    );
  }

  late final Dio _dio;
  static final ApiClient _instance = ApiClient._();

  static Dio get instance => _instance._dio;

  static Future<T> run<T>(Future<T> Function() request) async {
    try {
      return await request();
    } catch (e) {
      throw AppException.from(e);
    }
  }

  static void ensureSuccess(Response response, String fallbackKey) {
    final code = response.statusCode ?? 0;
    final data = response.data;
    if (code >= 200 && code < 300) {
      if (data is Map && data['success'] == false) {
        throw AppException.fromBody(data, fallbackKey, statusCode: code);
      }
      return;
    }
    throw AppException.fromBody(data, fallbackKey, statusCode: code);
  }

  static bool _shouldAttachToken(String path) {
    const public = [
      '/auth/login',
      '/auth/register',
      '/auth/forget-password',
      '/auth/reset-password',
      '/auth/verify-code',
    ];
    return public.every((item) => !path.contains(item));
  }

  static String _languageCode() {
    final fromGet = Get.locale?.languageCode;
    if (fromGet != null && fromGet.isNotEmpty) {
      return fromGet;
    }
    try {
      final context = Get.context;
      if (context != null && context.mounted) {
        return Localizations.localeOf(context).languageCode;
      }
    } catch (_) {}
    return 'en';
  }
}
