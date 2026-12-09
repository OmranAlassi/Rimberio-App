import 'package:flutter/widgets.dart';

import '../../../Settings/presentation_layer/screens/Settings_screen.dart';
import '../../../governmententities/presentation_layer/screens/governmententities_screen.dart';
import '../../../offer/presentation_layer/screens/offerlistpage.dart';
import '../../../serviceproviders/presentation_layer/screens/serviceproviders_screen.dart';
import '../../presentation_layer/screens/home_screen.dart';

class ClassesList {
  static List<Widget> buildPages() {
    return [
      HomeScreen(),
      Offerlistpage(),
      ServiceprovidersScreen(),
      GovernmententitiesScreen(),
      SettingsScreen(),
    ];
  }
}
