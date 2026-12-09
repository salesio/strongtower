import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:url_launcher/url_launcher.dart';

import '../data/site_content.dart';
import '../theme/app_colors.dart';
import '../utils/responsive.dart';
import 'brand_logo.dart';

class SiteFooter extends StatelessWidget {
  const SiteFooter({super.key});

  @override
  Widget build(BuildContext context) {
    final isMobile = context.isMobile;

    return Container(
      color: AppColors.footer,
      padding: EdgeInsets.fromLTRB(
        isMobile ? 20 : 32,
        56,
        isMobile ? 20 : 32,
        26,
      ),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1280),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (isMobile)
                _MobileFooter()
              else
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Expanded(flex: 5, child: _BrandColumn()),
                    const SizedBox(width: 32),
                    Expanded(flex: 3, child: _LinksColumn()),
                    const SizedBox(width: 32),
                    Expanded(flex: 4, child: _ContactColumn()),
                    const SizedBox(width: 32),
                    const Expanded(flex: 4, child: _NewsletterColumn()),
                  ],
                ),
              const SizedBox(height: 40),
              const Divider(color: Color(0xFF2A2F2C)),
              const SizedBox(height: 18),
              Wrap(
                alignment: WrapAlignment.spaceBetween,
                crossAxisAlignment: WrapCrossAlignment.center,
                spacing: 12,
                runSpacing: 8,
                children: [
                  const Text(
                    '© 2026 Strong Tower Real Estate. Todos os direitos reservados.',
                    style: TextStyle(color: Colors.white54, fontSize: 12.5),
                  ),
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      _FooterLink(
                        label: 'Termos de Uso',
                        onTap: () => _toast(context, 'Página em preparação.'),
                      ),
                      const SizedBox(width: 18),
                      _FooterLink(
                        label: 'Política de Privacidade',
                        onTap: () => _toast(context, 'Página em preparação.'),
                      ),
                    ],
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  static void _toast(BuildContext context, String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }
}

class _MobileFooter extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return const Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _BrandColumn(),
        SizedBox(height: 36),
        _LinksColumn(),
        SizedBox(height: 36),
        _ContactColumn(),
        SizedBox(height: 36),
        _NewsletterColumn(),
      ],
    );
  }
}

class _BrandColumn extends StatelessWidget {
  const _BrandColumn();

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const BrandLogo(height: 30),
        const SizedBox(height: 18),
        const Text(
          'A Strong Tower Real Estate é uma imobiliária de referência em Maputo, '
          'especializada na compra, venda e arrendamento de imóveis residenciais '
          'e comerciais.',
          style: TextStyle(color: Colors.white60, fontSize: 13.5, height: 1.7),
        ),
        const SizedBox(height: 20),
        Row(
          children: [
            _SocialButton(
              icon: Icons.facebook,
              url: 'https://www.facebook.com/',
            ),
            const SizedBox(width: 10),
            _SocialButton(
              icon: Icons.camera_alt_outlined,
              url: 'https://www.instagram.com/strongtower.realestate/',
            ),
            const SizedBox(width: 10),
            _SocialButton(
              icon: Icons.chat_outlined,
              url: siteWhatsappLink,
            ),
            const SizedBox(width: 10),
            _SocialButton(
              icon: Icons.mail_outline,
              url: 'mailto:$siteEmail',
            ),
          ],
        ),
      ],
    );
  }
}

class _SocialButton extends StatelessWidget {
  const _SocialButton({required this.icon, required this.url});

  final IconData icon;
  final String url;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: const Color(0xFF1E2320),
      shape: const CircleBorder(),
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: () => launchUrl(Uri.parse(url)),
        child: Padding(
          padding: const EdgeInsets.all(10),
          child: Icon(icon, size: 17, color: Colors.white70),
        ),
      ),
    );
  }
}

class _LinksColumn extends StatelessWidget {
  const _LinksColumn();

  @override
  Widget build(BuildContext context) {
    return const _FooterBlock(
      title: 'Navegação',
      children: [
        _FooterNavLink('Início', '/'),
        _FooterNavLink('Propriedades', '/propriedades'),
        _FooterNavLink('Favoritos', '/favoritos'),
        _FooterNavLink('Sobre nós', '/sobre'),
        _FooterNavLink('Contacto', '/contacto'),
      ],
    );
  }
}

class _FooterNavLink extends StatelessWidget {
  const _FooterNavLink(this.label, this.path);

  final String label;
  final String path;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: InkWell(
        onTap: () => context.go(path),
        child: Text(
          label,
          style: const TextStyle(
            color: Colors.white60,
            fontSize: 13.5,
            height: 1.4,
          ),
        ),
      ),
    );
  }
}

class _ContactColumn extends StatelessWidget {
  const _ContactColumn();

  @override
  Widget build(BuildContext context) {
    return const _FooterBlock(
      title: 'Contacto',
      children: [
        _ContactLine(icon: Icons.location_on_outlined, text: siteAddress),
        _ContactLine(icon: Icons.call_outlined, text: sitePhone),
        _ContactLine(icon: Icons.mail_outline, text: siteEmail),
        _ContactLine(icon: Icons.schedule_outlined, text: siteHours),
      ],
    );
  }
}

class _ContactLine extends StatelessWidget {
  const _ContactLine({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 16, color: AppColors.primary),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              text,
              style: const TextStyle(
                color: Colors.white60,
                fontSize: 13,
                height: 1.5,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _NewsletterColumn extends StatelessWidget {
  const _NewsletterColumn();

  @override
  Widget build(BuildContext context) {
    return _FooterBlock(
      title: 'Newsletter',
      children: [
        const Text(
          'Receba as melhores oportunidades imobiliárias directamente no seu email.',
          style: TextStyle(color: Colors.white60, fontSize: 13, height: 1.6),
        ),
        const SizedBox(height: 14),
        TextField(
          style: const TextStyle(color: Colors.white, fontSize: 13.5),
          decoration: InputDecoration(
            hintText: 'O seu email',
            hintStyle: const TextStyle(color: Colors.white38, fontSize: 13),
            filled: true,
            fillColor: const Color(0xFF1E2320),
            contentPadding:
                const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: const BorderSide(color: Color(0xFF2E3430)),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: const BorderSide(color: Color(0xFF2E3430)),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: const BorderSide(color: AppColors.primary),
            ),
          ),
        ),
        const SizedBox(height: 10),
        SizedBox(
          width: double.infinity,
          child: FilledButton(
            onPressed: () {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Subscrição registada. Obrigado!'),
                ),
              );
            },
            style: FilledButton.styleFrom(
              padding: const EdgeInsets.symmetric(vertical: 14),
            ),
            child: const Text('Subscrever'),
          ),
        ),
      ],
    );
  }
}

class _FooterBlock extends StatelessWidget {
  const _FooterBlock({required this.title, required this.children});

  final String title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title.toUpperCase(),
          style: const TextStyle(
            color: Colors.white,
            fontSize: 12,
            fontWeight: FontWeight.w800,
            letterSpacing: 1.8,
          ),
        ),
        const SizedBox(height: 18),
        ...children,
      ],
    );
  }
}

class _FooterLink extends StatelessWidget {
  const _FooterLink({required this.label, required this.onTap});

  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Text(
        label,
        style: const TextStyle(color: Colors.white54, fontSize: 12.5),
      ),
    );
  }
}
