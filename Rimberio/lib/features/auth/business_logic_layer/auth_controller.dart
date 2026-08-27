import 'dart:async';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:get/get.dart' hide Trans;
import 'package:easy_localization/easy_localization.dart';
import 'package:get_storage/get_storage.dart';
import 'package:image_picker/image_picker.dart';
import 'package:service_provider/common/widgets/app_user_avatar.dart';
import 'package:service_provider/core/error/app_exception.dart';
import 'package:service_provider/core/error/app_feedback.dart';
import 'package:service_provider/core/routing/routing_manager.dart';
import 'package:service_provider/core/session/session_reset.dart';
import 'package:service_provider/features/auth/data_layer/models/city_model.dart';
import 'package:service_provider/features/auth/data_layer/models/state_model.dart';
import 'package:service_provider/features/auth/data_layer/models/user_model.dart';
import 'package:service_provider/features/auth/data_layer/pending_provider_request.dart';
import 'package:service_provider/features/auth/data_layer/saved_login.dart';
import 'package:service_provider/features/auth/data_layer/services/auth_service.dart';
import 'package:service_provider/features/Settings/business_logic_layer/settings_controller.dart';

class AuthController extends GetxController {
  RxList<StateModel> states = <StateModel>[].obs;
  RxList<CityModel> cities = <CityModel>[].obs;
  RxInt selectedCityId = 0.obs;
  Rx<File?> imageFile = Rx<File?>(null);
  RxBool isobscure = true.obs;
  RxBool isobscure2 = true.obs;
  RxBool isobscure3 = true.obs;
  RxBool isobscure4 = true.obs;
  RxBool isobscure5 = true.obs;
  RxBool isobscure6 = true.obs;
  RxBool isobscure7 = true.obs;
  RxBool isobscure8 = true.obs;
  RxBool isChecked = false.obs;
  final AuthService _authService = AuthService();
  RxBool isLoading = false.obs;
  final RxBool isLoadingCities = false.obs;
  Rx<User?> currentUser = Rx<User?>(null);
  RxInt avatarStamp = 0.obs;
  final box = GetStorage();

  final SettingsController settingsController = Get.put(SettingsController());

  @override
  void onInit() {
    super.onInit();
    loadStates();
    loadUserData();
    avatarStamp.value = box.read('avatar_stamp') ?? 0;
  }

  String? get avatarUrl {
    final url = currentUser.value?.image;
    if (url == null || url.isEmpty) {
      return null;
    }
    final stamp = avatarStamp.value;
    if (stamp == 0) {
      return url;
    }
    final separator = url.contains('?') ? '&' : '?';
    return '$url${separator}v=$stamp';
  }

  RxList<CityModel> cityItems = <CityModel>[].obs;

