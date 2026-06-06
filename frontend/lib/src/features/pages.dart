import 'dart:async';
import 'dart:convert';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:dropdown_button2/dropdown_button2.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:http/http.dart' as http;
import 'package:intl/intl.dart';

import '../core/config/app_assets.dart';
import '../core/providers.dart';
import '../core/widgets/app_scaffold.dart';
import '../core/widgets/state_views.dart';
import 'auth/application/auth_controller.dart';
import 'auth/models/app_user.dart';
import 'marketplace/application/marketplace_controller.dart';
import 'marketplace/models/marketplace_models.dart';

class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key});

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _identifierController = TextEditingController(text: 'buyer@demo.com');
  final _passwordController = TextEditingController(text: '123456');

  @override
  void dispose() {
    _identifierController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final authState = ref.watch(authControllerProvider);
    ref.listen(authControllerProvider, (previous, next) {
      if (next.isAuthenticated) {
        context.go('/home');
      }
    });

    return AppScaffold(
      title: 'Welcome back',
      child: SingleChildScrollView(
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const SizedBox(height: 20),
              Center(
                child: Column(
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(24),
                      child: Image.asset(
                        AppAssets.logo,
                        height: 92,
                        width: 92,
                        fit: BoxFit.cover,
                      ),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'Jhamajham Deep Jyoti',
                      style: Theme.of(context).textTheme.headlineSmall
                          ?.copyWith(fontWeight: FontWeight.w800),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'Buy and sell mobile phones with a streamlined marketplace experience.',
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 28),
              TextFormField(
                controller: _identifierController,
                decoration: const InputDecoration(labelText: 'Email or Mobile'),
                validator: (value) => (value == null || value.trim().isEmpty)
                    ? 'Enter email or mobile'
                    : null,
              ),
              const SizedBox(height: 14),
              TextFormField(
                controller: _passwordController,
                decoration: const InputDecoration(labelText: 'Password'),
                obscureText: true,
                validator: (value) => (value == null || value.length < 6)
                    ? 'Enter a 6+ character password'
                    : null,
              ),
              const SizedBox(height: 16),
              if (authState.errorMessage != null) ...[
                Text(
                  authState.errorMessage!,
                  style: TextStyle(color: Theme.of(context).colorScheme.error),
                ),
                const SizedBox(height: 12),
              ],
              FilledButton(
                onPressed: authState.isLoading
                    ? null
                    : () async {
                        if (!_formKey.currentState!.validate()) {
                          return;
                        }
                        await ref
                            .read(authControllerProvider.notifier)
                            .login(
                              identifier: _identifierController.text,
                              password: _passwordController.text,
                            );
                      },
                child: authState.isLoading
                    ? const SizedBox(
                        height: 18,
                        width: 18,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                    : const Text('Sign In'),
              ),
              const SizedBox(height: 16),
              TextButton(
                onPressed: () => context.go('/register'),
                child: const Text('Create new account'),
              ),
              const SizedBox(height: 20),
              const _DemoHintCard(),
            ],
          ),
        ),
      ),
    );
  }
}

class _DemoHintCard extends StatelessWidget {
  const _DemoHintCard();

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Card(
      color: colorScheme.primaryContainer.withValues(alpha: 0.35),
      child: const Padding(
        padding: EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Demo credentials',
              style: TextStyle(fontWeight: FontWeight.w800),
            ),
            SizedBox(height: 8),
            Text('Buyer: buyer@demo.com / 123456'),
            SizedBox(height: 4),
            Text('Seller: seller@demo.com / 123456'),
            SizedBox(height: 4),
            Text('Admin: admin@demo.com / 123456'),
          ],
        ),
      ),
    );
  }
}

class RegisterScreen extends ConsumerStatefulWidget {
  const RegisterScreen({super.key});

  @override
  ConsumerState<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends ConsumerState<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _phoneController = TextEditingController();
  final _passwordController = TextEditingController();

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final authState = ref.watch(authControllerProvider);
    ref.listen(authControllerProvider, (previous, next) {
      if (next.isAuthenticated) {
        context.go('/home');
      }
    });

    return AppScaffold(
      title: 'Create account',
      child: SingleChildScrollView(
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                'Join the marketplace',
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Register with email or mobile and start buying or selling instantly.',
                style: Theme.of(context).textTheme.bodyMedium,
              ),
              const SizedBox(height: 20),
              TextFormField(
                controller: _nameController,
                decoration: const InputDecoration(labelText: 'Full name'),
                validator: (value) => (value == null || value.trim().isEmpty)
                    ? 'Enter your name'
                    : null,
              ),
              const SizedBox(height: 14),
              TextFormField(
                controller: _emailController,
                decoration: const InputDecoration(labelText: 'Email'),
                validator: (value) => (value == null || !value.contains('@'))
                    ? 'Enter a valid email'
                    : null,
              ),
              const SizedBox(height: 14),
              TextFormField(
                controller: _phoneController,
                decoration: const InputDecoration(labelText: 'Mobile number'),
                validator: (value) =>
                    (value == null || value.trim().length < 10)
                    ? 'Enter a valid mobile number'
                    : null,
              ),
              const SizedBox(height: 14),
              TextFormField(
                controller: _passwordController,
                decoration: const InputDecoration(labelText: 'Password'),
                obscureText: true,
                validator: (value) => (value == null || value.length < 6)
                    ? 'Enter a 6+ character password'
                    : null,
              ),
              const SizedBox(height: 16),
              if (authState.errorMessage != null) ...[
                Text(
                  authState.errorMessage!,
                  style: TextStyle(color: Theme.of(context).colorScheme.error),
                ),
                const SizedBox(height: 12),
              ],
              FilledButton(
                onPressed: authState.isLoading
                    ? null
                    : () async {
                        if (!_formKey.currentState!.validate()) {
                          return;
                        }
                        await ref
                            .read(authControllerProvider.notifier)
                            .register(
                              name: _nameController.text,
                              email: _emailController.text,
                              phone: _phoneController.text,
                              password: _passwordController.text,
                            );
                      },
                child: authState.isLoading
                    ? const SizedBox(
                        height: 18,
                        width: 18,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                    : const Text('Register'),
              ),
              const SizedBox(height: 16),
              TextButton(
                onPressed: () => context.go('/login'),
                child: const Text('Back to login'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ActionTile extends StatelessWidget {
  const _ActionTile({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.color,
    required this.onTap,
  });

  final String title;
  final String subtitle;
  final IconData icon;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(24),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Icon(icon, color: color, size: 30),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: Theme.of(context).textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(subtitle, style: Theme.of(context).textTheme.bodySmall),
                  ],
                ),
              ),
              const Icon(Icons.chevron_right),
            ],
          ),
        ),
      ),
    );
  }
}

// ─── Dashboard Category Circle (screenshot style) ────────────────────────────

class _DashboardCategoryCircle extends StatelessWidget {
  const _DashboardCategoryCircle({
    required this.title,
    required this.icon,
    required this.isSelected,
    required this.onTap,
    this.iconUrl,
  });

  final String title;
  final IconData icon;       // fallback when no network image
  final String? iconUrl;     // from API: full URL to category image
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final bgColor = isSelected ? colorScheme.primary : colorScheme.primaryContainer;
    final fgColor = isSelected ? colorScheme.onPrimary : colorScheme.onPrimaryContainer;

    return GestureDetector(
      onTap: onTap,
      child: SizedBox(
        width: 72,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 56,
              height: 56,
              clipBehavior: Clip.antiAlias,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: bgColor,
                border: isSelected
                    ? Border.all(color: colorScheme.primary, width: 2.5)
                    : null,
              ),
              child: iconUrl != null
                  ? CachedNetworkImage(
                      imageUrl: iconUrl!,
                      width: 56,
                      height: 56,
                      fit: BoxFit.cover,
                      placeholder: (context, url) =>
                          Center(child: Icon(icon, size: 24, color: fgColor)),
                      errorWidget: (context, url, error) =>
                          Center(child: Icon(icon, size: 24, color: fgColor)),
                    )
                  : Center(child: Icon(icon, size: 26, color: fgColor)),
            ),
            const SizedBox(height: 6),
            Text(
              title,
              textAlign: TextAlign.center,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: Theme.of(context).textTheme.labelSmall?.copyWith(
                    fontWeight: isSelected ? FontWeight.w700 : FontWeight.w400,
                    color: isSelected ? colorScheme.primary : colorScheme.onSurface,
                  ),
            ),
          ],
        ),
      ),
    );
  }
}

IconData _categoryIconForName(String categoryName) {
  switch (categoryName.toLowerCase()) {
    case 'mobile':
    case 'mobiles':
      return Icons.smartphone_outlined;
    case 'electronics':
      return Icons.devices_other_outlined;
    case 'laptop':
    case 'laptops':
      return Icons.laptop_mac_outlined;
    case 'clothes':
    case 'clothing':
    case 'fashion':
      return Icons.checkroom_outlined;
    case 'baby care':
    case 'baby':
      return Icons.child_care_outlined;
    case 'food':
    case 'grocery':
      return Icons.local_grocery_store_outlined;
    case 'home care':
    case 'home':
      return Icons.home_work_outlined;
    case 'confectionery':
    case 'sweets':
      return Icons.cake_outlined;
    case 'feminine hygiene':
    case 'feminine':
      return Icons.spa_outlined;
    default:
      return Icons.category_outlined;
  }
}

// ─── Dashboard Product Card (screenshot style — 2-column grid) ───────────────

class _DashboardProductCard extends StatelessWidget {
  const _DashboardProductCard({
    required this.listing,
    required this.onAddToCart,
    required this.onTap,
  });

  final MobileListing listing;
  final VoidCallback onAddToCart;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    // SKU metadata from specifications
    final skuCode   = listing.specifications['SKU'] ?? '';
    final unit      = listing.specifications['Unit'] ?? '';
    final variation = listing.specifications['Variation'] ?? '';

