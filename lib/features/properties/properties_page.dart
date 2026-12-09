import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/models/property.dart';
import '../../core/state/filters_provider.dart';
import '../../core/theme/app_colors.dart';
import '../../core/utils/formatters.dart';
import '../../core/utils/responsive.dart';
import '../../core/widgets/app_select.dart';
import '../../core/widgets/property_grid.dart';
import 'widgets/filters_panel.dart';

class PropertiesPage extends ConsumerStatefulWidget {
  const PropertiesPage({super.key});

  @override
  ConsumerState<PropertiesPage> createState() => _PropertiesPageState();
}

class _PropertiesPageState extends ConsumerState<PropertiesPage> {
  final TextEditingController _searchController = TextEditingController();
  bool _initialized = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_initialized) {
      _searchController.text = ref.read(filterProvider).query;
      _initialized = true;
    }
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _clearAll() {
    _searchController.clear();
    ref.read(filterProvider.notifier).clear();
  }

  void _openFilters() {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.surface,
      showDragHandle: true,
      builder: (sheetContext) {
        return DraggableScrollableSheet(
          expand: false,
          initialChildSize: 0.86,
          maxChildSize: 0.96,
          builder: (context, controller) {
            return SingleChildScrollView(
              controller: controller,
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
              child: FiltersPanel(
                showApply: true,
                onDone: () => Navigator.of(sheetContext).pop(),
              ),
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final isMobile = context.isMobile;
    final filter = ref.watch(filterProvider);
    final results = ref.watch(filteredPropertiesProvider);
    final notifier = ref.read(filterProvider.notifier);

    final activeCount = [
      filter.transaction != null,
      filter.type != null,
      filter.location != null,
      filter.maxPrice != null,
      filter.minBedrooms != null,
      filter.amenities.isNotEmpty,
      filter.query.trim().isNotEmpty,
    ].where((active) => active).length;

    return Column(
      children: [
        _Banner(isMobile: isMobile),
        Container(
          padding: EdgeInsets.symmetric(
            vertical: 30,
            horizontal: isMobile ? 20 : 32,
          ),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 1280),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _Toolbar(
                    isMobile: isMobile,
                    controller: _searchController,
                    filter: filter,
                    activeCount: activeCount,
                    onSearch: notifier.setQuery,
                    onSort: (value) => notifier.setSort(
                      SortOption.values.byName(value),
                    ),
                    onOpenFilters: _openFilters,
                  ),
                  if (filter.hasActiveFilters) ...[
                    const SizedBox(height: 18),
                    _ActiveFilters(
                      filter: filter,
                      onClearQuery: () {
                        _searchController.clear();
                        notifier.setQuery('');
                      },
                      onClearAll: _clearAll,
                      notifier: notifier,
                    ),
                  ],
                  const SizedBox(height: 26),
                  if (isMobile)
                    _Results(results: results, onClear: _clearAll)
                  else
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        SizedBox(
                          width: 286,
                          child: Container(
                            padding: const EdgeInsets.fromLTRB(22, 18, 22, 8),
                            decoration: BoxDecoration(
                              color: AppColors.surface,
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(color: AppColors.line),
                            ),
                            child: const FiltersPanel(),
                          ),
                        ),
                        const SizedBox(width: 26),
                        Expanded(
                          child: _Results(
                            results: results,
                            onClear: _clearAll,
                          ),
                        ),
                      ],
                    ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _Banner extends StatelessWidget {
  const _Banner({required this.isMobile});

  final bool isMobile;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      color: AppColors.ink,
      padding: EdgeInsets.symmetric(
        vertical: isMobile ? 38 : 58,
        horizontal: isMobile ? 20 : 32,
      ),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1280),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'PORTFÓLIO',
                style: TextStyle(
                  color: AppColors.primary,
                  fontSize: 11.5,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 2.6,
                ),
              ),
              const SizedBox(height: 12),
              Text(
                'Propriedades',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: isMobile ? 34 : 46,
                  fontWeight: FontWeight.w700,
                  height: 1.1,
                ),
              ),
              const SizedBox(height: 10),
              ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 620),
                child: Text(
                  'Explore apartamentos, moradias e espaços comerciais para '
                  'compra e arrendamento em Maputo e arredores.',
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.72),
                    fontSize: 14.5,
                    height: 1.6,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Toolbar extends StatelessWidget {
  const _Toolbar({
    required this.isMobile,
    required this.controller,
    required this.filter,
    required this.activeCount,
    required this.onSearch,
    required this.onSort,
    required this.onOpenFilters,
  });

  final bool isMobile;
  final TextEditingController controller;
  final PropertyFilter filter;
  final int activeCount;
  final ValueChanged<String> onSearch;
  final ValueChanged<String> onSort;
  final VoidCallback onOpenFilters;

  @override
  Widget build(BuildContext context) {
    final searchField = TextField(
      controller: controller,
      onChanged: onSearch,
      textInputAction: TextInputAction.search,
      decoration: const InputDecoration(
        hintText: 'Pesquisar por título, tipo ou localização...',
        prefixIcon: Icon(Icons.search_rounded, color: AppColors.muted),
      ),
    );

    final sortSelect = AppSelect(
      value: filter.sort.name,
      hint: 'Ordenar',
      icon: Icons.sort_rounded,
      options: [
        for (final option in SortOption.values)
          AppSelectOption(option.name, option.label),
      ],
      onChanged: onSort,
    );

    if (isMobile) {
      return Column(
        children: [
          searchField,
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: SizedBox(
                  height: 54,
                  child: OutlinedButton.icon(
                    onPressed: onOpenFilters,
                    icon: const Icon(Icons.tune_rounded, size: 19),
                    label: Text(
                      activeCount > 0 ? 'Filtros ($activeCount)' : 'Filtros',
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              SizedBox(width: 180, child: sortSelect),
            ],
          ),
        ],
      );
    }

    return Row(
      children: [
        Expanded(child: searchField),
        const SizedBox(width: 14),
        SizedBox(width: 260, child: sortSelect),
      ],
    );
  }
}

class _Results extends StatelessWidget {
  const _Results({required this.results, required this.onClear});

  final List<Property> results;
  final VoidCallback onClear;

  @override
  Widget build(BuildContext context) {
    if (results.isEmpty) {
      return Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(vertical: 64, horizontal: 24),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.line),
        ),
        child: Column(
          children: [
            Container(
              width: 56,
              height: 56,
              decoration: const BoxDecoration(
                color: AppColors.primarySoft,
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.search_off_rounded,
                color: AppColors.primaryDark,
              ),
            ),
            const SizedBox(height: 18),
            const Text(
              'Nenhum imóvel corresponde aos filtros',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: AppColors.ink,
                fontSize: 17,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'Experimente ajustar a localização, o preço ou remover '
              'algumas comodidades.',
              textAlign: TextAlign.center,
              style: TextStyle(color: AppColors.muted, fontSize: 13.5),
            ),
            const SizedBox(height: 20),
            FilledButton(
              onPressed: onClear,
              child: const Text('Limpar filtros'),
            ),
          ],
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Text(
              results.length == 1
                  ? '1 imóvel encontrado'
                  : '${results.length} imóveis encontrados',
              style: const TextStyle(
                color: AppColors.inkSoft,
                fontSize: 13.5,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        PropertyGrid(properties: results),
      ],
    );
  }
}

class _ActiveFilters extends StatelessWidget {
  const _ActiveFilters({
    required this.filter,
    required this.notifier,
    required this.onClearQuery,
    required this.onClearAll,
  });

  final PropertyFilter filter;
  final FilterNotifier notifier;
  final VoidCallback onClearQuery;
  final VoidCallback onClearAll;

  @override
  Widget build(BuildContext context) {
    final chips = <Widget>[];

    if (filter.transaction != null) {
      chips.add(_chip(
        'Negócio: ${filter.transaction!.label}',
        () => notifier.setTransaction(null),
      ));
    }
    if (filter.type != null) {
      chips.add(_chip(
        'Tipo: ${filter.type!.label}',
        () => notifier.setType(null),
      ));
    }
    if (filter.location != null) {
      chips.add(_chip(
        filter.location!,
        () => notifier.setLocation(null),
      ));
    }
    if (filter.maxPrice != null) {
      chips.add(_chip(
        'Até ${formatMeticais(filter.maxPrice!)}',
        () => notifier.setMaxPrice(null),
      ));
    }
    if (filter.minBedrooms != null) {
      chips.add(_chip(
        '${filter.minBedrooms}+ quartos',
        () => notifier.setMinBedrooms(null),
      ));
    }
    for (final amenity in filter.amenities) {
      chips.add(_chip(amenity, () => notifier.toggleAmenity(amenity)));
    }
    if (filter.query.trim().isNotEmpty) {
      chips.add(_chip('Pesquisa: "${filter.query}"', onClearQuery));
    }

    if (chips.isEmpty) return const SizedBox.shrink();

    return Wrap(
      spacing: 8,
      runSpacing: 8,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        ...chips,
        TextButton(
          onPressed: onClearAll,
          child: const Text('Limpar tudo'),
        ),
      ],
    );
  }

  Widget _chip(String label, VoidCallback onDeleted) {
    return InputChip(
      label: Text(label),
      onDeleted: onDeleted,
      deleteIcon: const Icon(Icons.close_rounded, size: 15),
      deleteIconColor: AppColors.primaryDark,
      backgroundColor: AppColors.primarySoft,
      side: BorderSide.none,
      labelStyle: const TextStyle(
        color: AppColors.primaryDark,
        fontWeight: FontWeight.w700,
        fontSize: 12,
      ),
      visualDensity: VisualDensity.compact,
    );
  }
}
