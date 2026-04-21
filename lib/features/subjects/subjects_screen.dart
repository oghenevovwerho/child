import 'package:child/core/services/notification_service.dart';
import 'package:child/core/theme/app_theme.dart';
import 'package:child/core/utils/app_icons.dart';
import 'package:child/core/widgets/generic_bar.dart';
import 'package:child/core/widgets/loading.dart';
import 'package:child/features/subjects/app_models.dart';
import 'package:child/features/subjects/filter_chip_row.dart';
import 'package:child/features/subjects/subject_grid_card.dart';
import 'package:child/features/subjects/subject_list_tile.dart';
import 'package:child/features/subjects/subjects_bloc.dart';
import 'package:child/features/subjects/subjects_search_bar.dart';
import 'package:child/features/subjects/subjects_stats_banner.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_fonts/google_fonts.dart';

class SubjectsScreen extends StatelessWidget {
  const SubjectsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => SubjectsBloc()..add(const SubjectsLoadEvent()),
      child: const _SubjectsView(),
    );
  }
}

class _SubjectsView extends StatefulWidget {
  const _SubjectsView();

  @override
  State<_SubjectsView> createState() => _SubjectsViewState();
}

class _SubjectsViewState extends State<_SubjectsView>
    with TickerProviderStateMixin {
  late final AnimationController _headerController;
  late final ScrollController _scrollController;
  bool _isScrolled = false;

  @override
  void initState() {
    super.initState();
    _headerController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1000),
    )..forward();
    _scrollController = ScrollController()
      ..addListener(() {
        final scrolled = _scrollController.offset > 20;
        if (scrolled != _isScrolled) {
          setState(() => _isScrolled = scrolled);
        }
      });
  }

  @override
  void dispose() {
    _headerController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      resizeToAvoidBottomInset: true,
      backgroundColor: isDark ? AppColors.bgDark : AppColors.bgLight,
      body: BlocBuilder<SubjectsBloc, SubjectsState>(
        builder: (context, state) {
          if (state is SubjectsLoading || state is SubjectsInitial) {
            return const LoadingView(comment: 'loading subjects...');
          }
          if (state is SubjectsError) {
            return _ErrorView(message: state.message);
          }
          if (state is SubjectsLoaded) {
            return _LoadedBody(
              state: state,
              scrollController: _scrollController,
              headerController: _headerController,
              isScrolled: _isScrolled,
              isDark: isDark,
            );
          }
          return const SizedBox.shrink();
        },
      ),
    );
  }
}

// ─── Loaded Body ─────────────────────────────────────────────────────────────

class _LoadedBody extends StatelessWidget {
  final SubjectsLoaded state;
  final ScrollController scrollController;
  final AnimationController headerController;
  final bool isScrolled;
  final bool isDark;

  const _LoadedBody({
    required this.state,
    required this.scrollController,
    required this.headerController,
    required this.isScrolled,
    required this.isDark,
  });

