import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../core/data/demo_properties.dart';
import '../../core/data/site_content.dart';
import '../../core/models/agent.dart';
import '../../core/theme/app_colors.dart';
import '../../core/utils/responsive.dart';
import '../../core/widgets/app_network_image.dart';
import '../../core/widgets/page_banner.dart';
import '../../core/widgets/section_header.dart';

class AboutPage extends StatelessWidget {
  const AboutPage({super.key});

  @override
  Widget build(BuildContext context) {
    final isMobile = context.isMobile;

    return Column(
      children: [
        PageBanner(
          eyebrow: 'Quem somos',
          title: 'A sua parceira imobiliária em Maputo',
          subtitle:
              'Mais do que corretores, somos parceiros de confiança no seu '
              'investimento imobiliário. Conheça a equipa e os valores que nos '
              'guiam todos os dias.',
          imageUrl: img('1600607687939-ce8a6c25118c', width: 1800),
        ),
        _StorySection(isMobile: isMobile),
        _StatsBand(),
        _ValuesSection(),
        _TeamSection(),
        _AboutCta(),
      ],
    );
  }
}

class _StorySection extends StatelessWidget {
  const _StorySection({required this.isMobile});

  final bool isMobile;

  @override
  Widget build(BuildContext context) {
    final text = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SectionHeader(
          eyebrow: 'A nossa história',
          title: 'Construímos parcerias\npara o longo prazo',
          subtitle:
              'Na Strong Tower Real Estate não somos apenas corretores — somos '
              'parceiros de confiança no seu investimento imobiliário. Com anos '
              'de experiência no mercado moçambicano, ajudamos famílias e '
              'investidores a encontrar e valorizar os melhores imóveis em '
              'Maputo e arredores.',
        ),
        const SizedBox(height: 22),
        for (final item in const [
          'Imóveis de alta qualidade, cuidadosamente selecionados.',
          'Localizações premium em Maputo, Matola e arredores.',
          'Aconselhamento personalizado do início ao fim.',
          'Transparência total em cada etapa do processo.',
        ])
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(
                  Icons.check_circle_rounded,
                  size: 19,
                  color: AppColors.primary,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    item,
                    style: const TextStyle(
                      color: AppColors.inkSoft,
                      fontSize: 14,
                      height: 1.55,
                    ),
                  ),
                ),
              ],
            ),
          ),
        const SizedBox(height: 12),
        FilledButton.icon(
          onPressed: () => context.go('/contacto'),
          icon: const Icon(Icons.support_agent_outlined, size: 18),
          label: const Text('Falar com a equipa'),
        ),
      ],
    );

    final image = Stack(
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(20),
          child: AspectRatio(
            aspectRatio: 4 / 3,
            child: AppNetworkImage(
              url: img('1512917774080-9991f1c4c750', width: 1200),
            ),
          ),
        ),
        Positioned(
          left: 16,
          bottom: 16,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(14),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.12),
                  blurRadius: 20,
                  offset: const Offset(0, 8),
                ),
              ],
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 38,
                  height: 38,
                  decoration: const BoxDecoration(
                    color: AppColors.primarySoft,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.handshake_outlined,
                    color: AppColors.primaryDark,
                    size: 20,
                  ),
                ),
                const SizedBox(width: 12),
                const Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '10+ anos',
                      style: TextStyle(
                        color: AppColors.ink,
                        fontWeight: FontWeight.w800,
                        fontSize: 15,
                      ),
                    ),
                    Text(
                      'de experiência',
                      style: TextStyle(
                        color: AppColors.muted,
                        fontSize: 11.5,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ],
    );

    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: isMobile ? 20 : 32,
        vertical: isMobile ? 56 : 80,
      ),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1280),
          child: isMobile
              ? Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [text, const SizedBox(height: 34), image],
                )
              : Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Expanded(flex: 6, child: text),
                    const SizedBox(width: 52),
                    Expanded(flex: 5, child: image),
                  ],
                ),
        ),
      ),
    );
  }
}

