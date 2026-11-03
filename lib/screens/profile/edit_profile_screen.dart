import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../core/theme/app_theme.dart';
import '../../localization/languages/lang.dart';
import '../../widgets/bookings/form_field_wrapper.dart';



class EditProfileScreen extends StatefulWidget {
  const EditProfileScreen({super.key});

  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  final _formKey = GlobalKey<FormState>();

  // Controllers — pre-filled with user data
  final _nameController = TextEditingController(text: 'રાજેશભાઈ પટેલ');
  final _mobileController = TextEditingController(text: '9876543210');
  final _villageController = TextEditingController(text: 'મોટા વરાછા');
  final _addressController = TextEditingController(
    text: '123, મુખ્ય રોડ, મોટા વરાછા',
  );

  String? _selectedGender = 'male';
  bool _isLoading = false;

  @override
  void dispose() {
    _nameController.dispose();
    _mobileController.dispose();
    _villageController.dispose();
    _addressController.dispose();
    super.dispose();
  }

  Future<void> _saveProfile() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;

    setState(() => _isLoading = true);

    // Simulate API call
    await Future.delayed(const Duration(seconds: 2));

    if (!mounted) return;

    setState(() => _isLoading = false);

    // Show success
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(lang('profile_updated')),
        backgroundColor: AppColors.success,
      ),
    );

    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.scaffoldBackground,
      appBar: AppBar(
        title: Text(lang('edit_profile')),
        leading: IconButton(
          onPressed: () => Navigator.pop(context),
          icon: const Icon(Icons.arrow_back_rounded),
        ),
      ),
      body: Column(
        children: [
          // ── Scrollable Form ────────────────
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(AppSpacing.pagePadding),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // ── Avatar Section ────────
                    _buildAvatarSection(),

                    const SizedBox(height: AppSpacing.sectionGap),

                    // ── Name ─────────────────
                    FormFieldWrapper(
                      label: lang('full_name'),
                      icon: Icons.person_rounded,
                      child: TextFormField(
                        controller: _nameController,
                        textCapitalization:
                            TextCapitalization.words,
                        style: AppTextStyles.body,
                        decoration: InputDecoration(
                          hintText: lang('enter_name'),
                        ),
                        validator: (val) {
                          if (val == null || val.trim().isEmpty) {
                            return lang('field_required');
                          }
                          return null;
                        },
                      ),
                    ),

                    const SizedBox(height: AppSpacing.xl),

                    // ── Mobile (Read Only) ───
                    FormFieldWrapper(
                      label: lang('mobile_number'),
                      icon: Icons.phone_android_rounded,
                      child: TextFormField(
                        controller: _mobileController,
                        readOnly: true,
                        style: AppTextStyles.body.copyWith(
                          color: AppColors.textSecondary,
                        ),
                        decoration: InputDecoration(
                          prefixText: '+91 ',
                          prefixStyle: AppTextStyles.body.copyWith(
                            color: AppColors.textSecondary,
                          ),
                          filled: true,
                          fillColor: AppColors.surface,
                          suffixIcon: const Icon(
                            Icons.lock_outline_rounded,
                            size: 18,
                            color: AppColors.textSecondary,
                          ),
                        ),
                      ),
                      helperText: 'મોબાઇલ નંબર બદલી શકાતો નથી',
                    ),


                    const SizedBox(height: AppSpacing.xl),

                    // ── Gender ───────────────
                    FormFieldWrapper(
                      label: lang('gender'),
                      icon: Icons.wc_rounded,
                      isRequired: false,
                      child: _buildGenderSelector(),
                    ),

                    const SizedBox(height: AppSpacing.xl),

                    // ── Village ──────────────
                    FormFieldWrapper(
                      label: lang('village'),
                      icon: Icons.location_city_rounded,
                      child: TextFormField(
                        controller: _villageController,
                        style: AppTextStyles.body,
                        decoration: InputDecoration(
                          hintText: lang('enter_village'),
                        ),
                        validator: (val) {
                          if (val == null || val.trim().isEmpty) {
                            return lang('field_required');
                          }
                          return null;
                        },
                      ),
                    ),

                    const SizedBox(height: AppSpacing.xl),

                    // ── Address ──────────────
                    FormFieldWrapper(
                      label: lang('address'),
                      icon: Icons.home_rounded,
                      isRequired: false,
                      child: TextFormField(
                        controller: _addressController,
                        maxLines: 3,
                        style: AppTextStyles.body,
                        decoration: InputDecoration(
                          hintText: lang('enter_address'),
                          alignLabelWithHint: true,
                        ),
                      ),
                    ),

                    const SizedBox(height: AppSpacing.xxxl),
                  ],
                ),
              ),
            ),
          ),

          // ── Save Button ────────────────────
          _buildSaveButton(),
        ],
      ),
    );
  }

  /// Avatar with camera icon
  Widget _buildAvatarSection() {
    return Center(
      child: Stack(
        children: [
          // Avatar
          Container(
            width: 100,
            height: 100,
            decoration: BoxDecoration(
              color: AppColors.primary.withOpacity(0.1),
              shape: BoxShape.circle,
              border: Border.all(
                color: AppColors.primaryLight,
                width: 3,
              ),
            ),
            child: const Icon(
              Icons.person_rounded,
              size: 52,
              color: AppColors.primary,
            ),
          ),

          // Camera button
          Positioned(
            bottom: 0,
            right: 0,
            child: GestureDetector(
              onTap: () {
                // Pick image — future feature
              },
              child: Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: AppColors.primary,
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: AppColors.background,
                    width: 2,
                  ),
                ),
                child: const Icon(
                  Icons.camera_alt_rounded,
                  size: 18,
                  color: AppColors.textOnPrimary,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// Gender selector
  Widget _buildGenderSelector() {
    return Row(
      children: [
        // Male
        Expanded(
          child: _buildGenderOption(
            label: lang('male'),
            icon: Icons.male_rounded,
            value: 'male',
          ),
        ),

        const SizedBox(width: AppSpacing.md),

        // Female
        Expanded(
          child: _buildGenderOption(
            label: lang('female'),
            icon: Icons.female_rounded,
            value: 'female',
          ),
        ),
      ],
    );
  }

  Widget _buildGenderOption({
    required String label,
    required IconData icon,
    required String value,
  }) {
    final isSelected = _selectedGender == value;

    return GestureDetector(
      onTap: () => setState(() => _selectedGender = value),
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
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 22,
              height: 22,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: isSelected
                      ? AppColors.primary
                      : AppColors.border,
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
            const SizedBox(width: AppSpacing.sm),
            Icon(
              icon,
              size: 22,
              color: isSelected
                  ? AppColors.primary
                  : AppColors.textSecondary,
            ),
            const SizedBox(width: AppSpacing.xs),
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
          ],
        ),
      ),
    );
  }

  /// Save button at bottom
  Widget _buildSaveButton() {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.pagePadding),
      decoration: BoxDecoration(
        color: AppColors.background,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.08),
            blurRadius: 10,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        child: SizedBox(
          height: AppSize.buttonHeight,
          child: ElevatedButton(
            onPressed: _isLoading ? null : _saveProfile,
            child: _isLoading
                ? const SizedBox(
                    width: 24,
                    height: 24,
                    child: CircularProgressIndicator(
                      strokeWidth: 2.5,
                      valueColor: AlwaysStoppedAnimation<Color>(
                        AppColors.textOnPrimary,
                      ),
                    ),
                  )
                : Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(Icons.save_rounded, size: 22),
                      const SizedBox(width: AppSpacing.md),
                      Text(
                        lang('update_profile'),
                        style: AppTextStyles.buttonText,
                      ),
                    ],
                  ),
          ),
        ),
      ),
    );
  }
}