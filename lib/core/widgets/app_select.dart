import 'package:flutter/material.dart';

import '../theme/app_colors.dart';

class AppSelectOption {
  const AppSelectOption(this.value, this.label);

  final String value;
  final String label;
}

class AppSelect extends StatelessWidget {
  const AppSelect({
    super.key,
    required this.value,
    required this.options,
    required this.onChanged,
    this.hint = 'Selecionar',
    this.icon,
  });

  final String value;
  final List<AppSelectOption> options;
  final ValueChanged<String> onChanged;
  final String hint;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final hasValue = options.any((option) => option.value == value);
    return Container(
      height: 54,
      padding: const EdgeInsets.symmetric(horizontal: 14),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.line),
      ),
      child: Row(
        children: [
          if (icon != null) ...[
            Icon(icon, size: 18, color: AppColors.muted),
            const SizedBox(width: 10),
          ],
          Expanded(
            child: DropdownButtonHideUnderline(
              child: DropdownButton<String>(
                value: hasValue ? value : null,
                isExpanded: true,
                hint: Text(
                  hint,
                  style: const TextStyle(
                    color: AppColors.muted,
                    fontSize: 14,
                  ),
                ),
                icon: const Icon(
                  Icons.keyboard_arrow_down_rounded,
                  color: AppColors.inkSoft,
                ),
                borderRadius: BorderRadius.circular(12),
                items: [
                  for (final option in options)
                    DropdownMenuItem<String>(
                      value: option.value,
                      child: Text(
                        option.label,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 14,
                          color: AppColors.ink,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                ],
                onChanged: (value) {
                  if (value != null) onChanged(value);
                },
              ),
            ),
          ),
        ],
      ),
    );
  }
}
