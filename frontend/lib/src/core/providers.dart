import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'services/api_client.dart';
import 'services/notification_service.dart';
import 'services/token_storage_service.dart';

final apiClientProvider = Provider<ApiClient>((ref) => const MockApiClient());
final notificationServiceProvider = Provider<NotificationService>((ref) => const MockNotificationService());
final tokenStorageServiceProvider = Provider<TokenStorageService>((ref) => InMemoryTokenStorageService());

// ── API base URL — single source of truth ────────────────────────────────────
const String kApiBaseUrl = String.fromEnvironment(
  'API_BASE_URL',
  defaultValue: 'https://ecommapi.acesportstech.in/api',
);

// ── Brand config — change these to customise the app identity ────────────────
class BrandConfig {
  const BrandConfig({
    required this.name,
    required this.logoAsset,
    required this.walletBalance,
  });

  final String name;
  final String logoAsset;
  final String walletBalance;
}

final brandConfigProvider = Provider<BrandConfig>((ref) {
  return const BrandConfig(
    name: 'Jhamajham Deep Jyoti',
    logoAsset: 'assets/app_logo.png',
    walletBalance: '₹310.60',
  );
});