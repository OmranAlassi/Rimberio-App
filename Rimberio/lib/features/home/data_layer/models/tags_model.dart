import '../../../../core/network/json_list.dart';

class TagsModel {
  final String name;
  TagsModel({required this.name});
  factory TagsModel.fromJson(Map<String, dynamic> json) {
    final raw = json['name']?.toString().trim() ?? '';
    final name = raw.toLowerCase() == 'motor' ? 'mortar' : raw;
    return TagsModel(name: name);
  }

  static List<TagsModel> fromJsonList(dynamic json) {
    return JsonList.of(json, TagsModel.fromJson);
  }
}
