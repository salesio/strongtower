import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/demo_properties.dart';
import '../models/property.dart';
import 'favorites_provider.dart';

enum SortOption {
  relevance('Relevância'),
  priceAsc('Preço: menor primeiro'),
  priceDesc('Preço: maior primeiro'),
  areaDesc('Área: maior primeiro'),
  popular('Mais procurados');

  const SortOption(this.label);

  final String label;
}

class PropertyFilter {
  const PropertyFilter({
    this.transaction,
    this.type,
    this.location,
    this.maxPrice,
    this.minBedrooms,
    this.query = '',
    this.sort = SortOption.relevance,
    this.amenities = const <String>{},
  });

  final TransactionType? transaction;
  final PropertyType? type;
  final String? location;
  final double? maxPrice;
  final int? minBedrooms;
  final String query;
  final SortOption sort;
  final Set<String> amenities;

  bool get hasActiveFilters =>
      transaction != null ||
      type != null ||
      location != null ||
      maxPrice != null ||
      minBedrooms != null ||
      query.trim().isNotEmpty ||
      amenities.isNotEmpty;

  PropertyFilter copyWith({
    TransactionType? transaction,
    bool clearTransaction = false,
    PropertyType? type,
    bool clearType = false,
    String? location,
    bool clearLocation = false,
    double? maxPrice,
    bool clearMaxPrice = false,
    int? minBedrooms,
    bool clearMinBedrooms = false,
    String? query,
    SortOption? sort,
    Set<String>? amenities,
  }) {
    return PropertyFilter(
      transaction:
          clearTransaction ? null : (transaction ?? this.transaction),
      type: clearType ? null : (type ?? this.type),
      location: clearLocation ? null : (location ?? this.location),
      maxPrice: clearMaxPrice ? null : (maxPrice ?? this.maxPrice),
      minBedrooms:
          clearMinBedrooms ? null : (minBedrooms ?? this.minBedrooms),
      query: query ?? this.query,
      sort: sort ?? this.sort,
      amenities: amenities ?? this.amenities,
    );
  }

  bool matches(Property property) {
    if (transaction != null && property.transaction != transaction) {
      return false;
    }
    if (type != null && property.type != type) return false;
    if (location != null && property.location != location) return false;
    if (maxPrice != null && property.price > maxPrice!) return false;
    if (minBedrooms != null && property.bedrooms < minBedrooms!) return false;

    final term = query.trim().toLowerCase();
    if (term.isNotEmpty) {
      final haystack =
          '${property.title} ${property.location} ${property.description} '
                  '${property.type.label}'
              .toLowerCase();
      if (!haystack.contains(term)) return false;
    }

    if (amenities.isNotEmpty &&
        !amenities.every(property.amenities.contains)) {
      return false;
    }

    return true;
  }
}

final filterProvider =
    NotifierProvider<FilterNotifier, PropertyFilter>(FilterNotifier.new);

class FilterNotifier extends Notifier<PropertyFilter> {
  @override
  PropertyFilter build() => const PropertyFilter();

  void setTransaction(TransactionType? value) {
    state = value == null
        ? state.copyWith(clearTransaction: true)
        : state.copyWith(transaction: value);
  }

  void setType(PropertyType? value) {
    state = value == null
        ? state.copyWith(clearType: true)
        : state.copyWith(type: value);
  }

  void setLocation(String? value) {
    state = value == null
        ? state.copyWith(clearLocation: true)
        : state.copyWith(location: value);
  }

  void setMaxPrice(double? value) {
    state = value == null
        ? state.copyWith(clearMaxPrice: true)
        : state.copyWith(maxPrice: value);
  }

  void setMinBedrooms(int? value) {
    state = value == null
        ? state.copyWith(clearMinBedrooms: true)
        : state.copyWith(minBedrooms: value);
  }

  void setQuery(String value) => state = state.copyWith(query: value);

  void setSort(SortOption value) => state = state.copyWith(sort: value);

  void toggleAmenity(String amenity) {
    final next = <String>{...state.amenities};
    if (!next.add(amenity)) next.remove(amenity);
    state = state.copyWith(amenities: next);
  }

  void clear() => state = const PropertyFilter();

  /// Applies the home-page quick search and resets the remaining filters.
  void applyQuickSearch({
    TransactionType? transaction,
    PropertyType? type,
    String? location,
  }) {
    state = PropertyFilter(
      transaction: transaction,
      type: type,
      location: location,
      sort: SortOption.relevance,
    );
  }
}

final allPropertiesProvider =
    Provider<List<Property>>((ref) => demoProperties);

final propertyByIdProvider = Provider.family<Property?, String>((ref, id) {
  final matches = ref.watch(allPropertiesProvider).where((p) => p.id == id);
  return matches.isEmpty ? null : matches.first;
});

final featuredPropertiesProvider = Provider<List<Property>>((ref) {
  return ref
      .watch(allPropertiesProvider)
      .where((property) => property.featured)
      .toList();
});

final filteredPropertiesProvider = Provider<List<Property>>((ref) {
  final filter = ref.watch(filterProvider);
  final list = ref
      .watch(allPropertiesProvider)
      .where(filter.matches)
      .toList();

  switch (filter.sort) {
    case SortOption.relevance:
      list.sort((a, b) {
        final featured = ((b.featured ? 1 : 0) - (a.featured ? 1 : 0));
        if (featured != 0) return featured;
        return b.views.compareTo(a.views);
      });
      break;
    case SortOption.priceAsc:
      list.sort((a, b) => a.price.compareTo(b.price));
      break;
    case SortOption.priceDesc:
      list.sort((a, b) => b.price.compareTo(a.price));
      break;
    case SortOption.areaDesc:
      list.sort((a, b) => b.areaM2.compareTo(a.areaM2));
      break;
    case SortOption.popular:
      list.sort((a, b) => b.views.compareTo(a.views));
      break;
  }

  return list;
});

final favoritePropertiesProvider = Provider<List<Property>>((ref) {
  final ids = ref.watch(favoritesProvider);
  return ref
      .watch(allPropertiesProvider)
      .where((property) => ids.contains(property.id))
      .toList();
});
