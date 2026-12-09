import 'dart:io';

import 'package:fancy_shimmer_image/fancy_shimmer_image.dart';
import 'package:flutter/material.dart';
import 'package:get_storage/get_storage.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

const String kDefaultUserAvatar = 'assets/images/person-male-svgrepo-com.png';
const String kAvatarByPhoneKey = 'avatar_by_phone';
const String kAvatarLocalPathKey = 'avatar_local_path';

class AppCachedUserAvatar extends StatelessWidget {
  const AppCachedUserAvatar({
    super.key,
    required this.size,
    this.localFile,
    this.imageUrl,
  });

  final double size;
  final File? localFile;
  final String? imageUrl;

  bool get _hasUrl {
    final url = imageUrl?.trim() ?? '';
    if (url.isEmpty || url == 'null') return false;
    final uri = Uri.tryParse(url);
    return uri != null && uri.hasScheme && uri.host.isNotEmpty;
  }

  @override
  Widget build(BuildContext context) {
    final file = localFile;
    final Widget image;
    if (file != null && file.existsSync()) {
      image = Image.file(file, width: size, height: size, fit: BoxFit.cover);
    } else if (_hasUrl) {
      image = FancyShimmerImage(
        imageUrl: imageUrl!.trim(),
        width: size,
        height: size,
        boxFit: BoxFit.cover,
        shimmerBaseColor: const Color(0xFFE6EBF2),
        shimmerHighlightColor: const Color(0xFFF6F8FB),
        shimmerBackColor: const Color(0xFFE6EBF2),
        errorWidget: Image.asset(
          kDefaultUserAvatar,
          width: size,
          height: size,
          fit: BoxFit.cover,
        ),
      );
    } else {
      image = Image.asset(
        kDefaultUserAvatar,
        width: size,
        height: size,
        fit: BoxFit.cover,
      );
    }

    return ClipOval(
      child: SizedBox(
        width: size,
        height: size,
        child: ColoredBox(color: Colors.white, child: image),
      ),
    );
  }
}

ImageProvider appUserAvatarImage({File? localFile, String? imageUrl}) {
  if (localFile != null && localFile.existsSync()) {
    return FileImage(localFile);
  }
  if (imageUrl != null && imageUrl.isNotEmpty) {
    return NetworkImage(imageUrl);
  }
  return const AssetImage(kDefaultUserAvatar);
}

/// Same phone always maps to the same storage key (963 / leading 0 / spaces).
String normalizeAvatarPhone(String? phone) {
  if (phone == null || phone.isEmpty) {
    return '';
  }
  var digits = phone.replaceAll(RegExp(r'\D'), '');
  if (digits.startsWith('963')) {
    digits = digits.substring(3);
  }
  if (digits.startsWith('0')) {
    digits = digits.substring(1);
  }
  return digits;
}

String? _phoneFromUserInfo() {
  final stored = GetStorage().read('user_info');
  if (stored is Map) {
    return stored['phone']?.toString();
  }
  return null;
}

Map<String, String> _avatarByPhone() {
  final raw = GetStorage().read(kAvatarByPhoneKey);
  if (raw is! Map) {
    return <String, String>{};
  }
  final mapped = <String, String>{};
  raw.forEach((key, value) {
    if (value is String && value.isNotEmpty) {
      mapped[key.toString()] = value;
    }
  });
  return mapped;
}

void _writeAvatarByPhone(Map<String, String> map) {
  GetStorage().write(kAvatarByPhoneKey, Map<String, String>.from(map));
}

void _bindPhoneToPath(String phone, String path) {
  final key = normalizeAvatarPhone(phone);
  if (key.isEmpty) {
    return;
  }
  final map = _avatarByPhone();
  map[key] = path;
  _writeAvatarByPhone(map);
}

void _deleteFileIfUnused(String? path, {String? keepForPhoneKey}) {
  if (path == null || path.isEmpty) {
    return;
  }
  final stillUsed = _avatarByPhone().entries.any(
    (entry) => entry.value == path && entry.key != keepForPhoneKey,
  );
  if (stillUsed) {
    return;
  }
  final file = File(path);
  if (file.existsSync()) {
    file.deleteSync();
  }
}

/// Copies the picked photo into app storage, keyed by the account phone.
Future<File> persistUserAvatar(File source, {String? phone}) async {
  final directory = await getApplicationDocumentsDirectory();
  final fileName = 'avatar_${DateTime.now().millisecondsSinceEpoch}.jpg';
  final destination = File(p.join(directory.path, fileName));
  final saved = await source.copy(destination.path);

  final accountPhone = phone ?? _phoneFromUserInfo();
  final phoneKey = normalizeAvatarPhone(accountPhone);
  if (phoneKey.isNotEmpty && accountPhone != null) {
    final previousPath = _avatarByPhone()[phoneKey];
    _bindPhoneToPath(accountPhone, saved.path);
    _deleteFileIfUnused(previousPath, keepForPhoneKey: phoneKey);
  }

  GetStorage().remove(kAvatarLocalPathKey);
  return saved;
}

/// Only returns a file stored for this phone. Never falls back to another account.
File? loadPersistedUserAvatar({String? phone}) {
  final accountPhone = phone ?? _phoneFromUserInfo();
  final phoneKey = normalizeAvatarPhone(accountPhone);
  if (phoneKey.isEmpty) {
    return null;
  }

  final path = _avatarByPhone()[phoneKey];
  if (path is String && File(path).existsSync()) {
    return File(path);
  }
  return null;
}

/// Keeps the photo on disk under this phone so logout does not lose it.
void rememberAvatarForPhone(String? phone, File? file) {
  final path = file?.path;
  if (path == null || path.isEmpty || !File(path).existsSync()) {
    return;
  }
  final accountPhone = phone ?? _phoneFromUserInfo() ?? '';
  if (normalizeAvatarPhone(accountPhone).isEmpty) {
    return;
  }
  _bindPhoneToPath(accountPhone, path);
  GetStorage().remove(kAvatarLocalPathKey);
}
