import 'dart:async';
import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:http/http.dart' as http;

import '../../../core/providers.dart';
import '../../../core/services/token_storage_service.dart';
import '../models/marketplace_models.dart';

final marketplaceRepositoryProvider = Provider<MockMarketplaceRepository>((ref) {
  return MockMarketplaceRepository(ref.read(tokenStorageServiceProvider));
});

class MarketplaceRemoteData {
  const MarketplaceRemoteData({
    required this.listings,
    required this.reviews,
    required this.categories,
    required this.wishlistIds,
  });

  final List<MobileListing> listings;
  final List<Review> reviews;
  final List<MarketplaceCategory> categories;
  final Set<String> wishlistIds;
}

class MockMarketplaceRepository {
  MockMarketplaceRepository(this._tokenStorageService);

  final TokenStorageService _tokenStorageService;

  // ── Load all data ──────────────────────────────────────────────────────────

  Future<MarketplaceRemoteData> loadData() async {
    const imageBase = 'https://ecommapi.acesportstech.in';

    // Fetch SKUs, prices and brands all in parallel
    final results = await Future.wait([
      http.get(Uri.parse('$kApiBaseUrl/sku')),
      http.get(Uri.parse('$kApiBaseUrl/skuByPrice')),
      http.get(Uri.parse('$kApiBaseUrl/brand')),
    ]);

    final skuResponse   = results[0];
    final priceResponse = results[1];
    final brandResponse = results[2];

    if (skuResponse.statusCode < 200 || skuResponse.statusCode >= 300) {
      throw Exception('Failed to load SKUs (${skuResponse.statusCode})');
    }

    // Build price map: skuId → latest active price record
    final priceMap = <int, Map<String, dynamic>>{};
    if (priceResponse.statusCode >= 200 && priceResponse.statusCode < 300) {
      final rawPrices = (jsonDecode(priceResponse.body)
              as Map<String, dynamic>)['data'] as List<dynamic>? ?? [];
      for (final item in rawPrices.whereType<Map<String, dynamic>>()) {
        if (item['is_active'] != true || item['is_deleted'] == true) continue;
        final skuId = (item['skuId'] as num?)?.toInt();
        if (skuId == null) continue;
        final existingId =
            (priceMap[skuId]?['skuByPriceId'] as num?)?.toInt() ?? 0;
        final thisId = (item['skuByPriceId'] as num?)?.toInt() ?? 0;
        if (thisId > existingId) priceMap[skuId] = item;
      }
    }

    // Build brand map: brandId → full logo URL
    final brandLogoMap = <int, String>{};
    if (brandResponse.statusCode >= 200 && brandResponse.statusCode < 300) {
      final rawBrands = (jsonDecode(brandResponse.body)
              as Map<String, dynamic>)['data'] as List<dynamic>? ?? [];
      for (final item in rawBrands.whereType<Map<String, dynamic>>()) {
        if (item['is_active'] != true || item['is_deleted'] == true) continue;
        final brandId = (item['brandId'] as num?)?.toInt();
        final rawLogo = item['brandLogo'] as String?;
        if (brandId != null && rawLogo != null && rawLogo.isNotEmpty) {
          brandLogoMap[brandId] = '$imageBase$rawLogo';
        }
      }
    }

    final rawSkus = (jsonDecode(skuResponse.body)
            as Map<String, dynamic>)['data'] as List<dynamic>? ?? [];
    final listings = rawSkus
        .whereType<Map<String, dynamic>>()
        .where((item) =>
            item['is_active'] == true && item['is_deleted'] != true)
        .map((item) => _skuFromJson(item, priceMap, brandLogoMap))
        .toList();

    final categories = await loadCategories();

    return MarketplaceRemoteData(
      listings: listings,
      reviews: const [],
      categories: categories,
      wishlistIds: const {},
    );
  }

  // ── Categories from /api/categoryGroup ────────────────────────────────────

  Future<List<MarketplaceCategory>> loadCategories() async {
    const imageBase = 'https://ecommapi.acesportstech.in';
    final response = await http
        .get(Uri.parse('$kApiBaseUrl/categoryGroup'))
        .timeout(const Duration(seconds: 10));
    if (response.statusCode < 200 || response.statusCode >= 300) {
      return const [];
    }
    final payload = jsonDecode(response.body) as Map<String, dynamic>;
    final items = payload['data'] as List<dynamic>? ?? [];
    final categories = items
        .whereType<Map<String, dynamic>>()
        .where((item) =>
            item['is_active'] == true && item['is_deleted'] != true)
        .map((item) {
          final rawIcon = item['categoryGroupIcon'] as String?;
          // Build absolute URL — rawIcon is like "/uploads/categorygroups/xxx.png"
          final iconUrl = (rawIcon != null && rawIcon.trim().isNotEmpty)
              ? '$imageBase${rawIcon.trim()}'
              : null;
          return MarketplaceCategory(
            name: (item['categoryGroupName'] as String? ?? '').trim(),
            count: 0,
            iconUrl: iconUrl,
          );
        })
        .where((c) => c.name.isNotEmpty)
        .toList();
    return categories;
  }

  // ── SKU → MobileListing mapper ─────────────────────────────────────────────

