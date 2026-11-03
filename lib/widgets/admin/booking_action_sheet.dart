import 'package:flutter/material.dart';
import '../../core/theme/app_theme.dart';
import '../../localization/languages/lang.dart';

class BookingActionSheet extends StatefulWidget {
  final bool isApprove;
  final VoidCallback onConfirm;
  final ValueChanged<String>? onNoteChanged;

  const BookingActionSheet({
    super.key,
    required this.isApprove,
    required this.onConfirm,
    this.onNoteChanged,
  });

  @override
  State<BookingActionSheet> createState() => _BookingActionSheetState();
}

class _BookingActionSheetState extends State<BookingActionSheet> {
  final _noteController = TextEditingController();
  final _reasonController = TextEditingController();
  bool _isLoading = false;

  @override
  void dispose() {
    _noteController.dispose();
    _reasonController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final color =
        widget.isApprove ? AppColors.success : AppColors.error;
    final icon = widget.isApprove
        ? Icons.check_circle_rounded
        : Icons.cancel_rounded;
    final title =
        widget.isApprove ? lang('approve') : lang('reject');
    final confirmMsg = widget.isApprove
        ? lang('approve_confirm')
        : lang('reject_confirm');

    return Container(
      padding: const EdgeInsets.all(AppSpacing.xl),
      decoration: const BoxDecoration(
        color: AppColors.background,
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(24),
        ),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Handle bar
          Center(
            child: Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: AppColors.border,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),

          const SizedBox(height: AppSpacing.xl),

          // Icon + Title
          Row(
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: color.withOpacity(0.1),
                  shape: BoxShape.circle,
                ),
                child: Icon(icon, color: color, size: 28),
              ),
              const SizedBox(width: AppSpacing.md),
              Text(
                title,
                style: AppTextStyles.sectionTitle.copyWith(
                  color: color,
                ),
              ),
            ],
          ),

          const SizedBox(height: AppSpacing.lg),

          // Confirm message
          Text(confirmMsg, style: AppTextStyles.body),

          const SizedBox(height: AppSpacing.xl),

          // Reason (for reject only)
          if (!widget.isApprove) ...[
            Text(
              lang('reject_reason'),
              style: AppTextStyles.body.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: AppSpacing.sm),
            TextField(
              controller: _reasonController,
              maxLines: 2,
              style: AppTextStyles.body,
              decoration: InputDecoration(
                hintText: lang('enter_reason'),
              ),
            ),
            const SizedBox(height: AppSpacing.lg),
          ],

          // Admin note
          Text(
            lang('admin_note'),
            style: AppTextStyles.body.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          TextField(
            controller: _noteController,
            maxLines: 2,
            style: AppTextStyles.body,
            decoration: InputDecoration(
              hintText: lang('enter_admin_note'),
            ),
          ),

          const SizedBox(height: AppSpacing.xl),

          // Action buttons
          Row(
            children: [
              // Cancel
              Expanded(
                child: SizedBox(
                  height: AppSize.buttonHeight,
                  child: OutlinedButton(
                    onPressed: () => Navigator.pop(context),
                    child: Text(
                      lang('cancel'),
                      style: AppTextStyles.buttonTextSecondary,
                    ),
                  ),
                ),
              ),

              const SizedBox(width: AppSpacing.md),

              // Confirm
              Expanded(
                child: SizedBox(
                  height: AppSize.buttonHeight,
                  child: ElevatedButton(
                    onPressed: _isLoading
                        ? null
                        : () async {
                            setState(() => _isLoading = true);
                            await Future.delayed(
                              const Duration(seconds: 1),
                            );
                            if (!mounted) return;
                            widget.onNoteChanged
                                ?.call(_noteController.text);
                            widget.onConfirm();
                            Navigator.pop(context);
                          },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: color,
                    ),
                    child: _isLoading
                        ? const SizedBox(
                            width: 22,
                            height: 22,
                            child: CircularProgressIndicator(
                              strokeWidth: 2.5,
                              valueColor:
                                  AlwaysStoppedAnimation<Color>(
                                AppColors.textOnPrimary,
                              ),
                            ),
                          )
                        : Text(
                            title,
                            style: AppTextStyles.buttonText,
                          ),
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: AppSpacing.lg),
        ],
      ),
    );
  }
}