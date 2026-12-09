import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';

import '../models/agent.dart';
import '../theme/app_colors.dart';

/// Foto de perfil do agente num container **quadrado com cantos
/// arredondados** e moldura âmbar. Sem foto (ou se a foto falhar),
/// mostra as iniciais sobre fundo suave.
class AgentAvatar extends StatelessWidget {
  const AgentAvatar({
    super.key,
    required this.agent,
    this.size = 56,
    this.radius = 14,
    this.showBorder = true,
  });

  final Agent agent;
  final double size;
  final double radius;
  final bool showBorder;

  @override
  Widget build(BuildContext context) {
    final photoUrl = agent.photoUrl;

    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: AppColors.primarySoft,
        borderRadius: BorderRadius.circular(radius + 2),
        border: showBorder
            ? Border.all(color: AppColors.primary, width: 1.25)
            : null,
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(radius),
        child: (photoUrl == null || photoUrl.isEmpty)
            ? _initials()
            : photoUrl.startsWith('http')
            ? CachedNetworkImage(
                imageUrl: photoUrl,
                fit: BoxFit.cover,
                width: size,
                height: size,
                fadeInDuration: const Duration(milliseconds: 200),
                placeholder: (context, url) => _initials(),
                errorWidget: (context, url, error) => _initials(),
              )
            : Image.asset(
                photoUrl,
                fit: BoxFit.cover,
                width: size,
                height: size,
                errorBuilder: (context, error, stackTrace) => _initials(),
              ),
      ),
    );
  }

  Widget _initials() {
    return Container(
      color: AppColors.primarySoft,
      alignment: Alignment.center,
      child: Text(
        agent.initials,
        style: TextStyle(
          color: AppColors.primaryDark,
          fontWeight: FontWeight.w800,
          fontSize: size * 0.34,
        ),
      ),
    );
  }
}
