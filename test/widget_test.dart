import 'package:flutter_test/flutter_test.dart';
import 'package:strongtower/core/data/demo_properties.dart';
import 'package:strongtower/core/models/property.dart';
import 'package:strongtower/core/state/filters_provider.dart';
import 'package:strongtower/core/utils/formatters.dart';

void main() {
  test('formats meticais with Portuguese thousands separators', () {
    expect(formatMeticais(22000), '22.000 MT');
    expect(formatMeticais(18500000), '18.500.000 MT');
  });

  test('formats rental prices with a period', () {
    expect(formatPrice(22000, unit: 'mês'), '22.000 MT / mês');
    expect(formatPrice(18500000), '18.500.000 MT');
  });

  test('filter matches transaction and type', () {
    final rental = demoProperties.first;
    const filter = PropertyFilter(
      transaction: TransactionType.arrendamento,
      type: PropertyType.apartamento,
    );
    expect(filter.matches(rental), isTrue);
  });

  test('max price excludes more expensive properties', () {
    const filter = PropertyFilter(maxPrice: 100000);
    final results = demoProperties.where(filter.matches);
    expect(results, isNotEmpty);
    expect(results.every((property) => property.price <= 100000), isTrue);
  });

  test('search term is matched against the listing text', () {
    const filter = PropertyFilter(query: 'laulane');
    final results = demoProperties.where(filter.matches).toList();
    expect(results, isNotEmpty);
    expect(results.first.location.toLowerCase(), contains('laulane'));
  });
}
