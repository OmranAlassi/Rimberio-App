// ignore_for_file: non_constant_identifier_names

class User {
  final int id;
  final String first_name;
  final String last_name;
  final String phone;
  final String? image;
  final int? cityId;
  final int? stateId;
  final String? cityName;
  final String? stateName;

  User({
    required this.id,
    required this.first_name,
    required this.last_name,
    required this.phone,
    this.image,
    this.cityId,
    this.stateId,
    this.cityName,
    this.stateName,
  });

  factory User.fromJson(Map<String, dynamic> json) {
    final city = json['city'];
    final cityMap = city is Map ? Map<String, dynamic>.from(city) : null;
    final stateRaw = cityMap?['state'] ?? json['state'];
    final stateMap = stateRaw is Map
        ? Map<String, dynamic>.from(stateRaw)
        : null;
    return User(
      id: json['id'] is int ? json['id'] : int.tryParse('${json['id']}') ?? 0,
      first_name: json['first_name'] ?? '',
      last_name: json['last_name'] ?? '',
      phone: json['phone']?.toString() ?? '',
      image: extractImageUrl(json),
      cityId: _readInt(json['city_id']) ?? _readInt(cityMap?['id']),
      stateId:
          _readInt(json['state_id']) ??
          _readInt(stateMap?['id']) ??
          _readInt(cityMap?['state_id']),
      cityName: cityMap != null
          ? cityMap['name']?.toString()
          : (city is String ? city : null),
      stateName: stateMap != null ? stateMap['name']?.toString() : null,
    );
  }

  User copyWith({
    int? id,
    String? first_name,
    String? last_name,
    String? phone,
    String? image,
    int? cityId,
    int? stateId,
    String? cityName,
    String? stateName,
  }) {
    return User(
      id: id ?? this.id,
      first_name: first_name ?? this.first_name,
      last_name: last_name ?? this.last_name,
      phone: phone ?? this.phone,
      image: image ?? this.image,
      cityId: cityId ?? this.cityId,
      stateId: stateId ?? this.stateId,
      cityName: cityName ?? this.cityName,
      stateName: stateName ?? this.stateName,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'first_name': first_name,
      'last_name': last_name,
      'phone': phone,
      'image': image,
      'city_id': cityId,
      'state_id': stateId,
      'city': {
        'id': cityId,
        'name': cityName,
        'state': {'id': stateId, 'name': stateName},
      },
    };
  }

  static int? _readInt(dynamic value) {
    if (value == null) {
      return null;
    }
    if (value is int) {
      return value;
    }
    return int.tryParse(value.toString());
  }

  /// The API sends the avatar as a string, a media object, or a media list
  static String? extractImageUrl(Map<String, dynamic> json) {
    return _asUrl(json['image']) ??
        _asUrl(json['avatar']) ??
        _asUrl(json['profile_image']) ??
        _fromMedia(json['media']);
  }

  static String? _fromMedia(dynamic media) {
    if (media is Map) {
      return _asUrl(media['image']) ??
          _asUrl(media['avatar']) ??
          _asUrl(media['profile']);
    }
    if (media is List && media.isNotEmpty) {
      return _asUrl(media.first);
    }
    return null;
  }

  static String? _asUrl(dynamic value) {
    if (value == null) {
      return null;
    }
    if (value is String) {
      final url = value.trim();
      return url.isEmpty ? null : url;
    }
    if (value is Map) {
      return _asUrl(
        value['original_url'] ?? value['url'] ?? value['src'] ?? value['path'],
      );
    }
    if (value is List && value.isNotEmpty) {
      return _asUrl(value.first);
    }
    return null;
  }
}
