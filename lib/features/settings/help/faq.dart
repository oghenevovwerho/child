import 'package:child/core/theme/app_theme.dart';
import 'package:child/core/utils/app_icons.dart';
import 'package:child/core/widgets/gradient_card.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class _FaqItem {
  const _FaqItem({
    required this.question,
    required this.answer,
    required this.category,
  });

  final String question;
  final String answer;
  final String category;
}

const _faqs = [
  _FaqItem(
    category: 'Payments',
    question: 'How do I top up my wallet?',
    answer:
        'Go to the Wallet tab and tap "Top Up". Enter your desired amount, choose a payment method (card, bank transfer, or USSD), and confirm. Funds are credited instantly for card payments and within 10 minutes for bank transfers.',
  ),
  _FaqItem(
    category: 'Payments',
    question: 'Why is my payment showing as pending?',
    answer:
        'Payments can show as pending for up to 24 hours during bank processing. If a payment remains pending after 24 hours, please contact support with your transaction reference number.',
  ),
  _FaqItem(
    category: 'Payments',
    question: 'Can I get a refund for a school fee payment?',
    answer:
        'Refund eligibility depends on the school\'s policy. Contact the school\'s accounts office directly with your transaction reference. Child support can help facilitate the conversation.',
  ),
  _FaqItem(
    category: 'Children',
    question: 'How do I link a child to my account?',
    answer:
        'Ask your school\'s administration for a unique linking code for your child. In the app, go to Settings → Children → Add Child and enter the code. Your child\'s profile will appear within a few minutes.',
  ),
  _FaqItem(
    category: 'Children',
    question: 'Can I link children from different schools?',
    answer:
        'Yes! Each child is linked to their specific school independently. You can manage children from multiple schools from a single parent account.',
  ),
  _FaqItem(
    category: 'Account',
    question: 'How do I change my password?',
    answer:
        'Go to Settings → Security & Auth → Change Password. You\'ll need to enter your current password and then set a new one with at least 8 characters.',
  ),
  _FaqItem(
    category: 'Account',
    question: 'What is two-factor authentication (2FA)?',
    answer:
        '2FA adds an extra layer of security. When enabled, you\'ll receive a one-time code via SMS whenever you log in. Enable it under Settings → Security & Auth.',
  ),
  _FaqItem(
    category: 'Account',
    question: 'How do I verify my email address?',
    answer:
        'Go to Settings → Personal Information. If your email is unverified, you\'ll see a "Verify" badge next to it. Tap it to receive a verification link in your inbox.',
  ),
  _FaqItem(
    category: 'Notifications',
    question: 'Why am I not receiving notifications?',
    answer:
        'Check that notifications are enabled in Settings → Notifications. Also verify your device\'s system notification permissions for the Child app in your phone\'s Settings.',
  ),
  _FaqItem(
    category: 'School',
    question: 'How do I contact my school through the app?',
    answer:
        'Go to the School tab and tap the phone or email listed under Contact. You can also use the website link to access the school\'s portal.',
  ),
];

class HelpScreen extends StatefulWidget {
  const HelpScreen({super.key});

  @override
  State<HelpScreen> createState() => _HelpScreenState();
}

class _HelpScreenState extends State<HelpScreen> {
  String _query = '';
  final _searchCtrl = TextEditingController();
  int? _expanded;

  List<_FaqItem> get _filtered => _query.isEmpty
      ? _faqs
      : _faqs
            .where(
              (f) =>
                  f.question.toLowerCase().contains(_query.toLowerCase()) ||
                  f.answer.toLowerCase().contains(_query.toLowerCase()),
            )
            .toList();

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final grouped = <String, List<_FaqItem>>{};
    for (final f in _filtered) {
      grouped.putIfAbsent(f.category, () => []).add(f);
    }

