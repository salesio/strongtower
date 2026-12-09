import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../utils/responsive.dart';
import 'app_network_image.dart';

class PageBanner extends StatelessWidget {
  const PageBanner({
    super.key,
    required this.eyebrow,
    required this.title,
    this.subtitle,
    this.imageUrl,
  });

  final String eyebrow;
  final String title;
  final String? subtitle;
  final String? imageUrl;

  @override
  Widget build(BuildContext context) {
    final isMobile = context.isMobile;

    final content = Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 1280),
        child: Padding(
          padding: EdgeInsets.symmetric(
            horizontal: isMobile ? 20 : 32,
            vertical: isMobile ? 42 : 64,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                eyebrow.toUpperCase(),
                style: const TextStyle(
                  color: AppColors.primary,
                  fontSize: 11.5,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 2.6,
                ),
              ),
              const SizedBox(height: 12),
              ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 760),
                child: Text(
                  title,
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: isMobile ? 32 : 44,
                    fontWeight: FontWeight.w700,
                    height: 1.12,
                    letterSpacing: -0.6,
                  ),
                ),
              ),
              if (subtitle != null) ...[
                const SizedBox(height: 14),
                ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 660),
                  child: Text(
                    subtitle!,
                    style: TextStyle(
                      color: Colors.white.withValues(alpha: 0.75),
                      fontSize: 14.5,
                      height: 1.65,
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );

    if (imageUrl == null) {
      return Container(color: AppColors.ink, child: content);
    }

    return ConstrainedBox(
      constraints: const BoxConstraints(minHeight: 280),
      child: Stack(
        children: [
          Positioned.fill(child: AppNetworkImage(url: imageUrl!)),
          Positioned.fill(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.centerLeft,
                  end: Alignment.centerRight,
                  colors: [
                    AppColors.dark.withValues(alpha: 0.94),
                    AppColors.dark.withValues(alpha: 0.7),
                  ],
                ),
              ),
            ),
          ),
          content,
        ],
      ),
    );
  }
}
