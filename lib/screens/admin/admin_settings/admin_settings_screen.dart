import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../../core/theme/app_theme.dart';
import '../../../localization/languages/lang.dart';
import '../../../localization/languages/app_locale.dart';
import '../../../widgets/profile/profile_menu_item.dart';
import '../../../widgets/profile/language_switch.dart';
import '../../../screens/login_screen.dart';
import '../../../screens/main_shell.dart';
import '../../../models/admin_models.dart';

class AdminSettingsScreen extends StatefulWidget {
  const AdminSettingsScreen({super.key});

  @override
  State<AdminSettingsScreen> createState() => _AdminSettingsScreenState();
}

class _AdminSettingsScreenState extends State<AdminSettingsScreen> {
  final _appLocale = AppLocale();

  // ── Hall Data (will come from DB) ──────────
  String _hallName = 'શ્રી પાટીદાર સમાજ ભવન';
  int _hallCapacity = 500;

  // ── Blocked Dates ──────────────────────────
  final List<BlockedDate> _blockedDates = [
    BlockedDate(
      id: 'BD001',
      fromDate: DateTime.now().add(const Duration(days: 10)),
      toDate: DateTime.now().add(const Duration(days: 12)),
      reason: 'જાળવણી કાર્ય - પાણીની ટાંકી સફાઈ',
    ),
    BlockedDate(
      id: 'BD002',
      fromDate: DateTime.now().add(const Duration(days: 30)),
      toDate: DateTime.now().add(const Duration(days: 30)),
      reason: 'દિવાળી રજા',
    ),
  ];

  // ── Notices ────────────────────────────────
  final List<NoticeItem> _notices = [
    NoticeItem(
      id: 'N001',
      title: 'દિવાળી રજા',
      description: '1 નવે. - 5 નવે. હોલ બંધ રહેશે',
      type: NoticeType.holiday,
      createdAt: DateTime.now().subtract(const Duration(days: 2)),
    ),
    NoticeItem(
      id: 'N002',
      title: 'જાળવણી કાર્ય',
      description: '10 ડિસે. પાણીની ટાંકી સફાઈ',
      type: NoticeType.maintenance,
      createdAt: DateTime.now().subtract(const Duration(days: 5)),
    ),
    NoticeItem(
      id: 'N003',
      title: 'નવો નિયમ',
      description: 'બુકિંગ 7 દિવસ પહેલા કરવું ફરજિયાત',
      type: NoticeType.important,
      createdAt: DateTime.now().subtract(const Duration(days: 10)),
    ),
  ];

  @override
  void initState() {
    super.initState();
    _appLocale.addListener(_onLocaleChanged);
  }

  @override
  void dispose() {
    _appLocale.removeListener(_onLocaleChanged);
    super.dispose();
  }

  void _onLocaleChanged() {
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.scaffoldBackground,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppSpacing.pagePadding),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // ── Top Bar ────────────────────
              Text(
                lang('settings'),
                style: AppTextStyles.sectionTitle,
              ),

              const SizedBox(height: AppSpacing.xl),

              // ── Language Switch ────────────
              const LanguageSwitch(),

              const SizedBox(height: AppSpacing.sectionGap),

              // ── Hall Settings ──────────────
              _buildSectionTitle(lang('hall_settings')),
              const SizedBox(height: AppSpacing.md),
              _buildHallSettings(),

              const SizedBox(height: AppSpacing.sectionGap),

              // ── Blocked Dates ──────────────
              _buildSectionTitle(lang('blocked_dates')),
              const SizedBox(height: AppSpacing.md),
              _buildBlockedDatesSection(),

              const SizedBox(height: AppSpacing.sectionGap),

              // ── Notices ────────────────────
              _buildSectionTitle(lang('manage_notices')),
              const SizedBox(height: AppSpacing.md),
              _buildNoticesSection(),

              const SizedBox(height: AppSpacing.sectionGap),

              // ── Account ────────────────────
              _buildSectionTitle(lang('account')),
              const SizedBox(height: AppSpacing.md),
              _buildAccountSection(),

              const SizedBox(height: AppSpacing.xl),

