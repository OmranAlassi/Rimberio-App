import 'package:service_provider/core/network/json_list.dart';

class SliderModel {
  final int id;
  final String title;
  final String image;

  SliderModel({required this.id, required this.title, required this.image});

  factory SliderModel.fromJson(Map<String, dynamic> json) {
    return SliderModel(
      id: json['id'],
      title: json['title'] ?? '',
      image: json['image'] ?? '',
    );
  }

  static List<SliderModel> fromJsonList(dynamic json) {
    return JsonList.of(json, SliderModel.fromJson);
  }
}
