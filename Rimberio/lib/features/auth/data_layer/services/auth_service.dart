import 'dart:io';

import 'package:dio/dio.dart';
import 'package:get_storage/get_storage.dart';
import 'package:service_provider/core/error/app_exception.dart';
import 'package:service_provider/core/network/api_client.dart';
import 'package:service_provider/features/auth/data_layer/models/city_model.dart';
import 'package:service_provider/features/auth/data_layer/models/state_model.dart';
import 'package:service_provider/features/auth/data_layer/models/user_model.dart';

class AuthService {
  final Dio _dio = ApiClient.instance;
  final box = GetStorage();

  Future<bool> login({required String phone, required String password}) {
    return ApiClient.run(() async {
      final response = await _dio.post(
        '/auth/login',
        data: {'phone': phone, 'password': password},
      );
      ApiClient.ensureSuccess(response, 'Login Failed');
      final payload = _mapData(response.data);
      if (payload == null) {
        throw AppException.fromBody(response.data, 'Login Failed');
      }
      _storeSession(payload, phone: phone);
      return true;
    });
  }

  Future<bool> otp({
    required String phone,
    required String code,
    required int forVerifiyAccount,
    bool persistSession = true,
  }) {
    return ApiClient.run(() async {
      final response = await _dio.post(
        '/auth/verify-code',
        data: {
          'phone': phone,
          'code': code,
          'for_verifiy_account': forVerifiyAccount,
        },
      );
      ApiClient.ensureSuccess(response, 'Login Failed');
      if (!persistSession) {
        return true;
      }
      final payload = _mapData(response.data);
      if (payload == null) {
        throw AppException.fromBody(response.data, 'Login Failed');
      }
      _storeSession(payload, phone: phone);
      return true;
    });
  }

  Future<List<CityModel>> getCities(int stateId) {
    return ApiClient.run(() async {
      final response = await _dio.get(
        '/cities',
        queryParameters: {'state_id': stateId},
      );
      ApiClient.ensureSuccess(response, 'Failed to load cities');
      return CityModel.fromJsonList(response.data);
    });
  }

  Future<List<StateModel>> getStates() {
    return ApiClient.run(() async {
      final response = await _dio.get('/states');
      ApiClient.ensureSuccess(response, 'Failed to load states');
      return StateModel.fromJsonList(response.data);
    });
  }

  Future<bool> signup({
    required String phone,
    required String firstname,
    required String lastname,
    required String password,
    required String passwordconfirmation,
    required int stateId,
    required int cityid,
  }) {
    return ApiClient.run(() async {
      final response = await _dio.post(
        '/auth/register',
        data: {
          'first_name': firstname,
          'last_name': lastname,
          'phone': phone,
          'password': password,
          'password_confirmation': passwordconfirmation,
          'city_id': cityid,
          'state_id': stateId,
        },
      );
      ApiClient.ensureSuccess(response, 'Signup Failed');
      return true;
    });
  }

  Future<bool> forgotPassword({required String phone}) {
    return ApiClient.run(() async {
      final response = await _dio.post(
        '/auth/forget-password',
        data: {'phone': phone},
      );
      ApiClient.ensureSuccess(response, 'Something went wrong');
      return true;
    });
  }

  Future<bool> resetpassword({
    required String phone,
    required String password,
    required String passwordconfirmation,
    required String code,
  }) {
    return ApiClient.run(() async {
      final response = await _dio.post(
        '/auth/reset-password',
        data: {
          'phone': phone,
          'code': code,
          'password': password,
          'password_confirmation': passwordconfirmation,
        },
      );
      ApiClient.ensureSuccess(response, 'Something went wrong');
      return true;
    });
  }

  Future<User?> updateProfile({
    required String firstName,
    required String lastName,
    int? cityid,
    File? imageFile,
  }) {
    return ApiClient.run(() async {
      final dataMap = <String, dynamic>{};
      if (firstName.isNotEmpty) {
        dataMap['first_name'] = firstName;
      }
      if (lastName.isNotEmpty) {
        dataMap['last_name'] = lastName;
      }
      if (cityid != null) {
        dataMap['city_id'] = cityid;
      }
      if (imageFile != null) {
        final fileName = 'avatar_${DateTime.now().millisecondsSinceEpoch}.jpg';
        dataMap['image'] = await MultipartFile.fromFile(
          imageFile.path,
          filename: fileName,
          contentType: MultipartFile.lookupMediaType(fileName),
        );
      }

      final response = await _dio.post(
        '/auth/update-profile',
        data: FormData.fromMap(dataMap),
      );
      ApiClient.ensureSuccess(response, 'Something went wrong');
      final data = response.data['data'];
      if (data == null) {
        throw AppException.local('Something went wrong');
      }
      final raw = Map<String, dynamic>.from(data['user'] ?? data);
      final user = User.fromJson(raw);
      raw['image'] = user.image;
      box.write('user_info', raw);
      return user;
    });
  }

  Future<bool> logout() async {
    try {
      final token = box.read('token');
      if (token != null && token.toString().isNotEmpty) {
        await _dio.delete('/auth/logout', data: {});
      }
    } catch (_) {
      // Still clear the local session so the user is not stuck logged in
    }
    await box.remove('token');
    await box.remove('user_info');
    return true;
  }

  Future<bool> changePassword({
    required String oldPassword,
    required String newPassword,
    required String newPasswordconfirmation,
    String? phone,
  }) {
    return ApiClient.run(() async {
      final data = <String, dynamic>{
        'old_password': oldPassword,
        'new_password': newPassword,
        'new_password_confirmation': newPasswordconfirmation,
      };
      if (phone != null && phone.trim().isNotEmpty) {
        data['phone'] = phone.trim();
      }
      final response = await _dio.post('/auth/change-password', data: data);
      ApiClient.ensureSuccess(response, 'Unauthenticated');
      final payload = _mapData(response.data);
      final token = payload?['token'];
      if (token != null && token.toString().isNotEmpty) {
        box.write('token', token.toString());
      }
      return true;
    });
  }

  Map<String, dynamic>? _mapData(dynamic body) {
    if (body is! Map) {
      return null;
    }
    final data = body['data'];
    if (data is! Map) {
      return null;
    }
    return Map<String, dynamic>.from(data);
  }

  void _storeSession(Map<String, dynamic> payload, {required String phone}) {
    box.write('token', payload['token']);
    final user = payload['user'];
    if (user is Map) {
      final map = Map<String, dynamic>.from(user);
      if (map['phone'] == null || map['phone'].toString().trim().isEmpty) {
        map['phone'] = phone;
      }
      box.write('user_info', map);
      return;
    }
    box.write('user_info', user);
  }
}
