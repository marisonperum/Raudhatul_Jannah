import 'package:flutter/material.dart';

import '../../domain/entities/poll_entity_v2.dart';

class PollOptionCardV2 extends StatelessWidget {
  final PollOptionV2 option;
  final bool isSelected;
  final bool allowMultiple;
  final VoidCallback onTap;

  const PollOptionCardV2({
    super.key,
    required this.option,
    required this.isSelected,
    required this.allowMultiple,
    required this.onTap,
  });

  String _getFriendlyLabel(String originalText) {
    final lower = originalText.toLowerCase().trim();
    if (lower == 'setuju') return 'Saya Mendukung';
    if (lower == 'ragu' || lower == 'pertimbangan' || lower == 'netral') {
      return 'Perlu Pertimbangan';
    }
    if (lower == 'tidak setuju' || lower == 'belum setuju') {
      return 'Belum Setuju';
    }
    return originalText;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return AnimatedContainer(
      duration: const Duration(milliseconds: 220),
      curve: Curves.easeOut,
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: isSelected
            ? colors.primary.withValues(alpha: 0.1)
            : colors.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: isSelected ? colors.primary : colors.outlineVariant,
          width: isSelected ? 1.8 : 1,
        ),
        boxShadow: [
          if (isSelected)
            BoxShadow(
              color: colors.primary.withValues(alpha: 0.15),
              blurRadius: 14,
              offset: const Offset(0, 4),
            ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(18),
        child: InkWell(
          borderRadius: BorderRadius.circular(18),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
            child: Row(
              children: [
                AnimatedContainer(
                  duration: const Duration(milliseconds: 180),
                  width: 24,
                  height: 24,
                  decoration: BoxDecoration(
                    shape: allowMultiple ? BoxShape.rectangle : BoxShape.circle,
                    borderRadius:
                        allowMultiple ? BorderRadius.circular(8) : null,
                    color: isSelected ? colors.primary : Colors.transparent,
                    border: Border.all(
                      color: isSelected ? colors.primary : colors.outline,
                      width: 1.8,
                    ),
                  ),
                  child: isSelected
                      ? Icon(Icons.check_rounded,
                          size: 16, color: colors.onPrimary)
                      : null,
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Text(
                    _getFriendlyLabel(option.optionText),
                    style: theme.textTheme.bodyLarge?.copyWith(
                      fontWeight:
                          isSelected ? FontWeight.w800 : FontWeight.w600,
                      color: isSelected ? colors.primary : colors.onSurface,
                    ),
                  ),
                ),
                if (isSelected) ...[
                  const SizedBox(width: 8),
                  Icon(Icons.verified_rounded, color: colors.primary, size: 20),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
