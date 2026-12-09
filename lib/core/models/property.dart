import 'package:flutter/material.dart';

import '../utils/formatters.dart';
import 'agent.dart';

enum TransactionType {
  venda('Venda', 'Comprar'),
  arrendamento('Arrendamento', 'Arrendar');

  const TransactionType(this.label, this.actionLabel);

  final String label;
  final String actionLabel;
}

enum PropertyType {
  apartamento('Apartamento'),
  moradia('Moradia'),
  duplex('Duplex'),
  escritorio('Escritório'),
  loja('Loja'),
  terreno('Terreno'),
  vivenda('Vivenda'),
  flat('Flat'),
  penthouse('Penthouse'),
  armazem('Armazém'),
  restaurante('Restaurante');

  const PropertyType(this.label);

  final String label;

  static PropertyType? fromName(String? name) {
    if (name == null || name.isEmpty) return null;
    for (final type in PropertyType.values) {
      if (type.name == name) return type;
    }
    return null;
  }
}

class Property {
  const Property({
    required this.id,
    required this.title,
    required this.description,
    required this.type,
    required this.transaction,
    required this.price,
    required this.location,
    required this.address,
    required this.bedrooms,
    required this.bathrooms,
    required this.parking,
    required this.areaM2,
    required this.amenities,
    required this.images,
    required this.agent,
    required this.lat,
    required this.lng,
    this.priceUnit,
    this.featured = false,
    this.createdAt = 'Recentemente',
    this.views = 0,
  });

  final String id;
  final String title;
  final String description;
  final PropertyType type;
  final TransactionType transaction;

  /// Price in meticais.
  final int price;

  /// Period for rentals, e.g. `mês`. Null means a one-off sale price.
  final String? priceUnit;
  final String location;
  final String address;
  final int bedrooms;
  final int bathrooms;
  final int parking;
  final int areaM2;
  final List<String> amenities;
  final List<String> images;
  final Agent agent;
  final double lat;
  final double lng;
  final bool featured;
  final String createdAt;
  final int views;

  String get coverImage => images.first;

  String get transactionLabel =>
      transaction == TransactionType.venda ? 'Para Venda' : 'Para Arrendamento';

  String get priceLabel => formatPrice(price, unit: priceUnit);

  String get shortPrice => formatCompactPrice(price);

  String get locationShort => location.split(',').first.trim();

  String get mapsLink =>
      'https://www.google.com/maps/search/?api=1&query=$lat,$lng';

  IconData get typeIcon => propertyTypeIcon(type);
}

IconData propertyTypeIcon(PropertyType type) {
  switch (type) {
    case PropertyType.apartamento:
      return Icons.apartment_outlined;
    case PropertyType.moradia:
      return Icons.house_outlined;
    case PropertyType.duplex:
      return Icons.holiday_village_outlined;
    case PropertyType.escritorio:
      return Icons.business_center_outlined;
    case PropertyType.loja:
      return Icons.storefront_outlined;
    case PropertyType.terreno:
      return Icons.landscape_outlined;
    case PropertyType.vivenda:
      return Icons.home_work_outlined;
    case PropertyType.flat:
      return Icons.domain_outlined;
    case PropertyType.penthouse:
      return Icons.location_city_outlined;
    case PropertyType.armazem:
      return Icons.warehouse_outlined;
    case PropertyType.restaurante:
      return Icons.restaurant_outlined;
  }
}
