import 'package:child/core/theme/app_theme.dart';
import 'package:child/core/utils/app_icons.dart';
import 'package:child/core/widgets/gradient_card.dart';
import 'package:child/features/security/auth_bloc.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

class AuthScreen extends StatelessWidget {
  const AuthScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(create: (_) => AuthBloc(), child: const _AuthView());
  }
}

class _AuthView extends StatefulWidget {
  const _AuthView();

  @override
  State<_AuthView> createState() => _AuthViewState();
}

class _AuthViewState extends State<_AuthView> {
  final _currentCtrl = TextEditingController();
  final _newCtrl = TextEditingController();
  final _confirmCtrl = TextEditingController();
  bool _showCurrent = false;
  bool _showNew = false;
  bool _showConfirm = false;

  @override
  void dispose() {
    _currentCtrl.dispose();
    _newCtrl.dispose();
    _confirmCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return BlocListener<AuthBloc, AuthState>(
      listener: (ctx, state) {
        if (state.successMessage != null) {
          ScaffoldMessenger.of(ctx).showSnackBar(
            SnackBar(
              content: Row(
                children: [
                  Icon(AppIcons.check, color: Colors.white, size: 18),
                  const SizedBox(width: 8),
                  Text(state.successMessage!),
                ],
              ),
              backgroundColor: AppColors.success,
            ),
          );
        }
        if (state.errorMessage != null) {
          ScaffoldMessenger.of(ctx).showSnackBar(
            SnackBar(
              content: Row(
                children: [
                  const Icon(AppIcons.warning, color: Colors.white, size: 18),
                  const SizedBox(width: 8),
                  Text(state.errorMessage!),
                ],
              ),
              backgroundColor: AppColors.error,
            ),
          );
          ctx.read<AuthBloc>().add(const AuthErrorCleared());
        }
      },
      child: Scaffold(
        backgroundColor: isDark ? AppColors.bgDark : AppColors.bgLight,
        appBar: AppBar(
          title: const Text('Security & Auth'),
          leading: BackButton(onPressed: () => context.pop()),
        ),
        body: BlocBuilder<AuthBloc, AuthState>(
          builder: (context, state) {
            return SingleChildScrollView(
              padding: const EdgeInsets.symmetric(vertical: 8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildSecurityScore(context, state, isDark),
                  _buildLoginMethodsSection(context, state, isDark),
                  _buildPasswordSection(context, state, isDark),
                  _buildSessionSection(context, state, isDark),
                  const SizedBox(height: 32),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildSecurityScore(
    BuildContext context,
    AuthState state,
    bool isDark,
  ) {
    final score = _computeScore(state);
    final color = score >= 80
        ? AppColors.success
        : score >= 50
        ? AppColors.warning
        : AppColors.error;

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
      child: GradientCard(
        gradient: LinearGradient(
          colors: [color.withValues(alpha: 0.8), color.withValues(alpha: 0.5)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        child: Row(
          children: [
            Stack(
              alignment: Alignment.center,
              children: [
                SizedBox(
                  width: 64,
                  height: 64,
                  child: CircularProgressIndicator(
                    value: score / 100,
                    strokeWidth: 5,
                    backgroundColor: Colors.white.withValues(alpha: 0.2),
                    valueColor: const AlwaysStoppedAnimation<Color>(
                      Colors.white,
                    ),
                  ),
                ),
                Text(
                  '$score',
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w900,
                    fontSize: 18,
                  ),
                ),
              ],
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    score >= 80
                        ? 'Strong Security'
                        : score >= 50
                        ? 'Fair Security'
                        : 'Weak Security',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    _securityTip(state),
                    style: TextStyle(
                      color: Colors.white.withValues(alpha: 0.8),
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  int _computeScore(AuthState s) {
    int score = 30;
    if (s.user.isEmailVerified) score += 20;
    if (s.user.twoFactorEnabled) score += 30;
    if (s.user.biometricEnabled) score += 20;
    return score;
  }

  String _securityTip(AuthState s) {
    if (!s.user.twoFactorEnabled) return 'Enable 2FA to boost your score';
    if (!s.user.biometricEnabled) return 'Add biometric login for extra safety';
    return 'Your account is well protected';
  }

  Widget _buildLoginMethodsSection(
    BuildContext context,
    AuthState state,
    bool isDark,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SectionHeader(title: 'Login Methods'),
        SectionCard(
          children: [
            SettingsTile(
              icon: AppIcons.fingerprint,
              title: 'Biometric Login',
              subtitle: state.user.biometricEnabled
                  ? 'Fingerprint / Face ID active'
                  : 'Use fingerprint or Face ID to sign in',
              iconColor: AppColors.emerald,
              iconBg: isDark
                  ? AppColors.emerald.withValues(alpha: 0.15)
                  : AppColors.emerald.withValues(alpha: 0.1),
              trailing: state.isLoading
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : Switch(
                      value: state.user.biometricEnabled,
                      onChanged: (_) => context.read<AuthBloc>().add(
                        const BiometricToggled(),
                      ),
                    ),
              onTap: () =>
                  context.read<AuthBloc>().add(const BiometricToggled()),
            ),
            SettingsTile(
              icon: AppIcons.twoFactor,
              title: 'Two-Factor Authentication',
              subtitle: state.user.twoFactorEnabled
                  ? 'SMS code sent to ${state.user.phone}'
                  : 'Add a second layer of security',
              iconColor: AppColors.sky,
              iconBg: isDark
                  ? AppColors.sky.withValues(alpha: 0.15)
                  : AppColors.sky.withValues(alpha: 0.1),
              badge: state.user.twoFactorEnabled ? null : 1,
              trailing: state.isLoading
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : Switch(
                      value: state.user.twoFactorEnabled,
                      onChanged: (_) => context.read<AuthBloc>().add(
                        const TwoFactorToggled(),
                      ),
                    ),
              onTap: () =>
                  context.read<AuthBloc>().add(const TwoFactorToggled()),
            ),
            SettingsTile(
              icon: AppIcons.mail,
              title: 'Email Verification',
              subtitle: state.user.isEmailVerified
                  ? state.user.email
                  : 'Verify your email address',
              iconColor: state.user.isEmailVerified
                  ? AppColors.success
                  : AppColors.warning,
              iconBg: isDark
                  ? (state.user.isEmailVerified
                            ? AppColors.success
                            : AppColors.warning)
                        .withValues(alpha: 0.15)
                  : (state.user.isEmailVerified
                            ? AppColors.success
                            : AppColors.warning)
                        .withValues(alpha: 0.1),
              trailing: StatusPill(
                label: state.user.isEmailVerified ? 'Verified' : 'Verify now',
                color: state.user.isEmailVerified
                    ? AppColors.success
                    : AppColors.warning,
              ),
              onTap: state.user.isEmailVerified ? null : () {},
              showDivider: false,
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildPasswordSection(
    BuildContext context,
    AuthState state,
    bool isDark,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SectionHeader(title: 'Password'),
        Container(
          margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
          decoration: BoxDecoration(
            color: isDark ? AppColors.cardDark : AppColors.cardLight,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: isDark ? AppColors.borderDark : AppColors.borderLight,
            ),
          ),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: isDark
                            ? AppColors.primaryContainer
                            : AppColors.primaryContainerLight,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: const Icon(
                        AppIcons.key,
                        size: 18,
                        color: AppColors.primary,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Text(
                      'Change Password',
                      style: Theme.of(context).textTheme.titleSmall,
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                _passwordField(
                  context,
                  controller: _currentCtrl,
                  label: 'Current password',
                  show: _showCurrent,
                  toggle: () => setState(() => _showCurrent = !_showCurrent),
                ),
                const SizedBox(height: 12),
                _passwordField(
                  context,
                  controller: _newCtrl,
                  label: 'New password',
                  show: _showNew,
                  toggle: () => setState(() => _showNew = !_showNew),
                ),
                const SizedBox(height: 12),
                _passwordField(
                  context,
                  controller: _confirmCtrl,
                  label: 'Confirm new password',
                  show: _showConfirm,
                  toggle: () => setState(() => _showConfirm = !_showConfirm),
                ),
                const SizedBox(height: 8),
                _buildPasswordStrengthIndicator(context, isDark),
                const SizedBox(height: 16),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton(
                    onPressed: state.isLoading
                        ? null
                        : () {
                            HapticFeedback.lightImpact();
                            context.read<AuthBloc>().add(
                              PasswordChangeRequested(
                                current: _currentCtrl.text,
                                next: _newCtrl.text,
                                confirm: _confirmCtrl.text,
                              ),
                            );
                          },
                    child: state.isLoading
                        ? const SizedBox(
                            height: 18,
                            width: 18,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Colors.white,
                            ),
                          )
                        : const Text('Update Password'),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildPasswordStrengthIndicator(BuildContext context, bool isDark) {
    final pwd = _newCtrl.text;
    if (pwd.isEmpty) return const SizedBox.shrink();

    int strength = 0;
    if (pwd.length >= 8) strength++;
    if (pwd.contains(RegExp(r'[A-Z]'))) strength++;
    if (pwd.contains(RegExp(r'[0-9]'))) strength++;
    if (pwd.contains(RegExp(r'[!@#\$%^&*]'))) strength++;

    final colors = [
      AppColors.error,
      AppColors.warning,
      AppColors.warning,
      AppColors.success,
    ];
    final labels = ['Weak', 'Fair', 'Good', 'Strong'];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: List.generate(
            4,
            (i) => Expanded(
              child: Container(
                height: 4,
                margin: EdgeInsets.only(right: i < 3 ? 4 : 0),
                decoration: BoxDecoration(
                  color: i < strength
                      ? colors[strength - 1]
                      : (isDark ? AppColors.borderDark : AppColors.borderLight),
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
          ),
        ),
        if (strength > 0) ...[
          const SizedBox(height: 4),
          Text(
            labels[strength - 1],
            style: TextStyle(
              fontSize: 11,
              color: colors[strength - 1],
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ],
    );
  }

  Widget _passwordField(
    BuildContext context, {
    required TextEditingController controller,
    required String label,
    required bool show,
    required VoidCallback toggle,
  }) {
    return StatefulBuilder(
      builder: (_, setState) => TextField(
        controller: controller,
        obscureText: !show,
        onChanged: (_) => setState(() {}),
        decoration: InputDecoration(
          labelText: label,
          suffixIcon: IconButton(
            icon: Icon(show ? AppIcons.eyeOff : AppIcons.eye, size: 18),
            onPressed: toggle,
          ),
        ),
      ),
    );
  }

  Widget _buildSessionSection(
    BuildContext context,
    AuthState state,
    bool isDark,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SectionHeader(title: 'Active Sessions'),
        SectionCard(
          children: [
            SettingsTile(
              icon: AppIcons.phone,
              title: 'Android · Lagos, NG',
              subtitle: 'This device · Last active just now',
              iconColor: AppColors.success,
              iconBg: isDark
                  ? AppColors.success.withValues(alpha: 0.15)
                  : AppColors.success.withValues(alpha: 0.1),
              trailing: const StatusPill(
                label: 'Current',
                color: AppColors.success,
              ),
              onTap: () => ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('This is your current session')),
              ),
            ),
            SettingsTile(
              icon: AppIcons.building,
              title: 'Chrome · Abuja, NG',
              subtitle: '2 days ago',
              iconColor: AppColors.warning,
              iconBg: isDark
                  ? AppColors.warning.withValues(alpha: 0.15)
                  : AppColors.warning.withValues(alpha: 0.1),
              trailing: TextButton(
                onPressed: () => ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Session revoked'),
                    backgroundColor: AppColors.error,
                  ),
                ),
                style: TextButton.styleFrom(
                  foregroundColor: AppColors.error,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 4,
                  ),
                  minimumSize: Size.zero,
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                ),
                child: const Text('Revoke', style: TextStyle(fontSize: 12)),
              ),
              onTap: () => ScaffoldMessenger.of(
                context,
              ).showSnackBar(const SnackBar(content: Text('Session details'))),
            ),
          ],
        ),
      ],
    );
  }
}
