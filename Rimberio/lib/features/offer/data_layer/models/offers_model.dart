import 'package:service_provider/core/network/json_list.dart';

class OfferModel {
  final int id;
  final String title;
  final String imageUrl;
  final String providerName;
  final String shopName;

  OfferModel({
    required this.id,
    required this.title,
    required this.imageUrl,
    required this.providerName,
    required this.shopName,
  });

  factory OfferModel.fromJson(Map<String, dynamic> json) {
    String url = '';
    if (json['media'] != null &&
        json['media']['image'] != null &&
        (json['media']['image'] as List).isNotEmpty) {
      url = json['media']['image'][0]['original_url'] ?? '';
    }

    return OfferModel(
      id: json['id'],
      title: json['title'] ?? '',
      imageUrl: url,
      providerName: json['serviceProvider']?['provider_name'] ?? '',
      shopName: json['serviceProvider']?['shop_name'] ?? '',
    );
  }

  static List<OfferModel> fromJsonList(dynamic json) {
    return JsonList.of(json, OfferModel.fromJson);
  }
}
