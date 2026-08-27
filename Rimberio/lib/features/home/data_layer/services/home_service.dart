import 'package:dio/dio.dart';
import 'package:service_provider/core/network/api_client.dart';
import 'package:service_provider/features/home/data_layer/models/slider_model.dart';
import 'package:service_provider/features/home/data_layer/models/tags_model.dart';

class HomeService {
  final Dio _dio = ApiClient.instance;

  Future<List<SliderModel>> getSliders() {
    return ApiClient.run(() async {
      final response = await _dio.get('/sliders');
      ApiClient.ensureSuccess(response, 'Slider loading failed');
      return SliderModel.fromJsonList(response.data);
    });
  }

  Future<List<TagsModel>> getTags() {
    return ApiClient.run(() async {
      final response = await _dio.get('/tags');
      ApiClient.ensureSuccess(response, 'Tag loading failed');
      return TagsModel.fromJsonList(response.data);
    });
  }
}