class _StatsBand extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      color: AppColors.surface,
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 36),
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
                runSpacing: 24,
                children: [
                  for (final stat in siteStats)
                    SizedBox(
                      width: width,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            stat.value,
                            style: const TextStyle(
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

class _ValuesSection extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: context.isMobile ? 20 : 32,
        vertical: context.isMobile ? 56 : 80,
      ),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1280),
          child: Column(
            children: [
              const SectionHeader(
                center: true,
                eyebrow: 'Os nossos valores',
                title: 'O que nos distingue',
              ),
              const SizedBox(height: 38),
              LayoutBuilder(
                builder: (context, constraints) {
                  final columns = constraints.maxWidth >= 1000
                      ? 4
                      : constraints.maxWidth >= 640
                          ? 2
                          : 1;
                  const spacing = 20.0;
                  final width = (constraints.maxWidth -
                          spacing * (columns - 1)) /
                      columns;
                  return Wrap(
                    spacing: spacing,
                    runSpacing: spacing,
                    children: [
                      for (final value in valueProps)
                        SizedBox(
                          width: width,
                          child: _AboutValueCard(value: value),
                        ),
                    ],
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _AboutValueCard extends StatelessWidget {
  const _AboutValueCard({required this.value});

  final ValueProp value;

  @override
  Widget build(BuildContext context) {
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

class _TeamSection extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    const agents = [danielMabulo, anaSitoe, carlosNhaca];

    return Container(
      color: AppColors.surface,
      padding: EdgeInsets.symmetric(
        horizontal: context.isMobile ? 20 : 32,
        vertical: context.isMobile ? 56 : 80,
      ),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1280),
          child: Column(
            children: [
              const SectionHeader(
                center: true,
                eyebrow: 'A equipa',
                title: 'Pessoas que conhecem o mercado',
                subtitle:
                    'Uma equipa local, disponível para o acompanhar em cada '
                    'etapa da compra, venda ou arrendamento.',
              ),
              const SizedBox(height: 38),
              LayoutBuilder(
                builder: (context, constraints) {
                  final columns = constraints.maxWidth >= 900 ? 3 : 1;
                  const spacing = 20.0;
                  final width = (constraints.maxWidth -
                          spacing * (columns - 1)) /
                      columns;
                  return Wrap(
                    spacing: spacing,
                    runSpacing: spacing,
                    children: [
                      for (final agent in agents)
                        SizedBox(
                          width: width,
                          child: _AgentCard(agent: agent),
                        ),
                    ],
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _AgentCard extends StatelessWidget {
  const _AgentCard({required this.agent});

  final Agent agent;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(26),
      decoration: BoxDecoration(
        color: AppColors.canvas,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.line),
      ),
      child: Column(
        children: [
          CircleAvatar(
            radius: 34,
            backgroundColor: AppColors.primarySoft,
            child: Text(
              agent.initials,
              style: const TextStyle(
                color: AppColors.primaryDark,
                fontSize: 20,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
          const SizedBox(height: 14),
          Text(
            agent.name,
            style: const TextStyle(
              color: AppColors.ink,
              fontSize: 16,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 3),
          Text(
            agent.role,
            style: const TextStyle(
              color: AppColors.muted,
              fontSize: 12.5,
            ),
          ),
          const SizedBox(height: 14),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              IconButton(
                tooltip: 'Ligar',
                onPressed: () => launchUrl(Uri.parse(agent.phoneLink)),
                icon: const Icon(Icons.call_outlined, size: 19),
              ),
              IconButton(
                tooltip: 'Email',
                onPressed: () => launchUrl(Uri.parse(agent.emailLink)),
                icon: const Icon(Icons.mail_outline, size: 19),
              ),
              IconButton(
                tooltip: 'WhatsApp',
                onPressed: () => launchUrl(Uri.parse(agent.whatsappLink)),
                icon: const Icon(Icons.chat_outlined, size: 19),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _AboutCta extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      color: AppColors.ink,
      padding: EdgeInsets.symmetric(
        horizontal: context.isMobile ? 20 : 32,
        vertical: context.isMobile ? 52 : 70,
      ),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 900),
          child: Column(
            children: [
              const Text(
                'Vamos encontrar o imóvel certo para si?',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 30,
                  fontWeight: FontWeight.w700,
                  height: 1.2,
                ),
              ),
              const SizedBox(height: 12),
              Text(
                'Conte-nos o que procura e a nossa equipa apresenta-lhe as '
                'melhores opções disponíveis.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: Colors.white.withValues(alpha: 0.72),
                  fontSize: 14.5,
                  height: 1.6,
                ),
              ),
              const SizedBox(height: 24),
              FilledButton.icon(
                onPressed: () => context.go('/contacto'),
                icon: const Icon(Icons.phone_in_talk_outlined, size: 18),
                label: const Text('Falar com a nossa equipa'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
