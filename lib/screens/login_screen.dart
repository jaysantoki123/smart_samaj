import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../core/theme/app_theme.dart';
import '../localization/languages/lang.dart';
import '../services/auth_service.dart';
import 'main_shell.dart';


class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  // ── Controllers ────────────────────────────
  final _mobileController = TextEditingController();
  final _otpControllers = List.generate(
    6,
    (_) => TextEditingController(),
  );
  final _otpFocusNodes = List.generate(
    6,
    (_) => FocusNode(),
  );

  // ── State ──────────────────────────────────
  bool _isOtpSent = false;
  bool _isLoading = false;
  String _mobileError = '';
  String _otpError = '';
  int _resendSeconds = 0;

  @override
  void dispose() {
    _mobileController.dispose();
    for (final c in _otpControllers) {
      c.dispose();
    }
    for (final f in _otpFocusNodes) {
      f.dispose();
    }
    super.dispose();
  }

  // ── Validate Mobile ────────────────────────
  bool _validateMobile() {
    final mobile = _mobileController.text.trim();

    if (mobile.isEmpty) {
      setState(() => _mobileError = lang('field_required'));
      return false;
    }

    if (mobile.length != 10 ||
        !RegExp(r'^[6-9]\d{9}$').hasMatch(mobile)) {
      setState(
        () => _mobileError = lang('error_invalid_mobile'),
      );
      return false;
    }

    setState(() => _mobileError = '');
    return true;
  }

  // ── Send OTP ───────────────────────────────
  Future<void> _sendOtp() async {
    if (!_validateMobile()) return;

    setState(() => _isLoading = true);

    final result = await AuthService.instance.sendOtp(_mobileController.text.trim());

    if (!mounted) return;

    setState(() => _isLoading = false);

    if (result['success'] == true) {
      setState(() {
        _isOtpSent = true;
        _resendSeconds = 30;
      });

      _startResendTimer();

      final msg = result['otp'] != null
          ? '${result['message']} (Dev OTP: ${result['otp']})'
          : result['message'];

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(msg),
          backgroundColor: AppColors.success,
        ),
      );

      _otpFocusNodes[0].requestFocus();
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(result['message'] ?? 'Failed to send OTP'),
          backgroundColor: AppColors.error,
        ),
      );
    }
  }

  // ── Resend Timer ───────────────────────────
  void _startResendTimer() {
    Future.doWhile(() async {
      await Future.delayed(const Duration(seconds: 1));
      if (!mounted) return false;

      setState(() => _resendSeconds--);

      return _resendSeconds > 0;
    });
  }

  // ── Verify OTP ─────────────────────────────
  Future<void> _verifyOtp() async {
    final otp = _otpControllers
        .map((c) => c.text)
        .join();

    if (otp.length != 6) {
      setState(
        () => _otpError = lang('error_invalid_otp'),
      );
      return;
    }

    setState(() {
      _otpError = '';
      _isLoading = true;
    });

    final result = await AuthService.instance.verifyOtp(
      _mobileController.text.trim(),
      otp,
    );

    if (!mounted) return;

    setState(() => _isLoading = false);

    if (result['success'] == true) {
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(
          builder: (_) => const MainShell(),
        ),
      );
    } else {
      setState(() {
        _otpError = result['message'] ?? lang('error_invalid_otp');
      });
    }
  }

  // ── Change Number ──────────────────────────
  void _changeNumber() {
    setState(() {
      _isOtpSent = false;
      _otpError = '';
      _resendSeconds = 0;
      for (final c in _otpControllers) {
        c.clear();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppSpacing.pagePadding),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const SizedBox(height: AppSpacing.xxxl),

              // ── Header ─────────────────────
              _buildHeader(),

              const SizedBox(height: AppSpacing.xxxl),

              // ── Form Card ──────────────────
              _buildFormCard(),

              const SizedBox(height: AppSpacing.xl),

              // ── Terms Text ─────────────────
              _buildTermsText(),
            ],
          ),
        ),
      ),
    );
  }

  /// ─────────────────────────────────────────
  /// Header with logo and titles
  /// ─────────────────────────────────────────
  Widget _buildHeader() {
    return Column(
      children: [
        // Logo
        Container(
          width: 100,
          height: 100,
          decoration: BoxDecoration(
            color: AppColors.surface,
            shape: BoxShape.circle,
            border: Border.all(
              color: AppColors.primaryLight,
              width: 2.5,
            ),
          ),
          child: const Icon(
            Icons.account_balance_rounded,
            size: 48,
            color: AppColors.primary,
          ),
        ),

        const SizedBox(height: AppSpacing.lg),

        // App Name
        Text(
          lang('app_name'),
          style: AppTextStyles.appName,
        ),

        const SizedBox(height: AppSpacing.sm),

        // Subtitle
        Text(
          _isOtpSent
              ? lang('otp_subtitle')
              : lang('login_subtitle'),
          style: AppTextStyles.secondaryText,
          textAlign: TextAlign.center,
        ),
      ],
    );
  }

  /// ─────────────────────────────────────────
  /// Form Card — switches between mobile & OTP
  /// ─────────────────────────────────────────
  Widget _buildFormCard() {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.xl),
      decoration: BoxDecoration(
        color: AppColors.background,
        borderRadius: AppRadius.cardBR,
        border: Border.all(color: AppColors.border),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: _isOtpSent
          ? _buildOtpSection()
          : _buildMobileSection(),
    );
  }

  /// ─────────────────────────────────────────
  /// Mobile Number Input Section
  /// ─────────────────────────────────────────
  Widget _buildMobileSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Label
        Text(
          lang('mobile_number'),
          style: AppTextStyles.cardTitle,
        ),

        const SizedBox(height: AppSpacing.md),

        // Mobile Input
        TextField(
          controller: _mobileController,
          keyboardType: TextInputType.phone,
          maxLength: 10,
          style: AppTextStyles.body.copyWith(
            fontSize: 20,
            letterSpacing: 2,
          ),
          inputFormatters: [
            FilteringTextInputFormatter.digitsOnly,
          ],
          decoration: InputDecoration(
            hintText: lang('mobile_hint'),
            prefixIcon: Container(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.md,
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(
                    Icons.phone_android_rounded,
                    color: AppColors.primary,
                    size: AppSize.iconSize,
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  Text(
                    '+91',
                    style: AppTextStyles.body.copyWith(
                      fontSize: 20,
                      color: AppColors.textSecondary,
                    ),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  Container(
                    width: 1,
                    height: 28,
                    color: AppColors.border,
                  ),
                ],
              ),
            ),
            counterText: '',
            errorText: _mobileError.isNotEmpty
                ? _mobileError
                : null,
            errorStyle: AppTextStyles.caption.copyWith(
              color: AppColors.error,
            ),
          ),
          onChanged: (_) {
            if (_mobileError.isNotEmpty) {
              setState(() => _mobileError = '');
            }
          },
        ),

        const SizedBox(height: AppSpacing.xl),

        // Send OTP Button
        SizedBox(
          height: AppSize.buttonHeight,
          child: ElevatedButton(
            onPressed: _isLoading ? null : _sendOtp,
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
                      const Icon(Icons.sms_rounded, size: 22),
                      const SizedBox(width: AppSpacing.md),
                      Text(
                        lang('send_otp'),
                        style: AppTextStyles.buttonText,
                      ),
                    ],
                  ),
          ),
        ),
      ],
    );
  }

  /// ─────────────────────────────────────────
  /// OTP Input Section
  /// ─────────────────────────────────────────
  Widget _buildOtpSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Mobile number display with change option
        _buildMobileDisplay(),

        const SizedBox(height: AppSpacing.xl),

        // OTP Label
        Text(
          lang('otp_subtitle'),
          style: AppTextStyles.cardTitle,
        ),

        const SizedBox(height: AppSpacing.lg),

        // OTP Boxes
        _buildOtpBoxes(),

        // OTP Error
        if (_otpError.isNotEmpty) ...[
          const SizedBox(height: AppSpacing.sm),
          Text(
            _otpError,
            style: AppTextStyles.caption.copyWith(
              color: AppColors.error,
            ),
            textAlign: TextAlign.center,
          ),
        ],

        const SizedBox(height: AppSpacing.xl),

        // Verify Button
        SizedBox(
          height: AppSize.buttonHeight,
          child: ElevatedButton(
            onPressed: _isLoading ? null : _verifyOtp,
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
                      const Icon(
                        Icons.verified_rounded,
                        size: 22,
                      ),
                      const SizedBox(width: AppSpacing.md),
                      Text(
                        lang('verify_otp'),
                        style: AppTextStyles.buttonText,
                      ),
                    ],
                  ),
          ),
        ),

        const SizedBox(height: AppSpacing.lg),

        // Resend OTP
        _buildResendButton(),
      ],
    );
  }

  /// ─────────────────────────────────────────
  /// Shows the entered mobile with change link
  /// ─────────────────────────────────────────
  Widget _buildMobileDisplay() {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: AppRadius.smallBR,
      ),
      child: Row(
        children: [
          const Icon(
            Icons.phone_android_rounded,
            color: AppColors.primary,
            size: 20,
          ),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Text(
              '${lang('otp_sent_to')}+91 ${_mobileController.text}',
              style: AppTextStyles.body.copyWith(
                fontWeight: FontWeight.w500,
              ),
              overflow: TextOverflow.ellipsis,
            ),
          ),
          const SizedBox(width: AppSpacing.sm),
          GestureDetector(
            onTap: _changeNumber,
            child: Text(
              lang('change_number'),
              style: AppTextStyles.secondaryText.copyWith(
                color: AppColors.primary,
                fontWeight: FontWeight.w600,
                decoration: TextDecoration.underline,
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// ─────────────────────────────────────────
  /// 6 individual OTP input boxes
  /// ─────────────────────────────────────────
  Widget _buildOtpBoxes() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: List.generate(6, (index) {
        return SizedBox(
          width: 48,
          height: 56,
          child: TextField(
            controller: _otpControllers[index],
            focusNode: _otpFocusNodes[index],
            keyboardType: TextInputType.number,
            textAlign: TextAlign.center,
            maxLength: 1,
            style: AppTextStyles.screenTitle.copyWith(
              fontSize: 22,
              fontWeight: FontWeight.w700,
            ),
            inputFormatters: [
              FilteringTextInputFormatter.digitsOnly,
            ],
            decoration: InputDecoration(
              counterText: '',
              contentPadding: EdgeInsets.zero,
              enabledBorder: OutlineInputBorder(
                borderRadius: AppRadius.smallBR,
                borderSide: BorderSide(
                  color: _otpError.isNotEmpty
                      ? AppColors.error
                      : AppColors.border,
                  width: 1.5,
                ),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: AppRadius.smallBR,
                borderSide: const BorderSide(
                  color: AppColors.primary,
                  width: 2,
                ),
              ),
              filled: true,
              fillColor: _otpControllers[index].text.isNotEmpty
                  ? AppColors.surface
                  : AppColors.background,
            ),
            onChanged: (value) {
              // Clear error on typing
              if (_otpError.isNotEmpty) {
                setState(() => _otpError = '');
              }

              if (value.isNotEmpty && index < 5) {
                // Move to next field
                _otpFocusNodes[index + 1].requestFocus();
              } else if (value.isEmpty && index > 0) {
                // Move to previous field on delete
                _otpFocusNodes[index - 1].requestFocus();
              }

              // Auto verify when all 6 digits entered
              final otp = _otpControllers
                  .map((c) => c.text)
                  .join();
              if (otp.length == 6) {
                _verifyOtp();
              }

              setState(() {});
            },
          ),
        );
      }),
    );
  }

  /// ─────────────────────────────────────────
  /// Resend OTP button with countdown
  /// ─────────────────────────────────────────
  Widget _buildResendButton() {
    return Center(
      child: _resendSeconds > 0
          ? Text(
              '${lang('resend_otp_in')} $_resendSeconds ${lang('seconds')}',
              style: AppTextStyles.secondaryText,
            )
          : TextButton(
              onPressed: () {
                for (final c in _otpControllers) {
                  c.clear();
                }
                _sendOtp();
              },
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(
                    Icons.refresh_rounded,
                    size: 20,
                    color: AppColors.primary,
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  Text(
                    lang('resend_otp'),
                    style: AppTextStyles.body.copyWith(
                      color: AppColors.primary,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
    );
  }

  /// ─────────────────────────────────────────
  /// Terms text at bottom
  /// ─────────────────────────────────────────
  Widget _buildTermsText() {
    return Text(
      lang('agree_terms'),
      style: AppTextStyles.caption,
      textAlign: TextAlign.center,
    );
  }
}