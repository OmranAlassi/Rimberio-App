import 'package:service_provider/core/error/app_exception.dart';
import 'package:service_provider/core/error/app_feedback.dart';
import 'package:url_launcher/url_launcher.dart';

class AppUrlLauncher {
  static Future<void> launchStaticUrl(String value, String type) async {
    try {
      final trimmed = value.trim();
      if (trimmed.isEmpty) {
        AppFeedback.error(AppException.local('Could not open the link'));
        return;
      }
      final Uri url;
      if (type.toUpperCase() == 'PHONE') {
        url = Uri.parse('tel:$trimmed');
      } else {
        url = Uri.parse(trimmed);
      }

      final opened = await launchUrl(url, mode: LaunchMode.externalApplication);
      if (!opened) {
        AppFeedback.error(AppException.local('Could not open the link'));
      }
    } catch (e) {
      AppFeedback.error(AppException.local('Could not open the link'));
    }
  }
}
