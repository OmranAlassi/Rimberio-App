import 'package:service_provider/core/network/json_list.dart';

class GovernmentEntityModel {
  final int id;
  final String name;
  final String svgImage;
  final List<SocialLink> socialLinks;

  GovernmentEntityModel({
    required this.id,
    required this.name,
    required this.svgImage,
    required this.socialLinks,
  });

  factory GovernmentEntityModel.fromJson(Map<String, dynamic> json) {
    return GovernmentEntityModel(
      id: json['id'],
      name: json['name'],
      svgImage: json['svg_image'],
      socialLinks: json['socialLinks'] is List
          ? (json['socialLinks'] as List)
                .whereType<Map>()
                .map((item) => SocialLink.fromJson(Map<String, dynamic>.from(item)))
                .toList()
          : const [],
    );
  }

  static List<GovernmentEntityModel> fromJsonList(dynamic json) {
    return JsonList.of(json, GovernmentEntityModel.fromJson);
  }
}

class SocialLink {
  final int id;
  final String typeLabel;
  final String typeCaseName;
  final String value;

  SocialLink({
    required this.id,
    required this.typeLabel,
    required this.typeCaseName,
    required this.value,
  });

  factory SocialLink.fromJson(Map<String, dynamic> json) {
    return SocialLink(
      id: json['id'],
      typeLabel: json['type_label'],
      typeCaseName: json['type_case_name'],
      value: json['value'],
    );
  }

  static List<SocialLink> fromJsonList(dynamic json) {
    if (json is! Map || json['socialLinks'] is! List) {
      return const [];
    }
    return [
      for (final item in json['socialLinks'] as List)
        if (item is Map) SocialLink.fromJson(Map<String, dynamic>.from(item)),
    ];
  }
}
