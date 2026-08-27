import 'package:dio/dio.dart';
import 'package:service_provider/core/network/api_client.dart';
import 'package:service_provider/features/category/data_layer/models/category_model.dart';
import 'package:service_provider/features/category/data_layer/models/sub_category_model.dart';

class CategoryService {
  final Dio _dio = ApiClient.instance;

  Future<List<CategoryModel>> getCategories({String? name}) {
    return ApiClient.run(() async {
      final response = await _dio.get(
        '/categories',
        queryParameters: name != null ? {'name': name} : null,
      );
      ApiClient.ensureSuccess(response, 'Failed to load categories');
      return CategoryModel.fromJsonList(response.data);
    });
  }

  Future<List<SubCategoryModel>> getSubCategories(
    int categoryId, {
    String? name,
  }) {
    return ApiClient.run(() async {
      final queryParams = <String, dynamic>{'category_ids[0]': categoryId};
      if (name != null && name.isNotEmpty) {
        queryParams['name'] = name;
      }
      final response = await _dio.get(
        '/sub-categories',
        queryParameters: queryParams,
      );
      ApiClient.ensureSuccess(response, 'Failed to load sub-categories');
      return SubCategoryModel.fromJsonList(response.data);
    });
  }
}