  @override
  Widget build(BuildContext context) {
    final bloc = context.read<SubjectsBloc>();

    return CustomScrollView(
      controller: scrollController,
      physics: const BouncingScrollPhysics(),
      slivers: [
        // ── Sliver App Bar ──────────────────────────────────────────────────
        GenericExpandableBar(
          scrolled: isScrolled,
          context: context,
          expandedContent: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [AppColors.primary, AppColors.secondary],
                  ),
                  borderRadius: BorderRadius.circular(11),
                ),
                child: Text(
                  'Grade 5 • Term 2',
                  style: GoogleFonts.winkySans(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: Colors.white,
                    letterSpacing: 0.5,
                  ),
                ),
              ),
              const SizedBox(height: 6),
              Text(
                'My Subjects',
                style: GoogleFonts.winkySans(
                  fontSize: 28,
                  fontWeight: FontWeight.w800,
                  color: isDark ? Colors.white : AppColors.bgDark,
                  height: 1.1,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                'Keep up the great work! 🌟',
                style: GoogleFonts.winkySans(
                  fontSize: 13,
                  color: isDark
                      ? AppColors.textSecDark
                      : AppColors.textSecLight,
                ),
              ),
            ],
          ),
          collapsedTitle: Text(
            'My Subjects',
            style: GoogleFonts.winkySans(
              fontSize: 28,
              fontWeight: FontWeight.w700,
              color: isDark ? Colors.white : AppColors.bgDark,
            ),
          ),
          collapsedActions: [
            // View toggle
            _ActionButton(
              icon: state.viewMode == SubjectsViewMode.grid
                  ? AppIcons.listView
                  : AppIcons.gridView,
              isDark: isDark,
              onTap: () => bloc.add(const SubjectsViewToggledEvent()),
            ),
            // Sort / more
            _ActionButton(
              icon: AppIcons.tune,
              isDark: isDark,
              onTap: () async {
                await NotificationService.instance.show(
                  id: 1,
                  title: 'Assignment Due',
                  body: 'Math homework is due tomorrow!',
                  payload: 'assignment_1',
                );
              },
            ),
            const SizedBox(width: 8),
          ],
        ),

        // ── Stats Banner ────────────────────────────────────────────────────
        SliverToBoxAdapter(
          child: SubjectsStatsBanner(subjects: state.allSubjects),
        ),

        // ── Search Bar ──────────────────────────────────────────────────────
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: 10.0,
              vertical: 8.0,
            ),
            child: SubjectsSearchBar(
              query: state.searchQuery,
              isDark: isDark,
              onChanged: (q) => bloc.add(SubjectsSearchChangedEvent(q)),
            ),
          ),
        ),

        // ── Filter Chips ────────────────────────────────────────────────────
        SliverToBoxAdapter(
          child: FilterChipRow(
            filters: DummyData.subjectFilters,
            activeFilter: state.activeFilter,
            isDark: isDark,
            onFilterSelected: (f) => bloc.add(SubjectsFilterChangedEvent(f)),
          ),
        ),

        // ── Results Header ──────────────────────────────────────────────────
        SliverToBoxAdapter(
          child: _ResultsHeader(
            count: state.filteredSubjects.length,
            isDark: isDark,
          ),
        ),

        // ── Content ─────────────────────────────────────────────────────────
        if (state.filteredSubjects.isEmpty)
          SliverFillRemaining(child: _EmptyState(isDark: isDark))
        else if (state.viewMode == SubjectsViewMode.grid)
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(8, 0, 8, 6),
            sliver: SliverGrid(
              delegate: SliverChildBuilderDelegate((context, index) {
                final subject = state.filteredSubjects[index];
                return AnimatedSubjectGridCard(
                  subject: subject,
                  index: index,
                  isFavorite: state.favorites.contains(subject.id),
                  onFavoriteTap: () => context.read<SubjectsBloc>().add(
                    SubjectsFavoriteToggledEvent(subject.id),
                  ),
                );
              }, childCount: state.filteredSubjects.length),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                mainAxisSpacing: 6,
                crossAxisSpacing: 4,
                childAspectRatio: 0.825,
              ),
            ),
          )
        else
          SliverPadding(
            padding: const EdgeInsets.symmetric(horizontal: 8.0),
            sliver: SliverList(
              delegate: SliverChildBuilderDelegate((context, index) {
                final subject = state.filteredSubjects[index];
                return Padding(
                  padding: const EdgeInsets.only(bottom: 6.0),
                  child: AnimatedSubjectListTile(
                    subject: subject,
                    index: index,
                    isFavorite: state.favorites.contains(subject.id),
                    onFavoriteTap: () => context.read<SubjectsBloc>().add(
                      SubjectsFavoriteToggledEvent(subject.id),
                    ),
                  ),
                );
              }, childCount: state.filteredSubjects.length),
            ),
          ),
      ],
    );
  }
}

class _ActionButton extends StatelessWidget {
  final IconData icon;
  final bool isDark;
  final VoidCallback onTap;

  const _ActionButton({
    required this.icon,
    required this.isDark,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 8, horizontal: 4),
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: AppColors.primary.withValues(alpha: 0.12),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: AppColors.primary.withValues(alpha: 0.2),
            width: 1,
          ),
        ),
        child: Icon(
          icon,
          size: 20,
          color: isDark ? Colors.white : AppColors.bgDark,
        ),
      ),
    );
  }
}

// ─── Results Header ────────────────────────────────────────────────────────────

class _ResultsHeader extends StatelessWidget {
  final int count;
  final bool isDark;

  const _ResultsHeader({required this.count, required this.isDark});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(10, 12, 8, 8),
      child: Row(
        children: [
          Text(
            '$count subject${count != 1 ? 's' : ''}',
            style: GoogleFonts.winkySans(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: isDark ? AppColors.textSecDark : AppColors.textSecLight,
            ),
          ),
          const Spacer(),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
            decoration: BoxDecoration(
              color: AppColors.primary.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(
              'Progress ↑',
              style: GoogleFonts.winkySans(
                fontSize: 11,
                fontWeight: FontWeight.w600,
                color: AppColors.primary,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ─── Error ────────────────────────────────────────────────────────────────────

class _ErrorView extends StatelessWidget {
  final String message;

  const _ErrorView({required this.message});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Text(
        message,
        style: GoogleFonts.winkySans(color: AppColors.error),
      ),
    );
  }
}

// ─── Empty State ──────────────────────────────────────────────────────────────

class _EmptyState extends StatelessWidget {
  final bool isDark;

  const _EmptyState({required this.isDark});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text('🔍', style: const TextStyle(fontSize: 56)),
          const SizedBox(height: 16),
          Text(
            'No subjects found',
            style: GoogleFonts.winkySans(
              fontSize: 20,
              fontWeight: FontWeight.w700,
              color: isDark ? Colors.white : AppColors.bgDark,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Try a different search or filter',
            style: GoogleFonts.winkySans(
              fontSize: 14,
              color: isDark ? AppColors.textSecDark : AppColors.textSecLight,
            ),
          ),
        ],
      ),
    );
  }
}
