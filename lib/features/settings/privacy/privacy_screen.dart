import 'package:child/core/theme/app_theme.dart';
import 'package:child/core/utils/app_icons.dart';
import 'package:child/core/widgets/gradient_card.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class PrivacyScreen extends StatefulWidget {
  const PrivacyScreen({super.key});

  @override
  State<PrivacyScreen> createState() => _PrivacyScreenState();
}

class _PrivacyScreenState extends State<PrivacyScreen> {
  bool _analytics = true;
  bool _personalizedAds = false;
  bool _locationServices = false;
  bool _dataSharingSchool = true;
  bool _dataSharingPartners = false;
  bool _crashReporting = true;
  bool _activityTracking = false;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: isDark ? AppColors.bgDark : AppColors.bgLight,
      appBar: AppBar(
        title: const Text('Privacy & Data'),
        leading: BackButton(onPressed: () => context.pop()),
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Info banner
            Padding(
              padding: const EdgeInsets.fromLTRB(8, 12, 8, 4),
              child: Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: AppColors.primary.withValues(alpha: 0.06),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: AppColors.primary.withValues(alpha: 0.2),
                  ),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Icon(
                      AppIcons.shield,
                      color: AppColors.primary,
                      size: 26,
                    ),
                    const SizedBox(width: 5),
                    Expanded(
                      child: Text(
                        'We respect your privacy. These settings '
                        'control how Child collects and uses your '
                        'data. The changes you make will take effect immediately.',
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: isDark
                              ? AppColors.textPrimaryDark
                              : AppColors.textPrimaryLight,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),

            const SectionHeader(title: 'Analytics & Diagnostics'),
            SectionCard(
              children: [
                SettingsTile(
                  icon: AppIcons.info,
                  title: 'Usage Analytics',
                  subtitle:
                      'Help improve Child by sharing anonymous usage data',
                  iconColor: AppColors.sky,
                  iconBg: isDark
                      ? AppColors.sky.withValues(alpha: 0.15)
                      : AppColors.sky.withValues(alpha: 0.1),
                  trailing: Switch(
                    value: _analytics,
                    onChanged: (v) => setState(() => _analytics = v),
                  ),
                  onTap: () => setState(() => _analytics = !_analytics),
                ),
                SettingsTile(
                  icon: AppIcons.warning,
                  title: 'Crash Reporting',
                  subtitle: 'Automatically send crash logs to help fix bugs',
                  iconColor: AppColors.orange,
                  iconBg: isDark
                      ? AppColors.orange.withValues(alpha: 0.15)
                      : AppColors.orange.withValues(alpha: 0.1),
                  trailing: Switch(
                    value: _crashReporting,
                    onChanged: (v) => setState(() => _crashReporting = v),
                  ),
                  onTap: () =>
                      setState(() => _crashReporting = !_crashReporting),
                ),
                SettingsTile(
                  icon: AppIcons.calendar,
                  title: 'Activity Tracking',
                  subtitle:
                      'Track in-app activity to personalise your experience',
                  iconColor: AppColors.violet,
                  iconBg: isDark
                      ? AppColors.violet.withValues(alpha: 0.15)
                      : AppColors.violet.withValues(alpha: 0.1),
                  trailing: Switch(
                    value: _activityTracking,
                    onChanged: (v) => setState(() => _activityTracking = v),
                  ),
                  onTap: () =>
                      setState(() => _activityTracking = !_activityTracking),
                  showDivider: false,
                ),
              ],
            ),

            const SectionHeader(title: 'Advertising', topPadding: 16),
            SectionCard(
              children: [
                SettingsTile(
                  icon: AppIcons.globe,
                  title: 'Personalised Ads',
                  subtitle:
                      'Allow use of your data to show relevant advertisements',
                  iconColor: AppColors.rose,
                  iconBg: isDark
                      ? AppColors.rose.withValues(alpha: 0.15)
                      : AppColors.rose.withValues(alpha: 0.1),
                  trailing: Switch(
                    value: _personalizedAds,
                    onChanged: (v) => setState(() => _personalizedAds = v),
                  ),
                  onTap: () =>
                      setState(() => _personalizedAds = !_personalizedAds),
                  showDivider: false,
                ),
              ],
            ),

            const SectionHeader(title: 'Location', topPadding: 16),
            SectionCard(
              children: [
                SettingsTile(
                  icon: AppIcons.location,
                  title: 'Location Services',
                  subtitle: 'Used to show nearby school branches and events',
                  iconColor: AppColors.emerald,
                  iconBg: isDark
                      ? AppColors.emerald.withValues(alpha: 0.15)
                      : AppColors.emerald.withValues(alpha: 0.1),
                  trailing: Switch(
                    value: _locationServices,
                    onChanged: (v) => setState(() => _locationServices = v),
                  ),
                  onTap: () =>
                      setState(() => _locationServices = !_locationServices),
                  showDivider: false,
                ),
              ],
            ),

            const SectionHeader(title: 'Data Sharing', topPadding: 16),
            SectionCard(
              children: [
                SettingsTile(
                  icon: AppIcons.school,
                  title: 'Share with School',
                  subtitle:
                      "Allow your school to access your child's app activity",
                  iconColor: AppColors.primary,
                  iconBg: isDark
                      ? AppColors.primaryContainer
                      : AppColors.primaryContainerLight,
                  trailing: Switch(
                    value: _dataSharingSchool,
                    onChanged: (v) => setState(() => _dataSharingSchool = v),
                  ),
                  onTap: () =>
                      setState(() => _dataSharingSchool = !_dataSharingSchool),
                ),
                SettingsTile(
                  icon: AppIcons.peopleFill,
                  title: 'Share with Partners',
                  subtitle:
                      'Allow trusted third-party integrations to access data',
                  iconColor: AppColors.amber,
                  iconBg: isDark
                      ? AppColors.amber.withValues(alpha: 0.15)
                      : AppColors.amber.withValues(alpha: 0.1),
                  trailing: Switch(
                    value: _dataSharingPartners,
                    onChanged: (v) => setState(() => _dataSharingPartners = v),
                  ),
                  onTap: () => setState(
                    () => _dataSharingPartners = !_dataSharingPartners,
                  ),
                  showDivider: false,
                ),
              ],
            ),

            const SectionHeader(title: 'Your Data', topPadding: 16),
            SectionCard(
              children: [
                SettingsTile(
                  icon: AppIcons.download,
                  title: 'Download My Data',
                  subtitle: 'Request a full export of your account data (JSON)',
                  onTap: _showDownloadConfirm,
                  iconColor: AppColors.sky,
                  iconBg: isDark
                      ? AppColors.sky.withValues(alpha: 0.15)
                      : AppColors.sky.withValues(alpha: 0.1),
                ),
                SettingsTile(
                  icon: AppIcons.refresh,
                  title: 'Manage Cookies',
                  subtitle: 'View and clear stored cookies',
                  onTap: () => ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Cookies cleared successfully'),
                      backgroundColor: AppColors.success,
                    ),
                  ),
                  iconColor: AppColors.indigo,
                  iconBg: isDark
                      ? AppColors.indigo.withValues(alpha: 0.15)
                      : AppColors.indigo.withValues(alpha: 0.1),
                ),
                SettingsTile(
                  icon: AppIcons.trash,
                  title: 'Delete All Data',
                  subtitle:
                      'Permanently erase all data associated with your account',
                  onTap: _showDeleteConfirm,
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
        ),
      ),
    );
  }

  void _showDownloadConfirm() {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => Container(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 40),
        color: isDark ? AppColors.cardDark : AppColors.cardLight,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 36,
              height: 4,
              decoration: BoxDecoration(
                color: isDark ? AppColors.borderDark : AppColors.borderLight,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(height: 20),
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: AppColors.sky.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(16),
              ),
              child: const Icon(
                AppIcons.download,
                color: AppColors.sky,
                size: 32,
              ),
            ),
            const SizedBox(height: 14),
            Text(
              'Download Your Data',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 8),
            Text(
              "We'll prepare a JSON export of your account, children profiles, and transaction history. You'll receive an email with the download link within 24 hours.",
              style: Theme.of(context).textTheme.bodySmall,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 20),
            SizedBox(
              width: double.infinity,
              child: FilledButton(
                onPressed: () {
                  ctx.pop();
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text(
                        'Export requested. Check your email in 24h.',
                      ),
                      backgroundColor: AppColors.success,
                    ),
                  );
                },
                child: const Text('Request Export'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showDeleteConfirm() {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: AppColors.error.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(10),
              ),
              child: const Icon(
                AppIcons.trash,
                color: AppColors.error,
                size: 20,
              ),
            ),
            const SizedBox(width: 10),
            const Text('Delete All Data'),
          ],
        ),
        content: const Text(
          'This permanently deletes all your data from our servers. This action cannot be reversed.',
        ),
        actions: [
          TextButton(onPressed: () => ctx.pop(), child: const Text('Cancel')),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: AppColors.error),
            onPressed: () => ctx.pop(),
            child: const Text('Delete All'),
          ),
        ],
      ),
    );
  }
}
