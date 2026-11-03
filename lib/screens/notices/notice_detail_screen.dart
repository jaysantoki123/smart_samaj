import 'package:flutter/material.dart';
import '../../models/home_data.dart';
import '../../core/theme/app_theme.dart';

class NoticeDetailScreen extends StatelessWidget {
  final Notice notice;

  const NoticeDetailScreen({
    super.key,
    required this.notice,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.scaffoldBackground,
      appBar: AppBar(
        title: const Text('સૂચનાની વિગતો'),
        backgroundColor:AppColors.primary,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(
          AppSpacing.pagePadding,
        ),
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.all(22),
          decoration: BoxDecoration(
            color: AppColors.background,
            borderRadius: AppRadius.cardBR,
            border: Border.all(
              color: notice.isPinned
                  ? AppColors.warning.withOpacity(0.35)
                  : AppColors.border,
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(
                notice.isPinned
                    ? Icons.campaign_rounded
                    : Icons.notifications_rounded,
                size: 38,
                color: notice.isPinned
                    ? AppColors.warning
                    : AppColors.info,
              ),
              const SizedBox(height: 20),
              Text(
                notice.title,
                style: AppTextStyles.sectionTitle,
              ),
              if (notice.isPinned) ...[
                const SizedBox(height: 12),
                Chip(
                  label: const Text('મહત્વપૂર્ણ સૂચના'),
                  backgroundColor:
                      AppColors.warning.withOpacity(0.12),
                ),
              ],
              const SizedBox(height: 20),
              Text(
                notice.content,
                style: AppTextStyles.body.copyWith(
                  height: 1.7,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}