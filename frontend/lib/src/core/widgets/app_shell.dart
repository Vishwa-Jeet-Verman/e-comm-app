import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/config/app_assets.dart';
import '../../core/providers.dart';

class AppShell extends ConsumerWidget {
  const AppShell({super.key, required this.navigationShell});

  final StatefulNavigationShell navigationShell;

  // Bottom nav maps to shell branch indices: Home=0, Xpand/Buy=1, Orders=6, Profile=7
  static const _branchIndices = [0, 1, 6, 7];

  void _onTap(int index) {
    final branch = _branchIndices[index];
    navigationShell.goBranch(
        branch, initialLocation: branch == navigationShell.currentIndex);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final brand = ref.watch(brandConfigProvider);
    final showBottomNavigation =
        _branchIndices.contains(navigationShell.currentIndex);
    final selectedIndex =
        _branchIndices.contains(navigationShell.currentIndex)
            ? _branchIndices.indexOf(navigationShell.currentIndex)
            : 0;

    final colorScheme = Theme.of(context).colorScheme;

    return Scaffold(
      backgroundColor: const Color(0xFFFFFBF5),
      body: Column(
        children: [
          // ── Persistent top bar ─────────────────────────────────────────
          _PersistentTopBar(brand: brand),

          // ── Page content ───────────────────────────────────────────────
          Expanded(child: navigationShell),
        ],
      ),
      bottomNavigationBar: showBottomNavigation
          ? Container(
              decoration: BoxDecoration(
                color: colorScheme.surface,
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.08),
                    blurRadius: 12,
                    offset: const Offset(0, -2),
                  ),
                ],
              ),
              child: SafeArea(
                top: false,
                child: SizedBox(
                  height: 64,
                  child: Row(
                    children: [
                      _BottomNavItem(
                        icon: Icons.home_outlined,
                        activeIcon: Icons.home,
                        label: 'Home',
                        isSelected: selectedIndex == 0,
                        onTap: () => _onTap(0),
                      ),
                      _BottomNavItem(
                        customIcon: Image.asset(
                          AppAssets.logo,
                          width: 26,
                          height: 26,
                          fit: BoxFit.contain,
                          color: selectedIndex == 1
                              ? colorScheme.primary
                              : colorScheme.onSurfaceVariant,
                        ),
                        label: 'Xpand',
                        isSelected: selectedIndex == 1,
                        onTap: () => _onTap(1),
                      ),
                      _BottomNavItem(
                        icon: Icons.shopping_bag_outlined,
                        activeIcon: Icons.shopping_bag,
                        label: 'My Order',
                        isSelected: selectedIndex == 2,
                        onTap: () => _onTap(2),
                      ),
                      _BottomNavItem(
                        icon: Icons.person_outline,
                        activeIcon: Icons.person,
                        label: 'Profile',
                        isSelected: selectedIndex == 3,
                        onTap: () => _onTap(3),
                      ),
                    ],
                  ),
                ),
              ),
            )
          : null,
    );
  }
}

// ── Persistent top bar widget ─────────────────────────────────────────────────

class _PersistentTopBar extends StatelessWidget {
  const _PersistentTopBar({required this.brand});

  final BrandConfig brand;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Material(
      color: const Color(0xFF1A3C8E).withValues(alpha: 0.03),
      elevation: 0,
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
          child: Row(
            children: [
              // Brand logo
              ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: Image.asset(
                  brand.logoAsset,
                  width: 40,
                  height: 40,
                  fit: BoxFit.cover,
                ),
              ),
              const SizedBox(width: 10),
              // Brand name — dynamic
              Expanded(
                child: Text(
                  brand.name,
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w800,
                        color: colorScheme.onSurface,
                      ),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              // Cart
              IconButton(
                onPressed: () => context.go('/cart'),
                tooltip: 'Cart',
                icon: Icon(
                  Icons.shopping_cart_outlined,
                  color: colorScheme.onSurface,
                  size: 26,
                ),
              ),
              // Wallet balance badge
              GestureDetector(
                onTap: () => context.go('/wallet'),
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
                  decoration: BoxDecoration(
                    color: const Color(0xFF138808),
                    borderRadius: BorderRadius.circular(24),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.account_balance_wallet,
                          color: Colors.white, size: 15),
                      const SizedBox(width: 5),
                      Text(
                        brand.walletBalance,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ── Bottom nav item ───────────────────────────────────────────────────────────

class _BottomNavItem extends StatelessWidget {
  const _BottomNavItem({
    this.icon,
    this.activeIcon,
    this.customIcon,
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  final IconData? icon;
  final IconData? activeIcon;
  final Widget? customIcon;
  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final color =
        isSelected ? colorScheme.primary : colorScheme.onSurfaceVariant;

    return Expanded(
      child: InkWell(
        onTap: onTap,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            customIcon ??
                Icon(
                  isSelected ? (activeIcon ?? icon!) : icon!,
                  color: color,
                  size: 26,
                ),
            const SizedBox(height: 4),
            Text(
              label,
              style: Theme.of(context).textTheme.labelSmall?.copyWith(
                    color: color,
                    fontWeight:
                        isSelected ? FontWeight.w700 : FontWeight.w400,
                  ),
            ),
          ],
        ),
      ),
    );
  }
}
