import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/state/favorites_provider.dart';
import '../../core/state/filters_provider.dart';
import '../../core/theme/app_colors.dart';
import '../../core/utils/responsive.dart';
import '../../core/widgets/page_banner.dart';
import '../../core/widgets/property_grid.dart';

class FavoritesPage extends ConsumerWidget {
  const FavoritesPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final favorites = ref.watch(favoritePropertiesProvider);
    final isMobile = context.isMobile;

    return Column(
      children: [
        const PageBanner(
          eyebrow: 'A sua seleção',
          title: 'Imóveis favoritos',
          subtitle:
              'Guarde os imóveis que despertaram o seu interesse e volte a '
              'compará-los quando quiser.',
        ),
        Container(
          padding: EdgeInsets.symmetric(
            horizontal: isMobile ? 20 : 32,
            vertical: 40,
          ),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 1280),
              child: favorites.isEmpty
                  ? _EmptyFavorites(isMobile: isMobile)
                  : Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Text(
                              favorites.length == 1
                                  ? '1 imóvel guardado'
                                  : '${favorites.length} imóveis guardados',
                              style: const TextStyle(
                                color: AppColors.ink,
                                fontSize: 16,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            const Spacer(),
                            TextButton.icon(
                              onPressed: () =>
                                  ref.read(favoritesProvider.notifier).clear(),
                              icon: const Icon(
                                Icons.delete_outline_rounded,
                                size: 17,
                              ),
                              label: const Text('Limpar favoritos'),
                            ),
                          ],
                        ),
                        const SizedBox(height: 20),
                        PropertyGrid(properties: favorites),
                      ],
                    ),
            ),
          ),
        ),
      ],
    );
  }
}

class _EmptyFavorites extends StatelessWidget {
  const _EmptyFavorites({required this.isMobile});

  final bool isMobile;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 72, horizontal: 24),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.line),
      ),
      child: Column(
        children: [
          Container(
            width: 64,
            height: 64,
            decoration: const BoxDecoration(
              color: AppColors.primarySoft,
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.favorite_border_rounded,
              color: AppColors.primaryDark,
              size: 28,
            ),
          ),
          const SizedBox(height: 20),
          const Text(
            'Ainda não guardou nenhum imóvel',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: AppColors.ink,
              fontSize: 19,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'Toque no coração de um imóvel para o guardar aqui.',
            textAlign: TextAlign.center,
            style: TextStyle(color: AppColors.muted, fontSize: 13.5),
          ),
          const SizedBox(height: 22),
          FilledButton.icon(
            onPressed: () => context.go('/propriedades'),
            icon: const Icon(Icons.apartment_outlined, size: 18),
            label: const Text('Explorar propriedades'),
          ),
        ],
      ),
    );
  }
}