    return Scaffold(
      backgroundColor: isDark ? AppColors.bgDark : AppColors.bgLight,
      appBar: AppBar(
        title: const Text('Help & FAQ'),
        leading: BackButton(onPressed: () => context.pop()),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
            child: TextField(
              controller: _searchCtrl,
              onChanged: (v) => setState(() {
                _query = v;
                _expanded = null;
              }),
              decoration: InputDecoration(
                hintText: 'Search help articles…',
                prefixIcon: const Icon(AppIcons.search, size: 18),
                suffixIcon: _query.isNotEmpty
                    ? IconButton(
                        icon: const Icon(AppIcons.close, size: 16),
                        onPressed: () {
                          _searchCtrl.clear();
                          setState(() {
                            _query = '';
                            _expanded = null;
                          });
                        },
                      )
                    : null,
              ),
            ),
          ),
          Expanded(
            child: _filtered.isEmpty
                ? _buildEmpty(context)
                : ListView(
                    padding: const EdgeInsets.only(bottom: 40),
                    children: [
                      ...grouped.entries.map(
                        (entry) => Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            SectionHeader(title: entry.key),
                            Container(
                              margin: const EdgeInsets.symmetric(
                                horizontal: 16,
                                vertical: 4,
                              ),
                              decoration: BoxDecoration(
                                color: isDark
                                    ? AppColors.cardDark
                                    : AppColors.cardLight,
                                borderRadius: BorderRadius.circular(16),
                                border: Border.all(
                                  color: isDark
                                      ? AppColors.borderDark
                                      : AppColors.borderLight,
                                ),
                              ),
                              child: ClipRRect(
                                borderRadius: BorderRadius.circular(16),
                                child: Column(
                                  children: entry.value
                                      .asMap()
                                      .entries
                                      .map(
                                        (e) => _buildFaqTile(
                                          context,
                                          e.value,
                                          isDark,
                                          index: _faqs.indexOf(e.value),
                                          isLast:
                                              e.key == entry.value.length - 1,
                                        ),
                                      )
                                      .toList(),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SectionHeader(
                        title: 'Still need help?',
                        topPadding: 20,
                      ),
                      SectionCard(
                        children: [
                          SettingsTile(
                            icon: AppIcons.feedback,
                            title: 'Contact Support',
                            subtitle: 'We typically reply within 2 hours',
                            iconColor: AppColors.primary,
                            iconBg: isDark
                                ? AppColors.primaryContainer
                                : AppColors.primaryContainerLight,
                            onTap: () =>
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(
                                    content: Text('Opening support chat…'),
                                  ),
                                ),
                          ),
                          SettingsTile(
                            icon: AppIcons.mail,
                            title: 'Email Us',
                            subtitle: 'support@child.app',
                            iconColor: AppColors.sky,
                            iconBg: isDark
                                ? AppColors.sky.withValues(alpha: 0.15)
                                : AppColors.sky.withValues(alpha: 0.1),
                            onTap: () =>
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(
                                    content: Text(
                                      'Opening email to support@child.app…',
                                    ),
                                  ),
                                ),
                            showDivider: false,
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

  Widget _buildFaqTile(
    BuildContext context,
    _FaqItem faq,
    bool isDark, {
    required int index,
    required bool isLast,
  }) {
    final isOpen = _expanded == index;
    return Column(
      children: [
        InkWell(
          onTap: () => setState(() => _expanded = isOpen ? null : index),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    faq.question,
                    style: Theme.of(
                      context,
                    ).textTheme.titleSmall?.copyWith(fontSize: 13),
                  ),
                ),
                const SizedBox(width: 8),
                AnimatedRotation(
                  duration: const Duration(milliseconds: 200),
                  turns: isOpen ? 0.5 : 0.0,
                  child: Icon(
                    AppIcons.chevronDown,
                    size: 18,
                    color: isDark
                        ? AppColors.textMutedDark
                        : AppColors.textMutedLight,
                  ),
                ),
              ],
            ),
          ),
        ),
        AnimatedCrossFade(
          duration: const Duration(milliseconds: 200),
          crossFadeState: isOpen
              ? CrossFadeState.showFirst
              : CrossFadeState.showSecond,
          firstChild: Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 14),
            child: Text(
              faq.answer,
              style: Theme.of(
                context,
              ).textTheme.bodySmall?.copyWith(height: 1.6),
            ),
          ),
          secondChild: const SizedBox(width: double.infinity),
        ),
        if (!isLast)
          Divider(
            indent: 16,
            height: 1,
            color: isDark ? AppColors.borderDark : AppColors.borderLight,
          ),
      ],
    );
  }

  Widget _buildEmpty(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(AppIcons.help, size: 48, color: AppColors.primary),
          const SizedBox(height: 12),
          Text(
            'No results for "$_query"',
            style: Theme.of(context).textTheme.titleSmall,
          ),
          const SizedBox(height: 6),
          Text(
            'Try different keywords or contact support.',
            style: Theme.of(context).textTheme.bodySmall,
          ),
        ],
      ),
    );
  }
}
