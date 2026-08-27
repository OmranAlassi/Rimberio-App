import 'package:service_provider/core/error/app_exception.dart';

class JsonList {
  static List<T> of<T>(
    dynamic json,
    T Function(Map<String, dynamic> item) map,
  ) {
    if (json is! Map) {
      throw AppException.local('Invalid response from server');
    }
    final data = json['data'];
    if (data is! List) {
      throw AppException.local('Invalid response from server');
    }
    return [
      for (final item in data)
        if (item is Map) map(Map<String, dynamic>.from(item)),
    ];
  }
}
