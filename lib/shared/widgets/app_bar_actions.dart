import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/theme/app_colors.dart';
import '../../features/cart/state/cart_controller.dart';
import '../../features/wishlist/state/wishlist_controller.dart';

class WishlistCartActions extends ConsumerWidget {
  const WishlistCartActions({
    super.key,
    this.onWishlistPressed,
    this.onCartPressed,
    this.wishlistIcon = Icons.favorite_border,
  });

  final VoidCallback? onWishlistPressed;
  final VoidCallback? onCartPressed;
  final IconData wishlistIcon;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final wishlistCount = ref.watch(wishlistControllerProvider).length;
    final cartCount = ref.watch(cartControllerProvider).items.fold<int>(
          0,
          (sum, item) => sum + item.quantity,
        );

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        _IconBadgeButton(
          count: wishlistCount,
          icon: wishlistIcon,
          onPressed: onWishlistPressed ?? () => context.push('/wishlist'),
        ),
        _IconBadgeButton(
          count: cartCount,
          icon: Icons.shopping_bag_outlined,
          onPressed: onCartPressed ?? () => context.push('/cart'),
        ),
      ],
    );
  }
}

class _IconBadgeButton extends StatelessWidget {
  const _IconBadgeButton({
    required this.count,
    required this.icon,
    required this.onPressed,
  });

  final int count;
  final IconData icon;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final showBadge = count > 0;
    final label = count > 99 ? '99+' : count.toString();

    return Stack(
      clipBehavior: Clip.none,
      children: [
        IconButton(
          onPressed: onPressed,
          icon: Icon(icon),
        ),
        if (showBadge)
          Positioned(
            right: 2,
            top: 2,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
              decoration: BoxDecoration(
                color: AppColors.accent,
                borderRadius: BorderRadius.circular(10),
              ),
              constraints: const BoxConstraints(minWidth: 18),
              child: Text(
                label,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.labelSmall?.copyWith(
                      color: AppColors.textStrong,
                      fontWeight: FontWeight.w600,
                    ),
              ),
            ),
          ),
      ],
    );
  }
}

