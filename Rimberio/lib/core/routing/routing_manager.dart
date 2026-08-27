import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:service_provider/core/animation/app_motion.dart';
import 'package:service_provider/core/animation/app_page_transition.dart';
import 'package:service_provider/features/auth/presentation_layer/screens/changepassword_screen.dart';
import 'package:service_provider/features/auth/presentation_layer/screens/verify_screen.dart';
import 'package:service_provider/features/category/presentation_layer/screens/all_category_screen.dart';
import 'package:service_provider/features/category/presentation_layer/screens/category_screen.dart';
import 'package:service_provider/features/notification/presentation_layer/screens/notification_screen.dart';
import 'package:service_provider/features/serviceproviders/presentation_layer/screens/providerdetail_screen.dart';
import 'package:service_provider/features/Settings/presentation_layer/screens/contactus_screen.dart';
import 'package:service_provider/features/Settings/presentation_layer/screens/editprofile_screen.dart';
import 'package:service_provider/features/Settings/presentation_layer/screens/privacy_policy_screen.dart';
import 'package:service_provider/features/Settings/presentation_layer/screens/Settings_screen.dart';
import 'package:service_provider/features/auth/presentation_layer/screens/forgetpassword_screen.dart';
import 'package:service_provider/features/auth/presentation_layer/screens/login_screen.dart';
import 'package:service_provider/features/auth/presentation_layer/screens/provider_screen.dart';
import 'package:service_provider/features/auth/presentation_layer/screens/register_screen.dart';
import 'package:service_provider/features/auth/presentation_layer/screens/resetpassword_screen.dart';
import 'package:service_provider/features/governmententities/presentation_layer/screens/governmententities_screen.dart';
import 'package:service_provider/features/home/presentation_layer/screens/home_screen.dart';
import 'package:service_provider/features/home/presentation_layer/screens/super_home.dart';
import 'package:service_provider/features/offer/presentation_layer/screens/offerlistpage.dart';
import 'package:service_provider/features/serviceproviders/presentation_layer/screens/serviceproviders_screen.dart';
import 'package:service_provider/features/splash/presentation_layer/screens/splash_screen.dart';

class RoutingManager {
  static String splashScr = '/';
  static String loginScr = '/Login';
  static String registerScr = '/SignUp';
  static String verifyScr = '/verifyScreen';
  static String forgetpassword = '/Forgetpassword';
  static String resetPassword = '/ResetPassword';
  static String superHome = '/SuperHome';
  static String homeScr = '/Home';
  static String providerScr = '/Provider';
  static String offer = '/Offer';
  static String serviceproviders = '/Serviceproviders';
  static String governmententities = '/Governmententities';
  static String settings = '/SettingsPage';
  static String privacyScr = '/PrivacyPolicy';
  static String contactUsScr = '/ContactUs';
  static String changepasswordScr = '/ChangepasswordScreen';
  static String editprofileScr = '/EditprofileScreen';
  static String notificationScr = '/NotificationScreen';
  static String allCategoryScr = '/AllCategoryScreen';
  static String categoryScreen = '/CategoryScreen';
  static String providerdetailScr = '/ProviderdetailScreen';

  static GetPage _page(String name, Widget Function() page) {
    return GetPage(
      name: name,
      page: page,
      customTransition: AppFadeSlideTransition(),
      transitionDuration: AppMotion.page,
      curve: AppMotion.easeOut,
    );
  }

  static String _argumentPhone() {
    final args = Get.arguments;
    if (args is String) {
      return args;
    }
    if (args is Map) {
      return args['phone']?.toString() ?? '';
    }
    return '';
  }

  static String _argumentText(String key) {
    final args = Get.arguments;
    if (args is Map) {
      return args[key]?.toString() ?? '';
    }
    return '';
  }

  static bool _argumentFlag(String key) {
    final args = Get.arguments;
    return args is Map && args[key] == true;
  }

  static List<GetPage> getPages() {
    return [
      _page(splashScr, () => SplashScreen()),
      _page(loginScr, () => LoginScreen()),
      _page(registerScr, () => RegisterScr()),
      _page(
        verifyScr,
        () => VerifyScreen(
          phone: _argumentPhone(),
          forPasswordReset: _argumentFlag('forPasswordReset'),
        ),
      ),
      _page(forgetpassword, () => ForgetpasswordScreen()),
      _page(
        resetPassword,
        () => ResetpasswordScreen(
          phone: _argumentPhone(),
          code: _argumentText('code'),
        ),
      ),
      _page(superHome, () => SuperHome()),
      _page(homeScr, () => HomeScreen()),
      _page(providerScr, () => ProviderScreen()),
      _page(offer, () => Offerlistpage()),
      _page(serviceproviders, () => ServiceprovidersScreen()),
      _page(governmententities, () => GovernmententitiesScreen()),
      _page(settings, () => SettingsScreen()),
      _page(privacyScr, () => PrivacyPolicyScreen()),
      _page(contactUsScr, () => ContactusScreen()),
      _page(changepasswordScr, () => ChangepasswordScreen()),
      _page(editprofileScr, () => EditprofileScreen()),
      _page(notificationScr, () => NotificationScreen()),
      _page(allCategoryScr, () => AllCategoryScreen()),
      _page(providerdetailScr, () => ProviderdetailScreen()),
      _page(categoryScreen, () => CategoryScreen()),
    ];
  }
}
