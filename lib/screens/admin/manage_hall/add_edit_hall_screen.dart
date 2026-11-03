import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../../core/theme/app_theme.dart';
import '../../../localization/languages/lang.dart';
import '../../../models/admin_models.dart';

/// Used for both adding a new section and editing an existing one.
/// Pass [section] to pre-fill for edit mode.
class AddEditHallScreen extends StatefulWidget {
  final HallSection? section;
  const AddEditHallScreen({super.key, this.section});

  @override
  State<AddEditHallScreen> createState() => _AddEditHallScreenState();
}

class _AddEditHallScreenState extends State<AddEditHallScreen> {
  final _store = HallSectionStore.instance;
  final _formKey = GlobalKey<FormState>();

  late final TextEditingController _nameController;
  late final TextEditingController _capacityController;
  bool _hasAC = true;
  bool _isSaving = false;

  bool get _isEdit => widget.section != null;

  @override
  void initState() {
    super.initState();
    _nameController =
        TextEditingController(text: widget.section?.name ?? '');
    _capacityController = TextEditingController(
      text: widget.section != null ? '${widget.section!.capacity}' : '',
    );
    _hasAC = widget.section?.hasAC ?? true;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _capacityController.dispose();
    super.dispose();
  }

  // ── Save action ───────────────────────────
  Future<void> _save() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;

    final name = _nameController.text.trim();
    final capacity = int.parse(_capacityController.text.trim());

    setState(() => _isSaving = true);

    // Simulate brief async (e.g. DB write)
    await Future.delayed(const Duration(milliseconds: 350));

    if (_isEdit) {
      _store.update(
        widget.section!.id,
        name: name,
        capacity: capacity,
        hasAC: _hasAC,
      );
    } else {
      _store.add(HallSection(
        id: 'sec_${DateTime.now().millisecondsSinceEpoch}',
        name: name,
        capacity: capacity,
        hasAC: _hasAC,
      ));
    }

