import 'package:equatable/equatable.dart';

enum ListingCondition { newItem, used }

extension ListingConditionLabel on ListingCondition {
  String get label => switch (this) {
        ListingCondition.newItem => 'New',
        ListingCondition.used => 'Used',
      };
}

class MarketplaceFilters extends Equatable {
  const MarketplaceFilters({
    this.query = '',
    this.category = 'All',
    this.brand = 'All',
    this.condition = 'All',
    this.location = 'All',
    this.minPrice = 0,
    this.maxPrice = 200000,
  });

  final String query;
  final String category;
  final String brand;
  final String condition;
  final String location;
  final double minPrice;
  final double maxPrice;

  const MarketplaceFilters.empty()
      : this(query: '', brand: 'All', condition: 'All', location: 'All', minPrice: 0, maxPrice: 200000);

  MarketplaceFilters copyWith({
    String? query,
    String? category,
    String? brand,
    String? condition,
    String? location,
    double? minPrice,
    double? maxPrice,
  }) {
    return MarketplaceFilters(
      query: query ?? this.query,
      category: category ?? this.category,
      brand: brand ?? this.brand,
      condition: condition ?? this.condition,
      location: location ?? this.location,
      minPrice: minPrice ?? this.minPrice,
      maxPrice: maxPrice ?? this.maxPrice,
    );
  }

  bool matches(MobileListing listing) {
    final queryText = query.toLowerCase();
    final matchesQuery = queryText.isEmpty ||
        listing.brand.toLowerCase().contains(queryText) ||
        listing.model.toLowerCase().contains(queryText) ||
        listing.description.toLowerCase().contains(queryText);
    final matchesCategory = category == 'All' || listing.category == category;
    final matchesBrand = brand == 'All' || listing.brand == brand;
    final matchesCondition = condition == 'All' || listing.condition.label == condition;
    final matchesLocation = location == 'All' || listing.location == location;
    final matchesPrice = listing.price >= minPrice && listing.price <= maxPrice;
    return matchesQuery && matchesCategory && matchesBrand && matchesCondition && matchesLocation && matchesPrice;
  }

  @override
  List<Object?> get props => [query, category, brand, condition, location, minPrice, maxPrice];
}

class MarketplaceCategory extends Equatable {
  const MarketplaceCategory({
    required this.name,
    required this.count,
    this.iconUrl,
  });

  final String name;
  final int count;
  final String? iconUrl; // full URL to the category group icon

  @override
  List<Object?> get props => [name, count, iconUrl];
}

class MobileListing extends Equatable {
  const MobileListing({
    required this.id,
    required this.brand,
    required this.model,
    this.category = 'General',
    required this.price,
    required this.condition,
    required this.location,
    required this.imageUrls,
    required this.specifications,
    required this.description,
    required this.sellerId,
    required this.sellerName,
    required this.sellerAvatarUrl,
    required this.sellerRating,
    required this.createdAt,
    this.isApproved = true,
  });

  final String id;
  final String brand;
  final String model;
  final String category;
  final double price;
  final ListingCondition condition;
  final String location;
  final List<String> imageUrls;
  final Map<String, String> specifications;
  final String description;
  final String sellerId;
  final String sellerName;
  final String sellerAvatarUrl;
  final double sellerRating;
  final DateTime createdAt;
  final bool isApproved;

  String get title => '$brand $model';

  MobileListing copyWith({
    String? id,
    String? brand,
    String? model,
    String? category,
    double? price,
    ListingCondition? condition,
    String? location,
    List<String>? imageUrls,
    Map<String, String>? specifications,
    String? description,
    String? sellerId,
    String? sellerName,
    String? sellerAvatarUrl,
    double? sellerRating,
    DateTime? createdAt,
    bool? isApproved,
  }) {
    return MobileListing(
      id: id ?? this.id,
      brand: brand ?? this.brand,
      model: model ?? this.model,
      category: category ?? this.category,
      price: price ?? this.price,
      condition: condition ?? this.condition,
      location: location ?? this.location,
      imageUrls: imageUrls ?? this.imageUrls,
      specifications: specifications ?? this.specifications,
      description: description ?? this.description,
      sellerId: sellerId ?? this.sellerId,
      sellerName: sellerName ?? this.sellerName,
      sellerAvatarUrl: sellerAvatarUrl ?? this.sellerAvatarUrl,
      sellerRating: sellerRating ?? this.sellerRating,
      createdAt: createdAt ?? this.createdAt,
      isApproved: isApproved ?? this.isApproved,
    );
  }

  @override
  List<Object?> get props => [
        id,
        brand,
        model,
        category,
        price,
        condition,
        location,
        imageUrls,
        specifications,
        description,
        sellerId,
        sellerName,
        sellerAvatarUrl,
        sellerRating,
        createdAt,
        isApproved,
      ];
}

class Review extends Equatable {
  const Review({
    required this.id,
    required this.listingId,
    required this.sellerId,
    required this.userName,
    required this.rating,
    required this.comment,
    required this.createdAt,
  });

  final String id;
  final String listingId;
  final String sellerId;
  final String userName;
  final int rating;
  final String comment;
  final DateTime createdAt;

  @override
  List<Object?> get props => [id, listingId, sellerId, userName, rating, comment, createdAt];
}