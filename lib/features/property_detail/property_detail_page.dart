import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../core/models/property.dart';
import '../../core/state/favorites_provider.dart';
import '../../core/state/filters_provider.dart';
import '../../core/theme/app_colors.dart';
import '../../core/utils/responsive.dart';
import '../../core/widgets/app_network_image.dart';
import '../../core/widgets/property_grid.dart';
import '../../core/widgets/property_map.dart';
import '../../core/widgets/section_header.dart';

class PropertyDetailPage extends ConsumerWidget {
  const PropertyDetailPage({super.key, required this.propertyId});

  final String propertyId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final property = ref.watch(propertyByIdProvider(propertyId));

    if (property == null) {
      return _NotFound(onBack: () => context.go('/propriedades'));
    }

    final isMobile = context.isMobile;
    final isFavorite = ref.watch(favoritesProvider).contains(property.id);
    final similar = ref
        .watch(allPropertiesProvider)
        .where(
          (other) =>
              other.id != property.id &&
              (other.type == property.type ||
                  other.location == property.location),
        )
        .take(3)
        .toList();

    return Column(
      children: [
        Container(
          padding: EdgeInsets.symmetric(
            horizontal: isMobile ? 20 : 32,
            vertical: 24,
          ),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 1280),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _Breadcrumb(title: property.title),
                  const SizedBox(height: 18),
                  _Header(
                    property: property,
                    isMobile: isMobile,
                    isFavorite: isFavorite,
                    onFavorite: () => ref
                        .read(favoritesProvider.notifier)
                        .toggle(property.id),
                  ),
                  const SizedBox(height: 22),
                  _Gallery(images: property.images),
                  const SizedBox(height: 30),
                  if (isMobile) ...[
                    _MainInfo(property: property),
                    const SizedBox(height: 24),
                    _Sidebar(
                      property: property,
                      isFavorite: isFavorite,
                      onFavorite: () => ref
                          .read(favoritesProvider.notifier)
                          .toggle(property.id),
                    ),
                  ] else
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(flex: 7, child: _MainInfo(property: property)),
                        const SizedBox(width: 30),
                        SizedBox(
                          width: 370,
                          child: _Sidebar(
                            property: property,
                            isFavorite: isFavorite,
                            onFavorite: () => ref
                                .read(favoritesProvider.notifier)
                                .toggle(property.id),
                          ),
                        ),
                      ],
                    ),
                ],
              ),
            ),
          ),
        ),
        if (similar.isNotEmpty)
          Container(
            color: AppColors.surface,
            padding: EdgeInsets.symmetric(
              horizontal: isMobile ? 20 : 32,
              vertical: 56,
            ),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 1280),
                child: Column(
                  children: [
                    SectionHeader(
                      eyebrow: 'Também pode gostar',
                      title: 'Imóveis semelhantes',
                      trailing: TextButton.icon(
                        onPressed: () => context.go('/propriedades'),
                        icon: const Icon(Icons.arrow_forward_rounded, size: 17),
                        iconAlignment: IconAlignment.end,
                        label: const Text('Ver todas'),
                      ),
                    ),
                    const SizedBox(height: 26),
                    PropertyGrid(properties: similar, maxItems: 3),
                  ],
                ),
              ),
            ),
          ),
      ],
    );
  }
}

class _Breadcrumb extends StatelessWidget {
  const _Breadcrumb({required this.title});

  final String title;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      crossAxisAlignment: WrapCrossAlignment.center,
      spacing: 4,
      children: [
        TextButton(
          onPressed: () => context.go('/'),
          style: TextButton.styleFrom(
            padding: const EdgeInsets.symmetric(horizontal: 4),
            minimumSize: Size.zero,
            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
          ),
          child: const Text('Início'),
        ),
        const Text('/', style: TextStyle(color: AppColors.muted)),
        TextButton(
          onPressed: () => context.go('/propriedades'),
          style: TextButton.styleFrom(
            padding: const EdgeInsets.symmetric(horizontal: 4),
            minimumSize: Size.zero,
            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
          ),
          child: const Text('Propriedades'),
        ),
        const Text('/', style: TextStyle(color: AppColors.muted)),
        ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 320),
          child: Text(
            title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              color: AppColors.muted,
              fontSize: 12.5,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ],
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({
    required this.property,
    required this.isMobile,
    required this.isFavorite,
    required this.onFavorite,
  });

