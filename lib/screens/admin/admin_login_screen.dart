import 'package:flutter/material.dart';
import '../../core/theme/app_theme.dart';
import '../../localization/languages/lang.dart';
import '../../screens/admin/admin_shell.dart';

class AdminLoginScreen extends StatefulWidget {
  const AdminLoginScreen({super.key});

  @override
  State<AdminLoginScreen> createState() => _AdminLoginScreenState();
}

class _AdminLoginScreenState extends State<AdminLoginScreen> {
  final _passwordController = TextEditingController();
  bool _obscure = true;
  bool _isLoading = false;
  String _error = '';

  @override
  void dispose() {
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _login() async {
    final password = _passwordController.text.trim();

    if (password.isEmpty) {
      setState(() => _error = lang('field_required'));
      return;
    }

    setState(() {
      _isLoading = true;
      _error = '';
    });

    await Future.delayed(const Duration(seconds: 1));

    if (!mounted) return;

    // Simple password check (replace with real auth)
    if (password == 'admin123') {
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(
          builder: (_) => const AdminShell(),
        ),
      );
    } else {
      setState(() {
        _isLoading = false;
        _error = lang('wrong_password');
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text(lang('admin_login')),
        leading: IconButton(
          onPressed: () => Navigator.pop(context),
          icon: const Icon(Icons.arrow_back_rounded),
        ),
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.pagePadding),
          child: Column(
            children: [
              const Spacer(),

              // Icon
              Container(
                width: 100,
                height: 100,
                decoration: BoxDecoration(
                  color: AppColors.primaryDark.withOpacity(0.1),
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: AppColors.primaryDark.withOpacity(0.3),
                    width: 2,
                  ),
                ),
                child: const Icon(
                  Icons.admin_panel_settings_rounded,
                  size: 52,
                  color: AppColors.primaryDark,
                ),
              ),

              const SizedBox(height: AppSpacing.xl),

              Text(
                lang('admin_panel'),
                style: AppTextStyles.screenTitle,
              ),

              const SizedBox(height: AppSpacing.xxxl),

              // Password field
              TextField(
                controller: _passwordController,
                obscureText: _obscure,
                style: AppTextStyles.body.copyWith(
                  letterSpacing: 2,
                ),
                decoration: InputDecoration(
                  labelText: lang('admin_password'),
                  hintText: lang('enter_password'),
                  prefixIcon: const Icon(
                    Icons.lock_rounded,
                    color: AppColors.primary,
                  ),
                  suffixIcon: GestureDetector(
                    onTap: () =>
                        setState(() => _obscure = !_obscure),
                    child: Icon(
                      _obscure
                          ? Icons.visibility_off_rounded
                          : Icons.visibility_rounded,
                      color: AppColors.textSecondary,
                    ),
                  ),
                  errorText:
                      _error.isNotEmpty ? _error : null,
                ),
                onChanged: (_) {
                  if (_error.isNotEmpty) {
                    setState(() => _error = '');
                  }
                },
                onSubmitted: (_) => _login(),
              ),

              const SizedBox(height: AppSpacing.xl),

              // Login button
              SizedBox(
                width: double.infinity,
                height: AppSize.buttonHeight,
                child: ElevatedButton(
                  onPressed: _isLoading ? null : _login,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primaryDark,
                  ),
                  child: _isLoading
                      ? const SizedBox(
                          width: 24,
                          height: 24,
                          child: CircularProgressIndicator(
                            strokeWidth: 2.5,
                            valueColor:
                                AlwaysStoppedAnimation<Color>(
                              AppColors.textOnPrimary,
                            ),
                          ),
                        )
                      : Row(
                          mainAxisAlignment:
                              MainAxisAlignment.center,
                          children: [
                            const Icon(Icons.login_rounded,
                                size: 22),
                            const SizedBox(width: AppSpacing.md),
                            Text(
                              lang('admin_login'),
                              style: AppTextStyles.buttonText,
                            ),
                          ],
                        ),
                ),
              ),

              const Spacer(flex: 2),
            ],
          ),
        ),
      ),
    );
  }
}