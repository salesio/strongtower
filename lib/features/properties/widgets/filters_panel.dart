import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/models/property.dart';
import '../../../core/state/filters_provider.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/widgets/app_select.dart';

const List<double> _priceCaps = [
  50000,
  100000,
  250000,
  500000,
  1000000,
  5000000,
  10000000,
  20000000,
  35000000,
];

const List<String> _amenityOptions = [
  'Piscina',
  'Garagem',
  'Segurança 24 Horas',
  'Mobiliado',
  'Vista para o Mar',
  'Jardim',
  'Ar Condicionado',
  'Gerador',
];

class FiltersPanel extends ConsumerWidget {
  const FiltersPanel({super.key, this.onDone, this.showApply = false});

  final VoidCallback? onDone;
  final bool showApply;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final filter = ref.watch(filterProvider);
    final notifier = ref.read(filterProvider.notifier);
    final locations = ref
        .watch(allPropertiesProvider)
        .map((property) => property.location)
        .toSet()
        .toList()
      ..sort();
    final count = ref.watch(filteredPropertiesProvider).length;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const Text(
              'Filtros',
              style: TextStyle(
                color: AppColors.ink,
                fontSize: 18,
                fontWeight: FontWeight.w800,
              ),
            ),
            const Spacer(),
            TextButton(
              onPressed: filter.hasActiveFilters ? notifier.clear : null,
              child: const Text('Limpar tudo'),
            ),
          ],
        ),
        const SizedBox(height: 6),
        _FilterBlock(
          label: 'Negócio',
          child: Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              _ChoicePill(
                label: 'Todos',
                selected: filter.transaction == null,
                onTap: () => notifier.setTransaction(null),
              ),
              for (final transaction in TransactionType.values)
                _ChoicePill(
                  label: transaction.actionLabel,
                  selected: filter.transaction == transaction,
                  onTap: () => notifier.setTransaction(transaction),
                ),
            ],
          ),
        ),
        _FilterBlock(
          label: 'Tipo de imóvel',
          child: AppSelect(
            value: filter.type?.name ?? '',
            hint: 'Todos os tipos',
            options: [
              const AppSelectOption('', 'Todos os tipos'),
              for (final type in PropertyType.values)
                AppSelectOption(type.name, type.label),
            ],
            onChanged: (value) =>
                notifier.setType(PropertyType.fromName(value)),
          ),
        ),
        _FilterBlock(
          label: 'Localização',
          child: AppSelect(
            value: filter.location ?? '',
            hint: 'Todas as localizações',
            options: [
              const AppSelectOption('', 'Todas as localizações'),
              for (final location in locations)
                AppSelectOption(location, location),
            ],
            onChanged: (value) =>
                notifier.setLocation(value.isEmpty ? null : value),
          ),
        ),
        _FilterBlock(
          label: 'Preço máximo',
          child: AppSelect(
            value: filter.maxPrice?.toString() ?? '',
            hint: 'Qualquer preço',
            options: [
              const AppSelectOption('', 'Qualquer preço'),
              for (final cap in _priceCaps)
                AppSelectOption(
                  cap.toString(),
                  'Até ${formatMeticais(cap)}',
                ),
            ],
            onChanged: (value) => notifier.setMaxPrice(
              value.isEmpty ? null : double.tryParse(value),
            ),
          ),
        ),
        _FilterBlock(
          label: 'Quartos',
          child: Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final bedrooms in const [1, 2, 3, 4])
                _ChoicePill(
                  label: '$bedrooms+',
                  selected: filter.minBedrooms == bedrooms,
                  onTap: () => notifier.setMinBedrooms(
                    filter.minBedrooms == bedrooms ? null : bedrooms,
                  ),
                ),
            ],
          ),
        ),
        _FilterBlock(
          label: 'Comodidades',
          child: Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final amenity in _amenityOptions)
                _AmenityChip(
                  label: amenity,
                  selected: filter.amenities.contains(amenity),
                  onTap: () => notifier.toggleAmenity(amenity),
                ),
            ],
          ),
        ),
        if (showApply) ...[
          const SizedBox(height: 8),
          SizedBox(
            width: double.infinity,
            child: FilledButton(
              onPressed: onDone,
              child: Text(
                count == 1 ? 'Ver 1 imóvel' : 'Ver $count imóveis',
              ),
            ),
          ),
        ],
      ],
    );
  }
}

class _FilterBlock extends StatelessWidget {
  const _FilterBlock({required this.label, required this.child});

  final String label;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 22),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label.toUpperCase(),
            style: const TextStyle(
              color: AppColors.muted,
              fontSize: 10.5,
              fontWeight: FontWeight.w800,
              letterSpacing: 1.2,
            ),
          ),
          const SizedBox(height: 10),
          child,
        ],
      ),
    );
  }
}

class _ChoicePill extends StatelessWidget {
  const _ChoicePill({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: selected ? AppColors.ink : AppColors.surface,
      borderRadius: BorderRadius.circular(10),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(10),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(10),
            border: Border.all(
              color: selected ? AppColors.ink : AppColors.line,
            ),
          ),
          child: Text(
            label,
            style: TextStyle(
              color: selected ? Colors.white : AppColors.inkSoft,
              fontWeight: FontWeight.w700,
              fontSize: 12.5,
            ),
          ),
        ),
      ),
    );
  }
}

class _AmenityChip extends StatelessWidget {
  const _AmenityChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: selected ? AppColors.primarySoft : AppColors.surface,
      borderRadius: BorderRadius.circular(10),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(10),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 9),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(10),
            border: Border.all(
              color: selected ? AppColors.primary : AppColors.line,
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (selected) ...[
                const Icon(
                  Icons.check_rounded,
                  size: 14,
                  color: AppColors.primaryDark,
                ),
                const SizedBox(width: 5),
              ],
              Text(
                label,
                style: TextStyle(
                  color:
                      selected ? AppColors.primaryDark : AppColors.inkSoft,
                  fontWeight: FontWeight.w700,
                  fontSize: 12,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
