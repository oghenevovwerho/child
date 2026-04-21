import 'package:badges/badges.dart' as badges;
import 'package:child/app_router.dart';
import 'package:child/core/theme/theme_bloc.dart';
import 'package:child/core/utils/app_icons.dart';
import 'package:child/core/theme/app_theme.dart';
import 'package:child/core/utils/extensions.dart';
import 'package:child/core/widgets/gradient_card.dart';
import 'package:child/features/settings_new/bloc/settings_bloc.dart';
import 'package:child/features/settings_new/data.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => SettingsBloc()..add(const SettingsLoaded()),
      child: const _SettingsView(),
    );
  }
}

class _SettingsView extends StatelessWidget {
  const _SettingsView();

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Scaffold(
      backgroundColor: isDark ? AppColors.bgDark : AppColors.bgLight,
      body: BlocBuilder<SettingsBloc, SettingsState>(
        builder: (context, state) {
          return CustomScrollView(
            slivers: [
              _buildAppBar(context, state, isDark),
              SliverToBoxAdapter(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildProfileCard(context, state, isDark),
                    const SizedBox(height: 8),
                    _buildLinkedChildrenPreview(context, isDark),
                    const SizedBox(height: 4),
                    _buildAccountSection(context, state, isDark),
                    _buildSchoolSection(context, isDark),
                    _buildFinanceSection(context, isDark),
                    _buildNotificationsSection(context, state, isDark),
                    _buildAppearanceSection(context, isDark),
                    _buildPrivacySection(context, isDark),
                    _buildSupportSection(context, isDark),
                    _buildDangerZone(context, isDark),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  // ── App Bar ──────────────────────────────────────────────────────────────────

  Widget _buildAppBar(BuildContext context, SettingsState state, bool isDark) {
    return SliverAppBar(
      floating: true,
      snap: true,
      pinned: false,
      backgroundColor: isDark ? AppColors.bgDark : AppColors.bgLight,
      title: Text(
        'Settings',
        style: Theme.of(context).textTheme.headlineMedium,
      ),
      actions: [
        badges.Badge(
          badgeContent: const Text(
            '3',
            style: TextStyle(
              color: Colors.white,
              fontSize: 9,
              fontWeight: FontWeight.w800,
            ),
          ),
          badgeStyle: const badges.BadgeStyle(
            badgeColor: AppColors.error,
            padding: EdgeInsets.all(4),
          ),
          child: IconButton(
            icon: Icon(
              AppIcons.notification,
              color: isDark
                  ? AppColors.textPrimaryDark
                  : AppColors.textPrimaryLight,
            ),
            onPressed: () => context.go(AppRoutes.notifications),
          ),
        ),
        const SizedBox(width: 4),
      ],
    );
  }

  // ── Profile Card ─────────────────────────────────────────────────────────────

  Widget _buildProfileCard(
    BuildContext context,
    SettingsState state,
    bool isDark,
  ) {
    final user = state.user;
    return Padding(
      padding: const EdgeInsets.fromLTRB(8, 4, 8, 0),
      child: GradientCard(
        padding: const EdgeInsets.all(20),
        gradient: const LinearGradient(
          colors: [Color(0xFF4C1D95), Color(0xFF7C3AED), Color(0xFFA855F7)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          stops: [0.0, 0.5, 1.0],
        ),
        child: Row(
          children: [
            Stack(
              children: [
                Container(
                  width: 60,
                  height: 60,
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(
                      color: Colors.white.withValues(alpha: 0.3),
                      width: 1.5,
                    ),
                  ),
                  alignment: Alignment.center,
                  child: Text(
                    user.avatarInitials,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 20,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
                if (user.isPremium)
                  Positioned(
                    bottom: -2,
                    right: -2,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 5,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.amber,
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: const Text(
                        'PRO',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 8,
                          fontWeight: FontWeight.w900,
                          letterSpacing: 0.5,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Text(
                        user.name,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 18,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(width: 6),
                      if (user.isEmailVerified)
                        Icon(
                          AppIcons.verified,
                          size: 16,
                          color: AppColors.success,
                        ),
                    ],
                  ),
                  const SizedBox(height: 3),
                  Text(
                    user.email,
                    style: TextStyle(
                      color: Colors.white.withValues(alpha: 0.75),
                      fontSize: 12,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    user.phone,
                    style: TextStyle(
                      color: Colors.white.withValues(alpha: 0.65),
                      fontSize: 11,
                    ),
                  ),
                ],
              ),
            ),
            GestureDetector(
              onTap: () => context.push(AppRoutes.personalInfo),
              child: Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(
                    color: Colors.white.withValues(alpha: 0.2),
                  ),
                ),
                child: const Icon(AppIcons.edit, color: Colors.white, size: 18),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ── Linked Children Preview ──────────────────────────────────────────────────

  Widget _buildLinkedChildrenPreview(BuildContext context, bool isDark) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(8, 12, 8, 4),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: isDark ? AppColors.cardDark : AppColors.cardLight,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: isDark ? AppColors.borderDark : AppColors.borderLight,
          ),
        ),
        child: Row(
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
                AppIcons.child,
                size: 18,
                color: AppColors.primary,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '${DummyData.children.length} Children Linked',
                    style: Theme.of(context).textTheme.titleSmall,
                  ),
                  const SizedBox(height: 2),
                  Text(
                    DummyData.children
                        .map((c) => c.name.split(' ').first)
                        .join(' · '),
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ],
              ),
            ),
            Row(
              children: DummyData.children
                  .map(
                    (c) => Padding(
                      padding: const EdgeInsets.only(left: 4),
                      child: AvatarChip(
                        initials: c.avatarInitials,
                        color: c.subjectColor,
                        size: 32,
                        fontSize: 11,
                      ),
                    ),
                  )
                  .toList(),
            ),
          ],
        ),
      ),
    );
  }

  // ── Account Section ──────────────────────────────────────────────────────────

  Widget _buildAccountSection(
    BuildContext context,
    SettingsState state,
    bool isDark,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SectionHeader(title: 'Account'),
        SectionCard(
          children: [
            SettingsTile(
              icon: AppIcons.person,
              title: 'Personal Information',
              subtitle: 'Name, email, phone number',
              onTap: () => context.push(AppRoutes.personalInfo),
            ),
            SettingsTile(
              icon: AppIcons.shield,
              title: 'Security & Authentication',
              subtitle: state.user.twoFactorEnabled
                  ? '2FA enabled · Biometric ${state.user.biometricEnabled ? "on" : "off"}'
                  : 'Password only · 2FA off',
              onTap: () => context.push(AppRoutes.auth),
              iconColor: AppColors.emerald,
              iconBg: isDark
                  ? AppColors.emerald.withValues(alpha: 0.15)
                  : AppColors.emerald.withValues(alpha: 0.1),
              badge: state.user.twoFactorEnabled ? null : 1,
            ),
            SettingsTile(
              icon: AppIcons.verified,
              title: 'Verification Status',
              subtitle:
                  'Email ${state.user.isEmailVerified ? "✓" : "✗"} · Phone ${state.user.isPhoneVerified ? "✓" : "✗"}',
              onTap: () => context.push(AppRoutes.personalInfo),
              iconColor: state.user.isEmailVerified
                  ? AppColors.info
                  : AppColors.warning,
              iconBg: isDark
                  ? AppColors.info.withValues(alpha: 0.15)
                  : AppColors.info.withValues(alpha: 0.1),
              trailing: StatusPill(
                label: state.user.isEmailVerified ? 'Verified' : 'Pending',
                color: state.user.isEmailVerified
                    ? AppColors.success
                    : AppColors.warning,
              ),
              showDivider: false,
            ),
          ],
        ),
      ],
    );
  }

  // ── School Section ───────────────────────────────────────────────────────────

  Widget _buildSchoolSection(BuildContext context, bool isDark) {
    final school = DummyData.school;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SectionHeader(title: 'School'),
        SectionCard(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
              child: Row(
                children: [
                  Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [AppColors.primary, AppColors.secondary],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    alignment: Alignment.center,
                    child: Text(
                      school.logoInitials,
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w900,
                        fontSize: 14,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          school.name,
                          style: Theme.of(context).textTheme.titleSmall,
                        ),
                        const SizedBox(height: 2),
                        Text(
                          '${school.city} · ${school.type}',
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                      ],
                    ),
                  ),
                  Row(
                    children: [
                      const Icon(
                        AppIcons.star,
                        size: 14,
                        color: AppColors.amber,
                      ),
                      const SizedBox(width: 3),
                      Text(
                        school.rating.toStringAsFixed(1),
                        style: Theme.of(context).textTheme.labelMedium
                            ?.copyWith(color: AppColors.amber),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            Divider(
              indent: 16,
              endIndent: 16,
              height: 1,
              color: isDark ? AppColors.borderDark : AppColors.borderLight,
            ),
            SettingsTile(
              icon: AppIcons.schoolOutline,
              title: 'School Profile',
              subtitle: 'Address, contact, website, accreditation',
              onTap: () => context.push(AppRoutes.schoolDetail),
            ),
            SettingsTile(
              icon: AppIcons.peopleFill,
              title: 'Children at this School',
              subtitle:
                  '${DummyData.children.length} enrolled · ${school.totalStudents} total students',
              onTap: () => context.push(AppRoutes.schoolChildren),
              iconColor: AppColors.violet,
              iconBg: isDark
                  ? AppColors.violet.withValues(alpha: 0.15)
                  : AppColors.violet.withValues(alpha: 0.1),
              trailing: Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: AppColors.primary.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  '${DummyData.children.length}',
                  style: const TextStyle(
                    color: AppColors.primary,
                    fontWeight: FontWeight.w800,
                    fontSize: 13,
                  ),
                ),
              ),
            ),
            SettingsTile(
              icon: AppIcons.calendar,
              title: 'Academic Calendar',
              subtitle: '2024/2025 session · Term 1 active',
              onTap: () => context.push(AppRoutes.calendar),
              iconColor: AppColors.sky,
              iconBg: isDark
                  ? AppColors.sky.withValues(alpha: 0.15)
                  : AppColors.sky.withValues(alpha: 0.1),
              showDivider: false,
            ),
          ],
        ),
      ],
    );
  }

  // ── Finance Section ──────────────────────────────────────────────────────────

  Widget _buildFinanceSection(BuildContext context, bool isDark) {
    final fmt = NumberFormat('#,###', 'en_NG');
    final totalSpent = DummyData.transactions
        .where((t) => t.type == TransactionType.debit)
        .fold(0.0, (sum, t) => sum + t.amount);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SectionHeader(title: 'Finance'),
        SectionCard(
          children: [
            SettingsTile(
              icon: AppIcons.transaction,
              title: 'All Transactions',
              subtitle:
                  '${DummyData.transactions.length} records · ₦${fmt.format(totalSpent)} total spent',
              onTap: () => context.push(AppRoutes.transactions),
              iconColor: AppColors.emerald,
              iconBg: isDark
                  ? AppColors.emerald.withValues(alpha: 0.15)
                  : AppColors.emerald.withValues(alpha: 0.1),
            ),
            SettingsTile(
              icon: AppIcons.wallet,
              title: 'Wallet & Balance',
              subtitle: 'Top up, withdraw, linked banks',
              onTap: () => context.go(AppRoutes.wallet),
              iconColor: AppColors.amber,
              iconBg: isDark
                  ? AppColors.amber.withValues(alpha: 0.15)
                  : AppColors.amber.withValues(alpha: 0.1),
            ),
            SettingsTile(
              icon: AppIcons.card,
              title: 'Payment Methods',
              subtitle: 'Cards, bank accounts, USSD',
              onTap: () => context.go(AppRoutes.wallet),
              iconColor: AppColors.indigo,
              iconBg: isDark
                  ? AppColors.indigo.withValues(alpha: 0.15)
                  : AppColors.indigo.withValues(alpha: 0.1),
            ),
            SettingsTile(
              icon: AppIcons.receipt,
              title: 'Invoices & Receipts',
              subtitle: 'Download payment receipts',
              onTap: () => context.push(AppRoutes.transactions),
              iconColor: AppColors.rose,
              iconBg: isDark
                  ? AppColors.rose.withValues(alpha: 0.15)
                  : AppColors.rose.withValues(alpha: 0.1),
              showDivider: false,
            ),
          ],
        ),
      ],
    );
  }

  // ── Notifications Section ────────────────────────────────────────────────────

  Widget _buildNotificationsSection(
    BuildContext context,
    SettingsState state,
    bool isDark,
  ) {
    final n = state.notifications;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SectionHeader(title: 'Notifications'),
        SectionCard(
          children: [
            SettingsTile(
              icon: AppIcons.notification,
              title: 'Push Notifications',
              subtitle: 'In-app and device push alerts',
              onTap: () =>
                  context.read<SettingsBloc>().add(const PushToggled()),
              trailing: Switch(
                value: n.pushEnabled,
                onChanged: (_) =>
                    context.read<SettingsBloc>().add(const PushToggled()),
              ),
            ),
            SettingsTile(
              icon: AppIcons.mail,
              title: 'Email Notifications',
              subtitle: 'Sent to ${state.user.email}',
              onTap: () =>
                  context.read<SettingsBloc>().add(const EmailToggled()),
              trailing: Switch(
                value: n.emailEnabled,
                onChanged: (_) =>
                    context.read<SettingsBloc>().add(const EmailToggled()),
              ),
            ),
            SettingsTile(
              icon: AppIcons.phone,
              title: 'SMS Alerts',
              subtitle: 'Sent to ${state.user.phone}',
              onTap: () => context.read<SettingsBloc>().add(const SmsToggled()),
              trailing: Switch(
                value: n.smsEnabled,
                onChanged: (_) =>
                    context.read<SettingsBloc>().add(const SmsToggled()),
              ),
            ),
            _buildSubToggle(
              context,
              isDark,
              label: 'Payment Alerts',
              value: n.paymentAlerts,
              onChanged: () =>
                  context.read<SettingsBloc>().add(const PaymentAlertToggled()),
            ),
            _buildSubToggle(
              context,
              isDark,
              label: 'Attendance Alerts',
              value: n.attendanceAlerts,
              onChanged: () => context.read<SettingsBloc>().add(
                const AttendanceAlertToggled(),
              ),
            ),
            _buildSubToggle(
              context,
              isDark,
              label: 'Grade & Result Alerts',
              value: n.gradeAlerts,
              onChanged: () =>
                  context.read<SettingsBloc>().add(const GradeAlertToggled()),
            ),
            _buildSubToggle(
              context,
              isDark,
              label: 'Announcements',
              value: n.announcementAlerts,
              onChanged: () => context.read<SettingsBloc>().add(
                const AnnouncementAlertToggled(),
              ),
            ),
            _buildSubToggle(
              context,
              isDark,
              label: 'Reminders',
              value: n.reminderAlerts,
              isLast: true,
              onChanged: () => context.read<SettingsBloc>().add(
                const ReminderAlertToggled(),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildSubToggle(
    BuildContext context,
    bool isDark, {
    required String label,
    required bool value,
    required VoidCallback onChanged,
    bool isLast = false,
  }) {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(56, 0, 16, 0),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  label,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: isDark
                        ? AppColors.textSecDark
                        : AppColors.textSecLight,
                  ),
                ),
              ),
              Switch(
                value: value,
                onChanged: (_) => onChanged(),
                materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
              ),
            ],
          ),
        ),
        if (!isLast)
          Divider(
            indent: 56,
            height: 1,
            color: isDark
                ? AppColors.borderDark.withValues(alpha: 0.4)
                : AppColors.borderLight,
          ),
      ],
    );
  }

  // ── Appearance Section ───────────────────────────────────────────────────────

  Widget _buildAppearanceSection(BuildContext context, bool isDark) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SectionHeader(title: 'Appearance'),
        SectionCard(
          children: [
            BlocBuilder<ThemeBloc, ThemeState>(
              builder: (context, themeState) => SettingsTile(
                icon: AppIcons.theme,
                title: 'Dark Mode',
                subtitle: context.dark ? 'Currently dark' : 'Currently light',
                trailing: Switch(
                  value: context.dark,
                  onChanged: (_) =>
                      context.read<ThemeBloc>().add(const ThemeToggled()),
                ),
                onTap: () =>
                    context.read<ThemeBloc>().add(const ThemeToggled()),
                iconColor: AppColors.violet,
                iconBg: isDark
                    ? AppColors.violet.withValues(alpha: 0.15)
                    : AppColors.violet.withValues(alpha: 0.1),
              ),
            ),
            SettingsTile(
              icon: AppIcons.language,
              title: 'Language',
              subtitle: 'English (UK)',
              onTap: () => _showLanguagePicker(context, isDark),
              trailing: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    'EN',
                    style: Theme.of(
                      context,
                    ).textTheme.labelMedium?.copyWith(color: AppColors.primary),
                  ),
                  const SizedBox(width: 4),
                  Icon(
                    AppIcons.chevronRight,
                    size: 16,
                    color: isDark
                        ? AppColors.textMutedDark
                        : AppColors.textMutedLight,
                  ),
                ],
              ),
              showDivider: false,
            ),
          ],
        ),
      ],
    );
  }

  // ── Privacy Section ──────────────────────────────────────────────────────────

  Widget _buildPrivacySection(BuildContext context, bool isDark) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SectionHeader(title: 'Privacy & Data'),
        SectionCard(
          children: [
            SettingsTile(
              icon: AppIcons.privacy,
              title: 'Privacy Settings',
              subtitle: 'Data sharing, analytics, tracking',
              onTap: () => context.push(AppRoutes.privacy),
              iconColor: AppColors.orange,
              iconBg: isDark
                  ? AppColors.orange.withValues(alpha: 0.15)
                  : AppColors.orange.withValues(alpha: 0.1),
            ),
            SettingsTile(
              icon: AppIcons.download,
              title: 'Download My Data',
              subtitle: 'Request a copy of your data',
              onTap: () => context.push(AppRoutes.privacy),
              iconColor: AppColors.sky,
              iconBg: isDark
                  ? AppColors.sky.withValues(alpha: 0.15)
                  : AppColors.sky.withValues(alpha: 0.1),
              showDivider: false,
            ),
          ],
        ),
      ],
    );
  }

  // ── Support Section ──────────────────────────────────────────────────────────

  Widget _buildSupportSection(BuildContext context, bool isDark) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SectionHeader(title: 'Support'),
        SectionCard(
          children: [
            SettingsTile(
              icon: AppIcons.help,
              title: 'Help & FAQ',
              subtitle: 'Browse common questions',
              onTap: () => context.push(AppRoutes.help),
            ),
            SettingsTile(
              icon: AppIcons.feedback,
              title: 'Send Feedback',
              subtitle: 'Help us improve',
              onTap: () => _showFeedbackSheet(context, isDark),
            ),
            SettingsTile(
              icon: AppIcons.rate,
              title: 'Rate the App',
              subtitle: 'Enjoying Child? Leave a review',
              onTap: () => ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Opening app store…')),
              ),
              iconColor: AppColors.amber,
              iconBg: isDark
                  ? AppColors.amber.withValues(alpha: 0.15)
                  : AppColors.amber.withValues(alpha: 0.1),
            ),
            SettingsTile(
              icon: AppIcons.terms,
              title: 'Terms & Privacy Policy',
              subtitle: 'Last updated Jan 2025',
              onTap: () => context.push(AppRoutes.privacy),
              showDivider: false,
            ),
          ],
        ),
        const SectionHeader(title: 'App Info', topPadding: 16),
        SectionCard(
          children: [
            SettingsTile(
              icon: AppIcons.info,
              title: 'Version',
              subtitle: 'Build 1.0.0+1',
              trailing: const StatusPill(
                label: 'Up to date',
                color: AppColors.success,
              ),
              onTap: () => ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Child v1.0.0 · Build 1 · Flutter 3.41.6'),
                ),
              ),
              showDivider: false,
            ),
          ],
        ),
      ],
    );
  }

  // ── Danger Zone ──────────────────────────────────────────────────────────────

  Widget _buildDangerZone(BuildContext context, bool isDark) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SectionHeader(title: 'Danger Zone'),
        SectionCard(
          children: [
            SettingsTile(
              icon: AppIcons.logout,
              title: 'Sign Out',
              subtitle: 'You can sign back in anytime',
              onTap: () => _showLogoutDialog(context),
              iconColor: AppColors.warning,
              iconBg: isDark
                  ? AppColors.warning.withValues(alpha: 0.15)
                  : AppColors.warning.withValues(alpha: 0.1),
              titleColor: AppColors.warning,
              trailing: const SizedBox.shrink(),
            ),
            SettingsTile(
              icon: AppIcons.trash,
              title: 'Delete Account',
              subtitle: 'Permanently remove all data',
              onTap: () => _showDeleteDialog(context),
              iconColor: AppColors.error,
              iconBg: isDark
                  ? AppColors.error.withValues(alpha: 0.15)
                  : AppColors.error.withValues(alpha: 0.1),
              titleColor: AppColors.error,
              trailing: const SizedBox.shrink(),
              showDivider: false,
            ),
          ],
        ),
      ],
    );
  }

  // ── Dialogs & Sheets ─────────────────────────────────────────────────────────

  void _showLogoutDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: AppColors.warning.withValues(alpha: 0.15),
                borderRadius: BorderRadius.circular(10),
              ),
              child: const Icon(
                AppIcons.logout,
                color: AppColors.warning,
                size: 20,
              ),
            ),
            const SizedBox(width: 10),
            const Text('Sign Out'),
          ],
        ),
        content: const Text(
          'Are you sure you want to sign out? You can sign back in anytime.',
        ),
        actions: [
          TextButton(onPressed: () => ctx.pop(), child: const Text('Cancel')),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: AppColors.warning),
            onPressed: () {
              ctx.pop();
              HapticFeedback.mediumImpact();
            },
            child: const Text('Sign Out'),
          ),
        ],
      ),
    );
  }

  void _showDeleteDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: AppColors.error.withValues(alpha: 0.15),
                borderRadius: BorderRadius.circular(10),
              ),
              child: const Icon(
                AppIcons.warning,
                color: AppColors.error,
                size: 20,
              ),
            ),
            const SizedBox(width: 10),
            const Text('Delete Account'),
          ],
        ),
        content: const Text(
          'This action cannot be undone. All your data, children profiles, and '
          'transaction history will be permanently deleted.',
        ),
        actions: [
          TextButton(onPressed: () => ctx.pop(), child: const Text('Cancel')),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: AppColors.error),
            onPressed: () => ctx.pop(),
            child: const Text('Delete Forever'),
          ),
        ],
      ),
    );
  }

  void _showFeedbackSheet(BuildContext context, bool isDark) {
    final ctrl = TextEditingController();
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (sheetCtx) => Padding(
        padding: EdgeInsets.fromLTRB(
          20,
          16,
          20,
          MediaQuery.of(sheetCtx).viewInsets.bottom + 32,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 36,
                height: 4,
                decoration: BoxDecoration(
                  color: isDark ? AppColors.borderDark : AppColors.borderLight,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const SizedBox(height: 16),
            Text(
              'Send Feedback',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 4),
            Text(
              'Your feedback helps us improve Child.',
              style: Theme.of(context).textTheme.bodySmall,
            ),
            const SizedBox(height: 14),
            TextField(
              controller: ctrl,
              maxLines: 4,
              decoration: const InputDecoration(
                hintText:
                    'Tell us what you love, what\'s broken, or what you\'d like…',
                alignLabelWithHint: true,
              ),
            ),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: FilledButton(
                onPressed: () {
                  Navigator.pop(sheetCtx);
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Thank you for your feedback!'),
                      backgroundColor: AppColors.success,
                    ),
                  );
                },
                child: const Text('Submit Feedback'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showLanguagePicker(BuildContext context, bool isDark) {
    const languages = [
      ('English (UK)', 'EN', true),
      ('English (US)', 'EN', false),
      ('Yoruba', 'YO', false),
      ('Igbo', 'IG', false),
      ('Hausa', 'HA', false),
      ('French', 'FR', false),
    ];
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (sheetCtx) => Container(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 40),
        color: isDark ? AppColors.cardDark : AppColors.cardLight,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 36,
                height: 4,
                decoration: BoxDecoration(
                  color: isDark ? AppColors.borderDark : AppColors.borderLight,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const SizedBox(height: 16),
            Text(
              'Select Language',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 12),
            ...languages.map(
              (lang) => ListTile(
                contentPadding: EdgeInsets.zero,
                title: Text(
                  lang.$1,
                  style: Theme.of(context).textTheme.titleSmall,
                ),
                leading: Container(
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(
                    color: lang.$3
                        ? AppColors.primary.withValues(alpha: 0.12)
                        : (isDark
                              ? AppColors.cardDark
                              : AppColors.surfaceLight),
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(
                      color: lang.$3
                          ? AppColors.primary
                          : (isDark
                                ? AppColors.borderDark
                                : AppColors.borderLight),
                    ),
                  ),
                  alignment: Alignment.center,
                  child: Text(
                    lang.$2,
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      color: lang.$3
                          ? AppColors.primary
                          : (isDark
                                ? AppColors.textSecDark
                                : AppColors.textSecLight),
                    ),
                  ),
                ),
                trailing: lang.$3
                    ? Icon(AppIcons.check, color: AppColors.primary, size: 18)
                    : null,
                onTap: () {
                  sheetCtx.pop();
                  if (!lang.$3) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text('Language set to ${lang.$1}'),
                        backgroundColor: AppColors.success,
                      ),
                    );
                  }
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
