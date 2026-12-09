import 'dart:ui' show PointerDeviceKind;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:url_launcher/url_launcher.dart';

import '../data/demo_properties.dart';
import '../data/site_content.dart';
import '../state/favorites_provider.dart';
import '../theme/app_colors.dart';
import '../utils/responsive.dart';
import 'agent_talk_card.dart';
import 'brand_logo.dart';
import 'site_footer.dart';

class SiteShell extends StatefulWidget {
  const SiteShell({super.key, required this.child, required this.path});

  final Widget child;
  final String path;

  @override
  State<SiteShell> createState() => _SiteShellState();
}

class _SiteShellState extends State<SiteShell> {
  final ScrollController _scrollController = ScrollController();

  @override
  void didUpdateWidget(covariant SiteShell oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.path != widget.path && _scrollController.hasClients) {
      _scrollController.jumpTo(0);
    }
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.canvas,
      body: Column(
        children: [
          _TopBar(path: widget.path),
          Expanded(
            child: ScrollConfiguration(
              behavior: const _AppScrollBehavior(),
              child: SingleChildScrollView(
                controller: _scrollController,
                child: Column(children: [widget.child, const SiteFooter()]),
              ),
            ),
          ),
        ],
      ),
      bottomNavigationBar: context.isMobile
          ? _BottomNav(path: widget.path)
          : null,
    );
  }
}

class _AppScrollBehavior extends MaterialScrollBehavior {
  const _AppScrollBehavior();

  @override
  Set<PointerDeviceKind> get dragDevices => const {
    PointerDeviceKind.touch,
    PointerDeviceKind.mouse,
    PointerDeviceKind.trackpad,
    PointerDeviceKind.stylus,
  };
}

class _NavItem {
  const _NavItem(this.label, this.path);

  final String label;
  final String path;
}

const List<_NavItem> _navItems = [
  _NavItem('Início', '/'),
  _NavItem('Propriedades', '/propriedades'),
  _NavItem('Sobre', '/sobre'),
  _NavItem('Contacto', '/contacto'),
];

bool _isActive(String itemPath, String currentPath) {
  if (itemPath == '/') return currentPath == '/';
  return currentPath == itemPath || currentPath.startsWith('$itemPath/');
}

class _TopBar extends ConsumerWidget {
  const _TopBar({required this.path});

  final String path;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final showFullNav = context.screenWidth >= 1180;
    final favorites = ref.watch(favoritesProvider);