  final Property property;
  final bool isMobile;
  final bool isFavorite;
  final VoidCallback onFavorite;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            _Badge(
              label: property.transactionLabel,
              background: property.transaction == TransactionType.venda
                  ? AppColors.ink
                  : AppColors.primary,
            ),
            const SizedBox(width: 8),
            _Badge(
              label: property.type.label,
              background: AppColors.primarySoft,
              foreground: AppColors.primaryDark,
            ),
            if (property.featured) ...[
              const SizedBox(width: 8),
              const _Badge(
                label: 'Destaque',
                background: AppColors.primary,
              ),
            ],
          ],
        ),
        const SizedBox(height: 14),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    property.title,
                    style: TextStyle(
                      color: AppColors.ink,
                      fontSize: isMobile ? 24 : 34,
                      fontWeight: FontWeight.w700,
                      height: 1.18,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      const Icon(
                        Icons.location_on_outlined,
                        size: 18,
                        color: AppColors.primaryDark,
                      ),
                      const SizedBox(width: 5),
                      Flexible(
                        child: Text(
                          property.location,
                          style: const TextStyle(
                            color: AppColors.muted,
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                      const SizedBox(width: 16),
                      const Icon(
                        Icons.visibility_outlined,
                        size: 16,
                        color: AppColors.muted,
                      ),
                      const SizedBox(width: 5),
                      Text(
                        '${property.views} visualizações',
                        style: const TextStyle(
                          color: AppColors.muted,
                          fontSize: 12.5,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            if (!isMobile) ...[
              const SizedBox(width: 24),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    property.priceLabel,
                    style: const TextStyle(
                      color: AppColors.primaryDark,
                      fontSize: 26,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    property.transaction == TransactionType.venda
                        ? 'Preço de venda'
                        : 'Arrendamento mensal',
                    style: const TextStyle(
                      color: AppColors.muted,
                      fontSize: 12,
                    ),
                  ),
              ],
              ),
            ],
          ],
        ),
      ],
    );
  }
}

class _Gallery extends StatefulWidget {
  const _Gallery({required this.images});

  final List<String> images;

  @override
  State<_Gallery> createState() => _GalleryState();
}

class _GalleryState extends State<_Gallery> {
  int _index = 0;

  void _go(int delta) {
    setState(() {
      _index = (_index + delta + widget.images.length) % widget.images.length;
    });
  }

