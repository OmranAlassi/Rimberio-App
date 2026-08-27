import 'package:service_provider/core/network/json_list.dart';

class CityModel {
  int cityId;
  String cityName;
  CityModel({required this.cityId, required this.cityName});
  factory CityModel.fromJson(Map<String, dynamic> json) {
    return CityModel(cityId: json['id'], cityName: json['name']);
  }
  static List<CityModel> fromJsonList(dynamic json) {
    return JsonList.of(json, CityModel.fromJson);
  }
}
