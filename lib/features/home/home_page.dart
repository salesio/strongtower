import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/data/demo_properties.dart';
import '../../core/data/site_content.dart';
import '../../core/models/property.dart';
import '../../core/state/filters_provider.dart';
import '../../core/theme/app_colors.dart';
import '../../core/utils/responsive.dart';
import '../../core/widgets/agent_talk_card.dart';
import '../../core/widgets/app_network_image.dart';
import '../../core/widgets/property_grid.dart';
import '../../core/widgets/section_header.dart';
import 'widgets/hero_search_card.dart';

class HomePage extends ConsumerWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final properties = ref.watch(allPropertiesProvider);
    final featured = ref.watch(featuredPropertiesProvider);

    return Column(
      children: [
        const _Hero(),
        _StatsStrip(),
        _CategoriesSection(properties: properties),
        _FeaturedSection(featured: featured),
        _NeighborhoodsSection(),
        const _WhySection(),
        const _TestimonialsSection(),
        const _CtaSection(),
      ],
    );
  }
}

class _Hero extends StatelessWidget {
  const _Hero();

  @override
  Widget build(BuildContext context) {
    final isMobile = context.isMobile;

    return ConstrainedBox(
      constraints: BoxConstraints(minHeight: isMobile ? 500 : 620),
      child: Stack(
        children: [
          Positioned.fill(child: AppNetworkImage(url: heroImageUrl)),
          Positioned.fill(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.centerLeft,
                  end: Alignment.centerRight,
                  colors: [
                    AppColors.dark.withValues(alpha: 0.94),
                    AppColors.dark.withValues(alpha: 0.72),
                    AppColors.dark.withValues(alpha: 0.42),
                  ],
                ),
              ),
            ),
          ),
          Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 1280),
              child: Padding(
                padding: EdgeInsets.symmetric(
                  horizontal: isMobile ? 20 : 32,
                  vertical: isMobile ? 48 : 76,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const _HeroBadge(),
                    const SizedBox(height: 20),
                    ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 780),
                      child: Text(
                        'Encontre o local perfeito\npara viver com a sua família',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: isMobile ? 38 : 60,
                          fontWeight: FontWeight.w700,
                          height: 1.08,
                          letterSpacing: isMobile ? -0.6 : -1.4,
                        ),
                      ),
                    ),
                    const SizedBox(height: 18),
                    ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 620),
                      child: Text(
                        'Apartamentos, moradias e espaços comerciais selecionados '
                        'em Maputo e arredores. Acompanhamos cada passo, da primeira '
                        'visita à assinatura da escritura.',
                        style: TextStyle(
                          color: Colors.white.withValues(alpha: 0.82),
                          fontSize: isMobile ? 15 : 16.5,
                          height: 1.6,
                        ),
                      ),
                    ),
                    const SizedBox(height: 28),
                    const HeroSearchCard(),
                    const SizedBox(height: 16),
                    Align(
                      alignment: Alignment.centerLeft,
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 440),
                        child: const AgentTalkCard(agent: danielMabulo),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _HeroBadge extends StatelessWidget {
  const _HeroBadge();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(30),
        border: Border.all(color: Colors.white.withValues(alpha: 0.22)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 7,
            height: 7,
            decoration: const BoxDecoration(
              color: AppColors.primary,
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: 9),
          const Text(
            'Imobiliária de referência em Maputo',
            style: TextStyle(
              color: Colors.white,
              fontSize: 12.5,
              fontWeight: FontWeight.w700,
              letterSpacing: 0.3,
            ),
          ),
        ],
      ),
    );
  }
}

