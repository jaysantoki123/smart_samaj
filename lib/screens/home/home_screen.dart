import 'package:flutter/material.dart';
import '../../core/theme/app_theme.dart';
import '../../localization/languages/lang.dart';
import '../main_shell.dart';
import '../../screens/bookings/booking_form_screen.dart';
import '../../screens/profile/profile_screen.dart';
import '../../models/home_data.dart';
import '../../services/home_service.dart';
import '../notices/all_notices_screen.dart';
import '../notices/notice_detail_screen.dart';
import '../calendar/calendar_screen.dart';
import 'package:shimmer/shimmer.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});
  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final HomeService _homeService = HomeService();

  HomeData? _homeData;
  bool _isLoading = true;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _loadHomeData();
  }

  Future<void> _loadHomeData() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final data = await _homeService.fetchHomeData();

      if (!mounted) return;

      setState(() {
        _homeData = data;
        _isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _errorMessage = e.toString();
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return _buildHomeSkeleton();
    }

    if (_errorMessage != null) {
      return Scaffold(
        body: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text('હોમ પેજ લોડ થઈ શક્યું નથી'),
              Text(_errorMessage!),
              const SizedBox(height: 8),
              ElevatedButton(
                onPressed: _loadHomeData,
                child: const Text('ફરી પ્રયાસ કરો'),
              ),
            ],
          ),
        ),
      );
    }

    final home = _homeData!;

    return Scaffold(
      backgroundColor: AppColors.scaffoldBackground,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppSpacing.pagePadding),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildGreetingHeader(context),
              const SizedBox(height: AppSpacing.lg),

              _buildHallPhotoCard(home.hall),
              const SizedBox(height: AppSpacing.lg),

              _buildTodayStatusCard(home.availability),
              const SizedBox(height: AppSpacing.sectionGap),

              _buildQuickActions(context),
              const SizedBox(height: AppSpacing.sectionGap),

              _buildNoticesSection(context, home.notices),
              const SizedBox(height: AppSpacing.sectionGap),

              _buildAdminContactCard(home.hall),
              const SizedBox(height: AppSpacing.lg),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHomeSkeleton() {
    return Shimmer.fromColors(
      baseColor: const Color(0xFFE5E8E5),
      highlightColor: const Color(0xFFF7F8F7),
      period: const Duration(milliseconds: 1400),
      child: SingleChildScrollView(
        physics: const NeverScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(20, 20, 20, 30),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Greeting header
            Row(
              children: [
                _skeletonBox(width: 64, height: 64, radius: 40),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _skeletonBox(width: 105, height: 16),
                      const SizedBox(height: 10),
                      _skeletonBox(width: 190, height: 25),
                    ],
                  ),
                ),
              ],
            ),

            const SizedBox(height: 30),

            // Community hall banner
            _skeletonBox(width: double.infinity, height: 220, radius: 28),

            const SizedBox(height: 28),

            // Today's availability
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(26),
              ),
              child: Row(
                children: [
                  _skeletonBox(width: 80, height: 80, radius: 18),
                  const SizedBox(width: 22),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _skeletonBox(width: 120, height: 20),
                        const SizedBox(height: 14),
                        _skeletonBox(width: 175, height: 24),
                      ],
                    ),
                  ),
                  _skeletonBox(width: 20, height: 20, radius: 20),
                ],
              ),
            ),

            const SizedBox(height: 38),

            // Services heading
            _skeletonBox(width: 100, height: 28),

            const SizedBox(height: 22),

            // Hall booking
            _buildSkeletonServiceCard(),

            const SizedBox(height: 20),

            // My bookings
            _buildSkeletonServiceCard(),

            const SizedBox(height: 38),

            // Latest notices heading
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                _skeletonBox(width: 145, height: 28),
                _skeletonBox(width: 70, height: 18),
              ],
            ),

            const SizedBox(height: 22),

            // Notice cards
            _buildSkeletonNoticeCard(),
            const SizedBox(height: 18),
            _buildSkeletonNoticeCard(),

            const SizedBox(height: 38),

            // Admin contact card
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(22),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(26),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _skeletonBox(width: 145, height: 24),
                  const SizedBox(height: 22),
                  Row(
                    children: [
                      _skeletonBox(width: 64, height: 64, radius: 40),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _skeletonBox(width: 145, height: 20),
                            const SizedBox(height: 12),
                            _skeletonBox(width: 125, height: 16),
                          ],
                        ),
                      ),
                      _skeletonBox(width: 58, height: 58, radius: 40),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // Reusable skeleton shape
  Widget _skeletonBox({
    double? width,
    required double height,
    double radius = 12,
  }) {
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(radius),
      ),
    );
  }

  // Service card skeleton
  Widget _buildSkeletonServiceCard() {
    return Container(
      width: double.infinity,
      height: 158,
      padding: const EdgeInsets.symmetric(horizontal: 26),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(26),
      ),
      child: Row(
        children: [
          _skeletonBox(width: 78, height: 78, radius: 18),
          const SizedBox(width: 28),
          Expanded(child: _skeletonBox(width: 130, height: 25)),
          _skeletonBox(width: 54, height: 54, radius: 40),
        ],
      ),
    );
  }

  // Notice card skeleton
  Widget _buildSkeletonNoticeCard() {
    return Container(
      width: double.infinity,
      height: 135,
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
      ),
      child: Row(
        children: [
          _skeletonBox(width: 65, height: 65, radius: 16),
          const SizedBox(width: 20),
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _skeletonBox(width: double.infinity, height: 20),
                const SizedBox(height: 12),
                _skeletonBox(width: 150, height: 20),
              ],
            ),
          ),
          const SizedBox(width: 10),
          _skeletonBox(width: 12, height: 22, radius: 6),
        ],
      ),
    );
  }

  /// ─────────────────────────────────────────
  /// Greeting with user name
  /// ─────────────────────────────────────────
  Widget _buildGreetingHeader(BuildContext context) {
    return Row(
      children: [
        GestureDetector(
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => const ProfileScreen()),
            );
          },
          child: Container(
            width: 52,
            height: 52,
            decoration: BoxDecoration(
              color: AppColors.primary.withValues(alpha: 0.1),
              shape: BoxShape.circle,
              border: Border.all(color: AppColors.primaryLight, width: 2),
            ),
            child: const Icon(
              Icons.person_rounded,
              color: AppColors.primary,
              size: 28,
            ),
          ),
        ),

        const SizedBox(width: AppSpacing.md),

        // Greeting text
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '${lang('greeting')} 👋',
                style: AppTextStyles.secondaryText,
              ),
              const SizedBox(height: AppSpacing.xs),
              Text(
                'રાજેશભાઈ પટેલ', // Will come from user data
                style: AppTextStyles.sectionTitle,
              ),
            ],
          ),
        ),

        // Notification bell
      ],
    );
  }

  /// ─────────────────────────────────────────
  /// Hall photo with overlay name
  /// ─────────────────────────────────────────
  Widget _buildHallPhotoCard(Hall hall) {
    return Container(
      height: 180,
      width: double.infinity,
      decoration: BoxDecoration(
        borderRadius: AppRadius.cardBR,
        color: AppColors.primaryDark,
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [AppColors.primary, AppColors.primaryDark],
        ),
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withValues(alpha: 0.3),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: AppRadius.cardBR,
        child: Stack(
          children: [
            // Hall image from API, if available
            if (hall.images.isNotEmpty)
              Positioned.fill(
                child: Image.network(
                  hall.images.first,
                  fit: BoxFit.cover,
                  errorBuilder: (context, error, stackTrace) {
                    return const SizedBox.shrink();
                  },
                ),
              ),

            // Green overlay to preserve your design
            Positioned.fill(
              child: Container(
                color: AppColors.primaryDark.withValues(
                  alpha: hall.images.isNotEmpty ? 0.72 : 0.0,
                ),
              ),
            ),

            // Decorative building icon
            Positioned(
              right: -20,
              top: -20,
              child: Icon(
                Icons.account_balance_rounded,
                size: 180,
                color: Colors.white.withValues(alpha: 0.08),
              ),
            ),

            // Hall information from API
            Padding(
              padding: const EdgeInsets.all(AppSpacing.xl),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.md,
                      vertical: AppSpacing.xs,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.2),
                      borderRadius: AppRadius.smallBR,
                    ),
                    child: Text(
                      lang('community_hall'),
                      style: AppTextStyles.caption.copyWith(
                        color: Colors.white,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),

                  const SizedBox(height: AppSpacing.sm),

                  Text(
                    hall.name,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextStyles.screenTitle.copyWith(
                      color: Colors.white,
                      fontSize: 22,
                    ),
                  ),

                  const SizedBox(height: AppSpacing.xs),

                  Row(
                    children: [
                      const Icon(
                        Icons.location_on_outlined,
                        color: Colors.white70,
                        size: 16,
                      ),
                      const SizedBox(width: AppSpacing.xs),
                      Expanded(
                        child: Text(
                          hall.address,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppTextStyles.secondaryText.copyWith(
                            color: Colors.white70,
                          ),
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
    );
  }

  /// ─────────────────────────────────────────
  /// Today's booking status card
  /// ─────────────────────────────────────────
  Widget _buildTodayStatusCard(Availability availability) {
    // This will come from API — hardcoded for now
    final bool isAvailableToday = true;

    return GestureDetector(
      onTap: () {
        Navigator.of(
          context,
        ).push(MaterialPageRoute(builder: (_) => const CalendarScreen()));
      },
      child: Container(
        padding: const EdgeInsets.all(AppSpacing.lg),
        decoration: BoxDecoration(
          color: AppColors.background,
          borderRadius: AppRadius.cardBR,
          border: Border.all(
            color: isAvailableToday
                ? AppColors.available.withValues(alpha: 0.3)
                : AppColors.booked.withValues(alpha: 0.3),
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.04),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Row(
          children: [
            // Status icon
            Container(
              width: 52,
              height: 52,
              decoration: BoxDecoration(
                color: isAvailableToday
                    ? AppColors.available.withValues(alpha: 0.1)
                    : AppColors.booked.withValues(alpha: 0.1),
                borderRadius: AppRadius.mediumBR,
              ),
              child: Icon(
                isAvailableToday
                    ? Icons.event_available_rounded
                    : Icons.event_busy_rounded,
                color: isAvailableToday
                    ? AppColors.available
                    : AppColors.booked,
                size: 28,
              ),
            ),

            const SizedBox(width: AppSpacing.lg),

            // Status text
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    lang('today_status'),
                    style: AppTextStyles.secondaryText,
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  Text(
                    isAvailableToday
                        ? lang('hall available')
                        : lang('hall booked'),
                    style: AppTextStyles.cardTitle.copyWith(
                      color: isAvailableToday
                          ? AppColors.available
                          : AppColors.booked,
                    ),
                  ),
                ],
              ),
            ),

            // View availability badge & arrow
            Container(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.sm,
                vertical: AppSpacing.xs,
              ),
              decoration: BoxDecoration(
                color: AppColors.primary.withValues(alpha: 0.08),
                borderRadius: AppRadius.smallBR,
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    lang('calendar'),
                    style: AppTextStyles.caption.copyWith(
                      color: AppColors.primary,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(width: 2),
                  const Icon(
                    Icons.chevron_right_rounded,
                    color: AppColors.primary,
                    size: 16,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// ─────────────────────────────────────────
  /// Three large quick action buttons
  /// ─────────────────────────────────────────
  Widget _buildQuickActions(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(lang('services'), style: AppTextStyles.sectionTitle),

        const SizedBox(height: AppSpacing.lg),

        // ── Button 1: Book Hall ──────
        _QuickActionButton(
          icon: Icons.add_circle_outline_rounded,
          label: lang('book_hall'),
          color: AppColors.primary,
          onTap: () {
            final mainShell = MainShellState.of(context);
            if (mainShell != null) {
              mainShell.switchTab(1);
            } else {
              Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => const BookingFormScreen()),
              );
            }
          },
        ),

        const SizedBox(height: AppSpacing.md),

        // ── Button 2: Availability Calendar ──────
        _QuickActionButton(
          icon: Icons.calendar_month_rounded,
          label: lang('availability_calendar'),
          color: AppColors.warning,
          onTap: () {
            Navigator.of(
              context,
            ).push(MaterialPageRoute(builder: (_) => const CalendarScreen()));
          },
        ),

        const SizedBox(height: AppSpacing.md),

        // ── Button 3: My Bookings ────────────
        _QuickActionButton(
          icon: Icons.menu_book_rounded,
          label: lang('my_bookings'),
          color: AppColors.info,
          onTap: () {
            MainShellState.of(context)?.switchTab(2);
          },
        ),
      ],
    );
  }

  /// ─────────────────────────────────────────
  /// Latest notices section
  /// ─────────────────────────────────────────
  Widget _buildNoticesSection(BuildContext context, List<Notice> notices) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(lang('latest_notices'), style: AppTextStyles.sectionTitle),
            GestureDetector(
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const AllNoticesScreen()),
                );
              },
              child: Text(
                lang('view all'),
                style: AppTextStyles.secondaryText.copyWith(
                  color: AppColors.primary,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.lg),
        ...notices.map((notice) {
          final color = notice.isPinned ? AppColors.warning : AppColors.info;

          return GestureDetector(
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => NoticeDetailScreen(notice: notice),
                ),
              );
            },
            child: _buildNoticeCard(
              title: notice.title,

              icon: notice.isPinned
                  ? Icons.campaign_rounded
                  : Icons.notifications_rounded,
              color: color,
            ),
          );
        }),
      ],
    );
  }

  /// Single notice card
  Widget _buildNoticeCard({
    required String title,
    // required String subtitle,
    required IconData icon,
    required Color color,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: AppSpacing.md),
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        color: AppColors.background,
        borderRadius: AppRadius.cardBR,
        border: Border.all(color: color.withValues(alpha: 0.2)),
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
          // Icon
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.1),
              borderRadius: AppRadius.smallBR,
            ),
            child: Icon(icon, color: color, size: 24),
          ),

          const SizedBox(width: AppSpacing.md),

          // Text
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: AppTextStyles.cardTitle),
                const SizedBox(height: AppSpacing.xs),
                // Text(subtitle, style: AppTextStyles.secondaryText),
              ],
            ),
          ),

          // Arrow
          const Icon(
            Icons.chevron_right_rounded,
            color: AppColors.textSecondary,
            size: 24,
          ),
        ],
      ),
    );
  }

  /// ─────────────────────────────────────────
  /// Admin contact card
  /// ─────────────────────────────────────────
  Widget _buildAdminContactCard(Hall hall) {
    return Container(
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
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Title
          Row(
            children: [
              const Icon(
                Icons.admin_panel_settings_rounded,
                color: AppColors.primary,
                size: 24,
              ),
              const SizedBox(width: AppSpacing.sm),
              Text(lang('admin_contact'), style: AppTextStyles.cardTitle),
            ],
          ),

          const Divider(height: AppSpacing.xl),

          // Admin info row
          Row(
            children: [
              // Avatar
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  shape: BoxShape.circle,
                  border: Border.all(color: AppColors.primaryLight),
                ),
                child: const Icon(
                  Icons.person_rounded,
                  color: AppColors.primary,
                  size: 24,
                ),
              ),

              const SizedBox(width: AppSpacing.md),

              // Name & number
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'રમેશભાઈ શાહ', // Admin name
                      style: AppTextStyles.body.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    Text('+91 98765 43210', style: AppTextStyles.secondaryText),
                  ],
                ),
              ),

              // Call button
              GestureDetector(
                onTap: () {
                  // Launch phone dialer
                },
                child: Container(
                  width: AppSize.minTouchTarget,
                  height: AppSize.minTouchTarget,
                  decoration: BoxDecoration(
                    color: AppColors.success.withValues(alpha: 0.1),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.call_rounded,
                    color: AppColors.success,
                    size: 24,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// ─────────────────────────────────────────────
/// Quick Action Button Widget
/// ─────────────────────────────────────────────
class _QuickActionButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;

  const _QuickActionButton({
    required this.icon,
    required this.label,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.xl,
          vertical: AppSpacing.lg,
        ),
        decoration: BoxDecoration(
          color: AppColors.background,
          borderRadius: AppRadius.cardBR,
          border: Border.all(color: color.withValues(alpha: 0.2)),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.04),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Row(
          children: [
            // Icon container
            Container(
              width: 52,
              height: 52,
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.1),
                borderRadius: AppRadius.mediumBR,
              ),
              child: Icon(icon, color: color, size: 28),
            ),

            const SizedBox(width: AppSpacing.lg),

            // Label
            Expanded(
              child: Text(
                label,
                style: AppTextStyles.cardTitle.copyWith(
                  color: AppColors.textPrimary,
                ),
              ),
            ),

            // Arrow
            Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.1),
                shape: BoxShape.circle,
              ),
              child: Icon(Icons.arrow_forward_rounded, color: color, size: 20),
            ),
          ],
        ),
      ),
    );
  }
}