  /// Maps a single SKU record + its price entry to a [MobileListing].
  /// Price fields from /api/skuByPrice:
  ///   rlp  = retail/MRP price (shown as MRP)
  ///   dlp  = dealer price  (shown as Case Price)
  ///   sStockist = stockist price
  MobileListing _skuFromJson(
    Map<String, dynamic> json,
    Map<int, Map<String, dynamic>> priceMap,
    Map<int, String> brandLogoMap,
  ) {
    final skuId          = (json['skuId']            as num?)?.toInt() ?? 0;
    final brandId        = (json['brandId']          as num?)?.toInt() ?? 0;
    final brand          = (json['brandName']         as String? ?? '').trim();
    final model          = (json['modelName']         as String? ?? '').trim();
    final variation      = (json['variationName']     as String? ?? '').trim();
    final variationType  = (json['variationTypeName'] as String? ?? '').trim();
    final category       = (json['categoryGroupName'] as String? ?? 'General').trim();
    final subCat         = (json['categoryName']      as String? ?? '').trim();
    final subSubCat      = (json['subCategoryName']   as String? ?? '').trim();
    final skuCode        = (json['sku']               as String? ?? '').trim();
    final unitType       = (json['unitType']          as String? ?? '').trim();
    final unitName       = (json['unitName']          as String? ?? '').trim();
    final remark         = (json['remark']            as String? ?? '').trim();

    // Brand logo URL from brandLogoMap
    final brandLogoUrl = brandLogoMap[brandId] ?? '';

    // Prices
    final price      = priceMap[skuId];
    final rlp        = (price?['rlp']       as num?)?.toDouble() ?? 0;
    final dlp        = (price?['dlp']       as num?)?.toDouble() ?? 0;
    final sStockist  = (price?['sStockist'] as num?)?.toDouble() ?? 0;

    final title = [brand, model, if (variation.isNotEmpty) variation]
        .where((p) => p.isNotEmpty)
        .join(' – ');

    final specs = <String, String>{
      'info:Brand':          brand,
      'info:Model':          model,
      if (subCat.isNotEmpty)    'info:Category':     subCat,
      if (subSubCat.isNotEmpty) 'info:Sub-Category': subSubCat,
      if (skuCode.isNotEmpty)   'info:SKU Code':     skuCode,
      if (rlp > 0)       'price:MRP (RLP)':          '₹${rlp.toStringAsFixed(2)}',
      if (dlp > 0)       'price:Dealer Price (DLP)': '₹${dlp.toStringAsFixed(2)}',
      if (sStockist > 0) 'price:Stockist Price':     '₹${sStockist.toStringAsFixed(2)}',
      if (variation.isNotEmpty)     'spec:Variation':      variation,
      if (variationType.isNotEmpty) 'spec:Variation Type': variationType,
      if (unitName.isNotEmpty)      'spec:Unit':           unitName,
      if (unitType.isNotEmpty)      'spec:Unit Type':      unitType,
      if (remark.isNotEmpty)        'spec:Remark':         remark,
    };

    return MobileListing(
      id: skuId.toString(),
      brand: brand.isNotEmpty ? brand : 'Unknown',
      model: model.isNotEmpty ? model : title,
      category: category,
      price: rlp > 0 ? rlp : dlp,
      condition: ListingCondition.newItem,
      location: '',
      imageUrls: const [],
      specifications: specs,
      description: [
        if (subCat.isNotEmpty)    subCat,
        if (variation.isNotEmpty) variation,
        if (skuCode.isNotEmpty)   'SKU: $skuCode',
      ].join(' · '),
      sellerId: '',
      sellerName: brand,
      sellerAvatarUrl: brandLogoUrl,   // brand logo used as the product image
      sellerRating: 0,
      createdAt: _parseDate(json['created_at']),
      isApproved: true,
    );
  }

  // ── Helpers ────────────────────────────────────────────────────────────────

  DateTime _parseDate(dynamic value) {
    if (value is String) return DateTime.tryParse(value) ?? DateTime.now();
    return DateTime.now();
  }

  Future<String?> _token() async => _tokenStorageService.readToken();

  Map<String, String> _authHeaders(String? token) => {
        'Content-Type': 'application/json',
        if (token != null && token.isNotEmpty) 'Authorization': 'Bearer $token',
      };

  String? _responseMessage(String body) {
    try {
      final payload = jsonDecode(body);
      if (payload is Map<String, dynamic>) {
        final msg = payload['error'] as String?;
        if (msg != null && msg.trim().isNotEmpty) return msg;
      }
    } catch (_) {}
    return null;
  }

  // ── Wishlist (wired up when API is ready) ──────────────────────────────────

  Future<void> addToWishlist(String listingId) async {
    final token = await _token();
    await http.post(
      Uri.parse('$kApiBaseUrl/wishlist'),
      headers: _authHeaders(token),
      body: jsonEncode({'listingId': listingId}),
    );
  }

  Future<void> removeFromWishlist(String listingId) async {
    final token = await _token();
    await http.delete(
      Uri.parse('$kApiBaseUrl/wishlist/$listingId'),
      headers: _authHeaders(token),
    );
  }

  // ── Write operations (stubs — wire to API when endpoints are ready) ─────────

  Future<void> createListing(MobileListing listing) async {
    // TODO: wire to POST /api/sku or equivalent when available
  }

  Future<void> updateListing(MobileListing listing) async {
    // TODO: wire to PUT /api/sku/:id when available
  }

  Future<void> deleteListing(String listingId) async {
    // TODO: wire to DELETE /api/sku/:id when available
  }

  Future<void> addReview(Review review) async {
    // TODO: wire to POST /api/review when available
  }
}