class _StatsStrip extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      color: AppColors.surface,
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 30),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1280),
          child: LayoutBuilder(
            builder: (context, constraints) {
              final columns = constraints.maxWidth >= 860 ? 4 : 2;
              const spacing = 24.0;
              final width =
                  (constraints.maxWidth - spacing * (columns - 1)) / columns;
              return Wrap(
                spacing: spacing,
                runSpacing: 26,
                children: [
                  for (final stat in siteStats)
                    SizedBox(
                      width: width,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            stat.value,
                            style: TextStyle(
                              color: AppColors.primaryDark,
                              fontSize: 34,
                              fontWeight: FontWeight.w700,
                              height: 1,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            stat.label,
                            style: const TextStyle(
                              color: AppColors.muted,
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}

class _CategoriesSection extends ConsumerWidget {
  const _CategoriesSection({required this.properties});

  final List<Property> properties;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final counts = <PropertyType, int>{
      for (final type in PropertyType.values)
        type: properties.where((property) => property.type == type).length,
    };

    return _Section(
      child: Column(
        children: [
          const SectionHeader(
            center: true,
            eyebrow: 'Explorar',
            title: 'Procure por tipo de imóvel',
            subtitle:
                'Desde apartamentos urbanos a moradias familiares e espaços '
                'comerciais — encontre o imóvel certo para o seu momento.',
          ),
          const SizedBox(height: 34),
          Wrap(
            spacing: 12,
            runSpacing: 12,
            alignment: WrapAlignment.center,
            children: [
              for (final type in PropertyType.values)
                _CategoryChip(
                  type: type,
                  count: counts[type] ?? 0,
                  onTap: () {
                    final notifier = ref.read(filterProvider.notifier);
                    notifier.clear();
                    notifier.setType(type);
                    context.go('/propriedades');
                  },
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class _CategoryChip extends StatelessWidget {
  const _CategoryChip({
    required this.type,
    required this.count,
    required this.onTap,
  });

  final PropertyType type;
  final int count;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final icon = propertyTypeIcon(type);

    return Material(
      color: AppColors.surface,
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 13),
          decoration: BoxDecoration(
            border: Border.all(color: AppColors.line),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 19, color: AppColors.primaryDark),
              const SizedBox(width: 10),
              Text(
                type.label,
                style: const TextStyle(
                  color: AppColors.ink,
                  fontWeight: FontWeight.w700,
                  fontSize: 13.5,
                ),
              ),
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                decoration: BoxDecoration(
                  color: AppColors.canvas,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  '$count',
                  style: const TextStyle(
                    color: AppColors.muted,
                    fontSize: 11,
                    fontWeight: FontWeight.w800,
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

class _FeaturedSection extends StatelessWidget {
  const _FeaturedSection({required this.featured});

  final List<Property> featured;

  @override
  Widget build(BuildContext context) {
    return _Section(
      background: AppColors.surface,
      child: Column(
        children: [
          SectionHeader(
            eyebrow: 'Seleção da equipa',
            title: 'Imóveis em destaque',
            subtitle:
                'Uma seleção de propriedades que combinam localização, '
                'qualidade e potencial de valorização.',
            trailing: TextButton.icon(
              onPressed: () => context.go('/propriedades'),
              icon: const Icon(Icons.arrow_forward_rounded, size: 17),
              iconAlignment: IconAlignment.end,
              label: const Text('Ver todas as propriedades'),
            ),
          ),
          const SizedBox(height: 34),
          PropertyGrid(properties: featured, maxItems: 6),
        ],
      ),
    );
  }
}

class _NeighborhoodsSection extends ConsumerWidget {
  const _NeighborhoodsSection();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return _Section(
      child: Column(
        children: [
          const SectionHeader(
            center: true,
            eyebrow: 'Localizações',
            title: 'Encontre o seu bairro ideal',
            subtitle:
                'Descubra os bairros mais procurados de Maputo, Matola e '
                'arredores e veja o que está disponível em cada zona.',
          ),
          const SizedBox(height: 34),
          LayoutBuilder(
            builder: (context, constraints) {
              final columns = constraints.maxWidth >= 1000
                  ? 3
                  : constraints.maxWidth >= 640
                  ? 2
                  : 1;
              const spacing = 20.0;
              final width =
                  (constraints.maxWidth - spacing * (columns - 1)) / columns;
              return Wrap(
                spacing: spacing,
                runSpacing: spacing,
                children: [
                  for (final neighborhood in neighborhoods)
                    SizedBox(
                      width: width,
                      child: _NeighborhoodTile(
                        neighborhood: neighborhood,
                        onTap: () {
                          final notifier = ref.read(filterProvider.notifier);
                          notifier.clear();
                          notifier.setQuery(neighborhood.name);
                          context.go('/propriedades');
                        },
                      ),
                    ),
                ],
              );
            },
          ),
        ],
      ),
    );
  }
}

class _NeighborhoodTile extends StatelessWidget {
  const _NeighborhoodTile({required this.neighborhood, required this.onTap});

  final Neighborhood neighborhood;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      borderRadius: BorderRadius.circular(18),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: AspectRatio(
          aspectRatio: 4 / 3,
          child: Stack(
            fit: StackFit.expand,
            children: [
              AppNetworkImage(url: neighborhood.imageUrl),
              DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      Colors.transparent,
                      AppColors.dark.withValues(alpha: 0.85),
                    ],
                  ),
                ),
              ),
              Positioned(
                left: 18,
                right: 18,
                bottom: 18,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      neighborhood.name,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 19,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 5),
                    Text(
                      '${neighborhood.propertyCount} imóveis disponíveis',
                      style: const TextStyle(
                        color: Colors.white70,
                        fontSize: 12.5,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
              Positioned(
                top: 14,
                right: 14,
                child: Container(
                  width: 34,
                  height: 34,
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.18),
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: Colors.white.withValues(alpha: 0.4),
                    ),
                  ),
                  child: const Icon(
                    Icons.arrow_outward_rounded,
                    size: 17,
                    color: Colors.white,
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

class _WhySection extends StatelessWidget {
  const _WhySection();

  @override
  Widget build(BuildContext context) {
    return _Section(
      background: AppColors.surface,
      child: Column(
        children: [
          const SectionHeader(
            center: true,
            eyebrow: 'Por que escolher-nos',
            title: 'Especialistas em imóveis\nlocais e internacionais',
            subtitle:
                'Combinamos conhecimento profundo do mercado moçambicano com '
                'padrões internacionais de excelência.',
          ),
          const SizedBox(height: 40),
          LayoutBuilder(
            builder: (context, constraints) {
              final columns = constraints.maxWidth >= 1000
                  ? 4
                  : constraints.maxWidth >= 640
                  ? 2
                  : 1;
              const spacing = 20.0;
              final width =
                  (constraints.maxWidth - spacing * (columns - 1)) / columns;
              return Wrap(
                spacing: spacing,
                runSpacing: spacing,
                children: [
                  for (final value in valueProps)
                    SizedBox(
                      width: width,
                      child: _ValueCard(value: value),
                    ),
                ],
              );
            },
          ),
        ],
      ),
    );
  }
}

class _ValueCard extends StatelessWidget {
  const _ValueCard({required this.value});

  final ValueProp value;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: AppColors.canvas,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.line),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 46,
            height: 46,
            decoration: BoxDecoration(
              color: AppColors.primarySoft,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(value.icon, color: AppColors.primaryDark, size: 23),
          ),
          const SizedBox(height: 18),
          Text(
            value.title,
            style: const TextStyle(
              color: AppColors.ink,
              fontSize: 16,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            value.description,
            style: const TextStyle(
              color: AppColors.muted,
              fontSize: 13.5,
              height: 1.6,
            ),
          ),
        ],
      ),
    );
  }
}

class _TestimonialsSection extends StatelessWidget {
  const _TestimonialsSection();

  @override
  Widget build(BuildContext context) {
    return _Section(
      child: Column(
        children: [
          const SectionHeader(
            center: true,
            eyebrow: 'Testemunhos',
            title: 'O que dizem os nossos clientes',
          ),
          const SizedBox(height: 34),
          LayoutBuilder(
            builder: (context, constraints) {
              final columns = constraints.maxWidth >= 1000
                  ? 3
                  : constraints.maxWidth >= 640
                  ? 2
                  : 1;
              const spacing = 20.0;
              final width =
                  (constraints.maxWidth - spacing * (columns - 1)) / columns;
              return Wrap(
                spacing: spacing,
                runSpacing: spacing,
                children: [
                  for (final testimonial in testimonials)
                    SizedBox(
                      width: width,
                      child: _TestimonialCard(testimonial: testimonial),
                    ),
                ],
              );
            },
          ),
        ],
      ),
    );
  }
}

class _TestimonialCard extends StatelessWidget {
  const _TestimonialCard({required this.testimonial});

  final Testimonial testimonial;

  @override
  Widget build(BuildContext context) {
    final initials = testimonial.name
        .split(' ')
        .take(2)
        .map((part) => part.substring(0, 1))
        .join()
        .toUpperCase();

    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.line),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(
            Icons.format_quote_rounded,
            color: AppColors.primary,
            size: 30,
          ),
          const SizedBox(height: 10),
          Text(
            testimonial.quote,
            style: const TextStyle(
              color: AppColors.inkSoft,
              fontSize: 14,
              height: 1.65,
            ),
          ),
          const SizedBox(height: 20),
          Row(
            children: [
              CircleAvatar(
                radius: 20,
                backgroundColor: AppColors.primarySoft,
                child: Text(
                  initials,
                  style: const TextStyle(
                    color: AppColors.primaryDark,
                    fontWeight: FontWeight.w800,
                    fontSize: 13,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    testimonial.name,
                    style: const TextStyle(
                      color: AppColors.ink,
                      fontWeight: FontWeight.w800,
                      fontSize: 13.5,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    testimonial.role,
                    style: const TextStyle(
                      color: AppColors.muted,
                      fontSize: 11.5,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _CtaSection extends StatelessWidget {
  const _CtaSection();

  @override
  Widget build(BuildContext context) {
    return ConstrainedBox(
      constraints: const BoxConstraints(minHeight: 340),
      child: Stack(
        children: [
          Positioned.fill(child: AppNetworkImage(url: ctaImageUrl)),
          Positioned.fill(
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: AppColors.dark.withValues(alpha: 0.78),
              ),
            ),
          ),
          Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 1280),
              child: Padding(
                padding: EdgeInsets.symmetric(
                  horizontal: context.isMobile ? 20 : 32,
                  vertical: 64,
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Text(
                      'Pronto para encontrar o imóvel perfeito?',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 34,
                        fontWeight: FontWeight.w700,
                        height: 1.15,
                      ),
                    ),
                    const SizedBox(height: 14),
                    Text(
                      'Deixe a Strong Tower guiá-lo na compra, venda ou '
                      'arrendamento com profissionalismo e transparência.',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: Colors.white.withValues(alpha: 0.8),
                        fontSize: 15,
                        height: 1.6,
                      ),
                    ),
                    const SizedBox(height: 28),
                    Wrap(
                      spacing: 12,
                      runSpacing: 12,
                      alignment: WrapAlignment.center,
                      children: [
                        FilledButton.icon(
                          onPressed: () => context.go('/contacto'),
                          icon: const Icon(
                            Icons.phone_in_talk_outlined,
                            size: 18,
                          ),
                          label: const Text('Falar com um consultor'),
                        ),
                        OutlinedButton(
                          onPressed: () => context.go('/propriedades'),
                          style: OutlinedButton.styleFrom(
                            foregroundColor: Colors.white,
                            side: BorderSide(
                              color: Colors.white.withValues(alpha: 0.5),
                            ),
                          ),
                          child: const Text('Ver propriedades'),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Section extends StatelessWidget {
  const _Section({required this.child, this.background});

  final Widget child;
  final Color? background;

  @override
  Widget build(BuildContext context) {
    return Container(
      color: background,
      padding: EdgeInsets.symmetric(
        vertical: context.isMobile ? 56 : 84,
        horizontal: context.isMobile ? 20 : 32,
      ),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1280),
          child: child,
        ),
      ),
    );
  }
}