              // ── Switch to User Mode ────────
              SizedBox(
                width: double.infinity,
                height: AppSize.buttonHeight,
                child: OutlinedButton.icon(
                  onPressed: () {
                    Navigator.of(context).pushAndRemoveUntil(
                      MaterialPageRoute(
                        builder: (_) => const MainShell(),
                      ),
                      (route) => false,
                    );
                  },
                  icon: const Icon(
                    Icons.swap_horiz_rounded,
                    color: AppColors.primary,
                  ),
                  label: Text(
                    lang('switch_to_user'),
                    style: AppTextStyles.buttonTextSecondary,
                  ),
                ),
              ),

              const SizedBox(height: AppSpacing.lg),

              // ── Logout ─────────────────────
              SizedBox(
                width: double.infinity,
                height: AppSize.buttonHeight,
                child: OutlinedButton.icon(
                  onPressed: () => _showLogoutDialog(),
                  icon: const Icon(
                    Icons.logout_rounded,
                    color: AppColors.error,
                  ),
                  label: Text(
                    lang('admin_logout'),
                    style: AppTextStyles.buttonTextSecondary
                        .copyWith(color: AppColors.error),
                  ),
                  style: OutlinedButton.styleFrom(
                    side: const BorderSide(color: AppColors.error),
                  ),
                ),
              ),

              const SizedBox(height: AppSpacing.xl),

              // ── Footer ─────────────────────
              Center(
                child: Column(
                  children: [
                    Text(
                      lang('app_name'),
                      style: AppTextStyles.cardTitle.copyWith(
                        color: AppColors.primary,
                      ),
                    ),
                    Text(
                      '${lang('app_version')}: 1.0.0',
                      style: AppTextStyles.caption,
                    ),
                  ],
                ),
              ),