    return GestureDetector(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          color: colorScheme.surface,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
              color: colorScheme.outlineVariant.withValues(alpha: 0.5)),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.04),
              blurRadius: 6,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ── Image / placeholder ──────────────────────────────────────
            Stack(
              children: [
                ClipRRect(
                  borderRadius:
                      const BorderRadius.vertical(top: Radius.circular(12)),
                  child: listing.imageUrls.isNotEmpty
                      ? CachedNetworkImage(
                          imageUrl: listing.imageUrls.first,
                          height: 130,
                          width: double.infinity,
                          fit: BoxFit.cover,
                          placeholder: (context, url) => _PlaceholderBox(
                              colorScheme: colorScheme, listing: listing),
                          errorWidget: (context, url, error) =>
                              _PlaceholderBox(
                                  colorScheme: colorScheme, listing: listing),
                        )
                      : _PlaceholderBox(
                          colorScheme: colorScheme, listing: listing),
                ),
                // Add button overlay
                Positioned(
                  right: 8,
                  bottom: 8,
                  child: GestureDetector(
                    onTap: onAddToCart,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 16, vertical: 6),
                      decoration: BoxDecoration(
                        color: const Color(0xFF4CAF50),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: const Text(
                        'Add',
                        style: TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w700,
                          fontSize: 12,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),

            // ── Product info ─────────────────────────────────────────────
            Padding(
              padding: const EdgeInsets.fromLTRB(10, 8, 10, 10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Title: brand – model
                  Text(
                    listing.title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                  ),
                  const SizedBox(height: 4),

                  // Variation + Unit
                  if (variation.isNotEmpty || unit.isNotEmpty)
                    Text(
                      [
                        if (variation.isNotEmpty) variation,
                        if (unit.isNotEmpty) '· $unit',
                      ].join(' '),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.labelSmall?.copyWith(
                            color: colorScheme.onSurfaceVariant,
                          ),
                    ),

                  // SKU code
                  if (skuCode.isNotEmpty) ...[
                    const SizedBox(height: 2),
                    Text(
                      'SKU: $skuCode',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.labelSmall?.copyWith(
                            color: colorScheme.onSurfaceVariant,
                            fontSize: 10,
                          ),
                    ),
                  ],

                  // Price tiers (when available)
                  if (listing.price > 0) ...[
                    const SizedBox(height: 4),
                    Text(
                      'MRP ₹${listing.specifications['MRP'] ?? listing.price.toStringAsFixed(0)}',
                      style: Theme.of(context).textTheme.labelSmall?.copyWith(
                            color: colorScheme.onSurfaceVariant,
                          ),
                    ),
                    if (listing.specifications['Dealer Price'] != null) ...[
                      const SizedBox(height: 2),
                      Text(
                        'Case Price: ${listing.specifications['Dealer Price']}',
                        style: Theme.of(context).textTheme.labelSmall?.copyWith(
                              color: const Color(0xFFFF6B00),
                              fontWeight: FontWeight.w700,
                            ),
                      ),
                    ],
                    if (listing.specifications['Stockist Price'] != null) ...[
                      const SizedBox(height: 2),
                      Text(
                        'Stockist: ${listing.specifications['Stockist Price']}',
                        style: Theme.of(context).textTheme.labelSmall?.copyWith(
                              color: const Color(0xFF138808),
                              fontWeight: FontWeight.w600,
                            ),
                      ),
                    ],
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// Placeholder when no image is available — shows brand logo if present, else initial
class _PlaceholderBox extends StatelessWidget {
  const _PlaceholderBox(
      {required this.colorScheme, required this.listing});

  final ColorScheme colorScheme;
  final MobileListing listing;

  @override
  Widget build(BuildContext context) {
    // Use brand logo from sellerAvatarUrl if available
    if (listing.sellerAvatarUrl.isNotEmpty) {
      return CachedNetworkImage(
        imageUrl: listing.sellerAvatarUrl,
        height: 130,
        width: double.infinity,
        fit: BoxFit.contain,
        color: null,
        placeholder: (context, url) => _InitialBox(
            colorScheme: colorScheme, listing: listing),
        errorWidget: (context, url, error) => _InitialBox(
            colorScheme: colorScheme, listing: listing),
      );
    }
    return _InitialBox(colorScheme: colorScheme, listing: listing);
  }
}

class _InitialBox extends StatelessWidget {
  const _InitialBox({required this.colorScheme, required this.listing});
  final ColorScheme colorScheme;
  final MobileListing listing;

  @override
  Widget build(BuildContext context) {
    final initial = listing.brand.isNotEmpty ? listing.brand[0].toUpperCase() : '?';
    return Container(
      height: 130,
      width: double.infinity,
      color: colorScheme.primaryContainer,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          CircleAvatar(
            radius: 28,
            backgroundColor: colorScheme.primary,
            child: Text(initial,
                style: const TextStyle(
                    color: Colors.white,
                    fontSize: 24,
                    fontWeight: FontWeight.w800)),
          ),
          const SizedBox(height: 6),
          Text(
            listing.specifications['info:Category'] ?? listing.category,
            style: Theme.of(context).textTheme.labelSmall?.copyWith(
                  color: colorScheme.onPrimaryContainer,
                ),
          ),
        ],
      ),
    );
  }
}

// ─── Dashboard Screen ─────────────────────────────────────────────────────────

class DashboardScreen extends ConsumerStatefulWidget {
  const DashboardScreen({super.key});

  @override
  ConsumerState<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends ConsumerState<DashboardScreen> {
  final _searchController = TextEditingController();
  final _sliderController = PageController();
  String _selectedCategory = 'All';

  @override
  void initState() {
    super.initState();
    _searchController.addListener(_syncSearchQuery);
  }

  @override
  void dispose() {
    _searchController.removeListener(_syncSearchQuery);
    _searchController.dispose();
    _sliderController.dispose();
    super.dispose();
  }

  void _syncSearchQuery() {
    final currentFilters = ref.read(marketplaceControllerProvider).filters;
    ref.read(marketplaceControllerProvider.notifier).updateFilters(
          currentFilters.copyWith(query: _searchController.text),
        );
  }

  void _selectCategory(String category) {
    setState(() => _selectedCategory = category);
    final currentFilters = ref.read(marketplaceControllerProvider).filters;
    ref.read(marketplaceControllerProvider.notifier).updateFilters(
          currentFilters.copyWith(category: category),
        );
  }

  @override
  Widget build(BuildContext context) {
    final authState = ref.watch(authControllerProvider);
    final marketState = ref.watch(marketplaceControllerProvider);
    final isAdmin = authState.user?.role == UserRole.admin;
    final visibleListings = marketState.filteredListings
        .where((listing) =>
            isAdmin || listing.isApproved || listing.sellerId == authState.user?.id)
        .toList();
    final selectedListings = _selectedCategory == 'All'
        ? visibleListings
        : visibleListings
            .where((listing) => listing.category == _selectedCategory)
            .toList();
    final previewListings =
        selectedListings.isNotEmpty ? selectedListings : visibleListings;
    final sliderImages = previewListings
        .map((listing) =>
            listing.imageUrls.isNotEmpty ? listing.imageUrls.first : null)
        .whereType<String>()
        .take(5)
        .toList();
    // Keep full MarketplaceCategory objects so we can access iconUrl
    final categoryItems = [
      const MarketplaceCategory(name: 'All', count: 0, iconUrl: null),
      ...marketState.categories,
    ];

    final colorScheme = Theme.of(context).colorScheme;

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: Column(
        children: [
            // ── Fixed: Search Bar ──────────────────────────────────────────
            Container(
              decoration: const BoxDecoration(
                color: Color(0xFFFFEEDF),
              ),
              padding: const EdgeInsets.fromLTRB(14, 8, 14, 8),
              child: Container(
                height: 48,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(28),
                  border: Border.all(
                      color: const Color(0xFFFF9933).withValues(alpha: 0.35)),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.04),
                      blurRadius: 8,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: TextField(
                  controller: _searchController,
                  textInputAction: TextInputAction.search,
                  decoration: InputDecoration(
                    border: InputBorder.none,
                    contentPadding: const EdgeInsets.symmetric(vertical: 13),
                    hintText: 'Search Products',
                    hintStyle: TextStyle(
                        color: colorScheme.onSurfaceVariant, fontSize: 14),
                    prefixIcon: Icon(Icons.search,
                        color: colorScheme.onSurfaceVariant),
                    suffixIcon: Icon(Icons.mic_none,
                        color: colorScheme.onSurfaceVariant),
                  ),
                ),
              ),
            ),

            // ── Fixed: Categories ──────────────────────────────────────────
            Container(
              color: Colors.white,
              padding: const EdgeInsets.only(bottom: 8),
              child: SizedBox(
                height: 96,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 14),
                  itemCount: categoryItems.length,
                  separatorBuilder: (context, index) =>
                      const SizedBox(width: 12),
                  itemBuilder: (context, index) {
                    final cat = categoryItems[index];
                    return _DashboardCategoryCircle(
                      title: cat.name,
                      icon: cat.name == 'All'
                          ? Icons.apps_rounded
                          : _categoryIconForName(cat.name),
                      iconUrl: cat.iconUrl,
                      isSelected: cat.name == _selectedCategory,
                      onTap: () => _selectCategory(cat.name),
                    );
                  },
                ),
              ),
            ),

            // ── Scrollable: Slider + Products ──────────────────────────────
            Expanded(
              child: Container(
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      Colors.white,
                      Color(0xFFE8F6E8),
                    ],
                  ),
                ),
                child: ListView(
                padding: EdgeInsets.zero,
                children: [
                  // ── Home Slider ──────────────────────────────────────────
                  SizedBox(
                    height: 180,
                    child: _ImageCarousel(
                      images: sliderImages.isNotEmpty
                          ? sliderImages
                          : const [
                              'https://picsum.photos/seed/jhamajham-home/1200/800'
                            ],
                      pageController: _sliderController,
                    ),
                  ),

                  const SizedBox(height: 16),

                  // ── Products Grid ────────────────────────────────────────
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 14),
                    child: Row(
                      children: [
                        Expanded(
                          child: Text(
                            _selectedCategory == 'All'
                                ? 'All Products'
                                : _selectedCategory,
                            style: Theme.of(context)
                                .textTheme
                                .titleMedium
                                ?.copyWith(fontWeight: FontWeight.w800),
                          ),
                        ),
                        Text(
                          '${selectedListings.length} items',
                          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              color: colorScheme.onSurfaceVariant),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 10),

                  if (selectedListings.isEmpty)
                    const Padding(
                      padding: EdgeInsets.all(24),
                      child: EmptyStateView(
                        title: 'No items found',
                        message:
                            'Try another category or clear the search filter.',
                        icon: Icons.search_off,
                      ),
                    )
                  else
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 14),
                      child: GridView.builder(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        gridDelegate:
                            const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 2,
                          crossAxisSpacing: 12,
                          mainAxisSpacing: 12,
                          childAspectRatio: 0.62,
                        ),
                        itemCount: selectedListings.length,
                        itemBuilder: (context, index) {
                          final listing = selectedListings[index];
                          return _DashboardProductCard(
                            listing: listing,
                            onTap: () =>
                                context.push('/listing/${listing.id}'),
                            onAddToCart: () => context.go('/cart'),
                          );
                        },
                      ),
                    ),

                  const SizedBox(height: 24),
                ],
              ),
            ),          // closes Container (gradient)
            ),
          ],
        ),
    );
  }
}

class BuyMobileScreen extends ConsumerStatefulWidget {
  const BuyMobileScreen({super.key});

  @override
  ConsumerState<BuyMobileScreen> createState() => _BuyMobileScreenState();
}

class _BuyMobileScreenState extends ConsumerState<BuyMobileScreen> {
  final _searchController = TextEditingController();
  bool _gridView = true;

  @override
  void initState() {
    super.initState();
    _searchController.addListener(() {
      final currentFilters = ref.read(marketplaceControllerProvider).filters;
      ref
          .read(marketplaceControllerProvider.notifier)
          .updateFilters(
            currentFilters.copyWith(query: _searchController.text),
          );
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final marketState = ref.watch(marketplaceControllerProvider);
    final authUser = ref.watch(authControllerProvider).user;
    final isAdmin = authUser?.role == UserRole.admin;
    final listings = marketState.filteredListings
        .where(
          (listing) => isAdmin || listing.isApproved || listing.sellerId == authUser?.id,
        )
        .toList();
    final categories = marketState.categories;

    return AppScaffold(
      title: 'Buy Mobile',
      titleWidget: SizedBox(
        width: 220,
        height: 34,
        child: TextField(
          controller: _searchController,
          textInputAction: TextInputAction.search,
          style: Theme.of(context).textTheme.bodySmall,
          decoration: InputDecoration(
            isDense: true,
            contentPadding: const EdgeInsets.symmetric(vertical: 8),
            hintText: 'Search brand, model, or keyword',
            prefixIcon: const Icon(Icons.search),
            suffixIcon: IconButton(
              onPressed: () {
                _searchController.clear();
                ref
                    .read(marketplaceControllerProvider.notifier)
                    .updateFilters(
                      marketState.filters.copyWith(query: ''),
                    );
              },
              icon: const Icon(Icons.close),
            ),
          ),
        ),
      ),
      actions: [
        IconButton(
          onPressed: () => setState(() => _gridView = !_gridView),
          icon: Icon(
            _gridView ? Icons.view_agenda_outlined : Icons.grid_view_outlined,
          ),
        ),
        IconButton(
          onPressed: () => _openFilters(context, marketState.filters),
          icon: const Icon(Icons.tune),
        ),
      ],
      child: Column(
        children: [
          Align(
            alignment: Alignment.centerLeft,
            child: Text(
              'Categories',
              style: Theme.of(context).textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: categories
                .map(
                  (category) => ChoiceChip(
                    label: Text(category.name),
                    selected: marketState.filters.category == category.name,
                    onSelected: (_) {
                      ref
                          .read(marketplaceControllerProvider.notifier)
                          .updateFilters(
                            marketState.filters.copyWith(
                              category: category.name,
                            ),
                          );
                    },
                  ),
                )
                .toList(),
          ),
          const SizedBox(height: 14),
          Expanded(
            child: listings.isEmpty
                ? const EmptyStateView(
                    title: 'No listings found',
                    message: 'Try changing the filters or search terms.',
                    icon: Icons.search_off,
                  )
                : _gridView
                ? GridView.builder(
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 2,
                          crossAxisSpacing: 12,
                          mainAxisSpacing: 12,
                      mainAxisExtent: 300,
                        ),
                  padding: const EdgeInsets.all(6),
                    itemCount: listings.length,
                    itemBuilder: (context, index) =>
                        _ListingTile(listing: listings[index], compact: true),
                  )
                : ListView.separated(
                    padding: const EdgeInsets.symmetric(
                      vertical: 6,
                      horizontal: 6,
                    ),
                    itemCount: listings.length,
                    separatorBuilder: (context, index) =>
                        const SizedBox(height: 12),
                    itemBuilder: (context, index) =>
                        _ListingTile(listing: listings[index]),
                  ),
          ),
        ],
      ),
    );
  }

  Future<void> _openFilters(
    BuildContext context,
    MarketplaceFilters currentFilters,
  ) async {
    final categories = ref.read(marketplaceControllerProvider).categories;
    final selectedFilters = await showModalBottomSheet<MarketplaceFilters>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Theme.of(context).colorScheme.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (context) => _FilterSheet(
        initialFilters: currentFilters,
        categories: categories,
      ),
    );

    if (selectedFilters != null) {
      ref
          .read(marketplaceControllerProvider.notifier)
          .updateFilters(selectedFilters);
      _searchController.text = selectedFilters.query;
    }
  }
}

class ListingDetailScreen extends ConsumerStatefulWidget {
  const ListingDetailScreen({super.key, required this.listingId});

