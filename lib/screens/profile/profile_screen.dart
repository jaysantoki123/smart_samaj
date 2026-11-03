import 'package:flutter/material.dart';
import '../../core/theme/app_theme.dart';
import '../../localization/languages/lang.dart';
import '../../localization/languages/app_locale.dart';
import '../../services/auth_service.dart';
import '../main_shell.dart';
import '../../widgets/profile/profile_header.dart';
import '../../widgets/profile/profile_menu_item.dart';
import '../../widgets/profile/language_switch.dart';
import '../login_screen.dart';
import '../profile/edit_profile_screen.dart';
import '../admin/admin_login_screen.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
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
    final user = AuthService.instance.currentUser;

    return Scaffold(
      backgroundColor: AppColors.scaffoldBackground,
      appBar: AppBar(
        title: const Text('સૂચનાની વિગતો'),
        backgroundColor: AppColors.primary,
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppSpacing.pagePadding),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: AppSpacing.lg),

              // ── Profile Header Card ────────
              _buildProfileCard(),

              const SizedBox(height: AppSpacing.sectionGap),

              // ── Language Switch ────────────
              const LanguageSwitch(),

              const SizedBox(height: AppSpacing.sectionGap),

              // ── Account Section ────────────
              _buildSectionTitle(lang('account')),
              const SizedBox(height: AppSpacing.md),
              _buildAccountSection(),

              const SizedBox(height: AppSpacing.sectionGap),

              // ── General Section ────────────
              _buildSectionTitle(lang('general')),
              const SizedBox(height: AppSpacing.md),
              _buildGeneralSection(),

              const SizedBox(height: AppSpacing.sectionGap),

              // ── Logout Button ──────────────
              _buildLogoutButton(),

              const SizedBox(height: AppSpacing.lg),

              // ── Delete Account ─────────────
              _buildDeleteAccount(),

              const SizedBox(height: AppSpacing.sectionGap),

              const SizedBox(height: AppSpacing.xl),
            ],
          ),
        ),
      ),
    );
  }

  // Top bar with title
  // Widget _buildTopBar() {
  //   return Row(
  //     children: [
  //       Expanded(
  //         child: Text(lang('my_profile'), style: AppTextStyles.sectionTitle),
  //       ),
  //     ],
  //   );
  // }

 Widget _buildProfileCard({
  String name = 'રાજેશભાઈ પટેલ',
  String phone = '+91 98765 43210',
  String location = 'મોટા વરાછા, સુરત',
  String memberSince = '2026',
  String totalBookings = '0',
}) {
  const green = Color(0xFF237B3B);
  const greenSoft = Color(0xFFE8F4E9);

  return Container(
    width: double.infinity,
    decoration: BoxDecoration(
      color: AppColors.background,
      borderRadius: BorderRadius.circular(28),
      border: Border.all(color: AppColors.border.withValues(alpha: 0.5)),
      boxShadow: [
        BoxShadow(
          color: Colors.black.withValues(alpha: 0.05),
          blurRadius: 18,
          offset: const Offset(0, 6),
        ),
      ],
    ),
    child: Column(
      children: [
        // ───────── Top: info + decorative background ─────────
        ClipRRect(
          borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
          child: Stack(
            children: [
              // Soft gradient background
              Positioned.fill(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.centerLeft,
                      end: Alignment.centerRight,
                      colors: [
                        AppColors.background,
                        AppColors.background,
                        AppColors.surface,
                      ],
                    ),
                  ),
                ),
              ),

              // Green blob (top-right)
              Positioned(
                top: -30,
                right: -30,
                child: Container(
                  width: 120,
                  height: 100,
                  decoration: BoxDecoration(
                    color: AppColors.primaryLight.withValues(alpha: 0.25),
                    borderRadius: const BorderRadius.only(
                      bottomLeft: Radius.circular(80),
                    ),
                  ),
                ),
              ),

              // Faded building icon (bottom-right)
              Positioned(
                right: 6,
                bottom: 6,
                child: Icon(
                  Icons.temple_hindu_rounded,
                  size: 110,
                  color: AppColors.primary.withValues(alpha: 0.10),
                ),
              ),

              // Actual content
              Padding(
                padding: const EdgeInsets.fromLTRB(24, 26, 24, 22),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Avatar + edit button
                    Stack(
                      clipBehavior: Clip.none,
                      children: [
                        Container(
                          width: 80,
                          height: 80,
                          decoration: const BoxDecoration(
                            shape: BoxShape.circle,
                            color: Color(0xFFD5EAD9),
                          ),
                          child: const Icon(
                            Icons.person_rounded,
                            size: 50,
                            color: green,
                          ),
                        ),
                        Positioned(
                          right: -2,
                          bottom: -2,
                          child: Material(
                            color: AppColors.primary,
                            shape: const CircleBorder(
                              side: BorderSide(color: Colors.white, width: 2),
                            ),
                            child: InkWell(
                              customBorder: const CircleBorder(),
                              onTap: _navigateToEditProfile,
                              child: const Padding(
                                padding: EdgeInsets.all(8),
                                child: Icon(
                                  Icons.edit_rounded,
                                  color: Colors.white,
                                  size: 16,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(width: 18),

                    // Details
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            name,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: AppTextStyles.screenTitle.copyWith(
                              fontSize: 22,
                            ),
                          ),
                          const SizedBox(height: 8),

                          // Badge
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 6,
                            ),
                            decoration: BoxDecoration(
                              color: greenSoft,
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  lang('member'),
                                  style: AppTextStyles.caption.copyWith(
                                    color: green,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                const SizedBox(width: 6),
                                const Icon(
                                  Icons.verified_rounded,
                                  color: green,
                                  size: 18,
                                ),
                              ],
                            ),
                          ),

                          const SizedBox(height: 12),

                          Row(
                            children: [
                              Icon(Icons.phone_rounded,
                                  size: 18, color: AppColors.textSecondary),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  phone,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: AppTextStyles.body,
                                ),
                              ),
                            ],
                          ),

                          const SizedBox(height: 8),

                          Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Icon(Icons.location_on_rounded,
                                  size: 18, color: AppColors.textSecondary),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  location,
                                  style: AppTextStyles.body,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),

        // ───────── Divider (inset like the screenshot) ─────────
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Divider(
            height: 1,
            thickness: 1,
            color: AppColors.border.withValues(alpha: 0.7),
          ),
        ),

        // ───────── Stats ─────────
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 18),
          child: IntrinsicHeight(
            child: Row(
              children: [
                Expanded(
                  child: _buildProfileStat(
                    icon: Icons.calendar_month_rounded,
                    value: memberSince,
                    label: lang('member_since'),
                    iconColor: green,
                    iconBackground: greenSoft,
                  ),
                ),
                VerticalDivider(
                  width: 1,
                  thickness: 1,
                  color: AppColors.border,
                ),
                Expanded(
                  child: _buildProfileStat(
                    icon: Icons.menu_book_rounded,
                    value: totalBookings,
                    label: lang('total_bookings'),
                    iconColor: const Color(0xFF1687D9),
                    iconBackground: const Color(0xFFE4F2FF),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    ),
  );
}

Widget _buildProfileStat({
  required IconData icon,
  required String value,
  required String label,
  required Color iconColor,
  required Color iconBackground,
}) {
  return Row(
    mainAxisAlignment: MainAxisAlignment.center,
    children: [
      Container(
        width: 40,
        height: 40,
        decoration: BoxDecoration(
          color: iconBackground,
          borderRadius: BorderRadius.circular(14),
        ),
        child: Icon(icon, color: iconColor, size: 20),
      ),
      const SizedBox(width: 12),
      Flexible(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              value,
              style: AppTextStyles.body.copyWith(
                fontSize: 15,
                fontWeight: FontWeight.w700,
              ),
            ),
            Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppTextStyles.caption,
            ),
          ],
        ),
      ),
    ],
  );
}

  /// Section title
  Widget _buildSectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(left: AppSpacing.xs),
      child: Text(
        title,
        style: AppTextStyles.secondaryText.copyWith(
          fontWeight: FontWeight.w600,
          fontSize: 13,
          letterSpacing: 0.5,
          color: AppColors.textSecondary,
        ),
      ),
    );
  }

  /// Account section menu
  Widget _buildAccountSection() {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.background,
        borderRadius: AppRadius.cardBR,
        border: Border.all(color: AppColors.border),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha:0.03),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        children: [
          // Edit Profile
          ProfileMenuItem(
            icon: Icons.person_outline_rounded,
            label: lang('edit_profile'),
            onTap: () => _navigateToEditProfile(),
          ),

          // My Bookings
          ProfileMenuItem(
            icon: Icons.menu_book_outlined,
            label: lang('my_bookings'),
            trailing: Container(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.sm,
                vertical: AppSpacing.xs,
              ),
              decoration: BoxDecoration(
                color: AppColors.primary.withValues(alpha: 0.1),
                borderRadius: AppRadius.smallBR,
              ),
              child: Text(
                '6',
                style: AppTextStyles.caption.copyWith(
                  color: AppColors.primary,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            onTap: () {
              MainShellState.of(context)?.switchTab(2);
            },
          ),

          // Admin Contact
          ProfileMenuItem(
            icon: Icons.admin_panel_settings_rounded,
            label: lang('admin_login'),
            iconColor: AppColors.primaryDark,
            showDivider: false,
            onTap: () {
              Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => const AdminLoginScreen()),
              );
            },
          ),
        ],
      ),
    );
  }

  /// General section menu
  Widget _buildGeneralSection() {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.background,
        borderRadius: AppRadius.cardBR,
        border: Border.all(color: AppColors.border),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha:0.03),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        children: [
          // Help & Support
          ProfileMenuItem(
            icon: Icons.help_outline_rounded,
            label: lang('help_support'),
            iconColor: AppColors.info,
            onTap: () {
              // Open help page
            },
          ),

          // Rate App
          ProfileMenuItem(
            icon: Icons.star_outline_rounded,
            label: lang('rate_app'),
            iconColor: AppColors.secondary,
            onTap: () {
              // Open Play Store
            },
          ),

          // Share App
          ProfileMenuItem(
            icon: Icons.share_outlined,
            label: lang('share_app'),
            iconColor: AppColors.primary,
            onTap: () {
              // Share app link
            },
          ),

          // Privacy Policy
          ProfileMenuItem(
            icon: Icons.privacy_tip_outlined,
            label: lang('privacy_policy'),
            iconColor: AppColors.textSecondary,
            onTap: () {
              // Open privacy policy
            },
          ),

          // Terms
          ProfileMenuItem(
            icon: Icons.description_outlined,
            label: lang('terms_conditions'),
            iconColor: AppColors.textSecondary,
            showDivider: false,
            onTap: () {
              // Open terms
            },
          ),
        ],
      ),
    );
  }

  /// Logout button
  Widget _buildLogoutButton() {
    return SizedBox(
      width: double.infinity,
      height: AppSize.buttonHeight,
      child: OutlinedButton.icon(
        onPressed: () => _showLogoutDialog(),
        icon: const Icon(
          Icons.logout_rounded,
          size: 22,
          color: AppColors.error,
        ),
        label: Text(
          lang('logout'),
          style: AppTextStyles.buttonTextSecondary.copyWith(
            color: AppColors.error,
          ),
        ),
        style: OutlinedButton.styleFrom(
          side: const BorderSide(color: AppColors.error, width: 1.5),
        ),
      ),
    );
  }

  /// Delete account text button
  Widget _buildDeleteAccount() {
    return Center(
      child: GestureDetector(
        onTap: () => _showDeleteDialog(),
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.sm),
          child: Text(
            lang('delete_account'),
            style: AppTextStyles.secondaryText.copyWith(
              color: AppColors.error.withValues(alpha: 0.7),
              decoration: TextDecoration.underline,
            ),
          ),
        ),
      ),
    );
  }


  /// Navigate to edit profile
  void _navigateToEditProfile() {
    Navigator.of(
      context,
    ).push(MaterialPageRoute(builder: (_) => const EditProfileScreen()));
  }

  /// Logout confirmation dialog
  void _showLogoutDialog() {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Row(
          children: [
            const Icon(Icons.logout_rounded, color: AppColors.error, size: 28),
            const SizedBox(width: AppSpacing.sm),
            Text(lang('logout'), style: AppTextStyles.cardTitle),
          ],
        ),
        content: Text(lang('logout_confirm'), style: AppTextStyles.body),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(
              lang('no'),
              style: AppTextStyles.body.copyWith(
                color: AppColors.textSecondary,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          ElevatedButton(
            onPressed: () async {
              Navigator.pop(ctx);
              await AuthService.instance.logout();
              if (!mounted) return;
              Navigator.of(context).pushAndRemoveUntil(
                MaterialPageRoute(builder: (_) => const LoginScreen()),
                (route) => false,
              );
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.error,
              minimumSize: const Size(100, 44),
            ),
            child: Text(lang('yes'), style: AppTextStyles.buttonText),
          ),
        ],
      ),
    );
  }

  /// Delete account confirmation dialog
  void _showDeleteDialog() {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Row(
          children: [
            const Icon(Icons.warning_rounded, color: AppColors.error, size: 28),
            const SizedBox(width: AppSpacing.sm),
            Expanded(
              child: Text(
                lang('delete_account'),
                style: AppTextStyles.cardTitle.copyWith(color: AppColors.error),
              ),
            ),
          ],
        ),
        content: Text(
          lang('delete_account_confirm'),
          style: AppTextStyles.body,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(
              lang('cancel'),
              style: AppTextStyles.body.copyWith(
                color: AppColors.textSecondary,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(ctx);
              Navigator.of(context).pushAndRemoveUntil(
                MaterialPageRoute(builder: (_) => const LoginScreen()),
                (route) => false,
              );
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.error,
              minimumSize: const Size(100, 44),
            ),
            child: Text(lang('yes'), style: AppTextStyles.buttonText),
          ),
        ],
      ),
    );
  }
}
