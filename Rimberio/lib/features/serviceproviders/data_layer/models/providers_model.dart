import '../../../../core/network/json_list.dart';

class ProviderModel {
  final int id;
  final String providerName;
  final String shopName;
  final String description;
  final String address;
  final int views;
  final String mainImage;
  final List<String> gallery;
  final int subCategoryId;
  final String subCategoryName;
  final List<String> tags;

  ProviderModel({
    required this.id,
    required this.providerName,
    required this.shopName,
    required this.description,
    required this.address,
    required this.views,
    required this.mainImage,
    required this.gallery,
    required this.tags,
    required this.subCategoryId,
    required this.subCategoryName,
  });

  factory ProviderModel.fromJson(Map<String, dynamic> json) {
    final media = json['media'];
    final mainImg = media is Map ? _imageUrl(media['image']) : '';

    List<String> galleryUrls = [];
    if (media is Map && media['gallery'] is List) {
      galleryUrls = (media['gallery'] as List)
          .map(_imageUrl)
          .where((url) => url.isNotEmpty)
          .toList();
    }

    List<String> tagNames = [];
    if (json['tags'] != null) {
      tagNames = (json['tags'] as List)
          .map((e) => _tagName(e['name'].toString()))
          .toList();
    }

    int parsedViews = 0;
    if (json['views'] != null) {
      parsedViews = int.tryParse(json['views'].toString()) ?? 0;
    }

    return ProviderModel(
      id: json['id'],
      providerName: json['provider_name'] ?? '',
      shopName: json['shop_name'] ?? '',
      description: json['description'] ?? '',
      address: json['address'] ?? '',
      views: parsedViews,
      mainImage: mainImg,
      gallery: galleryUrls,
      subCategoryId: json['subCategory']?['id'] ?? 0,
      subCategoryName: json['subCategory']?['name'] ?? '',
      tags: tagNames,
    );
  }

  static List<ProviderModel> fromJsonList(dynamic json) {
    return JsonList.of(json, ProviderModel.fromJson);
  }

  static String _tagName(String name) {
    final trimmed = name.trim();
    if (trimmed.toLowerCase() == 'motor') return 'mortar';
    return trimmed;
  }

  /// Missing media must stay an empty string. `null.toString()` is `"null"`.
  static String _imageUrl(dynamic value) {
    if (value == null) return '';
    if (value is String) {
      final url = value.trim();
      if (url.isEmpty || url == 'null') return '';
      return url;
    }
    if (value is Map) {
      return _imageUrl(
        value['original_url'] ?? value['url'] ?? value['src'] ?? value['path'],
      );
    }
    if (value is List && value.isNotEmpty) {
      return _imageUrl(value.first);
    }
    return '';
  }
}
