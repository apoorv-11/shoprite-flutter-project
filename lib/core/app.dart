import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'firebase/firebase_providers.dart';
import 'router/app_router.dart';
import 'theme/app_theme.dart';

class ShopRiteApp extends ConsumerWidget {
  const ShopRiteApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final router = ref.watch(appRouterProvider);
    final firebaseReady = ref.watch(firebaseReadyProvider);
    return MaterialApp.router(
      title: 'ShopRite',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(),
      routerConfig: router,
      builder: (context, child) {
        if (firebaseReady) return child ?? const SizedBox.shrink();
        return Stack(
          children: [
            child ?? const SizedBox.shrink(),
            Positioned(
              left: 12,
              right: 12,
              top: 12,
              child: Material(
                elevation: 2,
                borderRadius: BorderRadius.circular(14),
                color: Colors.black87,
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                  child: Text(
                    'Firebase not configured. Using offline mode.',
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: Colors.white),
                    textAlign: TextAlign.center,
                  ),
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}
