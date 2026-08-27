import 'package:get_storage/get_storage.dart';
import 'package:service_provider/common/widgets/app_user_avatar.dart';

const String kLastPhoneKey = 'last_phone';
const String kPasswordByPhoneKey = 'password_by_phone';

String loginPhoneInput(String? phone) {
  final key = normalizeAvatarPhone(phone);
  if (key.isEmpty) {
    return '';
  }
  return '0$key';
}

String? lastLoginPhone() {
  return GetStorage().read(kLastPhoneKey)?.toString();
}

void rememberLogin(String? phone) {
  final key = normalizeAvatarPhone(phone);
  if (key.isEmpty) {
    return;
  }
  final box = GetStorage();
  box.write(kLastPhoneKey, loginPhoneInput(phone));
  box.remove(kPasswordByPhoneKey);
}

void clearSavedPasswords() {
  GetStorage().remove(kPasswordByPhoneKey);
}
