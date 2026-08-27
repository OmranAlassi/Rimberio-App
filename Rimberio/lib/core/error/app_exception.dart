import 'dart:async';
import 'dart:io';

import 'package:dio/dio.dart';
import 'package:easy_localization/easy_localization.dart';

class AppException implements Exception {
  const AppException._(
    this._message, {
    this.fromServer = false,
    this.statusCode,
  });

  final String _message;
  final bool fromServer;
  final int? statusCode;

  String get userMessage => fromServer ? _message : _message.tr();

  factory AppException.local(String key) => AppException._(key);

  factory AppException.server(String message, {int? statusCode}) {
    return AppException._(message, fromServer: true, statusCode: statusCode);
  }

  factory AppException.fromBody(
    dynamic data,
    String fallbackKey, {
    int? statusCode,
  }) {
    return _parseBody(data, statusCode) ?? AppException.local(fallbackKey);
  }

  static bool isUserFacing(Object error) {
    return error is AppException ||
        error is DioException ||
        error is SocketException ||
        error is TimeoutException ||
        error is HandshakeException ||
        error is HttpException;
  }

  factory AppException.from(Object error) {
    if (error is AppException) {
      return error;
    }
    if (error is DioException) {
      return AppException.fromDio(error);
    }
    if (error is SocketException) {
      return AppException.local('No internet connection');
    }
    if (error is TimeoutException) {
      return AppException.local('Request timed out');
    }
    if (error is HttpException || error is HandshakeException) {
      return AppException.local('Unable to reach the server');
    }
    if (error is FormatException ||
        error is TypeError ||
        error is NoSuchMethodError) {
      return AppException.local('Invalid response from server');
    }
    final text = error.toString();
    if (text.contains('SocketException') ||
        text.contains('Failed host lookup') ||
        text.contains('Network is unreachable')) {
      return AppException.local('No internet connection');
    }
    return AppException.local('Something went wrong');
  }

  factory AppException.fromDio(DioException error) {
    switch (error.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
        return AppException.local('Request timed out');
      case DioExceptionType.connectionError:
        return AppException.local('No internet connection');
      case DioExceptionType.badCertificate:
        return AppException.local('Unable to reach the server');
      case DioExceptionType.cancel:
        return AppException.local('Request cancelled');
      case DioExceptionType.badResponse:
        return _fromResponse(error.response);
      case DioExceptionType.unknown:
        final cause = error.error;
        if (cause is SocketException) {
          return AppException.local('No internet connection');
        }
        if (cause is HandshakeException) {
          return AppException.local('Unable to reach the server');
        }
        return AppException.from(cause ?? 'Something went wrong');
    }
  }

  static AppException _fromResponse(Response? response) {
    final code = response?.statusCode;
    final parsed = _parseBody(response?.data, code);
    switch (code) {
      case 400:
      case 422:
        return parsed ?? AppException.local('Something went wrong');
      case 401:
        final path = response?.requestOptions.path ?? '';
        if (_isPublicAuth(path)) {
          return parsed ?? AppException.local('Login Failed');
        }
        return parsed ??
            AppException.local('Session expired, please log in again');
      case 403:
        return parsed ?? AppException.local('You do not have permission');
      case 404:
        return parsed ??
            AppException.local('The requested data was not found');
      case 413:
        return parsed ?? AppException.local('The file is too large');
      case 429:
        return parsed ?? AppException.local('Too many attempts, please wait');
      case 500:
      case 502:
      case 503:
      case 504:
        return parsed ??
            AppException.local('Server is busy, please try again later');
      default:
        return parsed ?? AppException.local('Something went wrong');
    }
  }

  static AppException? _parseBody(dynamic data, int? statusCode) {
    if (data is Map) {
      final errors = data['errors'];
      if (errors is Map && errors.isNotEmpty) {
        final first = errors.values.first;
        if (first is List && first.isNotEmpty) {
          return AppException.server(
            first.first.toString(),
            statusCode: statusCode,
          );
        }
        if (first is String && first.trim().isNotEmpty) {
          return AppException.server(first, statusCode: statusCode);
        }
      }
      final message = data['message'];
      if (message is String && message.trim().isNotEmpty) {
        return AppException.server(message, statusCode: statusCode);
      }
    }
    if (data is String &&
        data.trim().isNotEmpty &&
        data.length < 180 &&
        !data.contains('<')) {
      return AppException.server(data, statusCode: statusCode);
    }
    return null;
  }

  static bool _isPublicAuth(String path) {
    const public = [
      '/auth/login',
      '/auth/register',
      '/auth/forget-password',
      '/auth/reset-password',
      '/auth/verify-code',
    ];
    return public.any(path.contains);
  }

  @override
  String toString() => userMessage;
}