              const SizedBox(height: AppSpacing.xl),
            ],
          ),
        ),
      ),
    );
  }

  // ═══════════════════════════════════════════
  // SECTION TITLE
  // ═══════════════════════════════════════════
  Widget _buildSectionTitle(String title) {
    return Text(
      title,
      style: AppTextStyles.secondaryText.copyWith(
        fontWeight: FontWeight.w600,
        color: AppColors.textPrimary,
      ),
    );
  }

  // ═══════════════════════════════════════════
  // HALL SETTINGS SECTION
  // ═══════════════════════════════════════════
  Widget _buildHallSettings() {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.background,
        borderRadius: AppRadius.cardBR,
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        children: [
          ProfileMenuItem(
            icon: Icons.business_rounded,
            label: lang('hall_name'),
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  _hallName,
                  style: AppTextStyles.caption.copyWith(
                    color: AppColors.primary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(width: AppSpacing.xs),
                const Icon(
                  Icons.edit_rounded,
                  size: 16,
                  color: AppColors.primary,
                ),
              ],
            ),
            onTap: () => _showEditHallNameDialog(),
          ),
          ProfileMenuItem(
            icon: Icons.people_rounded,
            label: lang('hall_capacity'),
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  '$_hallCapacity ${lang('persons')}',
                  style: AppTextStyles.caption.copyWith(
                    color: AppColors.primary,
                  ),
                ),
                const SizedBox(width: AppSpacing.xs),
                const Icon(
                  Icons.edit_rounded,
                  size: 16,
                  color: AppColors.primary,
                ),
              ],
            ),
            showDivider: false,
            onTap: () => _showEditCapacityDialog(),
          ),
        ],
      ),
    );
  }

  // ═══════════════════════════════════════════
  // BLOCKED DATES SECTION
  // ═══════════════════════════════════════════
  Widget _buildBlockedDatesSection() {
    return Column(
      children: [
        // Add new block button
        GestureDetector(
          onTap: () => _showBlockDateDialog(),
          child: Container(
            width: double.infinity,
            padding: const EdgeInsets.all(AppSpacing.lg),
            decoration: BoxDecoration(
              color: AppColors.error.withValues(alpha: 0.05),
              borderRadius: AppRadius.cardBR,
              border: Border.all(
                color: AppColors.error.withValues(alpha: 0.2),
              ),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(
                    color: AppColors.error.withValues(alpha: 0.1),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.add_rounded,
                    color: AppColors.error,
                    size: 22,
                  ),
                ),
                const SizedBox(width: AppSpacing.md),
                Text(
                  lang('block_new_date'),
                  style: AppTextStyles.body.copyWith(
                    color: AppColors.error,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ),

        const SizedBox(height: AppSpacing.md),

        // List of blocked dates
        if (_blockedDates.isEmpty)
          _buildEmptyState(
            icon: Icons.event_available_rounded,
            message: lang('no_blocked_dates'),
            color: AppColors.success,
          )
        else
          ..._blockedDates.map((bd) => _buildBlockedDateCard(bd)),
      ],
    );
  }

  Widget _buildBlockedDateCard(BlockedDate blockedDate) {
    return Container(
      margin: const EdgeInsets.only(bottom: AppSpacing.md),
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        color: AppColors.background,
        borderRadius: AppRadius.cardBR,
        border: Border.all(
          color: AppColors.error.withValues(alpha: 0.2),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.03),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          // Date icon
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: AppColors.error.withValues(alpha: 0.1),
              borderRadius: AppRadius.smallBR,
            ),
            child: const Icon(
              Icons.block_rounded,
              color: AppColors.error,
              size: 24,
            ),
          ),

          const SizedBox(width: AppSpacing.md),

          // Info
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  blockedDate.dateDisplay,
                  style: AppTextStyles.cardTitle.copyWith(
                    color: AppColors.error,
                  ),
                ),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  blockedDate.reason,
                  style: AppTextStyles.secondaryText,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),

          // Delete button
          GestureDetector(
            onTap: () => _showUnblockDialog(blockedDate),
            child: Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: AppColors.error.withValues(alpha: 0.1),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.delete_outline_rounded,
                color: AppColors.error,
                size: 20,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ═══════════════════════════════════════════
  // NOTICES SECTION
  // ═══════════════════════════════════════════
  Widget _buildNoticesSection() {
    return Column(
      children: [
        // Add Notice Button
        GestureDetector(
          onTap: () => _showAddNoticeDialog(),
          child: Container(
            width: double.infinity,
            padding: const EdgeInsets.all(AppSpacing.lg),
            decoration: BoxDecoration(
              color: AppColors.primary.withValues(alpha: 0.05),
              borderRadius: AppRadius.cardBR,
              border: Border.all(
                color: AppColors.primary.withValues(alpha: 0.2),
              ),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(
                    color: AppColors.primary.withValues(alpha: 0.1),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.campaign_rounded,
                    color: AppColors.primary,
                    size: 22,
                  ),
                ),
                const SizedBox(width: AppSpacing.md),
                Text(
                  lang('add_notice'),
                  style: AppTextStyles.body.copyWith(
                    color: AppColors.primary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ),

        const SizedBox(height: AppSpacing.md),

        // List of notices
        if (_notices.isEmpty)
          _buildEmptyState(
            icon: Icons.notifications_off_outlined,
            message: lang('no_notices'),
            color: AppColors.textSecondary,
          )
        else
          ..._notices.map((n) => _buildNoticeCard(n)),
      ],
    );
  }

  Widget _buildNoticeCard(NoticeItem notice) {
    Color typeColor;
    IconData typeIcon;

    switch (notice.type) {
      case NoticeType.holiday:
        typeColor = AppColors.error;
        typeIcon = Icons.beach_access_rounded;
        break;
      case NoticeType.maintenance:
        typeColor = AppColors.warning;
        typeIcon = Icons.build_rounded;
        break;
      case NoticeType.important:
        typeColor = AppColors.info;
        typeIcon = Icons.priority_high_rounded;
        break;
      case NoticeType.info:
        typeColor = AppColors.primary;
        typeIcon = Icons.info_outline_rounded;
        break;
    }

    return Container(
      margin: const EdgeInsets.only(bottom: AppSpacing.md),
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        color: AppColors.background,
        borderRadius: AppRadius.cardBR,
        border: Border.all(color: AppColors.border),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.03),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Type Icon
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: typeColor.withValues(alpha: 0.1),
              borderRadius: AppRadius.smallBR,
            ),
            child: Icon(
              typeIcon,
              color: typeColor,
              size: 22,
            ),
          ),

          const SizedBox(width: AppSpacing.md),

          // Content
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  notice.title,
                  style: AppTextStyles.cardTitle,
                ),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  notice.description,
                  style: AppTextStyles.body,
                ),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  notice.formattedDate,
                  style: AppTextStyles.caption,
                ),
              ],
            ),
          ),

          // Delete button
          GestureDetector(
            onTap: () => _showDeleteNoticeDialog(notice),
            child: Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: AppColors.error.withValues(alpha: 0.08),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.delete_outline_rounded,
                color: AppColors.error,
                size: 18,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ═══════════════════════════════════════════
  // ACCOUNT SECTION
  // ═══════════════════════════════════════════
  Widget _buildAccountSection() {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.background,
        borderRadius: AppRadius.cardBR,
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        children: [
          ProfileMenuItem(
            icon: Icons.phone_rounded,
            label: lang('admin_mobile'),
            trailing: Text(
              '+91 98765 43210',
              style: AppTextStyles.caption,
            ),
            onTap: () {},
          ),
          ProfileMenuItem(
            icon: Icons.lock_rounded,
            label: lang('change_password'),
            showDivider: false,
            onTap: () => _showChangePasswordDialog(),
          ),
        ],
      ),
    );
  }

  // ═══════════════════════════════════════════
  // EMPTY STATE
  // ═══════════════════════════════════════════
  Widget _buildEmptyState({
    required IconData icon,
    required String message,
    required Color color,
  }) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppSpacing.xl),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.04),
        borderRadius: AppRadius.cardBR,
        border: Border.all(
          color: color.withValues(alpha: 0.1),
        ),
      ),
      child: Column(
        children: [
          Icon(icon, size: 40, color: color.withValues(alpha: 0.5)),
          const SizedBox(height: AppSpacing.sm),
          Text(
            message,
            style: AppTextStyles.secondaryText,
          ),
        ],
      ),
    );
  }

  // ═══════════════════════════════════════════
  // DIALOGS
  // ═══════════════════════════════════════════

  /// Edit Hall Name
  void _showEditHallNameDialog() {
    final controller = TextEditingController(text: _hallName);

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Row(
          children: [
            const Icon(Icons.business_rounded,
                color: AppColors.primary, size: 24),
            const SizedBox(width: AppSpacing.sm),
            Text(lang('edit_hall_name'), style: AppTextStyles.cardTitle),
          ],
        ),
        content: TextField(
          controller: controller,
          style: AppTextStyles.body,
          autofocus: true,
          decoration: InputDecoration(
            hintText: lang('enter_hall_name'),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(lang('cancel')),
          ),
          ElevatedButton(
            onPressed: () {
              final newName = controller.text.trim();
              if (newName.isNotEmpty) {
                setState(() => _hallName = newName);
                Navigator.pop(ctx);
                _showSuccess(lang('hall_name_updated'));
              }
            },
            child: Text(lang('save'), style: AppTextStyles.buttonText),
          ),
        ],
      ),
    );
  }

  /// Edit Capacity
  void _showEditCapacityDialog() {
    final controller = TextEditingController(text: '$_hallCapacity');

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Row(
          children: [
            const Icon(Icons.people_rounded,
                color: AppColors.primary, size: 24),
            const SizedBox(width: AppSpacing.sm),
            Text(lang('edit_capacity'), style: AppTextStyles.cardTitle),
          ],
        ),
        content: TextField(
          controller: controller,
          keyboardType: TextInputType.number,
          style: AppTextStyles.body,
          autofocus: true,
          inputFormatters: [FilteringTextInputFormatter.digitsOnly],
          decoration: InputDecoration(
            hintText: lang('enter_capacity'),
            suffixText: lang('persons'),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(lang('cancel')),
          ),
          ElevatedButton(
            onPressed: () {
              final cap = int.tryParse(controller.text.trim());
              if (cap != null && cap > 0) {
                setState(() => _hallCapacity = cap);
                Navigator.pop(ctx);
                _showSuccess(lang('capacity_updated'));
              }
            },
            child: Text(lang('save'), style: AppTextStyles.buttonText),
          ),
        ],
      ),
    );
  }

  /// Block Date Dialog
  void _showBlockDateDialog() {
    DateTime? fromDate;
    DateTime? toDate;
    bool isRange = false;
    final reasonController = TextEditingController();

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) {
          return AlertDialog(
            title: Row(
              children: [
                const Icon(Icons.block_rounded,
                    color: AppColors.error, size: 24),
                const SizedBox(width: AppSpacing.sm),
                Text(lang('block_date_title'),
                    style: AppTextStyles.cardTitle),
              ],
            ),
            content: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Range switch
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(lang('date_range_booking'),
                          style: AppTextStyles.body),
                      Switch(
                        value: isRange,
                        onChanged: (val) {
                          setDialogState(() {
                            isRange = val;
                            toDate = null;
                          });
                        },
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.md),

                  // From Date / Date
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: const Icon(Icons.calendar_today_rounded,
                        color: AppColors.primary),
                    title: Text(
                      fromDate == null
                          ? lang('select_date')
                          : '${fromDate!.day}/${fromDate!.month}/${fromDate!.year}',
                      style: AppTextStyles.body,
                    ),
                    trailing: const Icon(Icons.chevron_right_rounded),
                    onTap: () async {
                      final picked = await showDatePicker(
                        context: context,
                        initialDate: DateTime.now(),
                        firstDate: DateTime.now(),
                        lastDate:
                            DateTime.now().add(const Duration(days: 365)),
                      );
                      if (picked != null) {
                        setDialogState(() {
                          fromDate = picked;
                          if (!isRange) toDate = picked;
                        });
                      }
                    },
                  ),

                  // To Date (if range)
                  if (isRange)
                    ListTile(
                      contentPadding: EdgeInsets.zero,
                      leading: const Icon(Icons.calendar_today_rounded,
                          color: AppColors.primary),
                      title: Text(
                        toDate == null
                            ? lang('select_to_date')
                            : '${toDate!.day}/${toDate!.month}/${toDate!.year}',
                        style: AppTextStyles.body,
                      ),
                      trailing: const Icon(Icons.chevron_right_rounded),
                      onTap: () async {
                        final picked = await showDatePicker(
                          context: context,
                          initialDate: fromDate ?? DateTime.now(),
                          firstDate: fromDate ?? DateTime.now(),
                          lastDate:
                              DateTime.now().add(const Duration(days: 365)),
                        );
                        if (picked != null) {
                          setDialogState(() => toDate = picked);
                        }
                      },
                    ),

                  const SizedBox(height: AppSpacing.md),

                  // Reason
                  TextField(
                    controller: reasonController,
                    style: AppTextStyles.body,
                    decoration: InputDecoration(
                      hintText: lang('block_reason_hint'),
                    ),
                  ),
                ],
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(ctx),
                child: Text(lang('cancel')),
              ),
              ElevatedButton(
                onPressed: () {
                  if (fromDate != null &&
                      reasonController.text.trim().isNotEmpty) {
                    final newBlock = BlockedDate(
                      id: 'BD${DateTime.now().millisecondsSinceEpoch}',
                      fromDate: fromDate!,
                      toDate: toDate ?? fromDate!,
                      reason: reasonController.text.trim(),
                    );
                    setState(() {
                      _blockedDates.add(newBlock);
                    });
                    Navigator.pop(ctx);
                    _showSuccess(lang('date_blocked_success'));
                  }
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.error,
                ),
                child: Text(lang('block_date_btn'),
                    style: AppTextStyles.buttonText),
              ),
            ],
          );
        },
      ),
    );
  }

  /// Unblock Date Dialog
  void _showUnblockDialog(BlockedDate blockedDate) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(lang('unblock_date_title'), style: AppTextStyles.cardTitle),
        content: Text(
          '${lang('unblock_confirm')} (${blockedDate.dateDisplay})?',
          style: AppTextStyles.body,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(lang('cancel')),
          ),
          ElevatedButton(
            onPressed: () {
              setState(() {
                _blockedDates.removeWhere((b) => b.id == blockedDate.id);
              });
              Navigator.pop(ctx);
              _showSuccess(lang('date_unblocked_success'));
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.error,
            ),
            child: Text(lang('unblock'), style: AppTextStyles.buttonText),
          ),
        ],
      ),
    );
  }

  /// Add Notice Dialog
  void _showAddNoticeDialog() {
    final titleController = TextEditingController();
    final descController = TextEditingController();
    NoticeType selectedType = NoticeType.info;

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          title: Row(
            children: [
              const Icon(Icons.campaign_rounded,
                  color: AppColors.primary, size: 24),
              const SizedBox(width: AppSpacing.sm),
              Text(lang('add_notice'), style: AppTextStyles.cardTitle),
            ],
          ),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Title
                TextField(
                  controller: titleController,
                  style: AppTextStyles.body,
                  decoration: InputDecoration(
                    hintText: lang('notice_title_hint'),
                  ),
                ),
                const SizedBox(height: AppSpacing.md),

                // Description
                TextField(
                  controller: descController,
                  style: AppTextStyles.body,
                  maxLines: 3,
                  decoration: InputDecoration(
                    hintText: lang('notice_desc_hint'),
                  ),
                ),
                const SizedBox(height: AppSpacing.md),

                // Type Dropdown
                Text(lang('notice_type'), style: AppTextStyles.caption),
                const SizedBox(height: AppSpacing.xs),
                DropdownButtonFormField<NoticeType>(
                  value: selectedType,
                  decoration: const InputDecoration(
                    contentPadding: EdgeInsets.symmetric(
                        horizontal: AppSpacing.md, vertical: AppSpacing.sm),
                  ),
                  items: NoticeType.values.map((t) {
                    String typeLabel;
                    switch (t) {
                      case NoticeType.info:
                        typeLabel = lang('notice_type_general');
                        break;
                      case NoticeType.important:
                        typeLabel = lang('notice_type_important');
                        break;
                      case NoticeType.maintenance:
                        typeLabel = lang('notice_type_maintenance');
                        break;
                      case NoticeType.holiday:
                        typeLabel = lang('notice_type_holiday');
                        break;
                    }
                    return DropdownMenuItem(
                      value: t,
                      child: Text(typeLabel, style: AppTextStyles.body),
                    );
                  }).toList(),
                  onChanged: (val) {
                    if (val != null) {
                      setDialogState(() => selectedType = val);
                    }
                  },
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: Text(lang('cancel')),
            ),
            ElevatedButton(
              onPressed: () {
                final t = titleController.text.trim();
                final d = descController.text.trim();
                if (t.isNotEmpty && d.isNotEmpty) {
                  final newNotice = NoticeItem(
                    id: 'N${DateTime.now().millisecondsSinceEpoch}',
                    title: t,
                    description: d,
                    type: selectedType,
                    createdAt: DateTime.now(),
                  );
                  setState(() {
                    _notices.insert(0, newNotice);
                  });
                  Navigator.pop(ctx);
                  _showSuccess(lang('notice_added_success'));
                }
              },
              child: Text(lang('add'), style: AppTextStyles.buttonText),
            ),
          ],
        ),
      ),
    );
  }

  /// Delete Notice Dialog
  void _showDeleteNoticeDialog(NoticeItem notice) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(lang('delete_notice_title'), style: AppTextStyles.cardTitle),
        content: Text(
          '${lang('delete_notice_confirm')} "${notice.title}"?',
          style: AppTextStyles.body,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(lang('cancel')),
          ),
          ElevatedButton(
            onPressed: () {
              setState(() {
                _notices.removeWhere((n) => n.id == notice.id);
              });
              Navigator.pop(ctx);
              _showSuccess(lang('notice_deleted_success'));
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.error,
            ),
            child: Text(lang('delete_notice'), style: AppTextStyles.buttonText),
          ),
        ],
      ),
    );
  }

  /// Change Password Dialog
  void _showChangePasswordDialog() {
    final currentPass = TextEditingController();
    final newPass = TextEditingController();
    final confirmPass = TextEditingController();

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Row(
          children: [
            const Icon(Icons.lock_rounded, color: AppColors.primary, size: 24),
            const SizedBox(width: AppSpacing.sm),
            Text(lang('change_password'), style: AppTextStyles.cardTitle),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: currentPass,
              obscureText: true,
              style: AppTextStyles.body,
              decoration: InputDecoration(
                hintText: lang('current_password'),
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            TextField(
              controller: newPass,
              obscureText: true,
              style: AppTextStyles.body,
              decoration: InputDecoration(
                hintText: lang('new_password'),
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            TextField(
              controller: confirmPass,
              obscureText: true,
              style: AppTextStyles.body,
              decoration: InputDecoration(
                hintText: lang('confirm_password'),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(lang('cancel')),
          ),
          ElevatedButton(
            onPressed: () {
              if (newPass.text == confirmPass.text && newPass.text.isNotEmpty) {
                Navigator.pop(ctx);
                _showSuccess(lang('password_changed_success'));
              }
            },
            child: Text(lang('update'), style: AppTextStyles.buttonText),
          ),
        ],
      ),
    );
  }

  /// Logout Dialog
  void _showLogoutDialog() {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(lang('logout_title'), style: AppTextStyles.cardTitle),
        content: Text(
          lang('logout_confirm'),
          style: AppTextStyles.body,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(lang('cancel')),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(ctx);
              Navigator.of(context).pushAndRemoveUntil(
                MaterialPageRoute(
                  builder: (_) => const LoginScreen(),
                ),
                (route) => false,
              );
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.error,
            ),
            child: Text(lang('logout'), style: AppTextStyles.buttonText),
          ),
        ],
      ),
    );
  }

  void _showSuccess(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: AppColors.success,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: AppRadius.smallBR),
      ),
    );
  }
}
