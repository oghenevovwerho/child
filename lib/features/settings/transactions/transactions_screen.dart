import 'package:child/core/theme/app_theme.dart';
import 'package:child/core/utils/app_icons.dart';
import 'package:child/core/widgets/gradient_card.dart';
import 'package:child/features/settings/bloc/data.dart';
import 'package:child/features/settings/transactions/transactions_bloc.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:shimmer/shimmer.dart';

class TransactionsScreen extends StatelessWidget {
  const TransactionsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => TransactionsBloc(),
      child: const _TransactionsView(),
    );
  }
}

class _TransactionsView extends StatefulWidget {
  const _TransactionsView();

  @override
  State<_TransactionsView> createState() => _TransactionsViewState();
}

class _TransactionsViewState extends State<_TransactionsView> {
  final _searchCtrl = TextEditingController();

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: isDark ? AppColors.bgDark : AppColors.bgLight,
      appBar: AppBar(
        title: const Text('Transactions'),
        leading: context.canPop()
            ? BackButton(onPressed: () => context.pop())
            : null,
        actions: [
          IconButton(
            icon: const Icon(AppIcons.download),
            onPressed: () => ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('Statement will be emailed to you'),
                backgroundColor: AppColors.success,
              ),
            ),
            tooltip: 'Export',
          ),
          IconButton(
            icon: const Icon(AppIcons.filter),
            onPressed: () => _showFilterSheet(context),
            tooltip: 'Filter',
          ),
        ],
      ),
      body: BlocBuilder<TransactionsBloc, TransactionsState>(
        builder: (context, state) {
          return CustomScrollView(
            slivers: [
              SliverToBoxAdapter(
                child: Column(
                  children: [
                    _buildBalanceSummary(context, state, isDark),
                    _buildSearchBar(context, isDark),
                    _buildChildFilter(context, state, isDark),
                    _buildTypeFilter(context, state, isDark),
                  ],
                ),
              ),
              if (state.isLoading)
                SliverToBoxAdapter(child: _buildShimmer(isDark))
              else if (state.filtered.isEmpty)
                SliverToBoxAdapter(child: _buildEmpty(context, isDark))
              else ...[
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
                    child: Text(
                      '${state.filtered.length} transaction${state.filtered.length == 1 ? "" : "s"}',
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ),
                ),
                SliverList(
                  delegate: SliverChildBuilderDelegate(
                    (context, index) => _buildTransactionTile(
                      context,
                      state.filtered[index],
                      isDark,
                    ),
                    childCount: state.filtered.length,
                  ),
                ),
              ],
              const SliverToBoxAdapter(child: SizedBox(height: 40)),
            ],
          );
        },
      ),
    );
  }

  // ── Shimmer skeleton ──────────────────────────────────────────────────────

  Widget _buildShimmer(bool isDark) {
    final base = isDark ? AppColors.cardDark2 : const Color(0xFFE8E4FF);
    final hi = isDark ? AppColors.cardDark : const Color(0xFFF0EEFF);
    return Shimmer.fromColors(
      baseColor: base,
      highlightColor: hi,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Balance card skeleton
            Container(
              height: 148,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
              ),
            ),
            const SizedBox(height: 12),
            // Transaction rows
            ...List.generate(
              8,
              (_) => Container(
                height: 68,
                margin: const EdgeInsets.only(bottom: 6),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ── Balance Summary Card ──────────────────────────────────────────────────

  Widget _buildBalanceSummary(
    BuildContext context,
    TransactionsState state,
    bool isDark,
  ) {
    final fmt = NumberFormat('#,###', 'en_NG');

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
      child: GradientCard(
        padding: const EdgeInsets.all(18),
        gradient: const LinearGradient(
          colors: [Color(0xFF3B0764), AppColors.primary, Color(0xFF9333EA)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          stops: [0.0, 0.5, 1.0],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Text(
                  'Wallet Balance',
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.7),
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const Spacer(),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 3,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text(
                    '2024/25 · Term 1',
                    style: TextStyle(
                      color: Colors.white.withValues(alpha: 0.9),
                      fontSize: 10,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 6),
            Text(
              '₦${fmt.format(state.balance.abs())}',
              style: const TextStyle(
                color: Colors.white,
                fontSize: 28,
                fontWeight: FontWeight.w900,
                letterSpacing: -0.5,
              ),
            ),
            const SizedBox(height: 14),
            Row(
              children: [
                Expanded(
                  child: _summaryPill(
                    context,
                    label: 'Total In',
                    amount: '₦${fmt.format(state.totalCredit)}',
                    icon: AppIcons.moneyIn,
                    color: AppColors.success,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _summaryPill(
                    context,
                    label: 'Total Out',
                    amount: '₦${fmt.format(state.totalDebit)}',
                    icon: AppIcons.moneyOut,
                    color: AppColors.error,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _summaryPill(
    BuildContext context, {
    required String label,
    required String amount,
    required IconData icon,
    required Color color,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: Colors.white.withValues(alpha: 0.15)),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(5),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.2),
              borderRadius: BorderRadius.circular(6),
            ),
            child: Icon(icon, size: 12, color: color),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.65),
                    fontSize: 9,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                Text(
                  amount,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 12,
                    fontWeight: FontWeight.w800,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ── Search Bar ────────────────────────────────────────────────────────────

  Widget _buildSearchBar(BuildContext context, bool isDark) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
      child: TextField(
        controller: _searchCtrl,
        onChanged: (q) =>
            context.read<TransactionsBloc>().add(TransactionSearchChanged(q)),
        decoration: InputDecoration(
          hintText: 'Search transactions…',
          prefixIcon: const Icon(AppIcons.search, size: 18),
          suffixIcon: _searchCtrl.text.isNotEmpty
              ? IconButton(
                  icon: const Icon(AppIcons.close, size: 16),
                  onPressed: () {
                    _searchCtrl.clear();
                    context.read<TransactionsBloc>().add(
                      const TransactionSearchChanged(''),
                    );
                  },
                )
              : null,
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 14,
            vertical: 12,
          ),
        ),
      ),
    );
  }

  // ── Child Filter Chips ────────────────────────────────────────────────────

  Widget _buildChildFilter(
    BuildContext context,
    TransactionsState state,
    bool isDark,
  ) {
    final children = DummyData.children;

    return SizedBox(
      height: 36,
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        children: [
          _filterChip(
            context,
            isDark,
            label: 'All Children',
            selected: state.selectedChildId == null,
            onTap: () => context.read<TransactionsBloc>().add(
              const TransactionFilterChanged(null),
            ),
          ),
          ...children.map(
            (c) => _filterChip(
              context,
              isDark,
              label: c.name.split(' ').first,
              selected: state.selectedChildId == c.id,
              color: c.subjectColor,
              onTap: () => context.read<TransactionsBloc>().add(
                TransactionFilterChanged(c.id),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ── Type Filter Chips ─────────────────────────────────────────────────────

  Widget _buildTypeFilter(
    BuildContext context,
    TransactionsState state,
    bool isDark,
  ) {
    return SizedBox(
      height: 38,
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 0),
        children: [
          _filterChip(
            context,
            isDark,
            label: 'All',
            selected: state.selectedType == null,
            onTap: () => context.read<TransactionsBloc>().add(
              const TransactionTypeFilterChanged(null),
            ),
          ),
          _filterChip(
            context,
            isDark,
            label: 'Credits',
            selected: state.selectedType == TransactionType.credit,
            color: AppColors.success,
            icon: AppIcons.moneyIn,
            onTap: () => context.read<TransactionsBloc>().add(
              const TransactionTypeFilterChanged(TransactionType.credit),
            ),
          ),
          _filterChip(
            context,
            isDark,
            label: 'Debits',
            selected: state.selectedType == TransactionType.debit,
            color: AppColors.error,
            icon: AppIcons.moneyOut,
            onTap: () => context.read<TransactionsBloc>().add(
              const TransactionTypeFilterChanged(TransactionType.debit),
            ),
          ),
          ...TransactionCategory.values.map((cat) {
            final dummy = DummyData.transactions.firstWhere(
              (t) => t.category == cat,
              orElse: () => DummyData.transactions.first,
            );
            return _filterChip(
              context,
              isDark,
              label: dummy.categoryLabel,
              selected: state.selectedCategory == cat,
              color: dummy.categoryColor,
              onTap: () => context.read<TransactionsBloc>().add(
                TransactionCategoryFilterChanged(
                  state.selectedCategory == cat ? null : cat,
                ),
              ),
            );
          }),
        ],
      ),
    );
  }

  Widget _filterChip(
    BuildContext context,
    bool isDark, {
    required String label,
    required bool selected,
    Color? color,
    IconData? icon,
    required VoidCallback onTap,
  }) {
    final c = color ?? AppColors.primary;

    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        margin: const EdgeInsets.only(right: 6),
        padding: EdgeInsets.symmetric(
          horizontal: 12,
          vertical: icon != null ? 5 : 6,
        ),
        decoration: BoxDecoration(
          gradient: selected
              ? LinearGradient(
                  colors: [c, c.withValues(alpha: 0.75)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                )
              : null,
          color: selected
              ? null
              : (isDark ? AppColors.cardDark2 : AppColors.surfaceLight),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: selected
                ? c.withValues(alpha: 0.6)
                : (isDark ? AppColors.borderDark : AppColors.borderLight),
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (icon != null) ...[
              Icon(
                icon,
                size: 12,
                color: selected
                    ? Colors.white
                    : (isDark ? AppColors.textSecDark : AppColors.textSecLight),
              ),
              const SizedBox(width: 4),
            ],
            Text(
              label,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: selected
                    ? Colors.white
                    : (isDark ? AppColors.textSecDark : AppColors.textSecLight),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ── Transaction Tile ──────────────────────────────────────────────────────

  Widget _buildTransactionTile(
    BuildContext context,
    TransactionModel tx,
    bool isDark,
  ) {
    final fmt = NumberFormat('#,###', 'en_NG');
    final dateFmt = DateFormat('d MMM yyyy');
    final isCredit = tx.type == TransactionType.credit;
    final child = DummyData.children.firstWhere(
      (c) => c.id == tx.childId,
      orElse: () => DummyData.children.first,
    );

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 3, 16, 3),
      child: Container(
        decoration: BoxDecoration(
          color: isDark ? AppColors.cardDark : AppColors.cardLight,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: isDark ? AppColors.borderDark : AppColors.borderLight,
          ),
        ),
        child: Material(
          color: Colors.transparent,
          borderRadius: BorderRadius.circular(14),
          child: InkWell(
            borderRadius: BorderRadius.circular(14),
            onTap: () => _showTransactionDetail(context, tx, isDark),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              child: Row(
                children: [
                  // Category icon
                  Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      color: tx.categoryColor.withValues(
                        alpha: isDark ? 0.2 : 0.12,
                      ),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: tx.categoryColor.withValues(alpha: 0.25),
                      ),
                    ),
                    child: Icon(
                      _categoryIcon(tx.category),
                      size: 20,
                      color: tx.categoryColor,
                    ),
                  ),
                  const SizedBox(width: 12),

                  // Title + meta
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          tx.title,
                          style: Theme.of(
                            context,
                          ).textTheme.titleSmall?.copyWith(fontSize: 13),
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 3),
                        Row(
                          children: [
                            AvatarChip(
                              initials: child.avatarInitials,
                              color: child.subjectColor,
                              size: 16,
                              fontSize: 7,
                            ),
                            const SizedBox(width: 4),
                            Text(
                              child.name.split(' ').first,
                              style: Theme.of(
                                context,
                              ).textTheme.bodySmall?.copyWith(fontSize: 11),
                            ),
                            const SizedBox(width: 8),
                            Text(
                              dateFmt.format(tx.date),
                              style: Theme.of(
                                context,
                              ).textTheme.bodySmall?.copyWith(fontSize: 11),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),

                  // Amount + status
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        '${isCredit ? "+" : "-"}₦${fmt.format(tx.amount)}',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w800,
                          color: isCredit
                              ? AppColors.success
                              : (isDark
                                    ? AppColors.textPrimaryDark
                                    : AppColors.textPrimaryLight),
                        ),
                      ),
                      const SizedBox(height: 4),
                      StatusPill(
                        label: tx.status,
                        color: tx.status == 'Completed'
                            ? AppColors.success
                            : AppColors.warning,
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  IconData _categoryIcon(TransactionCategory cat) {
    switch (cat) {
      case TransactionCategory.tuition:
        return AppIcons.school;
      case TransactionCategory.feeding:
        return AppIcons.gift;
      case TransactionCategory.transport:
        return AppIcons.mapPin;
      case TransactionCategory.uniform:
        return AppIcons.badge;
      case TransactionCategory.books:
        return AppIcons.book;
      case TransactionCategory.exam:
        return AppIcons.certificate;
      case TransactionCategory.activity:
        return AppIcons.star;
      case TransactionCategory.other:
        return AppIcons.wallet;
    }
  }

  // ── Empty State ───────────────────────────────────────────────────────────

  Widget _buildEmpty(BuildContext context, bool isDark) {
    return Padding(
      padding: const EdgeInsets.all(48),
      child: Column(
        children: [
          Container(
            width: 72,
            height: 72,
            decoration: BoxDecoration(
              color: isDark
                  ? AppColors.primaryContainer
                  : AppColors.primaryContainerLight,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Icon(AppIcons.receipt, size: 32, color: AppColors.primary),
          ),
          const SizedBox(height: 16),
          Text(
            'No transactions found',
            style: Theme.of(context).textTheme.titleSmall,
          ),
          const SizedBox(height: 6),
          Text(
            'Try adjusting your filters or search query.',
            style: Theme.of(context).textTheme.bodySmall,
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  // ── Transaction Detail Sheet ──────────────────────────────────────────────

  void _showTransactionDetail(
    BuildContext context,
    TransactionModel tx,
    bool isDark,
  ) {
    final fmt = NumberFormat('#,###', 'en_NG');
    final dateFmt = DateFormat('EEEE, d MMMM yyyy');
    final isCredit = tx.type == TransactionType.credit;
    final child = DummyData.children.firstWhere(
      (c) => c.id == tx.childId,
      orElse: () => DummyData.children.first,
    );

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (sheetCtx) => Container(
        padding: EdgeInsets.fromLTRB(
          20,
          16,
          20,
          MediaQuery.of(context).viewInsets.bottom + 32,
        ),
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

            // Amount hero
            Container(
              width: 64,
              height: 64,
              decoration: BoxDecoration(
                color: tx.categoryColor.withValues(alpha: isDark ? 0.2 : 0.12),
                borderRadius: BorderRadius.circular(18),
                border: Border.all(
                  color: tx.categoryColor.withValues(alpha: 0.3),
                ),
              ),
              child: Icon(
                _categoryIcon(tx.category),
                size: 28,
                color: tx.categoryColor,
              ),
            ),
            const SizedBox(height: 12),
            Text(
              '${isCredit ? "+" : "-"}₦${fmt.format(tx.amount)}',
              style: TextStyle(
                fontSize: 28,
                fontWeight: FontWeight.w900,
                color: isCredit ? AppColors.success : null,
              ),
            ),
            const SizedBox(height: 4),
            Text(tx.title, style: Theme.of(context).textTheme.titleSmall),
            const SizedBox(height: 4),
            StatusPill(
              label: tx.status,
              color: tx.status == 'Completed'
                  ? AppColors.success
                  : AppColors.warning,
            ),

            const SizedBox(height: 20),
            const Divider(height: 1),
            const SizedBox(height: 12),

            // Detail rows
            _detailRow(
              context,
              isDark,
              label: 'Date',
              value: dateFmt.format(tx.date),
            ),
            _detailRow(
              context,
              isDark,
              label: 'Category',
              value: tx.categoryLabel,
            ),
            _detailRow(
              context,
              isDark,
              label: 'Description',
              value: tx.description,
            ),
            _detailRow(
              context,
              isDark,
              label: 'Child',
              value: '${child.name} · ${child.grade}',
            ),
            if (tx.reference != null)
              _detailRow(
                context,
                isDark,
                label: 'Reference',
                value: tx.reference!,
              ),

            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                icon: const Icon(AppIcons.download, size: 16),
                label: const Text('Download Receipt'),
                onPressed: () => Navigator.pop(sheetCtx),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _detailRow(
    BuildContext context,
    bool isDark, {
    required String label,
    required String value,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 100,
            child: Text(label, style: Theme.of(context).textTheme.labelSmall),
          ),
          Expanded(
            child: Text(
              value,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: isDark
                    ? AppColors.textPrimaryDark
                    : AppColors.textPrimaryLight,
                fontWeight: FontWeight.w500,
                fontSize: 13,
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _showFilterSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => BlocProvider.value(
        value: context.read<TransactionsBloc>(),
        child: _FilterSheet(),
      ),
    );
  }
}

class _FilterSheet extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return BlocBuilder<TransactionsBloc, TransactionsState>(
      builder: (context, state) {
        return Container(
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
                    color: isDark
                        ? AppColors.borderDark
                        : AppColors.borderLight,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Text(
                    'Filters',
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  const Spacer(),
                  TextButton(
                    onPressed: () {
                      context.read<TransactionsBloc>().add(
                        const TransactionFilterChanged(null),
                      );
                      context.read<TransactionsBloc>().add(
                        const TransactionCategoryFilterChanged(null),
                      );
                      context.read<TransactionsBloc>().add(
                        const TransactionTypeFilterChanged(null),
                      );
                      context.pop();
                    },
                    child: const Text('Clear All'),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Text('By Child', style: Theme.of(context).textTheme.labelMedium),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                children: [
                  _chip(
                    context,
                    isDark,
                    label: 'All',
                    selected: state.selectedChildId == null,
                    onTap: () => context.read<TransactionsBloc>().add(
                      const TransactionFilterChanged(null),
                    ),
                  ),
                  ...DummyData.children.map(
                    (c) => _chip(
                      context,
                      isDark,
                      label: c.name.split(' ').first,
                      selected: state.selectedChildId == c.id,
                      color: c.subjectColor,
                      onTap: () => context.read<TransactionsBloc>().add(
                        TransactionFilterChanged(c.id),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Text('By Type', style: Theme.of(context).textTheme.labelMedium),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                children: [
                  _chip(
                    context,
                    isDark,
                    label: 'All',
                    selected: state.selectedType == null,
                    onTap: () => context.read<TransactionsBloc>().add(
                      const TransactionTypeFilterChanged(null),
                    ),
                  ),
                  _chip(
                    context,
                    isDark,
                    label: 'Credits',
                    selected: state.selectedType == TransactionType.credit,
                    color: AppColors.success,
                    onTap: () => context.read<TransactionsBloc>().add(
                      const TransactionTypeFilterChanged(
                        TransactionType.credit,
                      ),
                    ),
                  ),
                  _chip(
                    context,
                    isDark,
                    label: 'Debits',
                    selected: state.selectedType == TransactionType.debit,
                    color: AppColors.error,
                    onTap: () => context.read<TransactionsBloc>().add(
                      const TransactionTypeFilterChanged(TransactionType.debit),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: () => context.pop(),
                  child: const Text('Apply Filters'),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _chip(
    BuildContext context,
    bool isDark, {
    required String label,
    required bool selected,
    Color? color,
    required VoidCallback onTap,
  }) {
    final c = color ?? AppColors.primary;
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
        decoration: BoxDecoration(
          color: selected
              ? c.withValues(alpha: 0.15)
              : (isDark ? AppColors.cardDark2 : AppColors.surfaceLight),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: selected
                ? c
                : (isDark ? AppColors.borderDark : AppColors.borderLight),
            width: selected ? 1.5 : 1,
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: selected
                ? c
                : (isDark ? AppColors.textSecDark : AppColors.textSecLight),
          ),
        ),
      ),
    );
  }
}
