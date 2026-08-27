import 'package:service_provider/core/network/json_list.dart';

class StateModel {
  int stateId;
  String stateName;
  StateModel({required this.stateId, required this.stateName});
  factory StateModel.fromJson(Map<String, dynamic> json) {
    return StateModel(stateId: json['id'], stateName: json['name']);
  }
  static List<StateModel> fromJsonList(dynamic json) {
    return JsonList.of(json, StateModel.fromJson);
  }
}
