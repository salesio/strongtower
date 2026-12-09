import 'package:flutter_riverpod/flutter_riverpod.dart';

final favoritesProvider =
    NotifierProvider<FavoritesNotifier, Set<String>>(FavoritesNotifier.new);

class FavoritesNotifier extends Notifier<Set<String>> {
  @override
  Set<String> build() => <String>{};

  void toggle(String propertyId) {
    final next = <String>{...state};
    if (!next.add(propertyId)) {
      next.remove(propertyId);
    }
    state = next;
  }

  bool contains(String propertyId) => state.contains(propertyId);

  void clear() => state = <String>{};
}
