import 'package:dio/dio.dart';
import 'package:service_provider/core/network/api_client.dart';
import 'package:service_provider/features/serviceproviders/data_layer/models/providers_model.dart';

class ProviderService {
  final Dio _dio = ApiClient.instance;

  Future<List<ProviderModel>> fetchProviders({String? name}) {
    return ApiClient.run(() async {
      final response = await _dio.get(
        '/service-providers',
        queryParameters: name != null ? {'name': name} : null,
      );
      ApiClient.ensureSuccess(response, 'Failed to load Providers');
      return ProviderModel.fromJsonList(response.data);
    });
  }
}
