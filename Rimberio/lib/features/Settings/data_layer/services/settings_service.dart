import 'package:dio/dio.dart';
import 'package:service_provider/core/network/api_client.dart';
import 'package:service_provider/features/Settings/data_layer/models/policy_model.dart';

class SettingsService {
  final Dio _dio = ApiClient.instance;

  Future<bool> contactUs({
    required String firstName,
    required String lastName,
    required String phone,
    required String message,
  }) {
    return ApiClient.run(() async {
      final response = await _dio.post(
        '/contacts',
        data: {
          'first_name': firstName,
          'last_name': lastName,
          'message': message,
          'phone': phone,
        },
      );
      ApiClient.ensureSuccess(response, 'Something went wrong');
      return true;
    });
  }

  Future<List<PolicyModel>> getPages() {
    return ApiClient.run(() async {
      final response = await _dio.get('/pages');
      ApiClient.ensureSuccess(response, 'Failed to load pages');
      return PolicyModel.fromJsonList(response.data);
    });
  }
}
