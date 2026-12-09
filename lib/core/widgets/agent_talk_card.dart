import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../models/agent.dart';
import '../theme/app_colors.dart';
import 'agent_avatar.dart';

/// Cartão “Fale com o Agente”: texto à esquerda e, **do lado
/// direito**, a foto do agente num quadrado de cantos arredondados.
/// Tocar abre o WhatsApp do agente.
class AgentTalkCard extends StatelessWidget {
  const AgentTalkCard({super.key, required this.agent});

  final Agent agent;

  String get _surname {
    final parts = agent.name.trim().split(RegExp(r'\s+'));
    return parts.length > 1 ? parts.last : agent.name;
  }

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white.withValues(alpha: 0.10),
      borderRadius: BorderRadius.circular(18),
      child: InkWell(
        onTap: () => launchUrl(Uri.parse(agent.whatsappLink)),
        borderRadius: BorderRadius.circular(18),
        child: Container(
          padding: const EdgeInsets.fromLTRB(18, 13, 13, 13),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: Colors.white.withValues(alpha: 0.22)),
          ),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      'Fale com o Agente $_surname',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 16.5,
                        fontWeight: FontWeight.w800,
                        height: 1.2,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${agent.role} · resposta rápida no WhatsApp',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: Colors.white.withValues(alpha: 0.75),
                        fontSize: 12.5,
                        height: 1.35,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 14),
              AgentAvatar(agent: agent, size: 58, radius: 14),
            ],
          ),
        ),
      ),
    );
  }
}

/// Versão compacta para a barra superior: o mesmo texto com o avatar
/// quadrado à direita, ou só o avatar quando não há espaço (telemóvel).
class AgentTalkPill extends StatelessWidget {
  const AgentTalkPill({super.key, required this.agent, this.compact = false});

  final Agent agent;
  final bool compact;

  String get _surname {
    final parts = agent.name.trim().split(RegExp(r'\s+'));
    return parts.length > 1 ? parts.last : agent.name;
  }

  @override
  Widget build(BuildContext context) {
    final avatar = AgentAvatar(
      agent: agent,
      size: compact ? 40 : 36,
      radius: compact ? 12 : 10,
    );

    final content = compact
        ? avatar
        : Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'Fale com o Agente $_surname',
                style: const TextStyle(
                  color: AppColors.ink,
                  fontSize: 13.5,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(width: 12),
              avatar,
            ],
          );

    return Tooltip(
      message: 'Fale com o Agente $_surname',
      child: Material(
        color: compact ? Colors.transparent : AppColors.canvas,
        borderRadius: BorderRadius.circular(14),
        child: InkWell(
          onTap: () => launchUrl(Uri.parse(agent.whatsappLink)),
          borderRadius: BorderRadius.circular(14),
          child: Container(
            padding: compact
                ? EdgeInsets.zero
                : const EdgeInsets.fromLTRB(16, 7, 7, 7),
            decoration: compact
                ? null
                : BoxDecoration(
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: AppColors.line),
                  ),
            child: content,
          ),
        ),
      ),
    );
  }
}
