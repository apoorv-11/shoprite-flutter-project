import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/widgets.dart';

import '../../firebase_options.dart';

class FirebaseInitializer {
  static Future<bool> init() async {
    WidgetsFlutterBinding.ensureInitialized();
    try {
      // TODO: Configure Firebase project
      // TODO: Add google-services.json / GoogleService-Info.plist
      await Firebase.initializeApp(
        options: DefaultFirebaseOptions.currentPlatform,
      );
      return true;
    } catch (_) {
      return false;
    }
  }
}
