import 'package:child/app_router.dart';
import 'package:child/core/theme/app_theme.dart';
import 'package:child/core/utils/app_icons.dart';
import 'package:child/core/widgets/gradient_card.dart';
import 'package:child/features/settings/bloc/data.dart';
import 'package:child/features/settings/school/school_bloc.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

class SchoolDetailScreen extends StatelessWidget {
  const SchoolDetailScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => SchoolBloc(),
      child: const _SchoolDetailView(),
    );
  }
}

class _SchoolDetailView extends StatelessWidget {
  const _SchoolDetailView();

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: isDark ? AppColors.bgDark : AppColors.bgLight,
      body: BlocBuilder<SchoolBloc, SchoolState>(
        builder: (context, state) {
          final school = state.school;

          return CustomScrollView(
            slivers: [
              _buildHeroAppBar(context, school, isDark),
              SliverToBoxAdapter(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildStatsRow(context, school, isDark),
                    _buildContactSection(context, school, isDark),
                    _buildAboutSection(context, school, isDark),
                    _buildChildrenTile(context, isDark),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildHeroAppBar(
    BuildContext context,
    SchoolModel school,
    bool isDark,
  ) {
    return SliverAppBar(
      expandedHeight: 200,
      pinned: true,
      backgroundColor: AppColors.primary,
      leading: context.canPop()
          ? BackButton(color: Colors.white, onPressed: () => context.pop())
          : null,
      actions: [
        IconButton(
          icon: Icon(AppIcons.share, color: Colors.white),
          onPressed: () => ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('School profile link copied')),
          ),
        ),
      ],
      flexibleSpace: FlexibleSpaceBar(
        background: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              colors: [
                Color(0xFF3B0764),
                AppColors.primary,
                AppColors.secondary,
              ],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
          child: SafeArea(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const SizedBox(height: 20),
                Container(
                  width: 72,
                  height: 72,
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                      color: Colors.white.withValues(alpha: 0.3),
                      width: 1.5,
                    ),
                  ),
                  alignment: Alignment.center,
                  child: Text(
                    school.logoInitials,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 26,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  school.name,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 4),
                Text(
                  school.motto,
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.7),
                    fontSize: 11,
                    fontStyle: FontStyle.italic,
                  ),
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),
        ),
        collapseMode: CollapseMode.pin,
      ),
    );
  }