  final String listingId;

  @override
  ConsumerState<ListingDetailScreen> createState() => _ListingDetailScreenState();
}

class _ListingDetailScreenState extends ConsumerState<ListingDetailScreen>
    with SingleTickerProviderStateMixin {
  late final TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final marketState = ref.watch(marketplaceControllerProvider);
    final listing = marketState.listingById(widget.listingId);
    final isWishlisted = marketState.wishlistIds.contains(widget.listingId);
    final colorScheme = Theme.of(context).colorScheme;

    if (listing == null) {
      return Scaffold(
        backgroundColor: const Color(0xFFFFFBF5),
        body: const EmptyStateView(
          title: 'Product not found',
          message: 'This product is no longer available.',
          icon: Icons.search_off,
        ),
      );
    }

    // Split specs by prefix
    final priceEntries = listing.specifications.entries
        .where((e) => e.key.startsWith('price:'))
        .map((e) => MapEntry(e.key.substring(6), e.value))
        .toList();
    final infoEntries = listing.specifications.entries
        .where((e) => e.key.startsWith('info:'))
        .map((e) => MapEntry(e.key.substring(5), e.value))
        .toList();
    final specEntries = listing.specifications.entries
        .where((e) => e.key.startsWith('spec:'))
        .map((e) => MapEntry(e.key.substring(5), e.value))
        .toList();

    return Scaffold(
      backgroundColor: const Color(0xFFFFFBF5),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFFFFEEDF), Color(0xFFFFFFFF), Color(0xFFE8F6E8)],
          ),
        ),
        child: SafeArea(
          top: false,
          child: Column(
            children: [
              // ── Scrollable top content ─────────────────────────────────
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.all(16),
                  children: [

                    // ── Back + title + wishlist row ──────────────────────
                    Row(
                      children: [
                        IconButton(
                          onPressed: () => context.pop(),
                          icon: const Icon(Icons.arrow_back_ios_new_rounded),
                          style: IconButton.styleFrom(
                            backgroundColor: Colors.white,
                            shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12)),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            listing.title,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: Theme.of(context)
                                .textTheme
                                .titleMedium
                                ?.copyWith(fontWeight: FontWeight.w800),
                          ),
                        ),
                        IconButton(
                          onPressed: () => ref
                              .read(marketplaceControllerProvider.notifier)
                              .toggleWishlist(widget.listingId),
                          icon: Icon(
                            isWishlisted
                                ? Icons.favorite
                                : Icons.favorite_border,
                            color: isWishlisted
                                ? Colors.redAccent
                                : colorScheme.onSurfaceVariant,
                          ),
                          style: IconButton.styleFrom(
                            backgroundColor: Colors.white,
                            shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12)),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),

                    // ── Product image / brand logo ───────────────────────
                    ClipRRect(
                      borderRadius: BorderRadius.circular(16),
                      child: listing.imageUrls.isNotEmpty
                          ? CachedNetworkImage(
                              imageUrl: listing.imageUrls.first,
                              height: 240,
                              width: double.infinity,
                              fit: BoxFit.cover,
                            )
                          : listing.sellerAvatarUrl.isNotEmpty
                              ? Container(
                                  height: 240,
                                  width: double.infinity,
                                  color: colorScheme.primaryContainer,
                                  padding: const EdgeInsets.all(32),
                                  child: CachedNetworkImage(
                                    imageUrl: listing.sellerAvatarUrl,
                                    fit: BoxFit.contain,
                                    placeholder: (context, url) => const Center(
                                        child: CircularProgressIndicator()),
                                    errorWidget: (context, url, error) =>
                                        _DetailLogoFallback(listing: listing),
                                  ),
                                )
                              : _DetailLogoFallback(listing: listing),
                    ),
                    const SizedBox(height: 16),

                    // ── Title + brand ────────────────────────────────────
                    Text(
                      listing.title,
                      style: Theme.of(context)
                          .textTheme
                          .titleLarge
                          ?.copyWith(fontWeight: FontWeight.w800),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${listing.brand}  ·  ${listing.category}',
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            color: colorScheme.onSurfaceVariant,
                          ),
                    ),
                    const SizedBox(height: 16),

                    // ── Horizontal tab bar ───────────────────────────────
                    Container(
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                            color: colorScheme.outlineVariant
                                .withValues(alpha: 0.5)),
                      ),
                      child: TabBar(
                        controller: _tabController,
                        labelStyle: Theme.of(context)
                            .textTheme
                            .labelMedium
                            ?.copyWith(fontWeight: FontWeight.w700),
                        unselectedLabelStyle:
                            Theme.of(context).textTheme.labelMedium,
                        labelColor: colorScheme.primary,
                        unselectedLabelColor: colorScheme.onSurfaceVariant,
                        indicatorColor: colorScheme.primary,
                        indicatorSize: TabBarIndicatorSize.tab,
                        dividerColor: Colors.transparent,
                        tabs: const [
                          Tab(text: 'Pricing'),
                          Tab(text: 'Information'),
                          Tab(text: 'Specs'),
                        ],
                      ),
                    ),
                    const SizedBox(height: 12),

                    // ── Tab content (non-scrolling, sized to content) ────
                    AnimatedBuilder(
                      animation: _tabController,
                      builder: (context, _) {
                        switch (_tabController.index) {
                          case 0:
                            return priceEntries.isEmpty
                                ? _EmptyTab(message: 'No pricing available')
                                : _InfoCard(
                                    children: priceEntries
                                        .asMap()
                                        .entries
                                        .map((entry) {
                                      final i = entry.key;
                                      final e = entry.value;
                                      Color vc = colorScheme.onSurface;
                                      bool bold = false;
                                      if (e.key.contains('Dealer')) {
                                        vc = const Color(0xFFFF6B00);
                                        bold = true;
                                      } else if (e.key.contains('Stockist')) {
                                        vc = const Color(0xFF138808);
                                        bold = true;
                                      }
                                      return _InfoRow(
                                        label: e.key,
                                        value: e.value,
                                        valueColor: vc,
                                        bold: bold,
                                        showDivider:
                                            i < priceEntries.length - 1,
                                      );
                                    }).toList(),
                                  );
                          case 1:
                            return infoEntries.isEmpty
                                ? _EmptyTab(message: 'No information available')
                                : _InfoCard(
                                    children: infoEntries
                                        .asMap()
                                        .entries
                                        .map((entry) => _InfoRow(
                                              label: entry.value.key,
                                              value: entry.value.value,
                                              showDivider: entry.key <
                                                  infoEntries.length - 1,
                                            ))
                                        .toList(),
                                  );
                          case 2:
                          default:
                            return specEntries.isEmpty
                                ? _EmptyTab(message: 'No specifications available')
                                : _InfoCard(
                                    children: specEntries
                                        .asMap()
                                        .entries
                                        .map((entry) => _InfoRow(
                                              label: entry.value.key,
                                              value: entry.value.value,
                                              showDivider: entry.key <
                                                  specEntries.length - 1,
                                            ))
                                        .toList(),
                                  );
                        }
                      },
                    ),

                    const SizedBox(height: 80),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),

      // ── Bottom action bar ──────────────────────────────────────────────
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: Colors.white,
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
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 10, 16, 12),
            child: Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () => ref
                        .read(marketplaceControllerProvider.notifier)
                        .toggleWishlist(widget.listingId),
                    icon: Icon(
                      isWishlisted ? Icons.favorite : Icons.favorite_border,
                      color: isWishlisted
                          ? Colors.redAccent
                          : colorScheme.primary,
                    ),
                    label: Text(isWishlisted ? 'Wishlisted' : 'Wishlist'),
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      side: BorderSide(
                          color: isWishlisted
                              ? Colors.redAccent
                              : colorScheme.primary),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: FilledButton.icon(
                    onPressed: () {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text('${listing.brand} added to cart'),
                          duration: const Duration(seconds: 2),
                          behavior: SnackBarBehavior.floating,
                        ),
                      );
                    },
                    icon: const Icon(Icons.shopping_cart_outlined),
                    label: const Text('Add to Cart'),
                    style: FilledButton.styleFrom(
                      backgroundColor: const Color(0xFF4CAF50),
                      padding: const EdgeInsets.symmetric(vertical: 14),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// ── Reusable detail screen widgets ───────────────────────────────────────────

class _EmptyTab extends StatelessWidget {
  const _EmptyTab({required this.message});
  final String message;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 32),
      child: Center(
        child: Text(
          message,
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
        ),
      ),
    );
  }
}

// Fallback shown in detail screen when no product image or brand logo is available
class _DetailLogoFallback extends StatelessWidget {
  const _DetailLogoFallback({required this.listing});
  final MobileListing listing;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return Container(
      height: 240,
      width: double.infinity,
      color: colorScheme.primaryContainer,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          CircleAvatar(
            radius: 40,
            backgroundColor: colorScheme.primary,
            child: Text(
              listing.brand.isNotEmpty ? listing.brand[0].toUpperCase() : '?',
              style: const TextStyle(
                  color: Colors.white, fontSize: 32, fontWeight: FontWeight.w800),
            ),
          ),
          const SizedBox(height: 10),
          Text(listing.category,
              style: Theme.of(context)
                  .textTheme
                  .bodyMedium
                  ?.copyWith(color: colorScheme.onPrimaryContainer)),
        ],
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  const _SectionHeader({required this.title, required this.icon});
  final String title;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return Row(
      children: [
        Icon(icon, size: 18, color: colorScheme.primary),
        const SizedBox(width: 8),
        Text(
          title,
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w800,
                color: colorScheme.onSurface,
              ),
        ),
      ],
    );
  }
}

class _InfoCard extends StatelessWidget {
  const _InfoCard({required this.children});
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: colorScheme.outlineVariant.withValues(alpha: 0.5)),
      ),
      child: Column(children: children),
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({
    required this.label,
    required this.value,
    this.valueColor,
    this.bold = false,
    this.showDivider = true,
  });
  final String label;
  final String value;
  final Color? valueColor;
  final bool bold;
  final bool showDivider;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(
                width: 130,
                child: Text(
                  label,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: colorScheme.onSurfaceVariant,
                      ),
                ),
              ),
              Expanded(
                child: Text(
                  value,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        fontWeight: bold ? FontWeight.w800 : FontWeight.w600,
                        color: valueColor ?? colorScheme.onSurface,
                      ),
                ),
              ),
            ],
          ),
        ),
        if (showDivider)
          Divider(height: 1, indent: 14, color: colorScheme.outlineVariant.withValues(alpha: 0.4)),
      ],
    );
  }
}