  // -----------------LogIn-----------------//
  Future<void> login(String phone, String password) async {
    try {
      isLoading.value = true;
      final success = await _authService.login(
        phone: phone,
        password: password,
      );
      if (success) {
        rememberLogin(phone);
        loadUserData(phone: phone);
        final becameProvider = await PendingProviderRequest.submitAfterSession(
          phone: phone,
        );
        if (!becameProvider) {
          AppFeedback.success('Login successfuly', 'Welcome!');
        }
        Get.offAllNamed(RoutingManager.superHome);
      }
    } catch (e) {
      AppFeedback.error(e, title: 'Login Failed');
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> otp(String phone, String otp, int forverifiyaccount) async {
    try {
      isLoading.value = true;
      final success = await _authService.otp(
        phone: phone,
        code: otp,
        forVerifiyAccount: forverifiyaccount,
      );
      if (success) {
        loadUserData(phone: phone);
        AppFeedback.success('Login successfuly', 'Welcome!');
        Get.offAllNamed(RoutingManager.superHome);
      }
    } catch (e) {
      AppFeedback.error(e, title: 'Login Failed');
    } finally {
      isLoading.value = false;
    }
  }

  // -----------------Register-----------------//
  Future<void> loadStates() async {
    isLoading.value = true;
    try {
      states.value = await _authService.getStates();
    } catch (e) {
      AppFeedback.error(e);
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> loadCities(int stateId) async {
    selectedCityId.value = 0;
    isLoadingCities.value = true;
    try {
      cities.value = await _authService.getCities(stateId);
    } catch (e) {
      AppFeedback.error(e);
    } finally {
      isLoadingCities.value = false;
    }
  }

  //-----------------------signup----------------------------//
  Future<void> signup(
    String phone,
    String firstname,
    String lastname,
    int stateId,
    int cityid,
    String password,
    String passwordconfirmation,
  ) async {
    try {
      isLoading.value = true;
      bool success = await _authService.signup(
        firstname: firstname,
        lastname: lastname,
        phone: phone,
        stateId: stateId,
        cityid: cityid,
        password: password,
        passwordconfirmation: passwordconfirmation,
      );
      if (success) {
        AppFeedback.success(
          'Your information accepted',
          'you will resive a code message',
        );
        Get.offAllNamed(RoutingManager.verifyScr, arguments: phone);
      }
    } catch (e) {
      AppFeedback.error(e, title: 'Signup Failed');
    } finally {
      isLoading.value = false;
    }
  }

  //---------------------logout--------------------------//
  Future<void> logout() async {
    if (Get.isDialogOpen ?? false) {
      Get.back();
      await Future<void>.delayed(Duration.zero);
    }
    isLoading.value = true;
    try {
      rememberAvatarForPhone(
        currentUser.value?.phone,
        settingsController.imageFile.value,
      );
      await _authService.logout();
      currentUser.value = null;
      settingsController.imageFile.value = null;
      avatarStamp.value = 0;
      box.remove('avatar_stamp');
      isLoading.value = false;
      Get.offAllNamed(RoutingManager.loginScr);
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (isClosed) {
          return;
        }
        resetSessionControllers();
      });
    } catch (e) {
      AppFeedback.error(e, title: 'Log out Failed');
    } finally {
      isLoading.value = false;
    }
  }

  //------------ForgotPassword-------------//
  Future<void> forgotPassword(
    String phone, {
    bool openVerifyScreen = true,
  }) async {
    try {
      isLoading.value = true;
      bool success = await _authService.forgotPassword(phone: phone);
      if (success) {
        AppFeedback.success(
          'Reset password code sent successfully',
          'you will resive a code message',
        );
        if (openVerifyScreen) {
          Get.toNamed(
            RoutingManager.verifyScr,
            arguments: {'phone': phone, 'forPasswordReset': true},
          );
        }
      }
    } catch (e) {
      AppFeedback.error(e);
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> resetpassword(
    String phone,
    String password,
    String passwordconfirmation,
    String code,
  ) async {
    try {
      isLoading.value = true;
      bool success = await _authService.resetpassword(
        phone: phone,
        password: password,
        passwordconfirmation: passwordconfirmation,
        code: code,
      );
      if (success) {
        AppFeedback.success('Reset password successfully', 'Log in again');
        rememberLogin(phone);
        Get.offAllNamed(RoutingManager.loginScr, arguments: loginPhoneInput(phone));
      }
    } catch (e) {
      AppFeedback.error(e);
    } finally {
      isLoading.value = false;
    }
  }
  //---------------------------------------------------------------------------------------------------------

  //---------------------------updateProfile------------------------//
  Future<void> updateProfile(
    String fName,
    String lName,
    String phone,
    int? cityId,
  ) async {
    try {
      isLoading.value = true;
      User? updatedUser = await _authService.updateProfile(
        firstName: fName,
        lastName: lName,
        cityid: cityId,
        imageFile: settingsController.imageFile.value,
      );
      if (updatedUser != null) {
        final merged = (updatedUser.image == null || updatedUser.image!.isEmpty)
            ? updatedUser.copyWith(image: currentUser.value?.image)
            : updatedUser;
        final stored = box.read('user_info');
        if (stored is Map) {
          final map = Map<String, dynamic>.from(stored);
          map['image'] = merged.image;
          box.write('user_info', map);
        } else {
          box.write('user_info', merged.toJson());
        }
        final stamp = DateTime.now().millisecondsSinceEpoch;
        box.write('avatar_stamp', stamp);
        avatarStamp.value = stamp;
        final previousUrl = currentUser.value?.image;
        if (previousUrl != null && previousUrl.isNotEmpty) {
          imageCache.evict(NetworkImage(previousUrl));
        }
        if (merged.image != null && merged.image!.isNotEmpty) {
          imageCache.evict(NetworkImage(merged.image!));
        }

        AppFeedback.success('Update Profile', 'Updated successfully');
        Get.offNamed(RoutingManager.superHome);
        // Refreshed after the target page is laid out, changing it while that
        // page is being built breaks the layout phase
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (isClosed) {
            return;
          }
          currentUser.value = merged;
        });
      } else {
        AppFeedback.error(AppException.local('Something went wrong'));
      }
    } catch (e) {
      AppFeedback.error(e);
    } finally {
      isLoading.value = false;
    }
  }

  //------------------loadProfile---------------------------//

  void loadUserData({String? phone}) {
    try {
      final storedUser = box.read('user_info');
      if (storedUser is Map) {
        currentUser.value = User.fromJson(Map<String, dynamic>.from(storedUser));
      } else {
        currentUser.value = null;
      }
      final token = box.read('token');
      if (token is String && token.isNotEmpty) {
        settingsController.imageFile.value = loadPersistedUserAvatar(
          phone: phone ?? currentUser.value?.phone,
        );
      } else {
        settingsController.imageFile.value = null;
      }
    } catch (_) {
      currentUser.value = null;
    }
  }

  /// City and state names come from the API in the active language
  Future<void> refreshLocalizedProfile() async {
    loadUserData();
    final user = currentUser.value;
    if (user == null) {
      return;
    }

    try {
      states.value = await _authService.getStates();
    } catch (e) {
      AppFeedback.error(e);
    }

    final stateId = user.stateId ?? 0;
    if (stateId <= 0) {
      return;
    }

    String? stateName;
    for (final state in states) {
      if (state.stateId == stateId) {
        stateName = state.stateName;
        break;
      }
    }

    String? cityName;
    final cityId = user.cityId ?? 0;
    try {
      final fetched = await _authService.getCities(stateId);
      cities.value = fetched;
      if (cityId > 0) {
        for (final city in fetched) {
          if (city.cityId == cityId) {
            cityName = city.cityName;
            break;
          }
        }
      }
    } catch (e) {
      AppFeedback.error(e);
    }

    if (cityName == null && stateName == null) {
      return;
    }

    final updated = user.copyWith(
      cityName: cityName ?? user.cityName,
      stateName: stateName ?? user.stateName,
    );
    currentUser.value = updated;
    final stored = box.read('user_info');
    final map = stored is Map
        ? Map<String, dynamic>.from(stored)
        : <String, dynamic>{};
    map.addAll(updated.toJson());
    box.write('user_info', map);
  }

  String? _accountPhone() {
    final fromUser = currentUser.value?.phone;
    if (fromUser != null && fromUser.trim().isNotEmpty) {
      return fromUser.trim();
    }
    final stored = box.read('user_info');
    if (stored is Map) {
      final phone = stored['phone']?.toString().trim();
      if (phone != null && phone.isNotEmpty) {
        return phone;
      }
    }
    return lastLoginPhone();
  }

  Future<void> changePassword(
    String oldPassword,
    String newPassword,
    String newPasswordconfirmation,
  ) async {
    try {
      isLoading.value = true;
      final phone = _accountPhone();
      bool success = await _authService.changePassword(
        oldPassword: oldPassword,
        newPassword: newPassword,
        newPasswordconfirmation: newPasswordconfirmation,
        phone: phone,
      );
      if (success) {
        rememberLogin(phone);
        box.remove('token');
        AppFeedback.success('Change Password', 'Password Changed successfully');
        Get.offAllNamed(
          RoutingManager.loginScr,
          arguments: loginPhoneInput(phone),
        );
      } else {
        AppFeedback.error(AppException.local('Unauthenticated'));
      }
    } catch (e) {
      AppFeedback.error(e);
    } finally {
      isLoading.value = false;
    }
  }

  // -----------------validators-----------------//
  FormFieldValidator<String> instagramValidator() {
    return (value) {
      if (value == null || value.isEmpty) {
        return 'Please fill out this field'.tr();
      }
      final uri = Uri.tryParse(value);

      if (uri == null || !uri.isAbsolute || !value.contains("instagram.com")) {
        return 'Please enter a valid Instagram link'.tr();
      }

      return null;
    };
  }

  FormFieldValidator<String> facebookValidator() {
    return (value) {
      if (value == null || value.isEmpty) {
        return 'Please fill out this field'.tr();
      }

      final uri = Uri.tryParse(value);

      if (uri == null || !uri.isAbsolute || !value.contains("facebook.com")) {
        return 'Please enter a valid Facebook link'.tr();
      }

      return null;
    };
  }

  FormFieldValidator<String> digitsOnlyValidator() {
    return (value) {
      if (value == null || value.isEmpty) {
        return 'Please fill out this field'.tr();
      } else if (!RegExp(r'^[0-9]+$').hasMatch(value)) {
        return 'Only digits are allowed'.tr();
      }
      return null;
    };
  }

  FormFieldValidator<String> requiredFieldValidator(String message) {
    return (value) {
      if (value == null || value.isEmpty) {
        return message.tr();
      }
      return null;
    };
  }

  FormFieldValidator<String> phoneValidator() {
    return (value) {
      if (value == null || value.isEmpty) {
        return 'Please fill out this field'.tr();
      } else if (value.length != 10) {
        return 'Phone number must be 10 digits'.tr();
      } else if (!RegExp(r'^[0-9]+$').hasMatch(value)) {
        return 'Only digits are allowed'.tr();
      } else if (!value.startsWith('09')) {
        return 'Phone number must start with 09'.tr();
      }
      return null;
    };
  }

  FormFieldValidator<String> validatePassword() {
    return (value) {
      if (value == null || value.isEmpty) {
        return 'Please fill out this field'.tr();
      }
      if (value.length < 8) {
        return 'you need to have more than 8 characters'.tr();
      }
      // if (!value.contains(RegExp(r'[A-Z]'))) {
      //   return 'Missing uppercase letter'.tr();
      // }
      // if (!value.contains(RegExp(r'[a-z]'))) {
      //   return 'Missing lowercase letter'.tr();
      // }
      // if (!value.contains(RegExp(r'\d'))) {
      //   return 'Missing a number'.tr();
      // }
      // if (!value.contains(RegExp(r'[!@#$%^&*]'))) {
      //   return 'Missing special character'.tr();
      // }
      return null;
    };
  }

  FormFieldValidator<String> confirmPasswordValidator(
    TextEditingController passController,
  ) {
    return (value) {
      if (value == null || value.isEmpty) {
        return 'Please fill out this field'.tr();
      }
      if (passController.text != value) {
        return 'Password do not match'.tr();
      }
      return null;
    };
  }

  Future<void> pickImage() async {
    try {
      final pickedFile = await ImagePicker().pickImage(
        source: ImageSource.gallery,
        maxWidth: 1080,
        imageQuality: 70,
      );

      if (pickedFile != null) {
        imageFile.value = File(pickedFile.path);
      }
    } catch (e) {
      AppFeedback.error(AppException.local('Unable to pick image'));
    }
  }
}