  @override
  Widget build(BuildContext context) {
    final isMobile = context.isMobile;

    return Column(
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(18),
          child: AspectRatio(
            aspectRatio: isMobile ? 4 / 3 : 16 / 9,
            child: Stack(
              fit: StackFit.expand,
              children: [
                AnimatedSwitcher(
                  duration: const Duration(milliseconds: 250),
                  child: AppNetworkImage(
                    key: ValueKey(_index),
                    url: widget.images[_index],
                  ),
                ),
                Positioned(
                  top: 14,
                  right: 14,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 11,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.dark.withValues(alpha: 0.7),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      '${_index + 1} / ${widget.images.length}',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 11.5,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
                if (widget.images.length > 1) ...[
                  Align(
                    alignment: Alignment.centerLeft,
                    child: Padding(
                      padding: const EdgeInsets.only(left: 12),
                      child: _CircleButton(
                        icon: Icons.arrow_back_ios_new_rounded,
                        onTap: () => _go(-1),
                      ),
                    ),
                  ),
                  Align(
                    alignment: Alignment.centerRight,
                    child: Padding(
                      padding: const EdgeInsets.only(right: 12),
                      child: _CircleButton(
                        icon: Icons.arrow_forward_ios_rounded,
                        onTap: () => _go(1),
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
        if (widget.images.length > 1) ...[
          const SizedBox(height: 10),
          SizedBox(
            height: 76,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: widget.images.length,
              separatorBuilder: (_, _) => const SizedBox(width: 10),
              itemBuilder: (context, index) {
                final selected = index == _index;
                return GestureDetector(
                  onTap: () => setState(() => _index = index),
                  child: Container(
                    width: 108,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(
                        color: selected
                            ? AppColors.primary
                            : Colors.transparent,
                        width: 2,
                      ),
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: AppNetworkImage(url: widget.images[index]),
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ],
    );
  }
}

class _CircleButton extends StatelessWidget {
  const _CircleButton({required this.icon, required this.onTap});

  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white.withValues(alpha: 0.92),
      shape: const CircleBorder(),
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(11),
          child: Icon(icon, size: 16, color: AppColors.ink),
        ),
      ),
    );
  }
}

class _MainInfo extends StatelessWidget {
  const _MainInfo({required this.property});

  final Property property;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _SpecsRow(property: property),
        const SizedBox(height: 30),
        const _Title(text: 'Sobre o imóvel'),
        const SizedBox(height: 10),
        Text(
          property.description,
          style: const TextStyle(
            color: AppColors.inkSoft,
            fontSize: 14.5,
            height: 1.75,
          ),
        ),
        const SizedBox(height: 30),
        const _Title(text: 'Comodidades e características'),
        const SizedBox(height: 14),
        Wrap(
          spacing: 9,
          runSpacing: 9,
          children: [
            for (final amenity in property.amenities)
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 9,
                ),
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(9),
                  border: Border.all(color: AppColors.line),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.check_circle_outline_rounded,
                      size: 15,
                      color: AppColors.primaryDark,
                    ),
                    const SizedBox(width: 7),
                    Text(
                      amenity,
                      style: const TextStyle(
                        color: AppColors.inkSoft,
                        fontSize: 12.5,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
          ],
        ),
        const SizedBox(height: 30),
        const _Title(text: 'Localização'),
        const SizedBox(height: 14),
        _LocationCard(property: property),
      ],
    );
  }
}

class _SpecsRow extends StatelessWidget {
  const _SpecsRow({required this.property});

  final Property property;

  @override
  Widget build(BuildContext context) {
    final items = <Widget>[
      if (property.bedrooms > 0)
        _SpecTile(
          icon: Icons.bed_outlined,
          value: '${property.bedrooms}',
          label: 'Quartos',
        ),
      if (property.bathrooms > 0)
        _SpecTile(
          icon: Icons.bathtub_outlined,
          value: '${property.bathrooms}',
          label: 'Casas de banho',
        ),
      _SpecTile(
        icon: Icons.square_foot_outlined,
        value: '${property.areaM2}',
        label: 'm² de área',
      ),
      if (property.parking > 0)
        _SpecTile(
          icon: Icons.directions_car_outlined,
          value: '${property.parking}',
          label: 'Estacionamento',
        ),
    ];

    return LayoutBuilder(
      builder: (context, constraints) {
        final columns = constraints.maxWidth >= 640
            ? items.length
            : (items.length > 2 ? 2 : items.length);
        const spacing = 12.0;
        final width =
            (constraints.maxWidth - spacing * (columns - 1)) / columns;
        return Wrap(
          spacing: spacing,
          runSpacing: spacing,
          children: [
            for (final item in items)
              SizedBox(width: width, child: item),
          ],
        );
      },
    );
  }
}

class _SpecTile extends StatelessWidget {
  const _SpecTile({
    required this.icon,
    required this.value,
    required this.label,
  });

  final IconData icon;
  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.line),
      ),
      child: Row(
        children: [
          Icon(icon, size: 22, color: AppColors.primaryDark),
          const SizedBox(width: 10),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                value,
                style: const TextStyle(
                  color: AppColors.ink,
                  fontSize: 16,
                  fontWeight: FontWeight.w800,
                ),
              ),
              Text(
                label,
                style: const TextStyle(
                  color: AppColors.muted,
                  fontSize: 10.5,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _Title extends StatelessWidget {
  const _Title({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: const TextStyle(
        color: AppColors.ink,
        fontSize: 19,
        fontWeight: FontWeight.w800,
      ),
    );
  }
}

class _LocationCard extends StatelessWidget {
  const _LocationCard({required this.property});

  final Property property;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.line),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: const BoxDecoration(
                  color: AppColors.primarySoft,
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.location_on_outlined,
                  color: AppColors.primaryDark,
                  size: 20,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Endereço',
                      style: TextStyle(
                        color: AppColors.muted,
                        fontSize: 11,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 0.8,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      property.address,
                      style: const TextStyle(
                        color: AppColors.ink,
                        fontSize: 13.5,
                        fontWeight: FontWeight.w600,
                        height: 1.45,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          PropertyMap(lat: property.lat, lng: property.lng),
          const SizedBox(height: 14),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              onPressed: () => launchUrl(Uri.parse(property.mapsLink)),
              icon: const Icon(Icons.open_in_new_rounded, size: 17),
              label: const Text('Abrir no Google Maps'),
            ),
          ),
        ],
      ),
    );
  }
}

class _Sidebar extends StatelessWidget {
  const _Sidebar({
    required this.property,
    required this.isFavorite,
    required this.onFavorite,
  });

  final Property property;
  final bool isFavorite;
  final VoidCallback onFavorite;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Container(
          padding: const EdgeInsets.all(22),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: AppColors.line),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Preço',
                style: TextStyle(
                  color: AppColors.muted,
                  fontSize: 11,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 1,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                property.priceLabel,
                style: const TextStyle(
                  color: AppColors.primaryDark,
                  fontSize: 26,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                child: FilledButton.icon(
                  onPressed: () => _showVisitDialog(context, property),
                  icon: const Icon(Icons.calendar_month_outlined, size: 18),
                  label: const Text('Agendar visita'),
                ),
              ),
              const SizedBox(height: 10),
              SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  onPressed: onFavorite,
                  icon: Icon(
                    isFavorite ? Icons.favorite : Icons.favorite_border,
                    size: 18,
                    color: isFavorite ? AppColors.danger : AppColors.ink,
                  ),
                  label: Text(
                    isFavorite ? 'Remover dos favoritos' : 'Guardar imóvel',
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 18),
        Container(
          padding: const EdgeInsets.all(22),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: AppColors.line),
          ),
          child: Column(
            children: [
              Row(
                children: [
                  CircleAvatar(
                    radius: 25,
                    backgroundColor: AppColors.primarySoft,
                    child: Text(
                      property.agent.initials,
                      style: const TextStyle(
                        color: AppColors.primaryDark,
                        fontWeight: FontWeight.w800,
                        fontSize: 15,
                      ),
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          property.agent.name,
                          style: const TextStyle(
                            color: AppColors.ink,
                            fontWeight: FontWeight.w800,
                            fontSize: 15,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          property.agent.role,
                          style: const TextStyle(
                            color: AppColors.muted,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 18),
              _AgentButton(
                icon: Icons.chat_outlined,
                label: 'WhatsApp',
                background: const Color(0xFF25D366),
                foreground: Colors.white,
                onTap: () => launchUrl(Uri.parse(property.agent.whatsappLink)),
              ),
              const SizedBox(height: 9),
              _AgentButton(
                icon: Icons.call_outlined,
                label: 'Ligar',
                background: AppColors.ink,
                foreground: Colors.white,
                onTap: () => launchUrl(Uri.parse(property.agent.phoneLink)),
              ),
              const SizedBox(height: 9),
              _AgentButton(
                icon: Icons.mail_outline,
                label: 'Enviar email',
                background: Colors.transparent,
                foreground: AppColors.ink,
                border: true,
                onTap: () => launchUrl(Uri.parse(property.agent.emailLink)),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _AgentButton extends StatelessWidget {
  const _AgentButton({
    required this.icon,
    required this.label,
    required this.background,
    required this.foreground,
    required this.onTap,
    this.border = false,
  });

  final IconData icon;
  final String label;
  final Color background;
  final Color foreground;
  final VoidCallback onTap;
  final bool border;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: background,
      borderRadius: BorderRadius.circular(10),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(10),
        child: Container(
          height: 46,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(10),
            border: border ? Border.all(color: AppColors.line) : null,
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: 18, color: foreground),
              const SizedBox(width: 8),
              Text(
                label,
                style: TextStyle(
                  color: foreground,
                  fontWeight: FontWeight.w800,
                  fontSize: 13,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _NotFound extends StatelessWidget {
  const _NotFound({required this.onBack});

  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 100, horizontal: 24),
      child: Center(
        child: Column(
          children: [
            const Icon(
              Icons.home_work_outlined,
              size: 46,
              color: AppColors.muted,
            ),
            const SizedBox(height: 16),
            const Text(
              'Imóvel não encontrado',
              style: TextStyle(
                color: AppColors.ink,
                fontSize: 20,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'Este imóvel pode já não estar disponível.',
              style: TextStyle(color: AppColors.muted),
            ),
            const SizedBox(height: 20),
            FilledButton(
              onPressed: onBack,
              child: const Text('Ver propriedades'),
            ),
          ],
        ),
      ),
    );
  }
}

Future<void> _showVisitDialog(BuildContext context, Property property) {
  return showDialog<void>(
    context: context,
    useRootNavigator: true,
    builder: (dialogContext) {
      return AlertDialog(
        title: const Text('Agendar visita'),
        content: SizedBox(
          width: 360,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Deixe os seus contactos e a nossa equipa confirma a visita '
                'ao imóvel "${property.title}".',
                style: const TextStyle(
                  color: AppColors.inkSoft,
                  fontSize: 13.5,
                  height: 1.55,
                ),
              ),
              const SizedBox(height: 16),
              const TextField(
                decoration: InputDecoration(hintText: 'Nome completo'),
              ),
              const SizedBox(height: 10),
              const TextField(
                decoration: InputDecoration(hintText: 'Telefone / WhatsApp'),
              ),
              const SizedBox(height: 10),
              const TextField(
                decoration: InputDecoration(
                  hintText: 'Data preferida (ex.: 15/07)',
                ),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () {
              Navigator.of(dialogContext).pop();
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text(
                    'Pedido enviado! A nossa equipa entra em contacto.',
                  ),
                ),
              );
            },
            child: const Text('Enviar pedido'),
          ),
        ],
      );
    },
  );
}

class _Badge extends StatelessWidget {
  const _Badge({
    required this.label,
    required this.background,
    this.foreground = Colors.white,
  });

  final String label;
  final Color background;
  final Color foreground;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(7),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: foreground,
          fontSize: 10.5,
          fontWeight: FontWeight.w800,
          letterSpacing: 0.2,
        ),
      ),
    );
  }
}
