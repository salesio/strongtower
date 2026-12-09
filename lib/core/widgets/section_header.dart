import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../utils/responsive.dart';

class SectionHeader extends StatelessWidget {
  const SectionHeader({
    super.key,
    this.eyebrow,
    required this.title,
    this.subtitle,
    this.trailing,
    this.center = false,
  });

  final String? eyebrow;
  final String title;
  final String? subtitle;
  final Widget? trailing;
  final bool center;

  @override
  Widget build(BuildContext context) {
    final textAlign = center ? TextAlign.center : TextAlign.start;
    final alignment =
        center ? CrossAxisAlignment.center : CrossAxisAlignment.start;

    return LayoutBuilder(
      builder: (context, constraints) {
        // Em ecrãs estreitos (telemóvel/tablet ou janela dividida) o botão
        // da direita espremia o título/subtítulo para uma coluna estreita.
        // A partir de ~760px de largura útil, empilhamos por baixo.
        final stackTrailing = center || constraints.maxWidth < 760;

        final heading = Column(
          crossAxisAlignment: alignment,
          children: [
            if (eyebrow != null) ...[
              Text(
                eyebrow!.toUpperCase(),
                textAlign: textAlign,
                style: const TextStyle(
                  color: AppColors.primaryDark,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 2.2,
                  fontSize: 12,
                ),
              ),
              const SizedBox(height: 12),
            ],
            Text(
              title,
              textAlign: textAlign,
              style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                    fontSize: context.isMobile ? 28 : 38,
                  ),
            ),
            if (subtitle != null) ...[
              const SizedBox(height: 12),
              ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 640),
                child: Text(
                  subtitle!,
                  textAlign: textAlign,
                  style: TextStyle(
                    color: AppColors.muted,
                    fontSize: context.isMobile ? 15 : 16,
                    height: 1.6,
                  ),
                ),
              ),
            ],
          ],
        );

        if (trailing == null || stackTrailing) {
          return Column(
            crossAxisAlignment: alignment,
            children: [
              heading,
              if (trailing != null) ...[
                const SizedBox(height: 14),
                trailing!,
              ],
            ],
          );
        }

        return Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Expanded(child: heading),
            const SizedBox(width: 24),
            Padding(
              padding: const EdgeInsets.only(bottom: 2),
              child: trailing!,
            ),
          ],
        );
      },
    );
  }
}
