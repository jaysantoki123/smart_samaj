import 'package:flutter/material.dart';
import '../../../core/theme/app_theme.dart';
import '../../../localization/languages/lang.dart';
import '../../../models/admin_models.dart';
import 'add_edit_hall_screen.dart';

class ManageHallScreen extends StatefulWidget {
  const ManageHallScreen({super.key});

  @override
  State<ManageHallScreen> createState() => _ManageHallScreenState();
}

class _ManageHallScreenState extends State<ManageHallScreen> {
  final _store = HallSectionStore.instance;

  @override
  void initState() {
    super.initState();
    _store.addListener(_onStoreChanged);
  }

  @override
  void dispose() {
    _store.removeListener(_onStoreChanged);
    super.dispose();
  }

  void _onStoreChanged() {
    if (mounted) setState(() {});
  }

  // ── Navigate to Add page ───────────────────
  void _addHall() async {
    await Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => const AddEditHallScreen(),
      ),
    );
  }

  // ── Navigate to Edit page ──────────────────
  void _editHall(HallSection section) async {
    await Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => AddEditHallScreen(section: section),
      ),
    );
  }

  // ── Delete confirmation ────────────────────
  void _deleteHall(HallSection section) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: AppRadius.cardBR,
        ),
        title: Row(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: AppColors.error.withOpacity(0.1),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.delete_outline_rounded,
                color: AppColors.error,
                size: 22,
              ),
            ),
            const SizedBox(width: AppSpacing.sm),
            Text(
              lang('delete_section'),
              style: AppTextStyles.cardTitle,
            ),
          ],
        ),
        content: RichText(
          text: TextSpan(
            style: AppTextStyles.body,
            children: [
              TextSpan(text: '${lang('delete_section_confirm')} '),
              TextSpan(
                text: '"${section.name}"',
                style: AppTextStyles.body.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              const TextSpan(text: '?'),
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
              _store.remove(section.id);
              Navigator.pop(ctx);
              _showSnack(lang('section_deleted'), isError: true);
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.error,
            ),
            child: Text(lang('delete_notice'),
                style: AppTextStyles.buttonText),
          ),
        ],
      ),
    );
  }

  void _showSnack(String msg, {bool isError = false}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(msg),
        backgroundColor: isError ? AppColors.error : AppColors.success,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: AppRadius.smallBR),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final sections = _store.sections;

    return Scaffold(
      backgroundColor: AppColors.scaffoldBackground,
      body: SafeArea(
        child: Column(
          children: [
            // ── Header ───────────────────────────
            _buildHeader(),

            // ── Body ─────────────────────────────
            Expanded(
              child: sections.isEmpty
                  ? _buildEmptyState()
                  : _buildSectionList(sections),
            ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _addHall,
        backgroundColor: AppColors.primary,
        icon: const Icon(Icons.add_rounded, color: AppColors.textOnPrimary),
        label: Text(
          lang('add_hall_section'),
          style: AppTextStyles.buttonText,
        ),
        elevation: 4,
      ),
    );
  }

  // ── Header ────────────────────────────────
  Widget _buildHeader() {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.pagePadding),
      decoration: BoxDecoration(
        color: AppColors.background,
        border: Border(
          bottom: BorderSide(color: AppColors.border, width: 1),
        ),
      ),
      child: Row(
        children: [
          // Icon
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: AppColors.primary.withOpacity(0.1),
              borderRadius: AppRadius.smallBR,
            ),
            child: const Icon(
              Icons.domain_rounded,
              color: AppColors.primary,
              size: 24,
            ),
          ),
          const SizedBox(width: AppSpacing.md),
          // Title + subtitle
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  lang('manage_hall'),
                  style: AppTextStyles.sectionTitle,
                ),
                Text(
                  '${_store.sections.length} ${lang('sections_configured')}',
                  style: AppTextStyles.caption,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ── Section List ──────────────────────────
  Widget _buildSectionList(List<HallSection> sections) {
    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.pagePadding,
        AppSpacing.lg,
        AppSpacing.pagePadding,
        120, // fab clearance
      ),
      itemCount: sections.length,
      itemBuilder: (ctx, i) => _buildSectionCard(sections[i]),
    );
  }

  Widget _buildSectionCard(HallSection section) {
    return Container(
      margin: const EdgeInsets.only(bottom: AppSpacing.md),
      decoration: BoxDecoration(
        color: AppColors.background,
        borderRadius: AppRadius.cardBR,
        border: Border.all(color: AppColors.border),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        children: [
          // ── Card Header ──────────────────────
          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.lg,
              vertical: AppSpacing.md,
            ),
            decoration: BoxDecoration(
              color: AppColors.primary.withOpacity(0.05),
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(AppRadius.card),
              ),
            ),
            child: Row(
              children: [
                // Section icon
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: AppColors.primary.withOpacity(0.12),
                    borderRadius: AppRadius.smallBR,
                  ),
                  child: Icon(
                    section.icon,
                    color: AppColors.primary,
                    size: 22,
                  ),
                ),
                const SizedBox(width: AppSpacing.md),
                // Name
                Expanded(
                  child: Text(
                    section.name,
                    style: AppTextStyles.cardTitle.copyWith(
                      color: AppColors.textPrimary,
                    ),
                  ),
                ),
                // AC Badge
                _buildBadge(
                  icon: section.hasAC
                      ? Icons.ac_unit_rounded
                      : Icons.air_rounded,
                  label: section.hasAC
                      ? lang('with_ac')
                      : lang('without_ac'),
                  color: section.hasAC
                      ? AppColors.info
                      : AppColors.textSecondary,
                ),
              ],
            ),
          ),

          // ── Card Body ────────────────────────
          Padding(
            padding: const EdgeInsets.all(AppSpacing.lg),
            child: Row(
              children: [
                // Capacity info
                _buildInfoChip(
                  Icons.people_rounded,
                  '${lang('capacity')}: ${section.capacity} ${lang('persons')}',
                ),

                const Spacer(),

                // Edit button
                _buildActionButton(
                  icon: Icons.edit_rounded,
                  color: AppColors.primary,
                  label: lang('edit'),
                  onTap: () => _editHall(section),
                ),

                const SizedBox(width: AppSpacing.sm),

                // Delete button — disabled if only 1 section left
                _buildActionButton(
                  icon: Icons.delete_outline_rounded,
                  color: _store.sections.length > 1
                      ? AppColors.error
                      : AppColors.textSecondary,
                  label: lang('delete_notice'),
                  onTap: _store.sections.length > 1
                      ? () => _deleteHall(section)
                      : null,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBadge({
    required IconData icon,
    required String label,
    required Color color,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.sm,
        vertical: AppSpacing.xs,
      ),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: AppRadius.smallBR,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 13, color: color),
          const SizedBox(width: 4),
          Text(
            label,
            style: AppTextStyles.caption.copyWith(
              color: color,
              fontWeight: FontWeight.w600,
              fontSize: 11,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoChip(IconData icon, String label) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 15, color: AppColors.textSecondary),
        const SizedBox(width: AppSpacing.xs),
        Text(label, style: AppTextStyles.secondaryText),
      ],
    );
  }

  Widget _buildActionButton({
    required IconData icon,
    required Color color,
    required String label,
    required VoidCallback? onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.md,
          vertical: AppSpacing.sm,
        ),
        decoration: BoxDecoration(
          color: color.withOpacity(onTap != null ? 0.08 : 0.04),
          borderRadius: AppRadius.smallBR,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 15, color: color),
            const SizedBox(width: AppSpacing.xs),
            Text(
              label,
              style: AppTextStyles.caption.copyWith(
                color: color,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ── Empty state ───────────────────────────
  Widget _buildEmptyState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.xl),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 80,
              height: 80,
              decoration: BoxDecoration(
                color: AppColors.primary.withOpacity(0.08),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.domain_outlined,
                size: 40,
                color: AppColors.primary,
              ),
            ),
            const SizedBox(height: AppSpacing.xl),
            Text(
              lang('no_hall_sections'),
              style: AppTextStyles.cardTitle,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: AppSpacing.sm),
            Text(
              lang('add_first_section_hint'),
              style: AppTextStyles.secondaryText,
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}
