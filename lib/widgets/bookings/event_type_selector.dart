import 'package:flutter/material.dart';
import '../../core/theme/app_theme.dart';
import '../../localization/languages/lang.dart';
import '../../models/booking_api_models.dart';

class EventTypeSelector extends StatelessWidget {
  final List<BookingEventType> eventTypes;
  final BookingEventType? selectedType;
  final ValueChanged<BookingEventType> onSelected;
  final String? error;

  const EventTypeSelector({
    super.key,
    required this.eventTypes,
    required this.selectedType,
    required this.onSelected,
    this.error,
  });

  IconData _getIcon(String name) {
    final value = name.toLowerCase();

    if (value.contains('wedding') || value.contains('લગ્ન')) {
      return Icons.favorite_rounded;
    }
    if (value.contains('engagement') || value.contains('સગાઈ')) {
      return Icons.diamond_rounded;
    }
    if (value.contains('birthday') || value.contains('જન્મદિવસ')) {
      return Icons.cake_rounded;
    }
    if (value.contains('meeting') || value.contains('બેઠક') || value.contains('મીટિંગ')) {
      return Icons.groups_rounded;
    }
    if (value.contains('religious') || value.contains('ધાર્મિક') || value.contains('પૂજા')) {
      return Icons.temple_hindu_rounded;
    }

    return Icons.more_horiz_rounded;
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (eventTypes.isEmpty)
          const Text('No event types available')
        else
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
              final event = eventTypes[index];

              final isSelected = selectedType?.id == event.id;

              return GestureDetector(
                onTap: () => onSelected(event),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  decoration: BoxDecoration(
                    color: isSelected
                        ? AppColors.primary.withOpacity(0.1)
                        : AppColors.background,
                    borderRadius: AppRadius.mediumBR,
                    border: Border.all(
                      color: isSelected ? AppColors.primary : AppColors.border,
                      width: isSelected ? 2 : 1,
                    ),
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        _getIcon(event.name),
                        size: 28,
                        color: isSelected
                            ? AppColors.primary
                            : AppColors.textSecondary,
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 4),
                        child: Text(
                          event.name,
                          textAlign: TextAlign.center,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: AppTextStyles.caption.copyWith(
                            color: isSelected
                                ? AppColors.primary
                                : AppColors.textPrimary,
                            fontWeight: isSelected
                                ? FontWeight.w600
                                : FontWeight.w400,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),

        if (error != null) ...[
          const SizedBox(height: AppSpacing.sm),
          Text(
            error!,
            style: AppTextStyles.caption.copyWith(color: AppColors.error),
          ),
        ],
      ],
    );
  }
}
