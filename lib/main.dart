import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'core/app.dart';
import 'core/firebase/firebase_initializer.dart';
import 'core/firebase/firebase_providers.dart';

Future<void> main() async {
  final firebaseReady = await FirebaseInitializer.init();
  runApp(
    ProviderScope(
      overrides: [
        firebaseReadyProvider.overrideWithValue(firebaseReady),
      ],
      child: const ShopRiteApp(),
    ),
  );
}
