import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/providers.dart';
import '../data/mock_marketplace_repository.dart';
import '../models/marketplace_models.dart';

final marketplaceRepositoryProvider = Provider<MockMarketplaceRepository>((ref) {
  return MockMarketplaceRepository(ref.read(tokenStorageServiceProvider));
});

class MarketplaceState {
  const MarketplaceState({
    required this.listings,
    required this.reviews,
    required this.categories,
    required this.wishlistIds,
    required this.filters,
    required this.isBusy,
    this.errorMessage,
  });

  const MarketplaceState.empty()
      : listings = const [],
        reviews = const [],
        categories = const [],
        wishlistIds = const <String>{},
        filters = const MarketplaceFilters.empty(),
        isBusy = false,
        errorMessage = null;

  final List<MobileListing> listings;
  final List<Review> reviews;
  final List<MarketplaceCategory> categories;
  final Set<String> wishlistIds;
  final MarketplaceFilters filters;
  final bool isBusy;
  final String? errorMessage;

  List<MobileListing> get filteredListings => listings.where(filters.matches).toList();

  List<MobileListing> get wishlistListings => listings.where((listing) => wishlistIds.contains(listing.id)).toList();

  MarketplaceState copyWith({
    List<MobileListing>? listings,
    List<Review>? reviews,
    List<MarketplaceCategory>? categories,
    Set<String>? wishlistIds,
    MarketplaceFilters? filters,
    bool? isBusy,
    String? errorMessage,
  }) {
    return MarketplaceState(
      listings: listings ?? this.listings,
      reviews: reviews ?? this.reviews,
      categories: categories ?? this.categories,
      wishlistIds: wishlistIds ?? this.wishlistIds,
      filters: filters ?? this.filters,
      isBusy: isBusy ?? this.isBusy,
      errorMessage: errorMessage,
    );
  }

  MobileListing? listingById(String id) {
    try {
      return listings.firstWhere((listing) => listing.id == id);
    } catch (_) {
      return null;
    }
  }

  List<Review> reviewsForListing(String listingId) => reviews.where((review) => review.listingId == listingId).toList();
}

final marketplaceControllerProvider = NotifierProvider<MarketplaceController, MarketplaceState>(MarketplaceController.new);

class MarketplaceController extends Notifier<MarketplaceState> {
  late final MockMarketplaceRepository _repository = ref.read(marketplaceRepositoryProvider);
  late final notificationService = ref.read(notificationServiceProvider);

  @override
  MarketplaceState build() {
    unawaited(_loadCategories());
    unawaited(_loadMarketplaceData());
    return const MarketplaceState.empty();
  }

  void updateFilters(MarketplaceFilters filters) {
    state = state.copyWith(filters: filters);
  }

  void clearFilters() {
    state = state.copyWith(filters: const MarketplaceFilters.empty());
  }

  void toggleWishlist(String listingId) {
    final nextWishlist = Set<String>.from(state.wishlistIds);
    if (!nextWishlist.add(listingId)) {
      nextWishlist.remove(listingId);
    }
    state = state.copyWith(wishlistIds: nextWishlist);
    unawaited(_syncWishlist(listingId, nextWishlist.contains(listingId)));
  }

  Future<void> addListing(MobileListing listing) async {
    state = state.copyWith(isBusy: true, errorMessage: null);
    try {
      await _repository.createListing(listing);
      await _loadMarketplaceData();
      await notificationService.showMessageNotification(
        title: 'Listing submitted',
        body: '${listing.title} is submitted for approval.',
        payload: listing.id,
      );
    } finally {
      state = state.copyWith(isBusy: false);
    }
  }

  void updateListing(MobileListing updatedListing) {
    unawaited(_updateListing(updatedListing));
  }

  void deleteListing(String listingId) {
    unawaited(_deleteListing(listingId));
  }

  Future<void> addReview(Review review) async {
    await _repository.addReview(review);
    await _loadMarketplaceData();
    await notificationService.showMessageNotification(
      title: 'New review',
      body: '${review.userName} rated a seller ${review.rating} stars.',
      payload: review.listingId,
    );
  }

  Future<void> _loadCategories() async {
    try {
      final categories = await _repository.loadCategories();
      state = state.copyWith(categories: categories);
    } catch (_) {
      // silently ignore — categories stay empty
    }
  }

  Future<void> _loadMarketplaceData() async {
    try {
      final data = await _repository.loadData();
      state = state.copyWith(
        listings: data.listings,
        reviews: data.reviews,
        // only overwrite categories if the full load also returns them
        categories: data.categories.isNotEmpty ? data.categories : state.categories,
        wishlistIds: data.wishlistIds,
        errorMessage: null,
      );
    } catch (_) {
      // Keep existing state if backend is temporarily unavailable.
    }
  }

  Future<void> _updateListing(MobileListing listing) async {
    try {
      await _repository.updateListing(listing);
      await _loadMarketplaceData();
    } catch (_) {}
  }

  Future<void> _deleteListing(String listingId) async {
    try {
      await _repository.deleteListing(listingId);
      await _loadMarketplaceData();
    } catch (_) {}
  }

  Future<void> _syncWishlist(String listingId, bool isAdded) async {
    try {
      if (isAdded) {
        await _repository.addToWishlist(listingId);
      } else {
        await _repository.removeFromWishlist(listingId);
      }
      await _loadMarketplaceData();
    } catch (_) {}
  }
}