  Widget _buildStatsRow(BuildContext context, SchoolModel school, bool isDark) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(8, 8, 8, 4),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 8),
        decoration: BoxDecoration(
          color: isDark ? AppColors.cardDark : AppColors.cardLight,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isDark ? AppColors.borderDark : AppColors.borderLight,
          ),
        ),
        child: Row(
          children: [
            Expanded(
              child: _statCol(
                context,
                value: '${school.totalStudents}',
                label: 'Students',
                color: AppColors.primary,
              ),
            ),
            _dividerLine(isDark),
            Expanded(
              child: _statCol(
                context,
                value: '${school.totalTeachers}',
                label: 'Teachers',
                color: AppColors.violet,
              ),
            ),
            _dividerLine(isDark),
            Expanded(
              child: _statCol(
                context,
                value: '${school.established}',
                label: 'Est.',
                color: AppColors.amber,
              ),
            ),
            _dividerLine(isDark),
            Expanded(
              child: _statCol(
                context,
                value: school.rating.toStringAsFixed(1),
                label: 'Rating',
                color: AppColors.success,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _statCol(
    BuildContext context, {
    required String value,
    required String label,
    required Color color,
  }) {
    return Column(
      children: [
        Text(
          value,
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.w900,
            color: color,
          ),
        ),
        const SizedBox(height: 2),
        Text(label, style: Theme.of(context).textTheme.labelSmall),
      ],
    );
  }

  Widget _dividerLine(bool isDark) {
    return Container(
      width: 1,
      height: 36,
      color: isDark ? AppColors.borderDark : AppColors.borderLight,
    );
  }

  Widget _buildContactSection(
    BuildContext context,
    SchoolModel school,
    bool isDark,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SectionHeader(title: 'Contact & Location'),
        SectionCard(
          children: [
            _infoTile(
              context,
              isDark,
              icon: AppIcons.location,
              iconColor: AppColors.rose,
              title: 'Address',
              value: '${school.address}, ${school.city}, ${school.state}',
              onCopy: () => _copy(context, school.address),
            ),
            _infoTile(
              context,
              isDark,
              icon: AppIcons.phone,
              iconColor: AppColors.emerald,
              title: 'Phone',
              value: school.phone,
              onCopy: () => _copy(context, school.phone),
            ),
            _infoTile(
              context,
              isDark,
              icon: AppIcons.mail,
              iconColor: AppColors.sky,
              title: 'Email',
              value: school.email,
              onCopy: () => _copy(context, school.email),
            ),
            _infoTile(
              context,
              isDark,
              icon: AppIcons.globe,
              iconColor: AppColors.violet,
              title: 'Website',
              value: school.website,
              onTap: () => ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text('Opening ${school.website}…')),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildAboutSection(
    BuildContext context,
    SchoolModel school,
    bool isDark,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SectionHeader(title: 'About the School'),
        SectionCard(
          children: [
            _infoTile(
              context,
              isDark,
              icon: AppIcons.teacher,
              iconColor: AppColors.amber,
              title: 'Principal',
              value: school.principalName,
            ),
            _infoTile(
              context,
              isDark,
              icon: AppIcons.building,
              iconColor: AppColors.indigo,
              title: 'School Type',
              value: school.type,
            ),
            _infoTile(
              context,
              isDark,
              icon: AppIcons.certificate,
              iconColor: AppColors.primary,
              title: 'Accreditation',
              value: school.accreditation,
            ),
            _infoTile(
              context,
              isDark,
              icon: AppIcons.mapPin,
              iconColor: AppColors.orange,
              title: 'Country',
              value: '${school.city}, ${school.state}, ${school.country}',
              showDivider: false,
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildChildrenTile(BuildContext context, bool isDark) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SectionHeader(title: 'Your Children Here'),
        SectionCard(
          children: [
            SettingsTile(
              icon: AppIcons.peopleFill,
              title: 'View All Children',
              subtitle:
                  '${DummyData.children.length} children enrolled at this school',
              onTap: () => context.push(AppRoutes.schoolChildren),
              iconColor: AppColors.violet,
              iconBg: isDark
                  ? AppColors.violet.withValues(alpha: 0.15)
                  : AppColors.violet.withValues(alpha: 0.1),
              showDivider: false,
            ),
          ],
        ),
      ],
    );
  }

  Widget _infoTile(
    BuildContext context,
    bool isDark, {
    required IconData icon,
    required Color iconColor,
    required String title,
    required String value,
    VoidCallback? onTap,
    VoidCallback? onCopy,
    IconData? trailingIcon,
    bool showDivider = true,
  }) {
    return Column(
      children: [
        GestureDetector(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            child: Row(
              children: [
                Container(
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(
                    color: iconColor.withValues(alpha: isDark ? 0.15 : 0.1),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(icon, size: 18, color: iconColor),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: Theme.of(context).textTheme.labelSmall?.copyWith(
                          color: isDark
                              ? AppColors.textMutedDark
                              : AppColors.textMutedLight,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        value,
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: isDark
                              ? AppColors.textPrimaryDark
                              : AppColors.textPrimaryLight,
                        ),
                      ),
                    ],
                  ),
                ),
                if (onCopy != null)
                  IconButton(
                    icon: Icon(
                      AppIcons.copy,
                      size: 16,
                      color: isDark
                          ? AppColors.textMutedDark
                          : AppColors.textMutedLight,
                    ),
                    onPressed: onCopy,
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(),
                  ),
                if (trailingIcon != null)
                  Icon(
                    trailingIcon,
                    size: 16,
                    color: isDark
                        ? AppColors.textMutedDark
                        : AppColors.textMutedLight,
                  ),
              ],
            ),
          ),
        ),
        if (showDivider)
          Divider(
            indent: 64,
            height: 1,
            color: isDark ? AppColors.borderDark : AppColors.borderLight,
          ),
      ],
    );
  }

  void _copy(BuildContext context, String text) {
    Clipboard.setData(ClipboardData(text: text));
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Copied to clipboard'),
        duration: Duration(seconds: 2),
      ),
    );
  }
}
