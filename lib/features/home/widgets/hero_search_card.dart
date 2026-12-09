import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/models/property.dart';
import '../../../core/state/filters_provider.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/responsive.dart';
import '../../../core/widgets/app_select.dart';

class HeroSearchCard extends ConsumerStatefulWidget {
  const HeroSearchCard({super.key});

  @override
  ConsumerState<HeroSearchCard> createState() => _HeroSearchCardState();
}

class _HeroSearchCardState extends ConsumerState<HeroSearchCard> {
  TransactionType _transaction = TransactionType.venda;
  PropertyType? _type;
  String? _location;

  void _search() {
    ref.read(filterProvider.notifier).applyQuickSearch(
          transaction: _transaction,
          type: _type,
          location: _location,
        );
    context.go('/propriedades');
  }

  @override
  Widget build(BuildContext context) {
    final isMobile = context.isMobile;
    final locations = ref
        .watch(allPropertiesProvider)
        .map((property) => property.location)
        .toSet()
        .toList()
      ..sort();

    final typeOptions = <AppSelectOption>[
      const AppSelectOption('', 'Todos os tipos'),
      for (final type in PropertyType.values)
        AppSelectOption(type.name, type.label),
    ];

    final locationOptions = <AppSelectOption>[
      const AppSelectOption('', 'Todas as localizações'),
      for (final location in locations)
        AppSelectOption(location, location),
    ];

    final fields = [
      _Field(
        label: 'Negócio',
        child: _TransactionToggle(
          value: _transaction,
          onChanged: (value) => setState(() => _transaction = value),
        ),
      ),
      _Field(
        label: 'Tipo de imóvel',
        child: AppSelect(
          value: _type?.name ?? '',
          options: typeOptions,
          icon: Icons.home_work_outlined,
          onChanged: (value) =>
              setState(() => _type = PropertyType.fromName(value)),
        ),
      ),
      _Field(
        label: 'Localização',
        child: AppSelect(
          value: _location ?? '',
          options: locationOptions,
          icon: Icons.location_on_outlined,
          onChanged: (value) => setState(
            () => _location = value.isEmpty ? null : value,
          ),
        ),
      ),
    ];

    final button = SizedBox(
      height: 54,
      child: FilledButton.icon(
        onPressed: _search,
        icon: const Icon(Icons.search_rounded, size: 20),
        label: const Text('Procurar imóveis'),
      ),
    );

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.16),
            blurRadius: 40,
            offset: const Offset(0, 18),
          ),
        ],
      ),
      child: isMobile
          ? Column(
              children: [
                for (final field in fields) ...[
                  field,
                  const SizedBox(height: 14),
                ],
                SizedBox(width: double.infinity, child: button),
              ],
            )
          : Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Expanded(flex: 3, child: fields[0]),
                const SizedBox(width: 12),
                Expanded(flex: 3, child: fields[1]),
                const SizedBox(width: 12),
                Expanded(flex: 4, child: fields[2]),
                const SizedBox(width: 12),
                button,
              ],
            ),
    );
  }
}

class _Field extends StatelessWidget {
  const _Field({required this.label, required this.child});

  final String label;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            color: AppColors.ink,
            fontSize: 11.5,
            fontWeight: FontWeight.w800,
            letterSpacing: 0.6,
          ),
        ),
        const SizedBox(height: 7),
        child,
      ],
    );
  }
}

class _TransactionToggle extends StatelessWidget {
  const _TransactionToggle({required this.value, required this.onChanged});

  final TransactionType value;
  final ValueChanged<TransactionType> onChanged;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 54,
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: AppColors.canvas,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.line),
      ),
      child: Row(
        children: [
          for (final type in TransactionType.values)
            Expanded(
              child: GestureDetector(
                onTap: () => onChanged(type),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 180),
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: value == type ? AppColors.ink : Colors.transparent,
                    borderRadius: BorderRadius.circular(9),
                  ),
                  child: Text(
                    type.actionLabel,
                    style: TextStyle(
                      color: value == type
                          ? Colors.white
                          : AppColors.inkSoft,
                      fontWeight: FontWeight.w700,
                      fontSize: 13.5,
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