    return Container(
      decoration: const BoxDecoration(
        color: AppColors.surface,
        border: Border(bottom: BorderSide(color: AppColors.line)),
      ),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1280),
          child: Padding(
            padding: EdgeInsets.symmetric(
              horizontal: context.isMobile ? 16 : 28,
              vertical: 12,
            ),
            child: Row(
              children: [
                BrandLogo(
                  height: context.screenWidth < 420
                      ? 20
                      : context.isMobile
                      ? 24
                      : 30,
                  onTap: () => context.go('/'),
                ),
                if (showFullNav) ...[
                  const SizedBox(width: 36),
                  for (final item in _navItems)
                    _NavLink(item: item, currentPath: path),
                  const Spacer(),
                  const _PhoneCta(),
                ] else
                  const Expanded(child: _AgentHeaderText()),
                const SizedBox(width: 8),
                if (!showFullNav) ...[
                  const AgentTalkPill(agent: danielMabulo, compact: true),
                  const SizedBox(width: 4),
                ],
                _FavoritesButton(
                  count: favorites.length,
                  onTap: () => context.go('/favoritos'),
                ),
                if (showFullNav) ...[
                  const SizedBox(width: 12),
                  const AgentTalkPill(agent: danielMabulo),
                ] else ...[
                  const SizedBox(width: 2),
                  IconButton(
                    tooltip: 'Menu',
                    onPressed: () => _openMenu(context),
                    icon: const Icon(Icons.menu_rounded),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _NavLink extends StatelessWidget {
  const _NavLink({required this.item, required this.currentPath});

  final _NavItem item;
  final String currentPath;

  @override
  Widget build(BuildContext context) {
    final active = _isActive(item.path, currentPath);

    return InkWell(
      onTap: () => context.go(item.path),
      borderRadius: BorderRadius.circular(8),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              item.label,
              style: TextStyle(
                color: active ? AppColors.ink : AppColors.inkSoft,
                fontWeight: active ? FontWeight.w800 : FontWeight.w600,
                fontSize: 14,
              ),
            ),
            const SizedBox(height: 6),
            AnimatedContainer(
              duration: const Duration(milliseconds: 180),
              height: 2,
              width: active ? 18 : 0,
              decoration: BoxDecoration(
                color: AppColors.primary,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Apenas o texto “FALE COM O AGENTE MABULO” no cabeçalho estreito
/// (sem caixa), entre o logótipo e o avatar quadrado. Tocar abre o WhatsApp.
class _AgentHeaderText extends StatelessWidget {
  const _AgentHeaderText();

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.centerLeft,
      child: InkWell(
        onTap: () => launchUrl(Uri.parse(danielMabulo.whatsappLink)),
        borderRadius: BorderRadius.circular(8),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(12, 4, 6, 4),
          child: LayoutBuilder(
            builder: (context, constraints) {
              final w = constraints.maxWidth;
              // Abaixo de ~70px úteis, três linhas curtas em vez de truncar.
              final threeLines = w < 70;
              return Text(
                'Fale com o Agente Mabulo'.toUpperCase(),
                maxLines: threeLines ? 3 : 2,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: AppColors.ink,
                  fontSize: threeLines ? 9.5 : (w < 105 ? 9 : 10.5),
                  fontWeight: FontWeight.w800,
                  letterSpacing: threeLines ? 0.4 : 0.3,
                  height: 1.3,
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}

class _PhoneCta extends StatelessWidget {
  const _PhoneCta();

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () => launchUrl(Uri.parse(sitePhoneLink)),
      borderRadius: BorderRadius.circular(8),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
        child: Row(
          children: [
            const Icon(
              Icons.call_outlined,
              size: 17,
              color: AppColors.primaryDark,
            ),
            const SizedBox(width: 7),
            Text(
              sitePhone,
              style: const TextStyle(
                color: AppColors.ink,
                fontWeight: FontWeight.w700,
                fontSize: 13.5,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _FavoritesButton extends StatelessWidget {
  const _FavoritesButton({required this.count, required this.onTap});

  final int count;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: 'Favoritos',
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(10),
        child: Padding(
          padding: const EdgeInsets.all(8),
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              const Icon(Icons.favorite_border, size: 22, color: AppColors.ink),
              if (count > 0)
                Positioned(
                  top: -6,
                  right: -8,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 5,
                      vertical: 2,
                    ),
                    constraints: const BoxConstraints(minWidth: 16),
                    decoration: BoxDecoration(
                      color: AppColors.primary,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Text(
                      '$count',
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 9.5,
                        fontWeight: FontWeight.w800,
                      ),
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

class _BottomNav extends StatelessWidget {
  const _BottomNav({required this.path});

  final String path;

  int get _index {
    if (path.startsWith('/propriedades')) return 1;
    if (path.startsWith('/favoritos')) return 2;
    if (path.startsWith('/contacto')) return 3;
    return 0;
  }

  @override
  Widget build(BuildContext context) {
    return NavigationBar(
      selectedIndex: _index,
      onDestinationSelected: (index) {
        switch (index) {
          case 0:
            context.go('/');
            break;
          case 1:
            context.go('/propriedades');
            break;
          case 2:
            context.go('/favoritos');
            break;
          case 3:
            context.go('/contacto');
            break;
        }
      },
      backgroundColor: AppColors.surface,
      indicatorColor: AppColors.primarySoft,
      height: 68,
      labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
      destinations: const [
        NavigationDestination(
          icon: Icon(Icons.home_outlined),
          selectedIcon: Icon(Icons.home_rounded),
          label: 'Início',
        ),
        NavigationDestination(
          icon: Icon(Icons.apartment_outlined),
          selectedIcon: Icon(Icons.apartment_rounded),
          label: 'Imóveis',
        ),
        NavigationDestination(
          icon: Icon(Icons.favorite_border),
          selectedIcon: Icon(Icons.favorite_rounded),
          label: 'Favoritos',
        ),
        NavigationDestination(
          icon: Icon(Icons.mail_outline),
          selectedIcon: Icon(Icons.mail_rounded),
          label: 'Contacto',
        ),
      ],
    );
  }
}

void _openMenu(BuildContext context) {
  showModalBottomSheet<void>(
    context: context,
    backgroundColor: AppColors.surface,
    showDragHandle: true,
    isScrollControlled: true,
    useRootNavigator: true,
    builder: (sheetContext) {
      return SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              for (final item in _navItems)
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text(
                    item.label,
                    style: const TextStyle(
                      color: AppColors.ink,
                      fontWeight: FontWeight.w700,
                      fontSize: 16,
                    ),
                  ),
                  trailing: const Icon(
                    Icons.arrow_forward_ios_rounded,
                    size: 14,
                    color: AppColors.muted,
                  ),
                  onTap: () {
                    Navigator.of(sheetContext).pop();
                    context.go(item.path);
                  },
                ),
              const Divider(height: 24),
              SizedBox(
                width: double.infinity,
                child: FilledButton.icon(
                  onPressed: () {
                    Navigator.of(sheetContext).pop();
                    context.go('/contacto');
                  },
                  icon: const Icon(Icons.phone_in_talk_outlined, size: 18),
                  label: const Text('Falar com um consultor'),
                ),
              ),
            ],
          ),
        ),
      );
    },
  );
}
