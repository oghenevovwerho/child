import 'package:child/core/theme/app_theme.dart';
import 'package:child/core/utils/app_icons.dart';
import 'package:child/core/widgets/gradient_card.dart';
import 'package:child/features/settings/bloc/data.dart';
import 'package:child/features/settings/school/school_bloc.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

class SchoolChildrenScreen extends StatelessWidget {
  const SchoolChildrenScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => SchoolBloc(),
      child: const _SchoolChildrenView(),
    );
  }
}

class _SchoolChildrenView extends StatelessWidget {
  const _SchoolChildrenView();

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: isDark ? AppColors.bgDark : AppColors.bgLight,
      appBar: AppBar(
        title: const Text('Children at School'),
        leading: context.canPop()
            ? BackButton(onPressed: () => context.pop())
            : null,
        actions: [IconButton(icon: const Icon(AppIcons.add), onPressed: () {})],
      ),
      body: BlocBuilder<SchoolBloc, SchoolState>(
        builder: (context, state) {
          if (state.isLoading) {
            return const Center(child: CircularProgressIndicator());
          }

          final children = state.children;
          final school = state.school;

          return CustomScrollView(
            slivers: [
              SliverToBoxAdapter(
                child: _buildSchoolBanner(context, school, isDark),
              ),
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(8, 4, 8, 8),
                  child: Text(
                    '${children.length} enrolled children',
                    style: Theme.of(context).textTheme.bodyLarge,
                  ),
                ),
              ),
              SliverList(
                delegate: SliverChildBuilderDelegate(
                  (context, index) =>
                      _buildChildCard(context, children[index], isDark),
                  childCount: children.length,
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildSchoolBanner(
    BuildContext context,
    SchoolModel school,
    bool isDark,
  ) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(8, 8, 8, 4),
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
              width: 42,
              height: 42,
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
                    '${school.city} · ${school.totalStudents} total students',
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ],
              ),
            ),
            Row(
              children: [
                const Icon(AppIcons.star, size: 13, color: AppColors.amber),
                const SizedBox(width: 3),
                Text(
                  school.rating.toStringAsFixed(1),
                  style: Theme.of(
                    context,
                  ).textTheme.labelMedium?.copyWith(color: AppColors.amber),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildChildCard(BuildContext context, ChildModel child, bool isDark) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(8, 4, 8, 4),
      child: Container(
        decoration: BoxDecoration(
          color: isDark ? AppColors.cardDark : AppColors.cardLight,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isDark ? AppColors.borderDark : AppColors.borderLight,
          ),
        ),
        child: Column(
          children: [
            // Header row
            Padding(
              padding: const EdgeInsets.fromLTRB(14, 14, 14, 10),
              child: Row(
                children: [
                  AvatarChip(
                    initials: child.avatarInitials,
                    color: child.subjectColor,
                    size: 48,
                    fontSize: 16,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          child.name,
                          style: Theme.of(context).textTheme.titleSmall,
                        ),
                        const SizedBox(height: 3),
                        Row(
                          children: [
                            StatusPill(
                              label: child.grade,
                              color: child.subjectColor,
                            ),
                            const SizedBox(width: 6),
                            Text(
                              child.className,
                              style: Theme.of(context).textTheme.bodySmall,
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    icon: Icon(
                      AppIcons.more,
                      color: isDark
                          ? AppColors.textMutedDark
                          : AppColors.textMutedLight,
                    ),
                    onPressed: () => _showChildOptions(context, child),
                  ),
                ],
              ),
            ),

            Divider(
              height: 1,
              indent: 14,
              endIndent: 14,
              color: isDark ? AppColors.borderDark : AppColors.borderLight,
            ),

            // Stats row
            Padding(
              padding: const EdgeInsets.fromLTRB(14, 10, 14, 10),
              child: Row(
                children: [
                  Expanded(
                    child: _childStat(
                      context,
                      label: 'Admission No.',
                      value: child.admissionNo,
                      isDark: isDark,
                    ),
                  ),
                  Container(
                    width: 1,
                    height: 32,
                    color: isDark
                        ? AppColors.borderDark
                        : AppColors.borderLight,
                  ),
                  Expanded(
                    child: _childStat(
                      context,
                      label: 'Age',
                      value: '${child.age} yrs',
                      isDark: isDark,
                    ),
                  ),
                ],
              ),
            ),

            // Quick action row
            Container(
              decoration: BoxDecoration(
                color: isDark
                    ? AppColors.bgDark.withValues(alpha: 0.5)
                    : AppColors.bgLight.withValues(alpha: 0.8),
                borderRadius: const BorderRadius.vertical(
                  bottom: Radius.circular(16),
                ),
              ),
              child: Row(
                children: [
                  _quickAction(
                    context,
                    isDark,
                    icon: AppIcons.book,
                    label: 'Results',
                    onTap: () {},
                  ),
                  _quickActionDivider(isDark),
                  _quickAction(
                    context,
                    isDark,
                    icon: AppIcons.calendar,
                    label: 'Schedule',
                    onTap: () {},
                  ),
                  _quickActionDivider(isDark),
                  _quickAction(
                    context,
                    isDark,
                    icon: AppIcons.payments,
                    label: 'Fees',
                    onTap: () {},
                  ),
                  _quickActionDivider(isDark),
                  _quickAction(
                    context,
                    isDark,
                    icon: AppIcons.teacher,
                    label: 'Teachers',
                    onTap: () {},
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _childStat(
    BuildContext context, {
    required String label,
    required String value,
    required bool isDark,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: Theme.of(context).textTheme.labelSmall),
          const SizedBox(height: 2),
          Text(
            value,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: isDark
                  ? AppColors.textPrimaryDark
                  : AppColors.textPrimaryLight,
              fontWeight: FontWeight.w600,
              fontSize: 12,
            ),
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }

  Widget _quickAction(
    BuildContext context,
    bool isDark, {
    required IconData icon,
    required String label,
    required VoidCallback onTap,
  }) {
    return Expanded(
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 10),
          child: Column(
            children: [
              Icon(icon, size: 16, color: AppColors.primary),
              const SizedBox(height: 3),
              Text(
                label,
                style: const TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.w600,
                  color: AppColors.primary,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _quickActionDivider(bool isDark) {
    return Container(
      width: 1,
      height: 28,
      color: isDark ? AppColors.borderDark : AppColors.borderLight,
    );
  }

  void _showChildOptions(BuildContext context, ChildModel child) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => _ChildOptionsSheet(child: child),
    );
  }
}

class _ChildOptionsSheet extends StatelessWidget {
  const _ChildOptionsSheet({required this.child});

  final ChildModel child;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 32),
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
          const SizedBox(height: 16),
          Row(
            children: [
              AvatarChip(
                initials: child.avatarInitials,
                color: child.subjectColor,
                size: 40,
              ),
              const SizedBox(width: 10),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    child.name,
                    style: Theme.of(context).textTheme.titleSmall,
                  ),
                  Text(
                    '${child.grade} · ${child.className}',
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 16),
          const Divider(height: 1),
          const SizedBox(height: 8),
          _option(
            context,
            isDark,
            icon: AppIcons.edit,
            label: 'Edit Profile',
            onTap: () => context.pop(),
          ),
          _option(
            context,
            isDark,
            icon: AppIcons.receipt,
            label: 'View Fee History',
            onTap: () => context.pop(),
          ),
          _option(
            context,
            isDark,
            icon: AppIcons.book,
            label: 'Academic Records',
            onTap: () => context.pop(),
          ),
          _option(
            context,
            isDark,
            icon: AppIcons.trash,
            label: 'Unlink Child',
            color: AppColors.error,
            onTap: () => context.pop(),
          ),
        ],
      ),
    );
  }

  Widget _option(
    BuildContext context,
    bool isDark, {
    required IconData icon,
    required String label,
    required VoidCallback onTap,
    Color? color,
  }) {
    final c =
        color ??
        (isDark ? AppColors.textPrimaryDark : AppColors.textPrimaryLight);
    return ListTile(
      leading: Icon(icon, size: 20, color: c),
      title: Text(
        label,
        style: Theme.of(
          context,
        ).textTheme.bodyMedium?.copyWith(color: c, fontWeight: FontWeight.w500),
      ),
      onTap: onTap,
      dense: true,
      contentPadding: EdgeInsets.zero,
    );
  }
}
