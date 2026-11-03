import 'package:flutter/material.dart';
import '../../core/theme/app_theme.dart';
import '../../localization/languages/lang.dart';

class EventTypeSelector extends StatelessWidget {
  final String? selectedType;
  final ValueChanged<String> onSelected;
  final String? error;

  const EventTypeSelector({
    super.key,
    required this.selectedType,
    required this.onSelected,
    this.error,
  });

  @override
  Widget build(BuildContext context) {
    final eventTypes = [
      {'key': 'wedding', 'icon': Icons.favorite_rounded},
      {'key': 'engagement', 'icon': Icons.diamond_rounded},
      {'key': 'birthday', 'icon': Icons.cake_rounded},
      {'key': 'meeting', 'icon': Icons.groups_rounded},
      {'key': 'religious', 'icon': Icons.temple_hindu_rounded},
      {'key': 'other', 'icon': Icons.more_horiz_rounded},
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // ── Grid of event types ──────────────
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 3,
            crossAxisSpacing: 10,
            mainAxisSpacing: 10,
            childAspectRatio: 1.1,
          ),
          itemCount: eventTypes.length,
          itemBuilder: (context, index) {
            final type = eventTypes[index];
            final key = type['key'] as String;
            final icon = type['icon'] as IconData;
            final isSelected = selectedType == key;

            return GestureDetector(
              onTap: () => onSelected(key),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                decoration: BoxDecoration(
                  color: isSelected
                      ? AppColors.primary.withOpacity(0.1)
                      : AppColors.background,
                  borderRadius: AppRadius.mediumBR,
                  border: Border.all(
                    color: isSelected
                        ? AppColors.primary
                        : AppColors.border,
                    width: isSelected ? 2 : 1,
                  ),
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      icon,
                      size: 28,
                      color: isSelected
                          ? AppColors.primary
                          : AppColors.textSecondary,
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    Text(
                      lang(key),
                      style: AppTextStyles.caption.copyWith(
                        color: isSelected
                            ? AppColors.primary
                            : AppColors.textPrimary,
                        fontWeight: isSelected
                            ? FontWeight.w600
                            : FontWeight.w400,
                        fontSize: 13,
                      ),
                      textAlign: TextAlign.center,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
            );
          },
        ),

        // ── Error Text ───────────────────────
        if (error != null) ...[
          const SizedBox(height: AppSpacing.sm),
          Padding(
            padding: const EdgeInsets.only(left: AppSpacing.sm),
            child: Text(
              error!,
              style: AppTextStyles.caption.copyWith(
                color: AppColors.error,
              ),
            ),
          ),
        ],
      ],
    );
  }
}