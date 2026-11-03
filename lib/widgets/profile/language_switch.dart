import 'package:flutter/material.dart';
import '../../core/theme/app_theme.dart';
import '../../localization/languages/lang.dart';
import '../../localization/languages/app_locale.dart';

class LanguageSwitch extends StatefulWidget {
  const LanguageSwitch({super.key});

  @override
  State<LanguageSwitch> createState() => _LanguageSwitchState();
}

class _LanguageSwitchState extends State<LanguageSwitch> {
  final AppLocale _appLocale = AppLocale();

  @override
  void initState() {
    super.initState();
    _appLocale.addListener(_onLanguageChanged);
  }

  void _onLanguageChanged() {
    setState(() {});
  }

  @override
  void dispose() {
    _appLocale.removeListener(_onLanguageChanged);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isGujarati = _appLocale.isGujarati;

    return Container(
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        color: AppColors.background,
        borderRadius: AppRadius.cardBR,
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Title
          Row(
            children: [
              const Icon(
                Icons.language_rounded,
                color: AppColors.primary,
                size: 22,
              ),
              const SizedBox(width: AppSpacing.sm),
              Text(
                lang('change_language'),
                style: AppTextStyles.cardTitle,
              ),
            ],
          ),

          const SizedBox(height: AppSpacing.lg),

          // Language options
          Row(
            children: [
              // Gujarati
              Expanded(
                child: _buildLanguageOption(
                  label: lang('gujarati'),
                  subLabel: 'ગુજરાતી',
                  isSelected: isGujarati,
                  onTap: () {
                    _appLocale.changeLanguage(AppLanguage.gujarati);
                  },
                ),
              ),

              const SizedBox(width: AppSpacing.md),

              // English
              Expanded(
                child: _buildLanguageOption(
                  label: lang('english'),
                  subLabel: 'English',
                  isSelected: !isGujarati,
                  onTap: () {
                    _appLocale.changeLanguage(AppLanguage.english);
                  },
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildLanguageOption({
    required String label,
    required String subLabel,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(
          vertical: AppSpacing.md,
        ),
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
          children: [
            // Radio indicator
            Container(
              width: 22,
              height: 22,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color:
                      isSelected ? AppColors.primary : AppColors.border,
                  width: 2,
                ),
                color: isSelected
                    ? AppColors.primary
                    : Colors.transparent,
              ),
              child: isSelected
                  ? const Icon(
                      Icons.check_rounded,
                      size: 14,
                      color: AppColors.textOnPrimary,
                    )
                  : null,
            ),

            const SizedBox(height: AppSpacing.sm),

            Text(
              label,
              style: AppTextStyles.body.copyWith(
                fontWeight:
                    isSelected ? FontWeight.w600 : FontWeight.w400,
                color: isSelected
                    ? AppColors.primary
                    : AppColors.textPrimary,
              ),
            ),

            if (label != subLabel) ...[
              const SizedBox(height: 2),
              Text(
                subLabel,
                style: AppTextStyles.caption.copyWith(
                  color: isSelected
                      ? AppColors.primary.withOpacity(0.7)
                      : AppColors.textSecondary,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}