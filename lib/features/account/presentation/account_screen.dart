import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../shared/widgets/app_bar_actions.dart';
import '../../../shared/widgets/custom_button.dart';
import '../../../shared/widgets/empty_state_widget.dart';
import '../../auth/state/auth_controller.dart';
import '../../orders/presentation/order_history_screen.dart';
import '../../orders/state/order_controller.dart';
import '../state/address_controller.dart';
import '../../orders/presentation/insights_screen.dart';

class AccountScreen extends ConsumerStatefulWidget {
  const AccountScreen({super.key});

  @override
  ConsumerState<AccountScreen> createState() => _AccountScreenState();
}

class _AccountScreenState extends ConsumerState<AccountScreen> {
  @override
  void initState() {
    super.initState();
    // Delay loading until after the first frame to ensure auth is ready
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final authState = ref.read(authControllerProvider);
      print('[AccountScreen] initState - isAuthenticated: ${authState.isAuthenticated}, userId: ${authState.user?.id}');
      if (authState.isAuthenticated && authState.user?.id != null) {
        print('[AccountScreen] Loading orders for user: ${authState.user?.id}');
        ref.read(orderControllerProvider.notifier).loadOrders(userId: authState.user?.id);
        ref.read(addressControllerProvider.notifier).loadAddresses(userId: authState.user?.id);
      } else {
        print('[AccountScreen] User not authenticated or no user ID');
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final authState = ref.watch(authControllerProvider);
    final addressState = ref.watch(addressControllerProvider);
    final user = authState.user;
    final headerTitle = (user?.displayName?.isNotEmpty ?? false) ? user!.displayName! : 'ShopRite member';

    return Scaffold(
      appBar: AppBar(
        title: const Text('Account'),
        actions: const [WishlistCartActions()],
      ),
      body: ListView(
        padding: const EdgeInsets.all(AppSpacing.lg),
        children: [
          Container(
            padding: const EdgeInsets.all(AppSpacing.lg),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: AppColors.border),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(headerTitle, style: Theme.of(context).textTheme.titleLarge),
                const SizedBox(height: 6),
                Text(
                  user?.email ?? 'Sign in to sync your profile',
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: AppColors.textMuted),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Saved addresses', style: Theme.of(context).textTheme.titleLarge),
              TextButton(
                onPressed: () => context.push('/address'),
                child: const Text('Manage'),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          if (addressState.addresses.isEmpty)
            const EmptyStateWidget(
              title: 'No addresses yet',
              message: 'Add a delivery address to get started.',
            )
          else
            ...addressState.addresses.map((address) {
              return Container(
                margin: const EdgeInsets.only(bottom: AppSpacing.md),
                padding: const EdgeInsets.all(AppSpacing.md),
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: AppColors.border),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(address.label, style: Theme.of(context).textTheme.titleSmall),
                    const SizedBox(height: 4),
                    Text(address.recipientName, style: Theme.of(context).textTheme.bodyLarge),
                    const SizedBox(height: 2),
                    Text(
                      address.fullAddress,
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: AppColors.textMuted),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      address.phone,
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: AppColors.textMuted),
                    ),
                  ],
                ),
              );
            }),
          const SizedBox(height: AppSpacing.lg),
          const OrderHistorySection(showTitle: true),

          const SizedBox(height: AppSpacing.lg),

          Container(
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: AppColors.border),
            ),
            child: ListTile(
              contentPadding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.md,
                vertical: 6,
              ),
              leading: const Icon(Icons.insights_outlined),

              title: const Text('Shopping Insights'),

              subtitle: const Text(
                'Track spending trends and order analytics',
              ),

              trailing: const Icon(
                Icons.arrow_forward_ios,
                size: 16,
              ),

              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const InsightsScreen(),
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          CustomButton(
            label: 'Back to home',
            isOutlined: true,
            onPressed: () => context.go('/browse'),
          ),
          const SizedBox(height: AppSpacing.xl),
          CustomButton(
            label: 'Sign out',
            isOutlined: true,
            onPressed: authState.isLoading
                ? null
                : () async {
                    try {
                      await ref.read(authControllerProvider.notifier).signOut();
                    } finally {
                      if (context.mounted) {
                        context.go('/auth');
                      }
                    }
                  },
          ),
        ],
      ),
    );
  }
}