class _SectionTabButton extends StatelessWidget {
  const _SectionTabButton({
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: Column(
            children: [
              Text(
                label,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.titleSmall?.copyWith(
                  fontWeight: isSelected ? FontWeight.w800 : FontWeight.w600,
                  color: isSelected
                      ? colorScheme.primary
                      : colorScheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 8),
              AnimatedContainer(
                duration: const Duration(milliseconds: 180),
                height: 3,
                width: double.infinity,
                decoration: BoxDecoration(
                  color: isSelected ? colorScheme.primary : Colors.transparent,
                  borderRadius: BorderRadius.circular(999),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _AppDropdownFormField<T> extends StatelessWidget {
  const _AppDropdownFormField({
    required this.value,
    required this.items,
    required this.onChanged,
    required this.labelText,
  });

  final T value;
  final List<DropdownMenuItem<T>> items;
  final ValueChanged<T?> onChanged;
  final String labelText;

  @override
  Widget build(BuildContext context) {
    return DropdownButtonFormField2<T>(
      isExpanded: true,
      value: value,
      items: items.map((item) {
        return DropdownMenuItem<T>(
          value: item.value,
          child: SizedBox(width: double.infinity, child: item.child),
        );
      }).toList(),
      onChanged: onChanged,
      decoration: InputDecoration(labelText: labelText),
      buttonStyleData: const ButtonStyleData(
        padding: EdgeInsets.symmetric(horizontal: 16),
      ),
      dropdownStyleData: DropdownStyleData(
        maxHeight: 280,
        isOverButton: false,
        offset: const Offset(0, 4),
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.surface,
          borderRadius: BorderRadius.circular(14),
        ),
      ),
      menuItemStyleData: const MenuItemStyleData(
        padding: EdgeInsets.symmetric(horizontal: 12),
      ),
    );
  }
}

class CheckoutScreen extends ConsumerStatefulWidget {
  const CheckoutScreen({super.key, required this.listingId});

  final String listingId;

  @override
  ConsumerState<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends ConsumerState<CheckoutScreen> {

  final _formKey = GlobalKey<FormState>();
  final _fullNameController = TextEditingController();
  final _phoneController = TextEditingController();
  final _addressController = TextEditingController();
  final _cityController = TextEditingController(text: 'Ahmedabad');
  final _stateController = TextEditingController(text: 'Gujarat');
  final _pincodeController = TextEditingController();
  String _paymentMethod = 'Cash on Delivery';
  bool _isPlacingOrder = false;

  @override
  void dispose() {
    _fullNameController.dispose();
    _phoneController.dispose();
    _addressController.dispose();
    _cityController.dispose();
    _stateController.dispose();
    _pincodeController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final marketState = ref.watch(marketplaceControllerProvider);
    final authUser = ref.watch(authControllerProvider).user;
    final isAdmin = authUser?.role == UserRole.admin;
    final listing = marketState.listingById(widget.listingId);

    if (listing == null) {
      return const Scaffold(
        body: EmptyStateView(
          title: 'Listing not found',
          message: 'This mobile listing is no longer available for purchase.',
          icon: Icons.search_off,
        ),
      );
    }

    if (!isAdmin) {
      return AppScaffold(
        title: 'Checkout',
        child: const EmptyStateView(
          title: 'Admin only purchase',
          message: 'Only admin can purchase submitted listings.',
          icon: Icons.lock_outline,
        ),
      );
    }

    const platformFee = 99.0;
    final total = listing.price + platformFee;

    return AppScaffold(
      title: 'Checkout',
      child: SingleChildScrollView(
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Row(
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(12),
                        child: CachedNetworkImage(
                          imageUrl: listing.imageUrls.first,
                          width: 82,
                          height: 82,
                          fit: BoxFit.cover,
                          placeholder: (context, url) => Container(
                            width: 82,
                            height: 82,
                            color: Theme.of(
                              context,
                            ).colorScheme.surfaceContainerHighest,
                          ),
                          errorWidget: (context, url, error) => Container(
                            width: 82,
                            height: 82,
                            color: Theme.of(
                              context,
                            ).colorScheme.surfaceContainerHighest,
                            child: const Icon(Icons.phone_iphone_outlined),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              listing.title,
                              style: Theme.of(context).textTheme.titleMedium
                                  ?.copyWith(fontWeight: FontWeight.w700),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              listing.condition.label,
                              style: Theme.of(context).textTheme.bodySmall,
                            ),
                            const SizedBox(height: 6),
                            Text(
                              NumberFormat.currency(
                                locale: 'en_IN',
                                symbol: '₹',
                              ).format(listing.price),
                              style: Theme.of(context).textTheme.titleMedium
                                  ?.copyWith(
                                    color: Theme.of(
                                      context,
                                    ).colorScheme.primary,
                                    fontWeight: FontWeight.w800,
                                  ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Text(
                'Delivery details',
                style: Theme.of(
                  context,
                ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800),
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _fullNameController,
                decoration: const InputDecoration(labelText: 'Full name'),
                validator: (value) => (value == null || value.trim().isEmpty)
                    ? 'Enter full name'
                    : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _phoneController,
                keyboardType: TextInputType.phone,
                decoration: const InputDecoration(labelText: 'Phone number'),
                validator: (value) =>
                    (value == null || value.trim().length < 10)
                    ? 'Enter valid phone number'
                    : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _addressController,
                maxLines: 3,
                decoration: const InputDecoration(labelText: 'Address'),
                validator: (value) => (value == null || value.trim().isEmpty)
                    ? 'Enter delivery address'
                    : null,
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: TextFormField(
                      controller: _cityController,
                      decoration: const InputDecoration(labelText: 'City'),
                      validator: (value) =>
                          (value == null || value.trim().isEmpty)
                          ? 'Required'
                          : null,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: TextFormField(
                      controller: _stateController,
                      decoration: const InputDecoration(labelText: 'State'),
                      validator: (value) =>
                          (value == null || value.trim().isEmpty)
                          ? 'Required'
                          : null,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _pincodeController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(labelText: 'Pincode'),
                validator: (value) => (value == null || value.trim().length < 6)
                    ? 'Enter valid pincode'
                    : null,
              ),
              const SizedBox(height: 20),
              Text(
                'Payment',
                style: Theme.of(
                  context,
                ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800),
              ),
              const SizedBox(height: 10),
              _AppDropdownFormField<String>(
                value: _paymentMethod,
                labelText: 'Payment method',
                items: const [
                  DropdownMenuItem(
                    value: 'Cash on Delivery',
                    child: Text('Cash on Delivery'),
                  ),
                  DropdownMenuItem(value: 'UPI', child: Text('UPI')),
                  DropdownMenuItem(value: 'Card', child: Text('Card')),
                ],
                onChanged: (value) => setState(
                  () => _paymentMethod = value ?? 'Cash on Delivery',
                ),
              ),
              const SizedBox(height: 20),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Column(
                    children: [
                      _CheckoutPriceRow(label: 'Item total', value: listing.price),
                      const SizedBox(height: 8),
                      const _CheckoutPriceRow(
                        label: 'Platform fee',
                        value: platformFee,
                      ),
                      const Divider(height: 22),
                      _CheckoutPriceRow(
                        label: 'Grand total',
                        value: total,
                        isBold: true,
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
              FilledButton.icon(
                onPressed: _isPlacingOrder
                    ? null
                    : () async {
                        final rootContext = context;
                        if (!_formKey.currentState!.validate()) {
                          return;
                        }
                        setState(() => _isPlacingOrder = true);
                        String? orderId;
                        String? errorMessage;
                        try {
                          orderId = await _placeOrder(
                            listing,
                            platformFee,
                            total,
                          );
                        } catch (error) {
                          errorMessage = error.toString();
                        }
                        if (!rootContext.mounted) {
                          return;
                        }
                        setState(() => _isPlacingOrder = false);

                        if (errorMessage != null) {
                          ScaffoldMessenger.of(rootContext).showSnackBar(
                            SnackBar(
                              content: Text('Order failed: $errorMessage'),
                            ),
                          );
                          return;
                        }

                        await showDialog<void>(
                          context: rootContext,
                          builder: (dialogContext) => AlertDialog(
                            title: const Text('Order placed'),
                            content: Text(
                              'Your order for ${listing.title} has been placed successfully.\nOrder ID: ${orderId ?? 'N/A'}',
                            ),
                            actions: [
                              TextButton(
                                onPressed: () {
                                  Navigator.of(dialogContext).pop();
                                  rootContext.go('/orders');
                                },
                                child: const Text('Continue'),
                              ),
                            ],
                          ),
                        );
                      },
                icon: _isPlacingOrder
                    ? const SizedBox(
                        width: 16,
                        height: 16,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(Icons.shopping_bag_outlined),
                label: Text(
                  _isPlacingOrder ? 'Placing order...' : 'Place order',
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<String> _placeOrder(
    MobileListing listing,
    double platformFee,
    double total,
  ) async {
    final uri = Uri.parse('$kApiBaseUrl/orders');
    final response = await http.post(
      uri,
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'listingId': listing.id,
        'listingTitle': listing.title,
        'sellerId': listing.sellerId,
        'buyerName': _fullNameController.text.trim(),
        'buyerPhone': _phoneController.text.trim(),
        'address': _addressController.text.trim(),
        'city': _cityController.text.trim(),
        'state': _stateController.text.trim(),
        'pincode': _pincodeController.text.trim(),
        'paymentMethod': _paymentMethod,
        'amount': listing.price,
        'platformFee': platformFee,
        'totalAmount': total,
      }),
    );

    if (response.statusCode < 200 || response.statusCode >= 300) {
      final body = jsonDecode(response.body) as Map<String, dynamic>;
      throw Exception(body['error'] ?? 'Unable to place order');
    }

    final body = jsonDecode(response.body) as Map<String, dynamic>;
    final order = body['order'] as Map<String, dynamic>?;
    return (order?['id'] as String?) ?? 'order-unknown';
  }
}

// Checkout screen price row — uses double value + optional bold
class _CheckoutPriceRow extends StatelessWidget {
  const _CheckoutPriceRow({
    required this.label,
    required this.value,
    this.isBold = false,
  });

  final String label;
  final double value;
  final bool isBold;

  @override
  Widget build(BuildContext context) {
    final style = (isBold
            ? Theme.of(context).textTheme.titleMedium
            : Theme.of(context).textTheme.bodyLarge)
        ?.copyWith(fontWeight: isBold ? FontWeight.w800 : FontWeight.w500);
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: style),
        Text(
          NumberFormat.currency(locale: 'en_IN', symbol: '₹').format(value),
          style: style,
        ),
      ],
    );
  }
}

class WalletScreen extends StatelessWidget {
  const WalletScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      title: 'Wallet',
      child: ListView(
        children: [
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(28),
              gradient: const LinearGradient(
                colors: [Color(0xFF0F7A4A), Color(0xFF16A085)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Available balance',
                  style: Theme.of(context).textTheme.titleSmall?.copyWith(
                        color: Colors.white.withValues(alpha: 0.9),
                      ),
                ),
                const SizedBox(height: 8),
                Text(
                  '₹24,580',
                  style: Theme.of(context).textTheme.displaySmall?.copyWith(
                        color: Colors.white,
                        fontWeight: FontWeight.w800,
                      ),
                ),
                const SizedBox(height: 18),
                Row(
                  children: [
                    Expanded(
                      child: FilledButton.tonal(
                        onPressed: () {},
                        child: const Text('Add money'),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: FilledButton(
                        onPressed: () {},
                        child: const Text('Withdraw'),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),
          Text(
            'Recent activity',
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
          ),
          const SizedBox(height: 12),
          ...const [
            ('Received from sale', '₹12,000', Icons.call_received),
            ('Order payment', '-₹4,800', Icons.call_made),
            ('Wallet top-up', '₹10,000', Icons.account_balance_wallet_outlined),
          ].map(
            (entry) => Card(
              child: ListTile(
                leading: CircleAvatar(child: Icon(entry.$3)),
                title: Text(entry.$1),
                trailing: Text(
                  entry.$2,
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class OrderHistoryScreen extends StatefulWidget {
  const OrderHistoryScreen({super.key});

  @override
  State<OrderHistoryScreen> createState() => _OrderHistoryScreenState();
}

class _OrderHistoryScreenState extends State<OrderHistoryScreen> {

  late Future<List<_OrderItem>> _ordersFuture;

  @override
  void initState() {
    super.initState();
    _ordersFuture = _fetchOrders();
  }

  Future<List<_OrderItem>> _fetchOrders() async {
    final response = await http.get(Uri.parse('$kApiBaseUrl/orders'));
    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw Exception('Failed to load orders (${response.statusCode})');
    }
    final payload = jsonDecode(response.body) as Map<String, dynamic>;
    final rawOrders = (payload['orders'] as List<dynamic>? ?? []);
    return rawOrders
        .whereType<Map<String, dynamic>>()
        .map(_OrderItem.fromJson)
        .toList();
  }

  Future<void> _refresh() async {
    final refreshed = _fetchOrders();
    setState(() => _ordersFuture = refreshed);
    await refreshed;
  }

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      title: 'My Orders',
      child: FutureBuilder<List<_OrderItem>>(
        future: _ordersFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (snapshot.hasError) {
            return Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.error_outline, size: 38),
                  const SizedBox(height: 10),
                  Text(
                    'Could not load orders',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: 6),
                  Text('${snapshot.error}', textAlign: TextAlign.center),
                  const SizedBox(height: 12),
                  FilledButton.icon(
                    onPressed: _refresh,
                    icon: const Icon(Icons.refresh),
                    label: const Text('Retry'),
                  ),
                ],
              ),
            );
          }

          final orders = snapshot.data ?? const <_OrderItem>[];
          if (orders.isEmpty) {
            return RefreshIndicator(
              onRefresh: _refresh,
              child: ListView(
                children: const [
                  SizedBox(height: 120),
                  EmptyStateView(
                    title: 'No orders yet',
                    message: 'Your placed mobile orders will appear here.',
                    icon: Icons.receipt_long_outlined,
                  ),
                ],
              ),
            );
          }

          return RefreshIndicator(
            onRefresh: _refresh,
            child: ListView.separated(
              itemCount: orders.length,
              separatorBuilder: (context, index) => const SizedBox(height: 10),
              itemBuilder: (context, index) {
                final order = orders[index];
                return Card(
                  child: ListTile(
                    contentPadding: const EdgeInsets.all(14),
                    title: Text(
                      order.listingTitle,
                      style: const TextStyle(fontWeight: FontWeight.w700),
                    ),
                    subtitle: Padding(
                      padding: const EdgeInsets.only(top: 6),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Order ID: ${order.id}'),
                          const SizedBox(height: 2),
                          Text('Status: ${order.status.toUpperCase()}'),
                          const SizedBox(height: 2),
                          Text(
                            'Placed: ${DateFormat('dd MMM yyyy, hh:mm a').format(order.createdAt)}',
                          ),
                        ],
                      ),
                    ),
                    trailing: Text(
                      NumberFormat.currency(
                        locale: 'en_IN',
                        symbol: '₹',
                      ).format(order.totalAmount),
                      style: Theme.of(context).textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                );
              },
            ),
          );
        },
      ),
    );
  }
}

class _OrderItem {
  const _OrderItem({
    required this.id,
    required this.listingTitle,
    required this.status,
    required this.totalAmount,
    required this.createdAt,
  });

  final String id;
  final String listingTitle;
  final String status;
  final double totalAmount;
  final DateTime createdAt;

  factory _OrderItem.fromJson(Map<String, dynamic> json) {
    return _OrderItem(
      id: (json['id'] as String?) ?? 'order-unknown',
      listingTitle: (json['listingTitle'] as String?) ?? 'Mobile listing',
      status: (json['status'] as String?) ?? 'placed',
      totalAmount: (json['totalAmount'] as num?)?.toDouble() ?? 0,
      createdAt:
          DateTime.tryParse((json['createdAt'] as String?) ?? '') ??
          DateTime.now(),
    );
  }
}

enum InvoiceOption {
  withInvoice,
  withoutInvoice;

  String get label {
    switch (this) {
      case InvoiceOption.withInvoice:
        return 'With Invoice';
      case InvoiceOption.withoutInvoice:
        return 'Without Invoice';
    }
  }
}

enum BrandBoxOption {
  withBrandBox,
  withoutBrandBox;

  String get label {
    switch (this) {
      case BrandBoxOption.withBrandBox:
        return 'With Brand Box';
      case BrandBoxOption.withoutBrandBox:
        return 'Without Brand Box';
    }
  }
}

enum WarrantyOption {
  withWarranty,
  withoutWarranty;

  String get label {
    switch (this) {
      case WarrantyOption.withWarranty:
        return 'In-warranty';
      case WarrantyOption.withoutWarranty:
        return 'Out-of-warranty';
    }
  }
}

class SellMobileScreen extends ConsumerStatefulWidget {
  const SellMobileScreen({super.key});

  @override
  ConsumerState<SellMobileScreen> createState() => _SellMobileScreenState();
}

class _SellMobileScreenState extends ConsumerState<SellMobileScreen> {
  final _formKey = GlobalKey<FormState>();
  final _brandController = TextEditingController();
  final _modelController = TextEditingController();
  final _priceController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _locationController = TextEditingController(text: 'Ahmedabad');
  final _imageUrlController = TextEditingController();
  final _specKeyController = TextEditingController();
  final _specValueController = TextEditingController();
  final List<String> _imageUrls = [];
  final Map<String, String> _specifications = {};
  ListingCondition _condition = ListingCondition.used;
  InvoiceOption _invoiceOption = InvoiceOption.withInvoice;
  BrandBoxOption _brandBoxOption = BrandBoxOption.withBrandBox;
  WarrantyOption _warrantyOption = WarrantyOption.withWarranty;

  static const List<String> _predefinedKeys = [
    'RAM',
    'Storage (ROM)',
    'Display Type',
    'Display Size (inches)',
    'Battery mAh (Android)',
    'Battery Health % (iPhone)',
    'Camera',
  ];

  String _selectedSpecKey = 'RAM';
  bool _isCustomKey = false;
  final _customKeyController = TextEditingController();

  @override
  void dispose() {
    _brandController.dispose();
    _modelController.dispose();
    _priceController.dispose();
    _descriptionController.dispose();
    _locationController.dispose();
    _imageUrlController.dispose();
    _specKeyController.dispose();
    _specValueController.dispose();
    _customKeyController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final marketState = ref.watch(marketplaceControllerProvider);
    final authUser = ref.watch(authControllerProvider).user;
    final isAdmin = authUser?.role == UserRole.admin;
    final myListings = isAdmin
      ? marketState.listings
      : marketState.listings
          .where((listing) => listing.sellerId == authUser?.id)
          .toList();

    return DefaultTabController(
      length: 2,
      child: AppScaffold(
        title: 'Sell Mobile',
        actions: [
          IconButton(onPressed: _resetForm, icon: const Icon(Icons.refresh)),
        ],
        child: Column(
          children: [
            const TabBar(
              tabs: [
                Tab(text: 'Create Listing'),
                Tab(text: 'My Listings'),
              ],
            ),
            const SizedBox(height: 16),
            Expanded(
              child: TabBarView(
                children: [
                  _buildForm(context, authUser, marketState.isBusy),
                  isAdmin
                      ? _buildMyListings(context, myListings)
                      : const EmptyStateView(
                          title: 'Submitted to admin',
                          message:
                              'Your listing requests are visible only to admin.',
                          icon: Icons.admin_panel_settings_outlined,
                        ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildForm(BuildContext context, AppUser? authUser, bool isBusy) {
    return SingleChildScrollView(
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'Condition',
              style: Theme.of(
                context,
              ).textTheme.labelLarge?.copyWith(fontWeight: FontWeight.w700),
            ),
            RadioGroup<ListingCondition>(
              groupValue: _condition,
              onChanged: (value) {
                if (value == null) {
                  return;
                }
                setState(() => _condition = value);
              },
              child: Row(
                children: [
                  Expanded(
                    child: RadioListTile<ListingCondition>(
                      contentPadding: EdgeInsets.zero,
                      title: const Text('New'),
                      value: ListingCondition.newItem,
                    ),
                  ),
                  Expanded(
                    child: RadioListTile<ListingCondition>(
                      contentPadding: EdgeInsets.zero,
                      title: const Text('Used'),
                      value: ListingCondition.used,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            Text(
              'Invoice',
              style: Theme.of(
                context,
              ).textTheme.labelLarge?.copyWith(fontWeight: FontWeight.w700),
            ),
            RadioGroup<InvoiceOption>(
              groupValue: _invoiceOption,
              onChanged: (value) {
                if (value == null) {
                  return;
                }
                setState(() => _invoiceOption = value);
              },
              child: Row(
                children: [
                  Expanded(
                    child: RadioListTile<InvoiceOption>(
                      contentPadding: EdgeInsets.zero,
                      title: const Text('With Invoice'),
                      value: InvoiceOption.withInvoice,
                    ),
                  ),
                  Expanded(
                    child: RadioListTile<InvoiceOption>(
                      contentPadding: EdgeInsets.zero,
                      title: const Text('Without Invoice'),
                      value: InvoiceOption.withoutInvoice,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Brand Box',
              style: Theme.of(
                context,
              ).textTheme.labelLarge?.copyWith(fontWeight: FontWeight.w700),
            ),
            RadioGroup<BrandBoxOption>(
              groupValue: _brandBoxOption,
              onChanged: (value) {
                if (value == null) {
                  return;
                }
                setState(() => _brandBoxOption = value);
              },
              child: Row(
                children: [
                  Expanded(
                    child: RadioListTile<BrandBoxOption>(
                      contentPadding: EdgeInsets.zero,
                      title: const Text('With Brand Box'),
                      value: BrandBoxOption.withBrandBox,
                    ),
                  ),
                  Expanded(
                    child: RadioListTile<BrandBoxOption>(
                      contentPadding: EdgeInsets.zero,
                      title: const Text('Without Brand Box'),
                      value: BrandBoxOption.withoutBrandBox,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Warranty',
              style: Theme.of(
                context,
              ).textTheme.labelLarge?.copyWith(fontWeight: FontWeight.w700),
            ),
            RadioGroup<WarrantyOption>(
              groupValue: _warrantyOption,
              onChanged: (value) {
                if (value == null) {
                  return;
                }
                setState(() => _warrantyOption = value);
              },
              child: Row(
                children: [
                  Expanded(
                    child: RadioListTile<WarrantyOption>(
                      contentPadding: EdgeInsets.zero,
                      title: const Text('In-warranty'),
                      value: WarrantyOption.withWarranty,
                    ),
                  ),
                  Expanded(
                    child: RadioListTile<WarrantyOption>(
                      contentPadding: EdgeInsets.zero,
                      title: const Text('Out-of-warranty'),
                      value: WarrantyOption.withoutWarranty,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 4),
            TextFormField(
              controller: _brandController,
              decoration: const InputDecoration(labelText: 'Brand'),
              validator: (value) => (value == null || value.trim().isEmpty)
                  ? 'Enter brand'
                  : null,
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _modelController,
              decoration: const InputDecoration(labelText: 'Model'),
              validator: (value) => (value == null || value.trim().isEmpty)
                  ? 'Enter model'
                  : null,
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _priceController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(labelText: 'Price'),
              validator: (value) => (double.tryParse(value ?? '') == null)
                  ? 'Enter a valid price'
                  : null,
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _locationController,
              decoration: const InputDecoration(labelText: 'Location'),
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _descriptionController,
              maxLines: 4,
              decoration: const InputDecoration(labelText: 'Description'),
              validator: (value) => (value == null || value.trim().isEmpty)
                  ? 'Enter description'
                  : null,
            ),
            const SizedBox(height: 12),
            _MultiInputCard(
              title: 'Images',
              child: Column(
                children: [
                  TextFormField(
                    controller: _imageUrlController,
                    decoration: const InputDecoration(labelText: 'Image URL'),
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: () {
                            final url = _imageUrlController.text.trim();
                            if (url.isEmpty) {
                              return;
                            }
                            setState(() {
                              _imageUrls.add(url);
                              _imageUrlController.clear();
                            });
                          },
                          icon: const Icon(Icons.add_photo_alternate_outlined),
                          label: const Text('Add image URL'),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: () {
                            setState(() {
                              _imageUrls.add(
                                'https://picsum.photos/seed/${DateTime.now().millisecondsSinceEpoch}/800/1000',
                              );
                            });
                          },
                          icon: const Icon(Icons.image_outlined),
                          label: const Text('Add demo image'),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  if (_imageUrls.isNotEmpty)
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: _imageUrls
                          .map(
                            (url) => InputChip(
                              label: Text(
                                url.split('/').last,
                                overflow: TextOverflow.ellipsis,
                              ),
                              onDeleted: () =>
                                  setState(() => _imageUrls.remove(url)),
                            ),
                          )
                          .toList(),
                    )
                  else
                    const Text(
                      'Add multiple URLs to simulate upload until real image picker integration is added.',
                    ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            _MultiInputCard(
              title: 'Key specifications',
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Key and Value Input in Same Row
                  Row(
                    children: [
                      // Key Dropdown or Custom Input
                      Expanded(
                        child: !_isCustomKey
                            ? _AppDropdownFormField<String>(
                                value: _selectedSpecKey,
                                items: [
                                  ...(_predefinedKeys
                                      .map(
                                        (key) => DropdownMenuItem(
                                          value: key,
                                          child: Text(key),
                                        ),
                                      )
                                      .toList()),
                                  const DropdownMenuItem(
                                    value: '__custom__',
                                    child: Text('➕ Add Custom Key'),
                                  ),
                                ],
                                onChanged: (value) {
                                  if (value == '__custom__') {
                                    setState(() {
                                      _isCustomKey = true;
                                      _customKeyController.clear();
                                      _specValueController.clear();
                                    });
                                  } else {
                                    setState(() {
                                      _selectedSpecKey = value ?? 'RAM';
                                      _specValueController.clear();
                                    });
                                  }
                                },
                                labelText: 'Specification',
                              )
                            : TextFormField(
                                controller: _customKeyController,
                                decoration: InputDecoration(
                                  labelText: 'Custom key',
                                  hintText: 'e.g., Processor',
                                  suffixIcon: IconButton(
                                    icon: const Icon(Icons.close),
                                    onPressed: () => setState(() {
                                      _isCustomKey = false;
                                      _customKeyController.clear();
                                      _specValueController.clear();
                                    }),
                                  ),
                                ),
                              ),
                      ),
                      const SizedBox(width: 8),
                      // Value Input
                      Expanded(
                        child: _buildSpecValueInput(
                          _isCustomKey
                              ? _customKeyController.text
                              : _selectedSpecKey,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  // Add Button Below Input Fields
                  OutlinedButton.icon(
                    onPressed: () {
                      final key = _isCustomKey
                          ? _customKeyController.text.trim()
                          : _selectedSpecKey;
                      final value = _specValueController.text.trim();
                      if (key.isEmpty || value.isEmpty) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('Please enter both key and value'),
                          ),
                        );
                        return;
                      }
                      setState(() {
                        _specifications[key] = value;
                        _specValueController.clear();
                        if (!_isCustomKey) {
                          _selectedSpecKey = 'RAM';
                        } else {
                          _customKeyController.clear();
                          _isCustomKey = false;
                        }
                      });
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text('Added: $key = $value')),
                      );
                    },
                    icon: const Icon(Icons.add),
                    label: const Text('Add specification'),
                  ),
                  // Display Added Specifications
                  if (_specifications.isNotEmpty) ...[
                    const SizedBox(height: 16),
                    const Divider(),
                    const SizedBox(height: 8),
                    Text(
                      'Added specifications:',
                      style: Theme.of(context).textTheme.labelLarge,
                    ),
                    const SizedBox(height: 8),
                    ..._specifications.entries.map((entry) {
                      return Card(
                        margin: const EdgeInsets.only(bottom: 8),
                        child: ListTile(
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 4,
                          ),
                          title: Text(
                            entry.key,
                            style: const TextStyle(
                              fontWeight: FontWeight.w700,
                              fontSize: 14,
                            ),
                          ),
                          subtitle: Text(
                            entry.value,
                            style: const TextStyle(fontSize: 13),
                          ),
                          trailing: IconButton(
                            icon: const Icon(Icons.close),
                            onPressed: () => setState(
                              () => _specifications.remove(entry.key),
                            ),
                          ),
                          dense: true,
                        ),
                      );
                    }),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 16),
            FilledButton(
              onPressed: isBusy
                  ? null
                  : () async {
                      if (authUser == null) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text(
                              'Please sign in before submitting a listing.',
                            ),
                          ),
                        );
                        return;
                      }
                      if (!_formKey.currentState!.validate()) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text(
                              'Please fill Brand, Model, Price, and Description correctly.',
                            ),
                          ),
                        );
                        return;
                      }
                      final listingSpecifications = Map<String, String>.from(
                        _specifications,
                      )
                        ..['Invoice'] = _invoiceOption.label
                        ..['Brand Box'] = _brandBoxOption.label
                        ..['Warranty'] = _warrantyOption.label;
                      final listing = MobileListing(
                        id: 'listing-${DateTime.now().millisecondsSinceEpoch}',
                        brand: _brandController.text.trim(),
                        model: _modelController.text.trim(),
                        price: double.parse(_priceController.text.trim()),
                        condition: _condition,
                        location: _locationController.text.trim(),
                        imageUrls: _imageUrls.isEmpty
                            ? [
                                'https://picsum.photos/seed/${DateTime.now().millisecondsSinceEpoch}/800/1000',
                              ]
                            : List<String>.from(_imageUrls),
                        specifications: listingSpecifications,
                        description: _descriptionController.text.trim(),
                        sellerId: authUser.id,
                        sellerName: authUser.name,
                        sellerAvatarUrl: authUser.avatarUrl,
                        sellerRating: 4.8,
                        createdAt: DateTime.now(),
                        isApproved: false,
                      );
                      await ref
                          .read(marketplaceControllerProvider.notifier)
                          .addListing(listing);
                      _resetForm();
                      if (!context.mounted) {
                        return;
                      }
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Listing submitted for approval'),
                        ),
                      );
                    },
              child: isBusy
                  ? const SizedBox(
                      height: 18,
                      width: 18,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.white,
                      ),
                    )
                  : const Text('Submit listing'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMyListings(
    BuildContext context,
    List<MobileListing> myListings,
  ) {
    if (myListings.isEmpty) {
      return const EmptyStateView(
        title: 'No listings yet',
        message: 'Create your first listing to start selling mobiles.',
        icon: Icons.sell_outlined,
      );
    }

    return ListView.separated(
      itemCount: myListings.length,
      separatorBuilder: (context, index) => const SizedBox(height: 12),
      itemBuilder: (context, index) {
        final listing = myListings[index];
        return Card(
          child: ListTile(
            contentPadding: const EdgeInsets.all(14),
            title: Text(
              listing.title,
              style: const TextStyle(fontWeight: FontWeight.w700),
            ),
            subtitle: Padding(
              padding: const EdgeInsets.only(top: 6),
              child: Text(
                '${listing.location} • ${listing.condition.label} • ₹${listing.price.toInt()}',
              ),
            ),
            trailing: PopupMenuButton<String>(
              onSelected: (value) {
                if (value == 'delete') {
                  ref
                      .read(marketplaceControllerProvider.notifier)
                      .deleteListing(listing.id);
                }
                if (value == 'edit') {
                  _showEditSheet(context, listing);
                }
              },
              itemBuilder: (context) => const [
                PopupMenuItem(value: 'edit', child: Text('Edit')),
                PopupMenuItem(value: 'delete', child: Text('Delete')),
              ],
            ),
          ),
        );
      },
    );
  }

  Future<void> _showEditSheet(
    BuildContext context,
    MobileListing listing,
  ) async {
    final brandController = TextEditingController(text: listing.brand);
    final modelController = TextEditingController(text: listing.model);
    final priceController = TextEditingController(
      text: listing.price.toStringAsFixed(0),
    );
    final locationController = TextEditingController(text: listing.location);
    final descriptionController = TextEditingController(
      text: listing.description,
    );
    ListingCondition condition = listing.condition;
    InvoiceOption invoiceOption = _invoiceOptionFromLabel(
      listing.specifications['Invoice'],
    );
    BrandBoxOption brandBoxOption = _brandBoxOptionFromLabel(
      listing.specifications['Brand Box'],
    );
    WarrantyOption warrantyOption = _warrantyOptionFromLabel(
      listing.specifications['Warranty'],
    );

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Theme.of(context).colorScheme.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (context) => Padding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.of(context).viewInsets.bottom,
        ),
        child: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Center(
                  child: Container(
                    width: 42,
                    height: 4,
                    decoration: BoxDecoration(
                      color: Theme.of(context).colorScheme.outlineVariant,
                      borderRadius: BorderRadius.circular(999),
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                Text(
                  'Edit listing',
                  style: Theme.of(
                    context,
                  ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800),
                ),
                const SizedBox(height: 12),
                Text(
                  'Condition',
                  style: Theme.of(context).textTheme.labelLarge?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                StatefulBuilder(
                  builder: (context, setModalState) {
                    return RadioGroup<ListingCondition>(
                      groupValue: condition,
                      onChanged: (value) {
                        if (value == null) {
                          return;
                        }
                        setModalState(() => condition = value);
                      },
                      child: Row(
                        children: [
                          Expanded(
                            child: RadioListTile<ListingCondition>(
                              contentPadding: EdgeInsets.zero,
                              title: const Text('New'),
                              value: ListingCondition.newItem,
                            ),
                          ),
                          Expanded(
                            child: RadioListTile<ListingCondition>(
                              contentPadding: EdgeInsets.zero,
                              title: const Text('Used'),
                              value: ListingCondition.used,
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                ),
                const SizedBox(height: 12),
                Text(
                  'Invoice',
                  style: Theme.of(context).textTheme.labelLarge?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                StatefulBuilder(
                  builder: (context, setModalState) {
                    return RadioGroup<InvoiceOption>(
                      groupValue: invoiceOption,
                      onChanged: (value) {
                        if (value == null) {
                          return;
                        }
                        setModalState(() => invoiceOption = value);
                      },
                      child: Row(
                        children: [
                          Expanded(
                            child: RadioListTile<InvoiceOption>(
                              contentPadding: EdgeInsets.zero,
                              title: const Text('With Invoice'),
                              value: InvoiceOption.withInvoice,
                            ),
                          ),
                          Expanded(
                            child: RadioListTile<InvoiceOption>(
                              contentPadding: EdgeInsets.zero,
                              title: const Text('Without Invoice'),
                              value: InvoiceOption.withoutInvoice,
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                ),
                const SizedBox(height: 8),
                Text(
                  'Brand Box',
                  style: Theme.of(context).textTheme.labelLarge?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                StatefulBuilder(
                  builder: (context, setModalState) {
                    return RadioGroup<BrandBoxOption>(
                      groupValue: brandBoxOption,
                      onChanged: (value) {
                        if (value == null) {
                          return;
                        }
                        setModalState(() => brandBoxOption = value);
                      },
                      child: Row(
                        children: [
                          Expanded(
                            child: RadioListTile<BrandBoxOption>(
                              contentPadding: EdgeInsets.zero,
                              title: const Text('With Brand Box'),
                              value: BrandBoxOption.withBrandBox,
                            ),
                          ),
                          Expanded(
                            child: RadioListTile<BrandBoxOption>(
                              contentPadding: EdgeInsets.zero,
                              title: const Text('Without Brand Box'),
                              value: BrandBoxOption.withoutBrandBox,
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                ),
                const SizedBox(height: 8),
                Text(
                  'Warranty',
                  style: Theme.of(context).textTheme.labelLarge?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                StatefulBuilder(
                  builder: (context, setModalState) {
                    return RadioGroup<WarrantyOption>(
                      groupValue: warrantyOption,
                      onChanged: (value) {
                        if (value == null) {
                          return;
                        }
                        setModalState(() => warrantyOption = value);
                      },
                      child: Row(
                        children: [
                          Expanded(
                            child: RadioListTile<WarrantyOption>(
                              contentPadding: EdgeInsets.zero,
                              title: const Text('In-warranty'),
                              value: WarrantyOption.withWarranty,
                            ),
                          ),
                          Expanded(
                            child: RadioListTile<WarrantyOption>(
                              contentPadding: EdgeInsets.zero,
                              title: const Text('Out-of-warranty'),
                              value: WarrantyOption.withoutWarranty,
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                ),
                const SizedBox(height: 4),
                TextField(
                  controller: brandController,
                  decoration: const InputDecoration(labelText: 'Brand'),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: modelController,
                  decoration: const InputDecoration(labelText: 'Model'),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: priceController,
                  decoration: const InputDecoration(labelText: 'Price'),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: locationController,
                  decoration: const InputDecoration(labelText: 'Location'),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: descriptionController,
                  maxLines: 4,
                  decoration: const InputDecoration(labelText: 'Description'),
                ),
                const SizedBox(height: 18),
                FilledButton(
                  onPressed: () {
                    final updatedSpecifications = Map<String, String>.from(
                      listing.specifications,
                    )
                      ..['Invoice'] = invoiceOption.label
                      ..['Brand Box'] = brandBoxOption.label
                      ..['Warranty'] = warrantyOption.label;
                    final updatedListing = listing.copyWith(
                      brand: brandController.text.trim(),
                      model: modelController.text.trim(),
                      condition: condition,
                      price:
                          double.tryParse(priceController.text.trim()) ??
                          listing.price,
                      location: locationController.text.trim(),
                      description: descriptionController.text.trim(),
                          specifications: updatedSpecifications,
                    );
                    ref
                        .read(marketplaceControllerProvider.notifier)
                        .updateListing(updatedListing);
                    Navigator.of(context).pop();
                  },
                  child: const Text('Save changes'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _resetForm() {
    _formKey.currentState?.reset();
    _brandController.clear();
    _modelController.clear();
    _priceController.clear();
    _descriptionController.clear();
    _locationController.text = 'Ahmedabad';
    _imageUrlController.clear();
    _specKeyController.clear();
    _specValueController.clear();
    _customKeyController.clear();
    _imageUrls.clear();
    _specifications.clear();
    _selectedSpecKey = 'RAM';
    _isCustomKey = false;
    setState(() {
      _condition = ListingCondition.used;
      _invoiceOption = InvoiceOption.withInvoice;
      _brandBoxOption = BrandBoxOption.withBrandBox;
      _warrantyOption = WarrantyOption.withWarranty;
    });
  }

  InvoiceOption _invoiceOptionFromLabel(String? value) {
    if (value == null) {
      return InvoiceOption.withInvoice;
    }
    final normalized = value.trim().toLowerCase();
    return normalized == 'without invoice'
        ? InvoiceOption.withoutInvoice
        : InvoiceOption.withInvoice;
  }

  BrandBoxOption _brandBoxOptionFromLabel(String? value) {
    if (value == null) {
      return BrandBoxOption.withBrandBox;
    }
    final normalized = value.trim().toLowerCase();
    return normalized == 'without brand box'
        ? BrandBoxOption.withoutBrandBox
        : BrandBoxOption.withBrandBox;
  }

  WarrantyOption _warrantyOptionFromLabel(String? value) {
    if (value == null) {
      return WarrantyOption.withWarranty;
    }
    final normalized = value.trim().toLowerCase();
    return normalized == 'out-of-warranty' || normalized == 'without warranty'
        ? WarrantyOption.withoutWarranty
        : WarrantyOption.withWarranty;
  }

  Widget _buildSpecValueInput(String specKey) {
    final isNumeric = [
      'RAM',
      'Storage (ROM)',
      'Display Size (inches)',
      'Battery mAh (Android)',
      'Battery Health % (iPhone)',
    ].contains(specKey);
    final isDropdown = specKey == 'Display Type';

    if (isDropdown) {
      return Expanded(
        child: _AppDropdownFormField<String>(
          value: _specValueController.text.isNotEmpty
              ? _specValueController.text
              : 'OLED',
          items: const ['OLED', 'LCD', 'AMOLED', 'IPS']
              .map((type) => DropdownMenuItem(value: type, child: Text(type)))
              .toList(),
          onChanged: (value) =>
              setState(() => _specValueController.text = value ?? 'OLED'),
          labelText: 'Select Type',
        ),
      );
    }

    String hint = 'Enter value';
    String label = 'Value';
    if (isNumeric) {
      if (specKey.contains('mAh') || specKey.contains('Health')) {
        hint = 'e.g., 5000, 80';
      } else if (specKey.contains('Display Size')) {
        hint = 'e.g., 6.5';
      } else {
        hint = 'e.g., 8';
      }
    }

    return Expanded(
      child: TextFormField(
        controller: _specValueController,
        keyboardType: isNumeric ? TextInputType.number : TextInputType.text,
        decoration: InputDecoration(labelText: label, hintText: hint),
      ),
    );
  }
}

class WishlistScreen extends ConsumerWidget {
  const WishlistScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final marketState = ref.watch(marketplaceControllerProvider);
    final wishlist = marketState.wishlistListings;

    return AppScaffold(
      title: 'Wishlist',
      child: wishlist.isEmpty
          ? const EmptyStateView(
              title: 'Wishlist is empty',
              message: 'Tap the heart icon on any listing to save it here.',
              icon: Icons.favorite_border,
            )
          : ListView.separated(
              itemCount: wishlist.length,
              separatorBuilder: (context, index) => const SizedBox(height: 12),
              itemBuilder: (context, index) {
                final listing = wishlist[index];
                return _ListingCard(
                  listing: listing,
                  isWishlisted: true,
                  onTap: () => context.push('/listing/${listing.id}'),
                  onWishlistToggle: () => ref
                      .read(marketplaceControllerProvider.notifier)
                      .toggleWishlist(listing.id),
                );
              },
            ),
    );
  }
}

class CartScreen extends StatelessWidget {
  const CartScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      title: 'Cart',
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.shopping_cart_outlined, size: 56),
            const SizedBox(height: 16),
            Text(
              'Your cart is empty',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
            ),
            const SizedBox(height: 8),
            Text(
              'Add mobile phones here before checkout.',
              style: Theme.of(context).textTheme.bodyMedium,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 20),
            FilledButton(
              onPressed: () => context.go('/buy'),
              child: const Text('Browse phones'),
            ),
          ],
        ),
      ),
    );
  }
}

class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final authState = ref.watch(authControllerProvider);
    final marketState = ref.watch(marketplaceControllerProvider);
    final user = authState.user;
    final myListings = user == null
        ? <MobileListing>[]
        : marketState.listings
              .where((listing) => listing.sellerId == user.id)
              .toList();
    final myReviews = user == null
        ? <Review>[]
        : marketState.reviews
              .where((review) => review.sellerId == user.id)
              .toList();
    final averageRating = myReviews.isEmpty
        ? 0.0
        : myReviews
                  .map((review) => review.rating)
                  .reduce((left, right) => left + right) /
              myReviews.length;

    return AppScaffold(
      title: 'Profile',
      leading: IconButton(
        tooltip: 'Back',
        onPressed: () {
          if (context.canPop()) {
            context.pop();
          } else {
            context.go('/home');
          }
        },
        icon: const Icon(Icons.arrow_back),
      ),
      actions: [
        IconButton(
          onPressed: user == null ? null : () => _showProfileEditSheet(context, ref),
          icon: const Icon(Icons.edit),
        ),
      ],
      child: user == null
          ? const Center(child: Text('Please sign in to view your profile.'))
          : ListView(
              children: [
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Row(
                      children: [
                        CircleAvatar(
                          radius: 30,
                          backgroundImage: CachedNetworkImageProvider(
                            user.avatarUrl,
                          ),
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                user.name,
                                style: Theme.of(context).textTheme.titleLarge
                                    ?.copyWith(fontWeight: FontWeight.w800),
                              ),
                              const SizedBox(height: 4),
                              Text('${user.role.label} • ${user.city}'),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 14),
                Row(
                  children: [
                    Expanded(
                      child: _StatCard(
                        label: 'Listings',
                        value: myListings.length.toString(),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _StatCard(
                        label: 'Wishlist',
                        value: marketState.wishlistListings.length.toString(),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _StatCard(
                        label: 'Rating',
                        value: averageRating.toStringAsFixed(1),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                _ActionCard(
                  title: 'Own listings',
                  subtitle:
                      'Manage, edit, or delete your listings from the Sell tab.',
                  icon: Icons.sell_outlined,
                  onTap: () => context.go('/sell'),
                ),
                const SizedBox(height: 10),
                _ActionCard(
                  title: 'Wishlist',
                  subtitle: 'Review your favorite phones.',
                  icon: Icons.favorite_border,
                  onTap: () => context.go('/wishlist'),
                ),
                const SizedBox(height: 10),
                _ActionCard(
                  title: 'Cart',
                  subtitle: 'Review phones before checkout.',
                  icon: Icons.shopping_cart_outlined,
                  onTap: () => context.go('/cart'),
                ),
                const SizedBox(height: 10),
                _ActionCard(
                  title: 'My orders',
                  subtitle: 'Track mobiles you purchased and their status.',
                  icon: Icons.receipt_long_outlined,
                  onTap: () => context.go('/orders'),
                ),
                const SizedBox(height: 14),
                Text(
                  'Received reviews',
                  style: Theme.of(
                    context,
                  ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800),
                ),
                const SizedBox(height: 8),
                if (myReviews.isEmpty)
                  const Text('No reviews yet.')
                else
                  ...myReviews.map(
                    (review) => Card(
                      margin: const EdgeInsets.only(bottom: 10),
                      child: ListTile(
                        title: Text(
                          '${review.userName} • ${review.rating} stars',
                        ),
                        subtitle: Text(review.comment),
                      ),
                    ),
                  ),
                const SizedBox(height: 20),
                FilledButton.tonal(
                  onPressed: () async {
                    await ref.read(authControllerProvider.notifier).logout();
                    if (context.mounted) {
                      context.go('/home');
                    }
                  },
                  child: const Text('Logout'),
                ),
              ],
            ),
    );
  }
}

class _ActionCard extends StatelessWidget {
  const _ActionCard({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.onTap,
  });

  final String title;
  final String subtitle;
  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: ListTile(
        leading: Icon(icon),
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.w700)),
        subtitle: Text(subtitle),
        trailing: const Icon(Icons.chevron_right),
        onTap: onTap,
      ),
    );
  }
}

Future<void> _showProfileEditSheet(BuildContext context, WidgetRef ref) async {
  final currentUser = ref.read(authControllerProvider).user;
  if (currentUser == null) {
    return;
  }

  final nameController = TextEditingController(text: currentUser.name);
  final phoneController = TextEditingController(text: currentUser.phone);
  final cityController = TextEditingController(text: currentUser.city);
  final bioController = TextEditingController(text: currentUser.bio);

  await showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Theme.of(context).colorScheme.surface,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
    ),
    builder: (sheetContext) => Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.of(sheetContext).viewInsets.bottom),
      child: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            children: [
              Center(
                child: Container(
                  width: 42,
                  height: 4,
                  decoration: BoxDecoration(
                    color: Theme.of(sheetContext).colorScheme.outlineVariant,
                    borderRadius: BorderRadius.circular(999),
                  ),
                ),
              ),
              const SizedBox(height: 20),
              Text(
                'Edit profile',
                style: Theme.of(sheetContext).textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
              ),
              const SizedBox(height: 20),
              TextField(controller: nameController, decoration: const InputDecoration(labelText: 'Name')),
              const SizedBox(height: 14),
              TextField(controller: phoneController, decoration: const InputDecoration(labelText: 'Phone')),
              const SizedBox(height: 14),
              TextField(controller: cityController, decoration: const InputDecoration(labelText: 'City')),
              const SizedBox(height: 14),
              TextField(
                controller: bioController,
                decoration: const InputDecoration(labelText: 'Bio'),
                maxLines: 3,
              ),
              const SizedBox(height: 20),
              FilledButton(
                onPressed: () async {
                  await ref.read(authControllerProvider.notifier).updateProfile(
                        currentUser.copyWith(
                          name: nameController.text.trim(),
                          phone: phoneController.text.trim(),
                          city: cityController.text.trim(),
                          bio: bioController.text.trim(),
                        ),
                      );
                  if (context.mounted) {
                    Navigator.of(sheetContext).pop();
                  }
                },
                child: const Text('Save changes'),
              ),
            ],
          ),
        ),
      ),
    ),
  );
}

class _StatCard extends StatelessWidget {
  const _StatCard({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: BorderRadius.circular(20),
      ),
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          Text(
            value,
            style: Theme.of(
              context,
            ).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 4),
          Text(label, style: Theme.of(context).textTheme.bodySmall),
        ],
      ),
    );
  }
}

class _ListingCard extends StatelessWidget {
  const _ListingCard({
    required this.listing,
    required this.isWishlisted,
    required this.onTap,
    required this.onWishlistToggle,
    this.compact = false,
  });

  final MobileListing listing;
  final bool isWishlisted;
  final VoidCallback onTap;
  final VoidCallback onWishlistToggle;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: compact
            ? _buildCompactCard(context, colorScheme)
            : _buildListCard(context, colorScheme),
      ),
    );
  }

  Widget _buildListCard(BuildContext context, ColorScheme colorScheme) {
    return Row(
      children: [
        Stack(
          children: [
            CachedNetworkImage(
              imageUrl: listing.imageUrls.first,
              fit: BoxFit.cover,
              width: 120,
              height: 140,
              placeholder: (context, url) => Container(
                width: 120,
                height: 140,
                color: colorScheme.surfaceContainerHighest,
              ),
              errorWidget: (context, url, error) => Container(
                width: 120,
                height: 140,
                color: colorScheme.surfaceContainerHighest,
                child: const Icon(Icons.phone_iphone_outlined, size: 42),
              ),
            ),
            Positioned(
              left: 8,
              top: 8,
              child: _Badge(label: listing.condition.label),
            ),
            Positioned(
              right: 4,
              top: 4,
              child: IconButton.filledTonal(
                onPressed: onWishlistToggle,
                icon: Icon(
                  isWishlisted ? Icons.favorite : Icons.favorite_border,
                ),
                iconSize: 20,
                visualDensity: VisualDensity.compact,
              ),
            ),
          ],
        ),
        Expanded(
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      listing.title,
                      style: Theme.of(context).textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      NumberFormat.currency(
                        locale: 'en_IN',
                        symbol: '₹',
                      ).format(listing.price),
                      style: Theme.of(context).textTheme.labelLarge?.copyWith(
                        color: colorScheme.primary,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        Icon(
                          Icons.location_on_outlined,
                          size: 14,
                          color: colorScheme.onSurfaceVariant,
                        ),
                        const SizedBox(width: 2),
                        Expanded(
                          child: Text(
                            listing.location,
                            style: Theme.of(context).textTheme.labelSmall
                                ?.copyWith(color: colorScheme.onSurfaceVariant),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
                Row(
                  children: [
                    CircleAvatar(
                      radius: 12,
                      backgroundImage: CachedNetworkImageProvider(
                        listing.sellerAvatarUrl,
                      ),
                    ),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        listing.sellerName,
                        style: Theme.of(context).textTheme.labelSmall?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildCompactCard(BuildContext context, ColorScheme colorScheme) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AspectRatio(
          aspectRatio: 1.0,
          child: Stack(
            fit: StackFit.expand,
            children: [
              CachedNetworkImage(
                imageUrl: listing.imageUrls.first,
                fit: BoxFit.cover,
                placeholder: (context, url) =>
                    Container(color: colorScheme.surfaceContainerHighest),
                errorWidget: (context, url, error) => Container(
                  color: colorScheme.surfaceContainerHighest,
                  child: const Icon(Icons.phone_iphone_outlined, size: 42),
                ),
              ),
              Positioned(
                left: 8,
                top: 8,
                child: _Badge(label: listing.condition.label),
              ),
              Positioned(
                right: 4,
                top: 4,
                child: IconButton.filledTonal(
                  onPressed: onWishlistToggle,
                  icon: Icon(
                    isWishlisted ? Icons.favorite : Icons.favorite_border,
                  ),
                  iconSize: 18,
                  visualDensity: VisualDensity.compact,
                ),
              ),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(10, 10, 10, 10),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                listing.title,
                style: Theme.of(
                  context,
                ).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 4),
              Text(
                NumberFormat.currency(
                  locale: 'en_IN',
                  symbol: '₹',
                ).format(listing.price),
                style: Theme.of(context).textTheme.labelLarge?.copyWith(
                  color: colorScheme.primary,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 6),
              Row(
                children: [
                  Icon(
                    Icons.location_on_outlined,
                    size: 14,
                    color: colorScheme.onSurfaceVariant,
                  ),
                  const SizedBox(width: 2),
                  Expanded(
                    child: Text(
                      listing.location,
                      style: Theme.of(context).textTheme.labelSmall?.copyWith(
                        color: colorScheme.onSurfaceVariant,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              Row(
                children: [
                  CircleAvatar(
                    radius: 10,
                    backgroundImage: CachedNetworkImageProvider(
                      listing.sellerAvatarUrl,
                    ),
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      listing.sellerName,
                      style: Theme.of(context).textTheme.labelSmall?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _Badge extends StatelessWidget {
  const _Badge({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: Colors.black.withValues(alpha: 0.7),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        child: Text(
          label,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 11,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
    );
  }
}

class _ListingTile extends ConsumerWidget {
  const _ListingTile({required this.listing, this.compact = false});

  final MobileListing listing;
  final bool compact;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final marketState = ref.watch(marketplaceControllerProvider);

    return _ListingCard(
      listing: listing,
      isWishlisted: marketState.wishlistIds.contains(listing.id),
      onTap: () => context.push('/listing/${listing.id}'),
      onWishlistToggle: () => ref
          .read(marketplaceControllerProvider.notifier)
          .toggleWishlist(listing.id),
      compact: compact,
    );
  }
}

class _FilterSheet extends StatefulWidget {
  const _FilterSheet({required this.initialFilters, required this.categories});

  final MarketplaceFilters initialFilters;
  final List<MarketplaceCategory> categories;

  @override
  State<_FilterSheet> createState() => _FilterSheetState();
}

class _FilterSheetState extends State<_FilterSheet> {
  late String _category = widget.initialFilters.category;
  late String _brand = widget.initialFilters.brand;
  late String _condition = widget.initialFilters.condition;
  late String _location = widget.initialFilters.location;
  late RangeValues _range = RangeValues(
    widget.initialFilters.minPrice,
    widget.initialFilters.maxPrice,
  );

  @override
  Widget build(BuildContext context) {
    final categories = [
      'All',
      ...widget.categories.map((category) => category.name),
    ];
    final brands = ['All', 'Apple', 'Samsung', 'OnePlus', 'Xiaomi'];
    final locations = ['All', 'Ahmedabad', 'Surat', 'Rajkot'];
    const conditions = ['All', 'New', 'Used'];
    final colorScheme = Theme.of(context).colorScheme;

    return Padding(
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom,
      ),
      child: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Center(
                child: Container(
                  width: 42,
                  height: 4,
                  decoration: BoxDecoration(
                    color: colorScheme.outlineVariant,
                    borderRadius: BorderRadius.circular(999),
                  ),
                ),
              ),
              const SizedBox(height: 20),
              Text(
                'Filter listings',
                style: Theme.of(
                  context,
                ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800),
              ),
              const SizedBox(height: 20),
              _AppDropdownFormField<String>(
                value: _category,
                items: categories
                    .map(
                      (value) => DropdownMenuItem(
                        value: value,
                        child: Text(value),
                      ),
                    )
                    .toList(),
                onChanged: (value) =>
                    setState(() => _category = value ?? 'All'),
                labelText: 'Category',
              ),
              const SizedBox(height: 14),
              _AppDropdownFormField<String>(
                value: _brand,
                items: brands
                    .map(
                      (value) =>
                          DropdownMenuItem(value: value, child: Text(value)),
                    )
                    .toList(),
                onChanged: (value) => setState(() => _brand = value ?? 'All'),
                labelText: 'Brand',
              ),
              const SizedBox(height: 14),
              _AppDropdownFormField<String>(
                value: _condition,
                items: conditions
                    .map(
                      (value) =>
                          DropdownMenuItem(value: value, child: Text(value)),
                    )
                    .toList(),
                onChanged: (value) =>
                    setState(() => _condition = value ?? 'All'),
                labelText: 'Condition',
              ),
              const SizedBox(height: 14),
              _AppDropdownFormField<String>(
                value: _location,
                items: locations
                    .map(
                      (value) =>
                          DropdownMenuItem(value: value, child: Text(value)),
                    )
                    .toList(),
                onChanged: (value) =>
                    setState(() => _location = value ?? 'All'),
                labelText: 'Location',
              ),
              const SizedBox(height: 20),
              Text(
                'Price range',
                style: Theme.of(
                  context,
                ).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 8),
              RangeSlider(
                values: _range,
                min: 0,
                max: 200000,
                divisions: 100,
                labels: RangeLabels(
                  '₹${_range.start.toInt()}',
                  '₹${_range.end.toInt()}',
                ),
                onChanged: (value) => setState(() => _range = value),
              ),
              const SizedBox(height: 20),
              Row(
                children: [
                  TextButton(
                    onPressed: () {
                      setState(() {
                        _category = 'All';
                        _brand = 'All';
                        _condition = 'All';
                        _location = 'All';
                        _range = const RangeValues(0, 200000);
                      });
                    },
                    child: const Text('Reset'),
                  ),
                  const Spacer(),
                  FilledButton(
                    onPressed: () {
                      Navigator.of(context).pop(
                        MarketplaceFilters(
                          query: widget.initialFilters.query,
                          category: _category,
                          brand: _brand,
                          condition: _condition,
                          location: _location,
                          minPrice: _range.start,
                          maxPrice: _range.end,
                        ),
                      );
                    },
                    child: const Text('Apply'),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ImageCarousel extends StatefulWidget {
  const _ImageCarousel({required this.images, required this.pageController});

  final List<String> images;
  final PageController pageController;

  @override
  State<_ImageCarousel> createState() => _ImageCarouselState();
}

class _ImageCarouselState extends State<_ImageCarousel> {
  int _currentIndex = 0;

  void _goToPrevious() {
    if (!widget.pageController.hasClients || _currentIndex <= 0) {
      return;
    }
    widget.pageController.previousPage(
      duration: const Duration(milliseconds: 250),
      curve: Curves.easeOut,
    );
  }

  void _goToNext() {
    if (!widget.pageController.hasClients ||
        _currentIndex >= widget.images.length - 1) {
      return;
    }
    widget.pageController.nextPage(
      duration: const Duration(milliseconds: 250),
      curve: Curves.easeOut,
    );
  }

  @override
  Widget build(BuildContext context) {
    return AspectRatio(
      aspectRatio: 0.95,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(28),
        child: Stack(
          children: [
            PageView.builder(
              controller: widget.pageController,
              itemCount: widget.images.length,
              onPageChanged: (index) => setState(() => _currentIndex = index),
              itemBuilder: (context, index) => CachedNetworkImage(
                imageUrl: widget.images[index],
                fit: BoxFit.cover,
                placeholder: (context, url) => Container(
                  color: Theme.of(context).colorScheme.surfaceContainerHighest,
                ),
                errorWidget: (context, url, error) => Container(
                  color: Theme.of(context).colorScheme.surfaceContainerHighest,
                  child: const Icon(Icons.phone_iphone, size: 48),
                ),
              ),
            ),
            Positioned(
              left: 10,
              top: 0,
              bottom: 0,
              child: Center(
                child: IconButton.filledTonal(
                  onPressed: _currentIndex == 0 ? null : _goToPrevious,
                  icon: const Icon(Icons.chevron_left),
                ),
              ),
            ),
            Positioned(
              right: 10,
              top: 0,
              bottom: 0,
              child: Center(
                child: IconButton.filledTonal(
                  onPressed: _currentIndex == widget.images.length - 1
                      ? null
                      : _goToNext,
                  icon: const Icon(Icons.chevron_right),
                ),
              ),
            ),
            Positioned(
              left: 0,
              right: 0,
              bottom: 12,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(widget.images.length, (index) {
                  final isActive = index == _currentIndex;
                  return AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    margin: const EdgeInsets.symmetric(horizontal: 3),
                    width: isActive ? 18 : 7,
                    height: 7,
                    decoration: BoxDecoration(
                      color: isActive
                          ? Colors.white
                          : Colors.white.withValues(alpha: 0.55),
                      borderRadius: BorderRadius.circular(999),
                    ),
                  );
                }),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SellerCard extends StatelessWidget {
  const _SellerCard({
    required this.listing,
    required this.onReviewTap,
  });

  final MobileListing listing;
  final VoidCallback onReviewTap;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            CircleAvatar(
              radius: 28,
              backgroundImage: CachedNetworkImageProvider(
                listing.sellerAvatarUrl,
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    listing.sellerName,
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Seller rating ${listing.sellerRating.toStringAsFixed(1)}',
                  ),
                ],
              ),
            ),
            IconButton.filledTonal(
              onPressed: onReviewTap,
              icon: const Icon(Icons.star_border),
            ),
          ],
        ),
      ),
    );
  }
}

class _SpecChip extends StatelessWidget {
  const _SpecChip({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Chip(label: Text(label));
  }
}

class _SpecificationRow extends StatelessWidget {
  const _SpecificationRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: BorderRadius.circular(18),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      child: Row(
        children: [
          Expanded(
            child: Text(
              label,
              style: const TextStyle(fontWeight: FontWeight.w700),
            ),
          ),
          const SizedBox(width: 12),
          Flexible(child: Text(value, textAlign: TextAlign.end)),
        ],
      ),
    );
  }
}

class _ReviewTile extends StatelessWidget {
  const _ReviewTile({required this.review});

  final Review review;

  @override
  Widget build(BuildContext context) {
    final formattedDate = DateFormat.MMMd().format(review.createdAt);

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                CircleAvatar(
                  radius: 18,
                  child: Text(review.userName.characters.first.toUpperCase()),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        review.userName,
                        style: const TextStyle(fontWeight: FontWeight.w700),
                      ),
                      Text(formattedDate),
                    ],
                  ),
                ),
                Row(
                  children: List.generate(
                    review.rating,
                    (index) =>
                        const Icon(Icons.star, size: 16, color: Colors.amber),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Text(review.comment),
          ],
        ),
      ),
    );
  }
}

class _MultiInputCard extends StatelessWidget {
  const _MultiInputCard({required this.title, required this.child});

  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: Theme.of(
                context,
              ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 12),
            child,
          ],
        ),
      ),
    );
  }
}
