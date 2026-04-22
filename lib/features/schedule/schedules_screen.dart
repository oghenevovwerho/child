import 'package:badges/badges.dart' as badges;
import 'package:child/core/theme/app_theme.dart';
import 'package:child/core/utils/app_icons.dart';
import 'package:child/core/utils/extensions.dart';
import 'package:child/features/schedule/app_models.dart';
import 'package:child/features/schedule/schedules_bloc.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';

// ─── Tab list (Tasks removed) ──────────────────────────────────────────────
const _kTabs = ["Today", 'Timetable', 'Calendar', 'Examinations'];

// ═══════════════════════════════════════════════════════════════════════════
// ROOT SCREEN
// ═══════════════════════════════════════════════════════════════════════════

class SchedulesScreen extends StatefulWidget {
  const SchedulesScreen({super.key});

  @override
  State<SchedulesScreen> createState() => _SchedulesScreenState();
}

class _SchedulesScreenState extends State<SchedulesScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: _kTabs.length, vsync: this);
    context.read<SchedulesBloc>().add(const SchedulesInitialized());
    _tabController.addListener(() {
      if (!_tabController.indexIsChanging) {
        context.read<SchedulesBloc>().add(
          SchedulesTabChanged(_tabController.index),
        );
      }
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return BlocBuilder<SchedulesBloc, SchedulesState>(
      builder: (context, state) {
        return Scaffold(
          backgroundColor: isDark ? AppColors.darkBg : AppColors.lightBg,
          body: Column(
            children: [
              // ── Full-bleed gradient hero (status-bar aware) ───────────
              _HeroHeader(state: state, isDark: isDark),
              // ── Sticky tab bar ────────────────────────────────────────
              _StickyTabBar(controller: _tabController, isDark: isDark),
              // ── Tab content ───────────────────────────────────────────
              Expanded(
                child: TabBarView(
                  controller: _tabController,
                  physics: const NeverScrollableScrollPhysics(),
                  children: [
                    _TodayTab(state: state),
                    _TimetableTab(state: state),
                    _CalendarTab(state: state),
                    _ExamsTab(state: state),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

// ═══════════════════════════════════════════════════════════════════════════
// HERO HEADER  –  full-bleed, status-bar safe, never scrolls
// ═══════════════════════════════════════════════════════════════════════════

class _HeroHeader extends StatelessWidget {
  final SchedulesState state;
  final bool isDark;

  const _HeroHeader({required this.state, required this.isDark});

  @override
  Widget build(BuildContext context) {
    final topPad = MediaQuery.of(context).padding.top;
    final now = DateTime.now();

    final currentTerm = state.terms.isEmpty
        ? null
        : state.terms.firstWhere(
            (t) => t.isCurrent,
            orElse: () => state.terms.first,
          );

    final upcomingCount = state.events
        .where(
          (e) =>
              e.date.isAfter(now) &&
              e.date.isBefore(now.add(const Duration(days: 7))),
        )
        .length;

    final examAhead = state.exams.where((e) => e.daysUntil >= 0).length;

    return Container(
      width: double.infinity,
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF2E2880), Color(0xFF4F46E5), Color(0xFF7C3AED)],
          stops: [0.0, 0.55, 1.0],
        ),
      ),
      child: Stack(
        children: [
          // decorative circles
          Positioned(
            top: topPad,
            right: -28,
            child: _DecorCircle(size: 150, opacity: 0.07),
          ),
          Positioned(
            bottom: 12,
            left: -18,
            child: _DecorCircle(size: 90, opacity: 0.06),
          ),
          Positioned(
            top: topPad + 28,
            right: 130,
            child: _DecorCircle(size: 44, opacity: 0.05),
          ),
          // content
          Padding(
            padding: EdgeInsets.fromLTRB(10, topPad + 8, 12, 10),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                // row 1: title + action buttons
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            DateFormat('EEEE, d MMM').format(now),
                            style: context.textTheme.titleMedium?.copyWith(
                              color: Colors.white.withValues(alpha: 0.7),
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            "Class Schedule",
                            style: context.textTheme.displayLarge?.copyWith(
                              color: Colors.white,
                              fontWeight: FontWeight.w900,
                              height: 1.1,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 12),

                // row 2: stat chips
                Row(
                  children: [
                    _HeroChip(
                      icon: AppIcons.event,
                      label: '$upcomingCount this week',
                    ),
                    const SizedBox(width: 8),
                    if (examAhead > 0)
                      _HeroChip(
                        icon: AppIcons.exam,
                        label:
                            '$examAhead exam${examAhead > 1 ? 's' : ''} ahead',
                      ),
                  ],
                ),

                const SizedBox(height: 14),

                // row 3: term progress
                if (currentTerm != null) ...[
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Container(
                            width: 7,
                            height: 7,
                            decoration: const BoxDecoration(
                              shape: BoxShape.circle,
                              color: Colors.white,
                            ),
                          ),
                          const SizedBox(width: 6),
                          Text(
                            currentTerm.name,
                            style: context.textTheme.titleLarge?.copyWith(
                              color: Colors.white.withValues(alpha: 0.9),
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
                      Text(
                        '${(currentTerm.progress * 100).toStringAsFixed(0)}%'
                        '  ·  ${currentTerm.totalDays - currentTerm.elapsedDays}d left',
                        style: context.textTheme.titleLarge?.copyWith(
                          color: Colors.white.withValues(alpha: 0.9),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 7),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(6),
                    child: LinearProgressIndicator(
                      value: currentTerm.progress.clamp(0.0, 1.0),
                      minHeight: 7,
                      backgroundColor: Colors.white.withValues(alpha: 0.18),
                      valueColor: const AlwaysStoppedAnimation<Color>(
                        Colors.white,
                      ),
                    ),
                  ),
                  const SizedBox(height: 5),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        DateFormat('d MMM yyyy').format(currentTerm.startDate),
                        style: context.textTheme.labelMedium?.copyWith(
                          color: Colors.white.withValues(alpha: 0.8),
                        ),
                      ),
                      Text(
                        DateFormat('d MMM yyyy').format(currentTerm.endDate),
                        style: context.textTheme.labelMedium?.copyWith(
                          color: Colors.white.withValues(alpha: 0.8),
                        ),
                      ),
                    ],
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _DecorCircle extends StatelessWidget {
  final double size;
  final double opacity;

  const _DecorCircle({required this.size, required this.opacity});

  @override
  Widget build(BuildContext context) => Container(
    width: size,
    height: size,
    decoration: BoxDecoration(
      shape: BoxShape.circle,
      color: Colors.white.withValues(alpha: opacity),
    ),
  );
}

class _HeroChip extends StatelessWidget {
  final IconData icon;
  final String label;

  const _HeroChip({required this.icon, required this.label});

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
    decoration: BoxDecoration(
      color: Colors.white.withValues(alpha: 0.14),
      borderRadius: BorderRadius.circular(12),
      border: Border.all(color: Colors.white.withValues(alpha: 0.22)),
    ),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, color: Colors.white, size: 20),
        const SizedBox(width: 5),
        Text(
          label,
          style: context.textTheme.titleMedium?.copyWith(
            color: Colors.white,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    ),
  );
}

// ═══════════════════════════════════════════════════════════════════════════
// STICKY TAB BAR
// ═══════════════════════════════════════════════════════════════════════════

class _StickyTabBar extends StatelessWidget {
  final TabController controller;
  final bool isDark;

  const _StickyTabBar({required this.controller, required this.isDark});

  @override
  Widget build(BuildContext context) {
    return Container(
      color: isDark ? AppColors.darkBg : AppColors.lightBg,
      child: TabBar(
        controller: controller,
        isScrollable: true,
        tabAlignment: TabAlignment.start,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        labelPadding: const EdgeInsets.symmetric(horizontal: 14),
        indicatorColor: AppColors.primary,
        indicatorWeight: 3,
        indicatorSize: TabBarIndicatorSize.label,
        labelStyle: GoogleFonts.winkySans(
          fontSize: 13,
          fontWeight: FontWeight.w700,
        ),
        unselectedLabelStyle: GoogleFonts.winkySans(
          fontSize: 13,
          fontWeight: FontWeight.w500,
        ),
        labelColor: AppColors.primary,
        unselectedLabelColor: isDark
            ? AppColors.textSecDark
            : AppColors.textSecLight,
        tabs: _kTabs.map((t) => Tab(text: t, height: 44)).toList(),
      ),
    );
  }
}

// ═══════════════════════════════════════════════════════════════════════════
// TODAY TAB
// ═══════════════════════════════════════════════════════════════════════════

class _TodayTab extends StatelessWidget {
  final SchedulesState state;

  const _TodayTab({required this.state});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final now = DateTime.now();
    final todayEntries =
        state.timetable.where((t) => t.dayOfWeek == now.weekday).toList()
          ..sort((a, b) => a.startTime.compareTo(b.startTime));
    final todayEvents = state.eventsForSelectedDate;
    final urgentAssignments = state.upcomingAssignments
        .where((a) => a.isUrgent)
        .toList();
    final upcomingExams =
        state.exams.where((e) => e.daysUntil >= 0 && e.daysUntil <= 7).toList()
          ..sort((a, b) => a.daysUntil.compareTo(b.daysUntil));

    return ListView(
      padding: const EdgeInsets.fromLTRB(8, 12, 8, 0),
      children: [
        _WeekStrip(state: state),
        const SizedBox(height: 16),

        if (urgentAssignments.isNotEmpty || upcomingExams.isNotEmpty) ...[
          _SectionHeader(
            title: 'Urgent',
            icon: AppIcons.warning,
            iconColor: AppColors.error,
          ),
          const SizedBox(height: 8),
          ...urgentAssignments.map((a) => _UrgentAssignmentCard(assignment: a)),
          if (upcomingExams.isNotEmpty)
            _UpcomingExamBanner(exams: upcomingExams),
          const SizedBox(height: 16),
        ],

        _SectionHeader(
          title: "Today's Classes",
          icon: AppIcons.timetable,
          iconColor: AppColors.primary,
          trailing: Text(
            '${todayEntries.length} periods',
            style: context.textTheme.labelMedium,
          ),
        ),
        const SizedBox(height: 8),
        if (todayEntries.isEmpty)
          _EmptyState(
            icon: AppIcons.timetable,
            message: 'No classes today',
            isDark: isDark,
          )
        else
          ...todayEntries.asMap().entries.map(
            (e) => _TimetableCard(
              entry: e.value,
              isNow: _isCurrentClass(e.value),
              isNext: _isNextClass(e.value, todayEntries),
            ),
          ),

        const SizedBox(height: 16),

        if (todayEvents.isNotEmpty) ...[
          _SectionHeader(
            title: "Today's Events",
            icon: AppIcons.event,
            iconColor: AppColors.secondary,
          ),
          const SizedBox(height: 8),
          ...todayEvents.map((e) => _EventCard(event: e, compact: true)),
          const SizedBox(height: 16),
        ],

        _SectionHeader(
          title: 'Coming Up',
          icon: AppIcons.calendarFilled,
          iconColor: AppColors.info,
        ),
        const SizedBox(height: 8),
        _UpcomingEventsList(events: state.events),
      ],
    );
  }

  bool _isCurrentClass(TimetableEntry entry) {
    final now = TimeOfDay.now();
    final nowMins = now.hour * 60 + now.minute;
    final startMins = entry.startTime.hour * 60 + entry.startTime.minute;
    final endMins = entry.endTime.hour * 60 + entry.endTime.minute;
    return nowMins >= startMins && nowMins < endMins;
  }

  bool _isNextClass(TimetableEntry entry, List<TimetableEntry> all) {
    final now = TimeOfDay.now();
    final nowMins = now.hour * 60 + now.minute;
    final startMins = entry.startTime.hour * 60 + entry.startTime.minute;
    if (startMins <= nowMins) return false;
    for (final other in all) {
      final otherStart = other.startTime.hour * 60 + other.startTime.minute;
      if (otherStart > nowMins && otherStart < startMins) return false;
    }
    return true;
  }
}

// ═══════════════════════════════════════════════════════════════════════════
// TIMETABLE TAB
// ═══════════════════════════════════════════════════════════════════════════

class _TimetableTab extends StatefulWidget {
  final SchedulesState state;

  const _TimetableTab({required this.state});

  @override
  State<_TimetableTab> createState() => _TimetableTabState();
}

class _TimetableTabState extends State<_TimetableTab> {
  int _selectedDay = DateTime.now().weekday.clamp(1, 5);

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    const days = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri'];
    final dayEntries =
        widget.state.timetable
            .where((t) => t.dayOfWeek == _selectedDay)
            .toList()
          ..sort((a, b) => a.startTime.compareTo(b.startTime));
    final countPerDay = {
      for (int d = 1; d <= 5; d++)
        d: widget.state.timetable.where((t) => t.dayOfWeek == d).length,
    };

    return Column(
      children: [
        Container(
          margin: const EdgeInsets.fromLTRB(8, 12, 8, 0),
          padding: const EdgeInsets.all(4),
          decoration: BoxDecoration(
            color: isDark ? AppColors.darkCard : Colors.white,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: AppColors.primary.withValues(alpha: 0.15),
            ),
          ),
          child: Row(
            children: List.generate(5, (i) {
              final day = i + 1;
              final isSelected = _selectedDay == day;
              final count = countPerDay[day] ?? 0;
              return Expanded(
                child: GestureDetector(
                  onTap: () => setState(() => _selectedDay = day),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    decoration: BoxDecoration(
                      gradient: isSelected
                          ? const LinearGradient(
                              colors: [AppColors.primary, AppColors.secondary],
                            )
                          : null,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Column(
                      children: [
                        Text(
                          days[i],
                          style: GoogleFonts.winkySans(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            color: isSelected
                                ? Colors.white
                                : isDark
                                ? AppColors.textSecDark
                                : AppColors.textSecLight,
                          ),
                        ),
                        const SizedBox(height: 4),
                        badges.Badge(
                          showBadge: count > 0,
                          badgeContent: Text(
                            '$count',
                            style: GoogleFonts.winkySans(
                              color: isSelected
                                  ? AppColors.primary
                                  : Colors.white,
                              fontSize: 8,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          badgeStyle: badges.BadgeStyle(
                            badgeColor: isSelected
                                ? Colors.white
                                : AppColors.primary,
                            padding: const EdgeInsets.all(3),
                          ),
                          child: const SizedBox(width: 8, height: 8),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            }),
          ),
        ),
        const SizedBox(height: 10),
        _SubjectLegend(entries: widget.state.timetable),
        const SizedBox(height: 8),
        Expanded(
          child: dayEntries.isEmpty
              ? _EmptyState(
                  icon: AppIcons.timetable,
                  message: 'No classes on ${days[_selectedDay - 1]}',
                  isDark: isDark,
                )
              : ListView.builder(
                  padding: const EdgeInsets.fromLTRB(8, 4, 8, 0),
                  itemCount: dayEntries.length,
                  itemBuilder: (ctx, i) {
                    final entry = dayEntries[i];
                    final prev = i > 0 ? dayEntries[i - 1] : null;
                    final hasBreak =
                        prev != null &&
                        _minutesBetween(prev.endTime, entry.startTime) >= 15;
                    return Column(
                      children: [
                        if (hasBreak)
                          _BreakIndicator(
                            minutes: _minutesBetween(
                              prev.endTime,
                              entry.startTime,
                            ),
                          ),
                        _TimetableCard(
                          entry: entry,
                          isNow: false,
                          isNext: false,
                        ),
                      ],
                    );
                  },
                ),
        ),
      ],
    );
  }

  int _minutesBetween(TimeOfDay a, TimeOfDay b) =>
      (b.hour * 60 + b.minute) - (a.hour * 60 + a.minute);
}

// ═══════════════════════════════════════════════════════════════════════════
// CALENDAR TAB
// ═══════════════════════════════════════════════════════════════════════════

class _CalendarTab extends StatefulWidget {
  final SchedulesState state;

  const _CalendarTab({required this.state});

  @override
  State<_CalendarTab> createState() => _CalendarTabState();
}

class _CalendarTabState extends State<_CalendarTab> {
  late DateTime _displayMonth;
  DateTime? _selected;

  @override
  void initState() {
    super.initState();
    final now = DateTime.now();
    _displayMonth = DateTime(now.year, now.month);
    _selected = now;
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final eventsForSelected = _selected == null
        ? <SchoolEvent>[]
        : widget.state.events
              .where(
                (e) =>
                    e.date.year == _selected!.year &&
                    e.date.month == _selected!.month &&
                    e.date.day == _selected!.day,
              )
              .toList();

    return ListView(
      padding: const EdgeInsets.fromLTRB(8, 12, 8, 0),
      children: [
        _TermsRow(terms: widget.state.terms),
        const SizedBox(height: 12),
        _MonthCalendar(
          displayMonth: _displayMonth,
          selected: _selected,
          events: widget.state.events,
          onDateSelected: (d) => setState(() => _selected = d),
          onMonthChanged: (m) => setState(() => _displayMonth = m),
          isDark: isDark,
        ),
        const SizedBox(height: 16),
        if (_selected != null) ...[
          _SectionHeader(
            title: DateFormat('EEEE, d MMMM').format(_selected!),
            icon: AppIcons.today,
            iconColor: AppColors.primary,
          ),
          const SizedBox(height: 8),
          if (eventsForSelected.isEmpty)
            _EmptyState(
              icon: AppIcons.calendar,
              message: 'No events on this day',
              isDark: isDark,
              compact: true,
            )
          else
            ...eventsForSelected.map((e) => _EventCard(event: e)),
          const SizedBox(height: 16),
        ],
        _SectionHeader(
          title: 'All Upcoming Events',
          icon: AppIcons.calendarFilled,
          iconColor: AppColors.secondary,
        ),
        const SizedBox(height: 8),
        ...widget.state.events
            .where(
              (e) => e.date.isAfter(
                DateTime.now().subtract(const Duration(days: 1)),
              ),
            )
            .take(12)
            .map((e) => _EventCard(event: e)),
      ],
    );
  }
}

// ═══════════════════════════════════════════════════════════════════════════
// EXAMS TAB
// ═══════════════════════════════════════════════════════════════════════════

class _ExamsTab extends StatelessWidget {
  final SchedulesState state;

  const _ExamsTab({required this.state});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final sorted = List<ExamSchedule>.from(state.exams)
      ..sort((a, b) => a.date.compareTo(b.date));
    final upcoming = sorted.where((e) => e.daysUntil >= 0).toList();
    final past = sorted.where((e) => e.daysUntil < 0).toList();

    return ListView(
      padding: const EdgeInsets.fromLTRB(8, 12, 8, 0),
      children: [
        if (upcoming.isNotEmpty) _ExamCountdownCard(exam: upcoming.first),
        const SizedBox(height: 16),
        _SectionHeader(
          title: 'Upcoming Exams',
          icon: AppIcons.exam,
          iconColor: AppColors.error,
          trailing: badges.Badge(
            badgeContent: Text(
              '${upcoming.length}',
              style: context.textTheme.labelMedium?.copyWith(
                color: Colors.white,
                fontSize: 10,
                fontWeight: FontWeight.w700,
              ),
            ),
            position: badges.BadgePosition.topEnd(end: 0),
            badgeStyle: const badges.BadgeStyle(badgeColor: AppColors.error),
            child: const SizedBox(width: 20, height: 20),
          ),
        ),
        const SizedBox(height: 8),
        if (upcoming.isEmpty)
          _EmptyState(
            icon: AppIcons.exam,
            message: 'No upcoming exams',
            isDark: isDark,
          )
        else
          ...upcoming.map((e) => _ExamCard(exam: e)),
        if (past.isNotEmpty) ...[
          const SizedBox(height: 16),
          _SectionHeader(
            title: 'Past Exams',
            icon: AppIcons.check,
            iconColor: AppColors.success,
          ),
          const SizedBox(height: 8),
          ...past.map((e) => _ExamCard(exam: e, isPast: true)),
        ],
      ],
    );
  }
}

// ═══════════════════════════════════════════════════════════════════════════
// SHARED WIDGETS
// ═══════════════════════════════════════════════════════════════════════════

class _SectionHeader extends StatelessWidget {
  final String title;
  final IconData icon;
  final Color iconColor;
  final Widget? trailing;

  const _SectionHeader({
    required this.title,
    required this.icon,
    required this.iconColor,
    this.trailing,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(6),
          decoration: BoxDecoration(
            color: iconColor.withValues(alpha: 0.12),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(icon, size: 14, color: iconColor),
        ),
        const SizedBox(width: 8),
        Text(title, style: context.textTheme.titleMedium),
        const Spacer(),
        ?trailing,
      ],
    );
  }
}

// ── Week strip ───────────────────────────────────────────────────────────────

class _WeekStrip extends StatelessWidget {
  final SchedulesState state;

  const _WeekStrip({required this.state});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final now = DateTime.now();
    final weekStart = state.currentWeekStart;
    const labels = ['M', 'T', 'W', 'T', 'F', 'S', 'S'];
    final days = List.generate(7, (i) => weekStart.add(Duration(days: i)));

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: days.asMap().entries.map((e) {
        final i = e.key;
        final day = e.value;
        final isToday =
            day.year == now.year &&
            day.month == now.month &&
            day.day == now.day;
        final isSel =
            day.year == state.selectedDate.year &&
            day.month == state.selectedDate.month &&
            day.day == state.selectedDate.day;
        final hasEvents = state.events.any(
          (ev) =>
              ev.date.year == day.year &&
              ev.date.month == day.month &&
              ev.date.day == day.day,
        );

        return GestureDetector(
          onTap: () =>
              context.read<SchedulesBloc>().add(SchedulesDateSelected(day)),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            width: 40,
            padding: const EdgeInsets.symmetric(vertical: 8),
            decoration: BoxDecoration(
              gradient: isSel
                  ? const LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [AppColors.primary, AppColors.secondary],
                    )
                  : null,
              color: isToday && !isSel
                  ? AppColors.primary.withValues(alpha: 0.1)
                  : null,
              borderRadius: BorderRadius.circular(12),
              border: isToday && !isSel
                  ? Border.all(color: AppColors.primary.withValues(alpha: 0.3))
                  : null,
            ),
            child: Column(
              children: [
                Text(
                  labels[i],
                  style: GoogleFonts.winkySans(
                    fontSize: 10,
                    fontWeight: FontWeight.w600,
                    color: isSel
                        ? Colors.white.withValues(alpha: 0.8)
                        : isDark
                        ? AppColors.textSecDark
                        : AppColors.textSecLight,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  '${day.day}',
                  style: GoogleFonts.winkySans(
                    fontSize: 14,
                    fontWeight: FontWeight.w800,
                    color: isSel
                        ? Colors.white
                        : isDark
                        ? AppColors.textPrimaryDark
                        : AppColors.textPrimaryLight,
                  ),
                ),
                const SizedBox(height: 4),
                Container(
                  width: 4,
                  height: 4,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: hasEvents
                        ? isSel
                              ? Colors.white
                              : AppColors.secondary
                        : Colors.transparent,
                  ),
                ),
              ],
            ),
          ),
        );
      }).toList(),
    );
  }
}

// ── Timetable card ───────────────────────────────────────────────────────────

class _TimetableCard extends StatelessWidget {
  final TimetableEntry entry;
  final bool isNow;
  final bool isNext;

  const _TimetableCard({
    required this.entry,
    required this.isNow,
    required this.isNext,
  });

  IconData _subjectIcon(String s) {
    final l = s.toLowerCase();
    if (l.contains('math')) return AppIcons.math;
    if (l.contains('science')) return AppIcons.science;
    if (l.contains('english')) return AppIcons.english;
    if (l.contains('art')) return AppIcons.arts;
    if (l.contains('pe') || l.contains('physical')) return AppIcons.pe;
    if (l.contains('civic')) return AppIcons.civic;
    if (l.contains('tech')) return AppIcons.technology;
    if (l.contains('social')) return AppIcons.history;
    if (l.contains('relig')) return AppIcons.religion;
    if (l.contains('home')) return AppIcons.homeEcon;
    return AppIcons.book;
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final color = entry.subjectColor;

    return Container(
      margin: const EdgeInsets.only(bottom: 6),
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkCard : Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: isNow
              ? color.withValues(alpha: 0.5)
              : color.withValues(alpha: 0.15),
          width: isNow ? 1.5 : 1,
        ),
        boxShadow: isNow
            ? [
                BoxShadow(
                  color: color.withValues(alpha: 0.15),
                  blurRadius: 12,
                  offset: const Offset(0, 4),
                ),
              ]
            : null,
      ),
      child: Row(
        children: [
          // time sidebar
          Container(
            width: 58,
            padding: const EdgeInsets.symmetric(vertical: 14),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.1),
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(13),
                bottomLeft: Radius.circular(13),
              ),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  entry.startTimeFormatted,
                  style: GoogleFonts.winkySans(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: color,
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 1),
                  child: Text(
                    '|',
                    style: TextStyle(
                      color: color.withValues(alpha: 0.35),
                      fontSize: 9,
                    ),
                  ),
                ),
                Text(
                  entry.endTimeFormatted,
                  style: GoogleFonts.winkySans(
                    fontSize: 10,
                    fontWeight: FontWeight.w500,
                    color: color.withValues(alpha: 0.7),
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  '${entry.durationMinutes}m',
                  style: GoogleFonts.winkySans(
                    fontSize: 9,
                    color: color.withValues(alpha: 0.5),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 12),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Flexible(
                              child: Text(
                                entry.subject,
                                style: GoogleFonts.winkySans(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w700,
                                  color: isDark
                                      ? AppColors.textPrimaryDark
                                      : AppColors.textPrimaryLight,
                                ),
                              ),
                            ),
                            if (isNow) ...[
                              const SizedBox(width: 6),
                              _PillTag(label: 'NOW', color: color),
                            ],
                            if (isNext) ...[
                              const SizedBox(width: 6),
                              _PillTag(label: 'NEXT', color: AppColors.info),
                            ],
                          ],
                        ),
                        const SizedBox(height: 5),
                        Row(
                          children: [
                            Icon(
                              AppIcons.person,
                              size: 11,
                              color: isDark
                                  ? AppColors.textSecDark
                                  : AppColors.textSecLight,
                            ),
                            const SizedBox(width: 3),
                            Flexible(
                              child: Text(
                                entry.teacher,
                                style: context.textTheme.bodySmall,
                              ),
                            ),
                            const SizedBox(width: 8),
                            Icon(
                              AppIcons.door,
                              size: 11,
                              color: isDark
                                  ? AppColors.textSecDark
                                  : AppColors.textSecLight,
                            ),
                            const SizedBox(width: 3),
                            Text(
                              entry.room,
                              style: context.textTheme.bodySmall,
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  Container(
                    margin: const EdgeInsets.only(right: 12),
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: color.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Icon(
                      _subjectIcon(entry.subject),
                      size: 18,
                      color: color,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _PillTag extends StatelessWidget {
  final String label;
  final Color color;

  const _PillTag({required this.label, required this.color});

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
    decoration: BoxDecoration(
      color: color,
      borderRadius: BorderRadius.circular(4),
    ),
    child: Text(
      label,
      style: GoogleFonts.winkySans(
        color: Colors.white,
        fontSize: 9,
        fontWeight: FontWeight.w800,
        letterSpacing: 0.5,
      ),
    ),
  );
}

// ── Event card ───────────────────────────────────────────────────────────────

class _EventCard extends StatelessWidget {
  final SchoolEvent event;
  final bool compact;

  const _EventCard({required this.event, this.compact = false});

  IconData _typeIcon(SchoolEventType type) => switch (type) {
    SchoolEventType.exam => AppIcons.exam,
    SchoolEventType.holiday => AppIcons.holiday,
    SchoolEventType.sports => AppIcons.sports,
    SchoolEventType.cultural => AppIcons.cultural,
    SchoolEventType.ptm => AppIcons.ptm,
    SchoolEventType.trip => AppIcons.trip,
    SchoolEventType.assembly => AppIcons.assembly,
    SchoolEventType.deadline => AppIcons.deadline,
    _ => AppIcons.event,
  };

  String _typeLabel(SchoolEventType type) => switch (type) {
    SchoolEventType.exam => 'Exam',
    SchoolEventType.holiday => 'Holiday',
    SchoolEventType.sports => 'Sports',
    SchoolEventType.cultural => 'Cultural',
    SchoolEventType.ptm => 'PTM',
    SchoolEventType.trip => 'Trip',
    SchoolEventType.assembly => 'Assembly',
    SchoolEventType.deadline => 'Deadline',
    _ => 'Event',
  };

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final color = event.color;

    return Container(
      margin: const EdgeInsets.only(bottom: 6),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkCard : Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: color.withValues(alpha: 0.2)),
      ),
      child: Row(
        children: [
          Container(
            width: 4,
            height: compact ? 40 : 56,
            decoration: BoxDecoration(
              color: color,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          const SizedBox(width: 12),
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(_typeIcon(event.type), size: 18, color: color),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  event.title,
                  style: GoogleFonts.winkySans(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: isDark
                        ? AppColors.textPrimaryDark
                        : AppColors.textPrimaryLight,
                  ),
                ),
                const SizedBox(height: 4),
                Wrap(
                  spacing: 6,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    _PillTag(label: _typeLabel(event.type), color: color),
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          AppIcons.calendar,
                          size: 11,
                          color: isDark
                              ? AppColors.textSecDark
                              : AppColors.textSecLight,
                        ),
                        const SizedBox(width: 3),
                        Text(
                          DateFormat('d MMM').format(event.date),
                          style: context.textTheme.bodySmall,
                        ),
                      ],
                    ),
                    if (event.location != null)
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            AppIcons.location,
                            size: 11,
                            color: isDark
                                ? AppColors.textSecDark
                                : AppColors.textSecLight,
                          ),
                          const SizedBox(width: 3),
                          Text(
                            event.location!,
                            style: context.textTheme.bodySmall,
                          ),
                        ],
                      ),
                  ],
                ),
              ],
            ),
          ),
          BlocBuilder<SchedulesBloc, SchedulesState>(
            builder: (ctx, s) {
              final reminded = s.remindedEventIds.contains(event.id);
              return IconButton(
                icon: Icon(
                  reminded ? AppIcons.bellFilled : AppIcons.bell,
                  size: 18,
                  color: reminded
                      ? AppColors.primary
                      : isDark
                      ? AppColors.textSecDark
                      : AppColors.textSecLight,
                ),
                onPressed: () => ctx.read<SchedulesBloc>().add(
                  SchedulesReminderToggled(event.id),
                ),
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints(minWidth: 32, minHeight: 32),
              );
            },
          ),
        ],
      ),
    );
  }
}

// ── Exam countdown banner ────────────────────────────────────────────────────

class _ExamCountdownCard extends StatelessWidget {
  final ExamSchedule exam;

  const _ExamCountdownCard({required this.exam});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            exam.subjectColor.withValues(alpha: 0.85),
            exam.subjectColor,
          ],
        ),
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
            color: exam.subjectColor.withValues(alpha: 0.3),
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Next Exam',
                  style: GoogleFonts.winkySans(
                    color: Colors.white.withValues(alpha: 0.75),
                    fontSize: 12,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  exam.subject,
                  style: GoogleFonts.winkySans(
                    color: Colors.white,
                    fontSize: 20,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Icon(
                      AppIcons.calendar,
                      color: Colors.white.withValues(alpha: 0.8),
                      size: 13,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      DateFormat('EEE, d MMM').format(exam.date),
                      style: GoogleFonts.winkySans(
                        color: Colors.white.withValues(alpha: 0.9),
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Icon(
                      AppIcons.location,
                      color: Colors.white.withValues(alpha: 0.8),
                      size: 13,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      exam.room,
                      style: GoogleFonts.winkySans(
                        color: Colors.white.withValues(alpha: 0.9),
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          Container(
            width: 64,
            height: 64,
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.2),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: Colors.white.withValues(alpha: 0.3)),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  '${exam.daysUntil}',
                  style: GoogleFonts.winkySans(
                    color: Colors.white,
                    fontSize: 28,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                Text(
                  exam.daysUntil == 1 ? 'DAY' : 'DAYS',
                  style: GoogleFonts.winkySans(
                    color: Colors.white.withValues(alpha: 0.8),
                    fontSize: 9,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 1,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ── Exam card ────────────────────────────────────────────────────────────────

class _ExamCard extends StatelessWidget {
  final ExamSchedule exam;
  final bool isPast;

  const _ExamCard({required this.exam, this.isPast = false});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final color = isPast ? AppColors.success : exam.subjectColor;

    return Container(
      margin: const EdgeInsets.only(bottom: 6),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkCard : Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: color.withValues(alpha: 0.2)),
      ),
      child: Row(
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              gradient: isPast
                  ? null
                  : LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [color.withValues(alpha: 0.7), color],
                    ),
              color: isPast ? AppColors.success.withValues(alpha: 0.1) : null,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Center(
              child: isPast
                  ? Icon(
                      AppIcons.checkFilled,
                      color: AppColors.success,
                      size: 22,
                    )
                  : Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          '${exam.daysUntil}',
                          style: GoogleFonts.winkySans(
                            color: Colors.white,
                            fontSize: 16,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        Text(
                          exam.daysUntil == 1 ? 'day' : 'days',
                          style: GoogleFonts.winkySans(
                            color: Colors.white.withValues(alpha: 0.8),
                            fontSize: 9,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        exam.subject,
                        style: GoogleFonts.winkySans(
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                          color: isDark
                              ? AppColors.textPrimaryDark
                              : AppColors.textPrimaryLight,
                        ),
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 7,
                        vertical: 3,
                      ),
                      decoration: BoxDecoration(
                        color: color.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        exam.examType,
                        style: GoogleFonts.winkySans(
                          color: color,
                          fontSize: 10,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 5),
                Row(
                  children: [
                    Icon(
                      AppIcons.calendar,
                      size: 11,
                      color: isDark
                          ? AppColors.textSecDark
                          : AppColors.textSecLight,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      DateFormat('EEE, d MMM').format(exam.date),
                      style: context.textTheme.bodySmall,
                    ),
                    const SizedBox(width: 8),
                    Icon(
                      AppIcons.clockRegular,
                      size: 11,
                      color: isDark
                          ? AppColors.textSecDark
                          : AppColors.textSecLight,
                    ),
                    const SizedBox(width: 4),
                    Flexible(
                      child: Text(
                        '${exam.startTime.hour.toString().padLeft(2, '0')}:'
                        '${exam.startTime.minute.toString().padLeft(2, '0')} – '
                        '${exam.endTime.hour.toString().padLeft(2, '0')}:'
                        '${exam.endTime.minute.toString().padLeft(2, '0')}',
                        style: context.textTheme.bodySmall,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 3),
                Row(
                  children: [
                    Icon(
                      AppIcons.location,
                      size: 11,
                      color: isDark
                          ? AppColors.textSecDark
                          : AppColors.textSecLight,
                    ),
                    const SizedBox(width: 4),
                    Text(exam.room, style: context.textTheme.bodySmall),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ── Month calendar ───────────────────────────────────────────────────────────

class _MonthCalendar extends StatelessWidget {
  final DateTime displayMonth;
  final DateTime? selected;
  final List<SchoolEvent> events;
  final ValueChanged<DateTime> onDateSelected;
  final ValueChanged<DateTime> onMonthChanged;
  final bool isDark;

  const _MonthCalendar({
    required this.displayMonth,
    required this.selected,
    required this.events,
    required this.onDateSelected,
    required this.onMonthChanged,
    required this.isDark,
  });

  @override
  Widget build(BuildContext context) {
    final firstDay = DateTime(displayMonth.year, displayMonth.month, 1);
    final lastDay = DateTime(displayMonth.year, displayMonth.month + 1, 0);
    final startOffset = (firstDay.weekday - 1) % 7;
    final rows = ((startOffset + lastDay.day) / 7).ceil();

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkCard : Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.primary.withValues(alpha: 0.12)),
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              IconButton(
                icon: Icon(AppIcons.chevronLeft, size: 18),
                onPressed: () => onMonthChanged(
                  DateTime(displayMonth.year, displayMonth.month - 1),
                ),
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints(minWidth: 32, minHeight: 32),
              ),
              Text(
                DateFormat('MMMM yyyy').format(displayMonth),
                style: context.textTheme.titleMedium,
              ),
              IconButton(
                icon: Icon(AppIcons.chevronRight, size: 18),
                onPressed: () => onMonthChanged(
                  DateTime(displayMonth.year, displayMonth.month + 1),
                ),
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints(minWidth: 32, minHeight: 32),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: ['M', 'T', 'W', 'T', 'F', 'S', 'S']
                .map(
                  (d) => Expanded(
                    child: Center(
                      child: Text(
                        d,
                        style: GoogleFonts.winkySans(
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          color: isDark
                              ? AppColors.textSecDark
                              : AppColors.textSecLight,
                        ),
                      ),
                    ),
                  ),
                )
                .toList(),
          ),
          const SizedBox(height: 6),
          ...List.generate(rows, (row) {
            return Row(
              children: List.generate(7, (col) {
                final idx = row * 7 + col;
                final dayNum = idx - startOffset + 1;
                if (dayNum < 1 || dayNum > lastDay.day) {
                  return const Expanded(child: SizedBox(height: 44));
                }
                final date = DateTime(
                  displayMonth.year,
                  displayMonth.month,
                  dayNum,
                );
                final now = DateTime.now();
                final isToday =
                    date.year == now.year &&
                    date.month == now.month &&
                    date.day == now.day;
                final isSel =
                    selected != null &&
                    date.year == selected!.year &&
                    date.month == selected!.month &&
                    date.day == selected!.day;
                final dots = events
                    .where(
                      (e) =>
                          e.date.year == date.year &&
                          e.date.month == date.month &&
                          e.date.day == date.day,
                    )
                    .take(3)
                    .toList();

                return Expanded(
                  child: GestureDetector(
                    onTap: () => onDateSelected(date),
                    child: Container(
                      height: 44,
                      margin: const EdgeInsets.all(1),
                      decoration: BoxDecoration(
                        gradient: isSel
                            ? const LinearGradient(
                                colors: [
                                  AppColors.primary,
                                  AppColors.secondary,
                                ],
                              )
                            : null,
                        color: isToday && !isSel
                            ? AppColors.primary.withValues(alpha: 0.08)
                            : null,
                        borderRadius: BorderRadius.circular(10),
                        border: isToday && !isSel
                            ? Border.all(
                                color: AppColors.primary.withValues(alpha: 0.3),
                              )
                            : null,
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            '$dayNum',
                            style: GoogleFonts.winkySans(
                              fontSize: 13,
                              fontWeight: FontWeight.w700,
                              color: isSel
                                  ? Colors.white
                                  : isToday
                                  ? AppColors.primary
                                  : isDark
                                  ? AppColors.textPrimaryDark
                                  : AppColors.textPrimaryLight,
                            ),
                          ),
                          if (dots.isNotEmpty)
                            Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: dots
                                  .map(
                                    (e) => Container(
                                      width: 4,
                                      height: 4,
                                      margin: const EdgeInsets.symmetric(
                                        horizontal: 1,
                                      ),
                                      decoration: BoxDecoration(
                                        shape: BoxShape.circle,
                                        color: isSel
                                            ? Colors.white.withValues(
                                                alpha: 0.8,
                                              )
                                            : e.color,
                                      ),
                                    ),
                                  )
                                  .toList(),
                            )
                          else
                            const SizedBox(height: 5),
                        ],
                      ),
                    ),
                  ),
                );
              }),
            );
          }),
        ],
      ),
    );
  }
}

// ── Terms row ─────────────────────────────────────────────────────────────────

class _TermsRow extends StatelessWidget {
  final List<SchoolTerm> terms;

  const _TermsRow({required this.terms});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Row(
      children: terms.asMap().entries.map((entry) {
        final i = entry.key;
        final term = entry.value;
        final isActive = term.isCurrent;
        return Expanded(
          child: Container(
            margin: EdgeInsets.only(right: i < terms.length - 1 ? 8 : 0),
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              color: isActive
                  ? term.color.withValues(alpha: 0.1)
                  : isDark
                  ? AppColors.darkCard
                  : Colors.white,
              borderRadius: BorderRadius.circular(13),
              border: Border.all(
                color: isActive
                    ? term.color.withValues(alpha: 0.4)
                    : term.color.withValues(alpha: 0.15),
                width: isActive ? 1.5 : 1,
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (isActive)
                      Container(
                        width: 6,
                        height: 6,
                        margin: const EdgeInsets.only(right: 4),
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: term.color,
                        ),
                      ),
                    Flexible(
                      child: Text(
                        term.name,
                        style: GoogleFonts.winkySans(
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                          color: isActive
                              ? term.color
                              : isDark
                              ? AppColors.textSecDark
                              : AppColors.textSecLight,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 2),
                ClipRRect(
                  borderRadius: BorderRadius.circular(3),
                  child: LinearProgressIndicator(
                    value: term.progress.clamp(0.0, 1.0),
                    minHeight: 3,
                    backgroundColor: term.color.withValues(alpha: 0.15),
                    valueColor: AlwaysStoppedAnimation<Color>(term.color),
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  '${(term.progress * 100).toStringAsFixed(0)}%',
                  style: GoogleFonts.winkySans(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: term.color.withValues(alpha: 0.8),
                  ),
                ),
              ],
            ),
          ),
        );
      }).toList(),
    );
  }
}

// ── Upcoming events list ──────────────────────────────────────────────────────

class _UpcomingEventsList extends StatelessWidget {
  final List<SchoolEvent> events;

  const _UpcomingEventsList({required this.events});

  @override
  Widget build(BuildContext context) {
    final upcoming =
        events
            .where(
              (e) =>
                  e.date.isAfter(DateTime.now()) &&
                  e.date.isBefore(DateTime.now().add(const Duration(days: 30))),
            )
            .take(5)
            .toList()
          ..sort((a, b) => a.date.compareTo(b.date));
    if (upcoming.isEmpty) return const SizedBox.shrink();
    return Column(
      children: upcoming
          .map((e) => _EventCard(event: e, compact: true))
          .toList(),
    );
  }
}

// ── Urgent assignment card ────────────────────────────────────────────────────

class _UrgentAssignmentCard extends StatelessWidget {
  final Assignment assignment;

  const _UrgentAssignmentCard({required this.assignment});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final daysLeft = assignment.dueDate.difference(DateTime.now()).inDays;

    return Container(
      margin: const EdgeInsets.only(bottom: 6),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            AppColors.error.withValues(alpha: 0.08),
            AppColors.warning.withValues(alpha: 0.06),
          ],
        ),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.error.withValues(alpha: 0.3)),
      ),
      child: Row(
        children: [
          Icon(AppIcons.warning, color: AppColors.error, size: 18),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  assignment.title,
                  style: GoogleFonts.winkySans(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: isDark
                        ? AppColors.textPrimaryDark
                        : AppColors.textPrimaryLight,
                  ),
                ),
                Text(
                  '${assignment.subject} · Due in ${daysLeft}d',
                  style: context.textTheme.bodySmall?.copyWith(
                    color: AppColors.error,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              color: AppColors.error,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(
              '${daysLeft}d',
              style: GoogleFonts.winkySans(
                color: Colors.white,
                fontSize: 12,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ── Upcoming exam banner ──────────────────────────────────────────────────────

class _UpcomingExamBanner extends StatelessWidget {
  final List<ExamSchedule> exams;

  const _UpcomingExamBanner({required this.exams});

  @override
  Widget build(BuildContext context) {
    final first = exams.first;
    return Container(
      margin: const EdgeInsets.only(bottom: 6),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            AppColors.error.withValues(alpha: 0.12),
            first.subjectColor.withValues(alpha: 0.08),
          ],
        ),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.error.withValues(alpha: 0.25)),
      ),
      child: Row(
        children: [
          Icon(AppIcons.exam, color: AppColors.error, size: 18),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              '${exams.length} exam${exams.length > 1 ? 's' : ''} '
              'coming up · First: ${first.subject} in ${first.daysUntil}d',
              style: context.textTheme.bodySmall?.copyWith(
                fontWeight: FontWeight.w600,
                color: AppColors.error,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ── Subject legend ────────────────────────────────────────────────────────────

class _SubjectLegend extends StatelessWidget {
  final List<TimetableEntry> entries;

  const _SubjectLegend({required this.entries});

  @override
  Widget build(BuildContext context) {
    final unique = <String, Color>{};
    for (final e in entries) {
      unique[e.subject] = e.subjectColor;
    }

    return SizedBox(
      height: 37,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 8),
        itemCount: unique.length,
        separatorBuilder: (_, index) => const SizedBox(width: 8),
        itemBuilder: (ctx, i) {
          final s = unique.entries.elementAt(i);
          return Container(
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 5),
            decoration: BoxDecoration(
              color: s.value.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: s.value.withValues(alpha: 0.25)),
            ),
            child: Row(
              children: [
                Container(
                  width: 6,
                  height: 6,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: s.value,
                  ),
                ),
                const SizedBox(width: 5),
                Text(
                  s.key,
                  style: context.textTheme.titleSmall?.copyWith(
                    color: s.value,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

// ── Break indicator ───────────────────────────────────────────────────────────

class _BreakIndicator extends StatelessWidget {
  final int minutes;

  const _BreakIndicator({required this.minutes});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final lineColor = (isDark ? Colors.white : Colors.black).withValues(
      alpha: 0.08,
    );
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          SizedBox(
            width: 58,
            child: Center(
              child: Text(
                '${minutes}m',
                style: GoogleFonts.winkySans(
                  fontSize: 9,
                  fontWeight: FontWeight.w600,
                  color: isDark
                      ? AppColors.textSecDark
                      : AppColors.textSecLight,
                ),
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Row(
              children: [
                Expanded(child: Container(height: 1, color: lineColor)),
                const SizedBox(width: 6),
                Text(
                  'Break',
                  style: GoogleFonts.winkySans(
                    fontSize: 9,
                    fontWeight: FontWeight.w600,
                    color: isDark
                        ? AppColors.textSecDark
                        : AppColors.textSecLight,
                  ),
                ),
                const SizedBox(width: 6),
                Expanded(child: Container(height: 1, color: lineColor)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ── Empty state ───────────────────────────────────────────────────────────────

class _EmptyState extends StatelessWidget {
  final IconData icon;
  final String message;
  final bool isDark;
  final bool compact;

  const _EmptyState({
    required this.icon,
    required this.message,
    required this.isDark,
    this.compact = false,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(vertical: compact ? 20 : 40),
      child: Column(
        children: [
          Icon(
            icon,
            size: compact ? 28 : 40,
            color: isDark
                ? AppColors.textSecDark.withValues(alpha: 0.4)
                : AppColors.textSecLight.withValues(alpha: 0.4),
          ),
          const SizedBox(height: 8),
          Text(
            message,
            style: context.textTheme.bodyMedium?.copyWith(
              color: isDark
                  ? AppColors.textSecDark.withValues(alpha: 0.6)
                  : AppColors.textSecLight.withValues(alpha: 0.6),
            ),
          ),
        ],
      ),
    );
  }
}
