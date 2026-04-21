import 'package:child/core/theme/app_theme.dart';
import 'package:child/core/utils/app_icons.dart';
import 'package:child/core/widgets/gradient_card.dart';
import 'package:child/features/settings/personal_info/info_bloc.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:shimmer/shimmer.dart';

class PersonalInfoScreen extends StatelessWidget {
  const PersonalInfoScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => ProfileBloc(),
      child: const _PersonalInfoView(),
    );
  }
}

class _PersonalInfoView extends StatefulWidget {
  const _PersonalInfoView();

  @override
  State<_PersonalInfoView> createState() => _PersonalInfoViewState();
}

class _PersonalInfoViewState extends State<_PersonalInfoView> {
  late final TextEditingController _nameCtrl;
  late final TextEditingController _emailCtrl;
  late final TextEditingController _phoneCtrl;
  bool _initialized = false;

  @override
  void dispose() {
    _nameCtrl.dispose();
    _emailCtrl.dispose();
    _phoneCtrl.dispose();
    super.dispose();
  }

  void _initControllers(ProfileState state) {
    if (_initialized) return;
    _nameCtrl = TextEditingController(text: state.editName);
    _emailCtrl = TextEditingController(text: state.editEmail);
    _phoneCtrl = TextEditingController(text: state.editPhone);
    _initialized = true;
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return BlocConsumer<ProfileBloc, ProfileState>(
      listener: (ctx, state) {
        if (state.successMessage != null) {
          ScaffoldMessenger.of(ctx).showSnackBar(
            SnackBar(
              content: Row(
                children: [
                  Icon(AppIcons.check, color: Colors.white, size: 16),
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
              content: Text(state.errorMessage!),
              backgroundColor: AppColors.error,
            ),
          );
          ctx.read<ProfileBloc>().add(const ProfileErrorCleared());
        }
      },
      builder: (context, state) {
        if (!state.isLoading) _initControllers(state);

        return Scaffold(
          backgroundColor: isDark ? AppColors.bgDark : AppColors.bgLight,
          appBar: AppBar(
            title: const Text('Personal Information'),
            leading: BackButton(onPressed: () => context.pop()),
            actions: [
              if (state.isDirty)
                TextButton(
                  onPressed: state.isSaving
                      ? null
                      : () => context.read<ProfileBloc>().add(
                          const ProfileSaved(),
                        ),
                  child: state.isSaving
                      ? const SizedBox(
                          width: 16,
                          height: 16,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: AppColors.primary,
                          ),
                        )
                      : const Text(
                          'Save',
                          style: TextStyle(
                            color: AppColors.primary,
                            fontWeight: FontWeight.w700,
                            fontSize: 15,
                          ),
                        ),
                ),
              const SizedBox(width: 8),
            ],
          ),
          body: state.isLoading
              ? _buildShimmer(isDark)
              : _buildForm(context, state, isDark),
        );
      },
    );
  }

  // ── Shimmer skeleton ───────────────────────────────────────────────────────

  Widget _buildShimmer(bool isDark) {
    final base = isDark ? AppColors.cardDark2 : const Color(0xFFE8E4FF);
    final highlight = isDark ? AppColors.cardDark : const Color(0xFFF0EEFF);
    return Shimmer.fromColors(
      baseColor: base,
      highlightColor: highlight,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            // Avatar placeholder
            Center(
              child: Column(
                children: [
                  Container(
                    width: 88,
                    height: 88,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(24),
                    ),
                  ),
                  const SizedBox(height: 10),
                  Container(
                    width: 120,
                    height: 14,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(7),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 32),
            // Field skeletons
            ...List.generate(
              4,
              (i) => Padding(
                padding: const EdgeInsets.only(bottom: 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      width: 80,
                      height: 12,
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(6),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Container(
                      width: double.infinity,
                      height: 52,
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ── Form ───────────────────────────────────────────────────────────────────

  Widget _buildForm(BuildContext context, ProfileState state, bool isDark) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Avatar section
          Center(
            child: Stack(
              children: [
                Container(
                  width: 88,
                  height: 88,
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [AppColors.primary, AppColors.secondary],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(24),
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.primary.withValues(alpha: 0.35),
                        blurRadius: 16,
                        offset: const Offset(0, 6),
                      ),
                    ],
                  ),
                  alignment: Alignment.center,
                  child: Text(
                    state.user.avatarInitials,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 28,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                ),
                Positioned(
                  bottom: 0,
                  right: 0,
                  child: GestureDetector(
                    onTap: () => context.read<ProfileBloc>().add(
                      const ProfileAvatarChangeRequested(),
                    ),
                    child: Container(
                      width: 28,
                      height: 28,
                      decoration: BoxDecoration(
                        color: AppColors.primary,
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(
                          color: isDark ? AppColors.bgDark : AppColors.bgLight,
                          width: 2,
                        ),
                      ),
                      child: const Icon(
                        AppIcons.camera,
                        size: 14,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 8),
          Center(
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                StatusPill(label: state.user.role, color: AppColors.primary),
                if (state.user.isPremium) ...[
                  const SizedBox(width: 6),
                  const StatusPill(label: 'PRO', color: AppColors.amber),
                ],
              ],
            ),
          ),

          const SizedBox(height: 28),

          // Full name
          _buildField(
            context,
            label: 'Full Name',
            controller: _nameCtrl,
            hint: 'Your full name',
            icon: AppIcons.person,
            inputType: TextInputType.name,
            onChanged: (v) =>
                context.read<ProfileBloc>().add(ProfileNameChanged(v)),
          ),
          const SizedBox(height: 14),

          // Email
          _buildField(
            context,
            label: 'Email Address',
            controller: _emailCtrl,
            hint: 'your@email.com',
            icon: AppIcons.mail,
            inputType: TextInputType.emailAddress,
            onChanged: (v) =>
                context.read<ProfileBloc>().add(ProfileEmailChanged(v)),
            trailing: state.user.isEmailVerified
                ? const Icon(
                    AppIcons.verified,
                    size: 18,
                    color: AppColors.success,
                  )
                : GestureDetector(
                    onTap: () => ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Verification email sent'),
                        backgroundColor: AppColors.success,
                      ),
                    ),
                    child: const StatusPill(
                      label: 'Verify',
                      color: AppColors.warning,
                    ),
                  ),
          ),
          const SizedBox(height: 14),

          // Phone
          _buildField(
            context,
            label: 'Phone Number',
            controller: _phoneCtrl,
            hint: '+234 000 000 0000',
            icon: AppIcons.phone,
            inputType: TextInputType.phone,
            onChanged: (v) =>
                context.read<ProfileBloc>().add(ProfilePhoneChanged(v)),
          ),
          const SizedBox(height: 14),

          // Role (read-only)
          _buildReadOnly(
            context,
            isDark,
            label: 'Account Role',
            value: state.user.role,
            icon: AppIcons.badge,
          ),
          const SizedBox(height: 14),

          // Linked children count (read-only)
          _buildReadOnly(
            context,
            isDark,
            label: 'Linked Children',
            value: '${state.user.linkedChildIds.length} children',
            icon: AppIcons.peopleFill,
          ),

          const SizedBox(height: 28),

          // Save button (bottom)
          SizedBox(
            width: double.infinity,
            child: FilledButton(
              onPressed: state.isSaving || !state.isDirty
                  ? null
                  : () => context.read<ProfileBloc>().add(const ProfileSaved()),
              child: state.isSaving
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.white,
                      ),
                    )
                  : Text(state.isDirty ? 'Save Changes' : 'No Changes'),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildField(
    BuildContext context, {
    required String label,
    required TextEditingController controller,
    required String hint,
    required IconData icon,
    required TextInputType inputType,
    required ValueChanged<String> onChanged,
    Widget? trailing,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: Theme.of(context).textTheme.labelMedium),
        const SizedBox(height: 6),
        TextField(
          controller: controller,
          keyboardType: inputType,
          onChanged: onChanged,
          decoration: InputDecoration(
            hintText: hint,
            prefixIcon: Icon(icon, size: 18),
            suffixIcon: trailing != null
                ? Padding(
                    padding: const EdgeInsets.only(right: 12),
                    child: trailing,
                  )
                : null,
            suffixIconConstraints: const BoxConstraints(minHeight: 36),
          ),
        ),
      ],
    );
  }

  Widget _buildReadOnly(
    BuildContext context,
    bool isDark, {
    required String label,
    required String value,
    required IconData icon,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: Theme.of(context).textTheme.labelMedium),
        const SizedBox(height: 6),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          decoration: BoxDecoration(
            color: isDark ? AppColors.cardDark2 : AppColors.surfaceLight,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: isDark ? AppColors.borderDark : AppColors.borderLight,
            ),
          ),
          child: Row(
            children: [
              Icon(
                icon,
                size: 18,
                color: isDark
                    ? AppColors.textMutedDark
                    : AppColors.textMutedLight,
              ),
              const SizedBox(width: 12),
              Text(
                value,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: isDark
                      ? AppColors.textSecDark
                      : AppColors.textSecLight,
                ),
              ),
              const Spacer(),
              Icon(
                AppIcons.lock,
                size: 14,
                color: isDark
                    ? AppColors.textMutedDark
                    : AppColors.textMutedLight,
              ),
            ],
          ),
        ),
      ],
    );
  }
}
