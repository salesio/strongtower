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
    final alignment = center ? CrossAxisAlignment.center : CrossAxisAlignment.start;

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
              style: const TextStyle(
                color: AppColors.muted,
                fontSize: 16,
                height: 1.6,
              ),
            ),
          ),
        ],
      ],
    );

    if (trailing == null || center) {
      return Column(
        crossAxisAlignment: alignment,
        children: [
          heading,
          if (trailing != null) ...[
            const SizedBox(height: 18),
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
        trailing!,
      ],
    );
  }
}
