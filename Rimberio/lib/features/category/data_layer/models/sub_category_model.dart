// ignore_for_file: non_constant_identifier_names

import 'package:service_provider/core/network/json_list.dart';

class SubCategoryModel {
  final int id;
  final String name;
  final String svgImage;

  SubCategoryModel({
    required this.id,
    required this.name,
    required this.svgImage,
  });

  factory SubCategoryModel.fromJson(Map<String, dynamic> json) {
    return SubCategoryModel(
      id: json['id'],
      name: json['name'] ?? '',
      svgImage: json['svg_image'] ?? '',
    );
  }

  static List<SubCategoryModel> fromJsonList(dynamic json) {
    return JsonList.of(json, SubCategoryModel.fromJson);
  }
}