    if (!mounted) return;
    setState(() => _isSaving = false);

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          _isEdit ? lang('section_updated') : lang('section_added'),
        ),
        backgroundColor: AppColors.success,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: AppRadius.smallBR),
      ),
    );

    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.scaffoldBackground,
      body: SafeArea(
        child: Column(
          children: [
            // ── Top bar ──────────────────────
            _buildTopBar(),

            // ── Form ─────────────────────────
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(AppSpacing.pagePadding),
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      // ── Section preview card ──
                      _buildPreviewCard(),

                      const SizedBox(height: AppSpacing.xl),

                      // ── Fields ────────────────
                      _buildFieldGroup(),

                      const SizedBox(height: AppSpacing.sectionGap),
                    ],
                  ),
                ),
              ),
            ),

            // ── Save button ──────────────────
            _buildSaveButton(),
          ],
        ),
      ),
    );
  }

  // ─── Top bar ─────────────────────────────
  Widget _buildTopBar() {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: AppSpacing.sm,
      ),
      decoration: BoxDecoration(
        color: AppColors.background,
        border: Border(
          bottom: BorderSide(color: AppColors.border),
        ),
      ),
      child: Row(
        children: [
          // Back
          IconButton(
            onPressed: () => Navigator.of(context).pop(),
            icon: const Icon(Icons.arrow_back_ios_new_rounded,
                color: AppColors.textPrimary, size: 20),
          ),
          const SizedBox(width: AppSpacing.xs),
          // Title
          Expanded(
            child: Text(
              _isEdit ? lang('edit_section') : lang('add_hall_section'),
              style: AppTextStyles.sectionTitle,
            ),
          ),
        ],
      ),
    );
  }

  // ─── Live preview card ────────────────────
  Widget _buildPreviewCard() {
    final nameText = _nameController.text.trim();
    final capText = _capacityController.text.trim();

    return AnimatedContainer(
      duration: const Duration(milliseconds: 250),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            AppColors.primary,
            AppColors.primaryDark,
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: AppRadius.cardBR,
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withOpacity(0.35),
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      padding: const EdgeInsets.all(AppSpacing.xl),
      child: Row(
        children: [
          // Icon
          Container(
            width: 56,
            height: 56,
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.15),
              borderRadius: AppRadius.mediumBR,
            ),
            child: const Icon(
              Icons.domain_rounded,
              size: 30,
              color: Colors.white,
            ),
          ),
          const SizedBox(width: AppSpacing.lg),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  nameText.isEmpty ? lang('section_name') : nameText,
                  style: AppTextStyles.cardTitle.copyWith(
                    color: Colors.white,
                    fontSize: 18,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: AppSpacing.xs),
                Row(
                  children: [
                    const Icon(Icons.people_rounded,
                        size: 14, color: Colors.white70),
                    const SizedBox(width: 4),
                    Text(
                      capText.isEmpty
                          ? lang('enter_capacity')
                          : '$capText ${lang('persons')}',
                      style: AppTextStyles.caption
                          .copyWith(color: Colors.white70),
                    ),
                    const SizedBox(width: AppSpacing.md),
                    Icon(
                      _hasAC
                          ? Icons.ac_unit_rounded
                          : Icons.air_rounded,
                      size: 14,
                      color: Colors.white70,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      _hasAC ? lang('with_ac') : lang('without_ac'),
                      style: AppTextStyles.caption
                          .copyWith(color: Colors.white70),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ─── Form fields ─────────────────────────
  Widget _buildFieldGroup() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // ── Section Name ───────────────────
        _buildLabel(Icons.meeting_room_rounded, lang('section_name')),
        const SizedBox(height: AppSpacing.sm),
        TextFormField(
          controller: _nameController,
          style: AppTextStyles.body,
          textCapitalization: TextCapitalization.words,
          onChanged: (_) => setState(() {}),
          validator: (v) {
            if (v == null || v.trim().isEmpty) {
              return lang('field_required');
            }
            return null;
          },
          decoration: InputDecoration(
            hintText: lang('enter_section_name'),
            prefixIcon: const Icon(Icons.edit_rounded,
                size: 20, color: AppColors.primary),
          ),
        ),

        const SizedBox(height: AppSpacing.xl),

        // ── Capacity ───────────────────────
        _buildLabel(Icons.people_rounded, lang('hall_capacity')),
        const SizedBox(height: AppSpacing.sm),
        TextFormField(
          controller: _capacityController,
          style: AppTextStyles.body,
          keyboardType: TextInputType.number,
          onChanged: (_) => setState(() {}),
          inputFormatters: [FilteringTextInputFormatter.digitsOnly],
          validator: (v) {
            if (v == null || v.trim().isEmpty) {
              return lang('field_required');
            }
            final n = int.tryParse(v.trim());
            if (n == null || n <= 0) return lang('field_required');
            return null;
          },
          decoration: InputDecoration(
            hintText: lang('enter_capacity'),
            prefixIcon: const Icon(Icons.people_outline_rounded,
                size: 20, color: AppColors.primary),
            suffixText: lang('persons'),
          ),
        ),

        const SizedBox(height: AppSpacing.xl),

        // ── AC / Non-AC ────────────────────
        _buildLabel(Icons.thermostat_rounded, lang('ac_preference')),
        const SizedBox(height: AppSpacing.sm),
        Container(
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: AppRadius.mediumBR,
            border: Border.all(color: AppColors.border),
          ),
          child: Row(
            children: [
              _buildACToggleTab(
                label: lang('with_ac'),
                icon: Icons.ac_unit_rounded,
                isSelected: _hasAC,
                onTap: () => setState(() => _hasAC = true),
              ),
              _buildACToggleTab(
                label: lang('without_ac'),
                icon: Icons.air_rounded,
                isSelected: !_hasAC,
                onTap: () => setState(() => _hasAC = false),
              ),
            ],
          ),
        ),

        const SizedBox(height: AppSpacing.xl),

        // ── Info banner ────────────────────
        Container(
          padding: const EdgeInsets.all(AppSpacing.md),
          decoration: BoxDecoration(
            color: AppColors.info.withOpacity(0.07),
            borderRadius: AppRadius.smallBR,
            border: Border.all(
              color: AppColors.info.withOpacity(0.2),
            ),
          ),
          child: Row(
            children: [
              const Icon(Icons.info_outline_rounded,
                  size: 18, color: AppColors.info),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: Text(
                  lang('hall_section_info'),
                  style: AppTextStyles.caption.copyWith(
                    color: AppColors.info,
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildLabel(IconData icon, String label) {
    return Row(
      children: [
        Icon(icon, size: 16, color: AppColors.primary),
        const SizedBox(width: AppSpacing.xs),
        Text(
          label,
          style: AppTextStyles.secondaryText.copyWith(
            fontWeight: FontWeight.w600,
            color: AppColors.textPrimary,
          ),
        ),
      ],
    );
  }

  Widget _buildACToggleTab({
    required String label,
    required IconData icon,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.symmetric(
            vertical: AppSpacing.md,
            horizontal: AppSpacing.sm,
          ),
          decoration: BoxDecoration(
            color: isSelected ? AppColors.primary : Colors.transparent,
            borderRadius: AppRadius.mediumBR,
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                icon,
                size: 18,
                color: isSelected
                    ? AppColors.textOnPrimary
                    : AppColors.textSecondary,
              ),
              const SizedBox(width: AppSpacing.sm),
              Text(
                label,
                style: AppTextStyles.body.copyWith(
                  color: isSelected
                      ? AppColors.textOnPrimary
                      : AppColors.textSecondary,
                  fontWeight:
                      isSelected ? FontWeight.w600 : FontWeight.w400,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ─── Save button ──────────────────────────
  Widget _buildSaveButton() {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.pagePadding),
      decoration: BoxDecoration(
        color: AppColors.background,
        border: Border(top: BorderSide(color: AppColors.border)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 6,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      child: SizedBox(
        height: AppSize.buttonHeight,
        child: ElevatedButton(
          onPressed: _isSaving ? null : _save,
          child: _isSaving
              ? const SizedBox(
                  width: 22,
                  height: 22,
                  child: CircularProgressIndicator(
                    strokeWidth: 2.5,
                    color: AppColors.textOnPrimary,
                  ),
                )
              : Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Icons.check_circle_rounded, size: 20),
                    const SizedBox(width: AppSpacing.sm),
                    Text(
                      _isEdit
                          ? lang('section_updated').split('!').first
                          : lang('save'),
                      style: AppTextStyles.buttonText,
                    ),
                  ],
                ),
        ),
      ),
    );
  }
}
