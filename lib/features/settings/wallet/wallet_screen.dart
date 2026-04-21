import 'package:child/core/theme/app_theme.dart';
import 'package:child/core/utils/app_icons.dart';
import 'package:child/core/widgets/gradient_card.dart';
import 'package:child/features/settings/bloc/data.dart';
import 'package:child/features/settings/wallet/wallet_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';

class WalletScreen extends StatelessWidget {
  const WalletScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => WalletBloc(),
      child: const _WalletView(),
    );
  }
}

class _WalletView extends StatelessWidget {
  const _WalletView();

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return BlocListener<WalletBloc, WalletState>(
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
          ctx.read<WalletBloc>().add(const WalletErrorCleared());
        }
      },
      child: Scaffold(
        backgroundColor: isDark ? AppColors.bgDark : AppColors.bgLight,
        body: BlocBuilder<WalletBloc, WalletState>(
          builder: (context, state) {
            return CustomScrollView(
              slivers: [
                _buildAppBar(context, state, isDark),
                SliverToBoxAdapter(
                  child: Column(
                    children: [
                      _buildBalanceCard(context, state, isDark),
                      _buildTabBar(context, state, isDark),
                      _buildTabContent(context, state, isDark),
                      const SizedBox(height: 40),
                    ],
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  // ── App Bar ────────────────────────────────────────────────────────────────

  Widget _buildAppBar(BuildContext context, WalletState state, bool isDark) {
    return SliverAppBar(
      pinned: true,
      backgroundColor: isDark ? AppColors.bgDark : AppColors.bgLight,
      title: const Text('Wallet'),
      leading: context.canPop()
          ? BackButton(onPressed: () => context.pop())
          : null,
      actions: [
        IconButton(
          icon: const Icon(AppIcons.more),
          onPressed: () => _showWalletMenu(context, isDark),
        ),
      ],
    );
  }

  // ── Balance Card ───────────────────────────────────────────────────────────

  Widget _buildBalanceCard(
    BuildContext context,
    WalletState state,
    bool isDark,
  ) {
    final fmt = NumberFormat('#,###.##', 'en_NG');

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
      child: GradientCard(
        padding: const EdgeInsets.all(22),
        gradient: const LinearGradient(
          colors: [Color(0xFF1E0850), Color(0xFF5B21B6), Color(0xFF8B5CF6)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          stops: [0.0, 0.45, 1.0],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(AppIcons.wallet, color: Colors.white, size: 18),
                const SizedBox(width: 8),
                Text(
                  'Child Wallet',
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.75),
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const Spacer(),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.success.withValues(alpha: 0.25),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(
                      color: AppColors.success.withValues(alpha: 0.4),
                    ),
                  ),
                  child: const Text(
                    'Active',
                    style: TextStyle(
                      color: AppColors.success,
                      fontSize: 10,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            Text(
              '₦${fmt.format(state.balance)}',
              style: const TextStyle(
                color: Colors.white,
                fontSize: 34,
                fontWeight: FontWeight.w900,
                letterSpacing: -1.5,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              'Available balance',
              style: TextStyle(
                color: Colors.white.withValues(alpha: 0.55),
                fontSize: 12,
              ),
            ),
            if (state.pendingAmount > 0) ...[
              const SizedBox(height: 6),
              Text(
                '₦${fmt.format(state.pendingAmount)} pending',
                style: TextStyle(
                  color: AppColors.warning.withValues(alpha: 0.9),
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  // ── Tab Bar ────────────────────────────────────────────────────────────────

  Widget _buildTabBar(BuildContext context, WalletState state, bool isDark) {
    final tabs = [
      (WalletTab.overview, 'Overview'),
      (WalletTab.topUp, 'Top Up'),
      (WalletTab.withdraw, 'Withdraw'),
      (WalletTab.history, 'History'),
    ];

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Container(
        padding: const EdgeInsets.all(4),
        decoration: BoxDecoration(
          color: isDark ? AppColors.cardDark2 : AppColors.surfaceLight,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          children: tabs
              .map(
                (t) => Expanded(
                  child: GestureDetector(
                    onTap: () =>
                        context.read<WalletBloc>().add(WalletTabChanged(t.$1)),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      padding: const EdgeInsets.symmetric(vertical: 8),
                      decoration: BoxDecoration(
                        color: state.tab == t.$1
                            ? AppColors.primary
                            : Colors.transparent,
                        borderRadius: BorderRadius.circular(9),
                      ),
                      child: Text(
                        t.$2,
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: state.tab == t.$1
                              ? Colors.white
                              : (isDark
                                    ? AppColors.textSecDark
                                    : AppColors.textSecLight),
                        ),
                      ),
                    ),
                  ),
                ),
              )
              .toList(),
        ),
      ),
    );
  }

  // ── Tab Content ────────────────────────────────────────────────────────────

  Widget _buildTabContent(
    BuildContext context,
    WalletState state,
    bool isDark,
  ) {
    switch (state.tab) {
      case WalletTab.overview:
        return _buildOverview(context, state, isDark);
      case WalletTab.topUp:
        return _buildTopUp(context, state, isDark);
      case WalletTab.withdraw:
        return _buildWithdraw(context, state, isDark);
      case WalletTab.history:
        return _buildHistory(context, state, isDark);
    }
  }

  // ── Overview Tab ───────────────────────────────────────────────────────────

  Widget _buildOverview(BuildContext context, WalletState state, bool isDark) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SectionHeader(title: 'Linked Cards'),
        SectionCard(
          children: [
            ...state.linkedCards.asMap().entries.map(
              (entry) => SettingsTile(
                icon: AppIcons.card,
                title: '${entry.value.brand} •••• ${entry.value.last4}',
                subtitle: 'Expires ${entry.value.expiry}',
                iconColor: entry.value.brand == 'Visa'
                    ? AppColors.sky
                    : AppColors.amber,
                iconBg: isDark
                    ? (entry.value.brand == 'Visa'
                              ? AppColors.sky
                              : AppColors.amber)
                          .withValues(alpha: 0.15)
                    : (entry.value.brand == 'Visa'
                              ? AppColors.sky
                              : AppColors.amber)
                          .withValues(alpha: 0.1),
                trailing: entry.key == 0
                    ? const StatusPill(
                        label: 'Default',
                        color: AppColors.success,
                      )
                    : null,
                showDivider: entry.key < state.linkedCards.length - 1,
                onTap: () => _showCardOptions(
                  context,
                  state.linkedCards[entry.key],
                  isDark,
                ),
              ),
            ),
            SettingsTile(
              icon: AppIcons.add,
              title: 'Add New Card',
              subtitle: 'Link a debit or credit card',
              iconColor: AppColors.primary,
              trailing: const SizedBox.shrink(),
              showDivider: false,
              onTap: () => _showAddCardSheet(context, isDark),
            ),
          ],
        ),
        const SectionHeader(title: 'Linked Banks', topPadding: 16),
        SectionCard(
          children: [
            ...state.linkedBanks.asMap().entries.map(
              (entry) => SettingsTile(
                icon: AppIcons.bank,
                title: entry.value.name,
                subtitle: '•••• •••• ${entry.value.accountNo.substring(6)}',
                iconColor: AppColors.emerald,
                iconBg: isDark
                    ? AppColors.emerald.withValues(alpha: 0.15)
                    : AppColors.emerald.withValues(alpha: 0.1),
                showDivider: entry.key < state.linkedBanks.length - 1,
                onTap: () => _showBankOptions(
                  context,
                  state.linkedBanks[entry.key],
                  isDark,
                ),
              ),
            ),
            SettingsTile(
              icon: AppIcons.add,
              title: 'Add Bank Account',
              subtitle: 'Link for withdrawals',
              iconColor: AppColors.primary,
              trailing: const SizedBox.shrink(),
              showDivider: false,
              onTap: () => _showAddBankSheet(context, isDark),
            ),
          ],
        ),
        const SectionHeader(title: 'Quick Settings', topPadding: 16),
        SectionCard(
          children: [
            SettingsTile(
              icon: AppIcons.notification,
              title: 'Transaction Alerts',
              subtitle: 'Get notified for every debit/credit',
              trailing: Switch(
                value: true,
                onChanged: (v) => ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(
                      'Transaction alerts ${v ? "enabled" : "disabled"}',
                    ),
                  ),
                ),
              ),
              onTap: () => ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Transaction alert settings updated'),
                ),
              ),
            ),
            //TOBORE ADDED FIRST TWO
            SettingsTile(
              icon: AppIcons.notification,
              title: 'Transaction Alerts',
              subtitle: 'No limit currently set',
              onTap: () => _showSpendingLimitSheet(context, isDark),
              showDivider: false,
            ),
          ],
        ),
      ],
    );
  }

  // ── Top Up Tab ─────────────────────────────────────────────────────────────

  Widget _buildTopUp(BuildContext context, WalletState state, bool isDark) {
    final presets = [1000.0, 5000.0, 10000.0, 20000.0, 50000.0, 100000.0];
    final fmt = NumberFormat('#,###', 'en_NG');
    final controller = TextEditingController(
      text: state.topUpAmount > 0 ? state.topUpAmount.toStringAsFixed(0) : '',
    );

    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 8),
          Text('Enter Amount', style: Theme.of(context).textTheme.titleSmall),
          const SizedBox(height: 10),
          TextField(
            controller: controller,
            keyboardType: TextInputType.number,
            inputFormatters: [FilteringTextInputFormatter.digitsOnly],
            onChanged: (v) => context.read<WalletBloc>().add(
              TopUpAmountChanged(double.tryParse(v) ?? 0.0),
            ),
            decoration: const InputDecoration(
              prefixText: '₦ ',
              hintText: '0',
              labelText: 'Amount',
            ),
            style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: presets
                .map(
                  (p) => GestureDetector(
                    onTap: () {
                      context.read<WalletBloc>().add(TopUpAmountChanged(p));
                      controller.text = p.toStringAsFixed(0);
                    },
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 8,
                      ),
                      decoration: BoxDecoration(
                        color: state.topUpAmount == p
                            ? AppColors.primary
                            : (isDark
                                  ? AppColors.cardDark2
                                  : AppColors.surfaceLight),
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(
                          color: state.topUpAmount == p
                              ? AppColors.primary
                              : (isDark
                                    ? AppColors.borderDark
                                    : AppColors.borderLight),
                        ),
                      ),
                      child: Text(
                        '₦${fmt.format(p)}',
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: state.topUpAmount == p
                              ? Colors.white
                              : (isDark
                                    ? AppColors.textSecDark
                                    : AppColors.textSecLight),
                        ),
                      ),
                    ),
                  ),
                )
                .toList(),
          ),
          const SizedBox(height: 20),
          Text('Pay With', style: Theme.of(context).textTheme.titleSmall),
          const SizedBox(height: 10),
          ...PaymentMethod.values.map(
            (m) => _buildMethodTile(context, state, isDark, m),
          ),
          const SizedBox(height: 20),
          SizedBox(
            width: double.infinity,
            child: FilledButton(
              onPressed: state.isProcessing
                  ? null
                  : () {
                      HapticFeedback.mediumImpact();
                      context.read<WalletBloc>().add(const TopUpInitiated());
                    },
              child: state.isProcessing
                  ? const SizedBox(
                      height: 18,
                      width: 18,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.white,
                      ),
                    )
                  : Text(
                      state.topUpAmount > 0
                          ? 'Pay ₦${fmt.format(state.topUpAmount)}'
                          : 'Enter an amount',
                    ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMethodTile(
    BuildContext context,
    WalletState state,
    bool isDark,
    PaymentMethod method,
  ) {
    final isSelected = state.selectedMethod == method;
    final (label, sub, icon, color) = switch (method) {
      PaymentMethod.card => (
        'Debit / Credit Card',
        '${state.linkedCards.length} card${state.linkedCards.length == 1 ? "" : "s"} linked',
        AppIcons.card,
        AppColors.sky,
      ),
      PaymentMethod.bank => (
        'Bank Transfer',
        'Direct bank transfer',
        AppIcons.bank,
        AppColors.emerald,
      ),
      PaymentMethod.ussd => (
        'USSD',
        'Dial *737# or *822#',
        AppIcons.phone,
        AppColors.amber,
      ),
    };

    return GestureDetector(
      onTap: () =>
          context.read<WalletBloc>().add(PaymentMethodSelected(method)),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        margin: const EdgeInsets.only(bottom: 8),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        decoration: BoxDecoration(
          color: isSelected
              ? AppColors.primary.withValues(alpha: 0.08)
              : (isDark ? AppColors.cardDark : AppColors.cardLight),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isSelected
                ? AppColors.primary
                : (isDark ? AppColors.borderDark : AppColors.borderLight),
            width: isSelected ? 1.5 : 1,
          ),
        ),
        child: Row(
          children: [
            Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: color.withValues(alpha: isDark ? 0.18 : 0.1),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(icon, size: 18, color: color),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    label,
                    style: Theme.of(
                      context,
                    ).textTheme.titleSmall?.copyWith(fontSize: 13),
                  ),
                  Text(sub, style: Theme.of(context).textTheme.bodySmall),
                ],
              ),
            ),
            AnimatedContainer(
              duration: const Duration(milliseconds: 180),
              width: 20,
              height: 20,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: isSelected
                      ? AppColors.primary
                      : (isDark ? AppColors.borderDark : AppColors.borderLight),
                  width: isSelected ? 5 : 1.5,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ── Withdraw Tab ───────────────────────────────────────────────────────────

  Widget _buildWithdraw(BuildContext context, WalletState state, bool isDark) {
    final fmt = NumberFormat('#,###', 'en_NG');
    final controller = TextEditingController();

    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: AppColors.warning.withValues(alpha: 0.08),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: AppColors.warning.withValues(alpha: 0.3),
              ),
            ),
            child: Row(
              children: [
                const Icon(AppIcons.info, color: AppColors.warning, size: 18),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    'Withdrawals are processed within 1–3 business days.',
                    style: Theme.of(
                      context,
                    ).textTheme.bodySmall?.copyWith(color: AppColors.warning),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Text(
            'Available: ₦${fmt.format(state.balance)}',
            style: Theme.of(context).textTheme.titleSmall,
          ),
          const SizedBox(height: 10),
          TextField(
            controller: controller,
            keyboardType: TextInputType.number,
            inputFormatters: [FilteringTextInputFormatter.digitsOnly],
            decoration: const InputDecoration(
              prefixText: '₦ ',
              hintText: '0',
              labelText: 'Amount to withdraw',
            ),
            style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 16),
          Text('Withdraw To', style: Theme.of(context).textTheme.titleSmall),
          const SizedBox(height: 10),
          ...state.linkedBanks.map(
            (bank) => Container(
              margin: const EdgeInsets.only(bottom: 8),
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              decoration: BoxDecoration(
                color: AppColors.emerald.withValues(alpha: 0.06),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: AppColors.emerald.withValues(alpha: 0.3),
                ),
              ),
              child: Row(
                children: [
                  Container(
                    width: 36,
                    height: 36,
                    decoration: BoxDecoration(
                      color: AppColors.emerald.withValues(alpha: 0.15),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Icon(
                      AppIcons.bank,
                      size: 18,
                      color: AppColors.emerald,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        bank.name,
                        style: Theme.of(
                          context,
                        ).textTheme.titleSmall?.copyWith(fontSize: 13),
                      ),
                      Text(
                        bank.accountNo,
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    ],
                  ),
                  const Spacer(),
                  const StatusPill(label: 'Default', color: AppColors.success),
                ],
              ),
            ),
          ),
          const SizedBox(height: 20),
          SizedBox(
            width: double.infinity,
            child: FilledButton(
              onPressed: state.isProcessing
                  ? null
                  : () {
                      final amount = double.tryParse(controller.text) ?? 0.0;
                      context.read<WalletBloc>().add(WithdrawInitiated(amount));
                    },
              child: state.isProcessing
                  ? const SizedBox(
                      height: 18,
                      width: 18,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.white,
                      ),
                    )
                  : const Text('Request Withdrawal'),
            ),
          ),
        ],
      ),
    );
  }

  // ── History Tab ────────────────────────────────────────────────────────────

  Widget _buildHistory(BuildContext context, WalletState state, bool isDark) {
    final fmt = NumberFormat('#,###', 'en_NG');
    final dateFmt = DateFormat('d MMM · HH:mm');

    return Column(
      children: [
        const SizedBox(height: 8),
        ...state.transactions.map(
          (tx) => Padding(
            padding: const EdgeInsets.fromLTRB(16, 3, 16, 3),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
              decoration: BoxDecoration(
                color: isDark ? AppColors.cardDark : AppColors.cardLight,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: isDark ? AppColors.borderDark : AppColors.borderLight,
                ),
              ),
              child: Row(
                children: [
                  Container(
                    width: 36,
                    height: 36,
                    decoration: BoxDecoration(
                      color: tx.categoryColor.withValues(
                        alpha: isDark ? 0.18 : 0.1,
                      ),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Icon(
                      tx.type == TransactionType.credit
                          ? AppIcons.moneyIn
                          : AppIcons.moneyOut,
                      size: 16,
                      color: tx.type == TransactionType.credit
                          ? AppColors.success
                          : tx.categoryColor,
                    ),
                  ),
                  const SizedBox(width: 11),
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
                        Text(
                          dateFmt.format(tx.date),
                          style: Theme.of(
                            context,
                          ).textTheme.bodySmall?.copyWith(fontSize: 11),
                        ),
                      ],
                    ),
                  ),
                  Text(
                    '${tx.type == TransactionType.credit ? "+" : "-"}₦${fmt.format(tx.amount)}',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: tx.type == TransactionType.credit
                          ? AppColors.success
                          : (isDark
                                ? AppColors.textPrimaryDark
                                : AppColors.textPrimaryLight),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        const SizedBox(height: 16),
      ],
    );
  }

  // ── Helper Sheets ─────────────────────────────────────────────────────────

  void _showCardOptions(BuildContext context, SavedCard card, bool isDark) {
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
          children: [
            _sheetHandle(isDark),
            const SizedBox(height: 16),
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: AppColors.sky.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(AppIcons.card, color: AppColors.sky, size: 22),
                ),
                const SizedBox(width: 12),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${card.brand} •••• ${card.last4}',
                      style: Theme.of(context).textTheme.titleSmall,
                    ),
                    Text(
                      'Expires ${card.expiry}',
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 16),
            const Divider(height: 1),
            const SizedBox(height: 8),
            _sheetOption(
              context,
              isDark,
              icon: AppIcons.star,
              label: 'Set as Default',
              onTap: () {
                sheetCtx.pop();
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Default card updated'),
                    backgroundColor: AppColors.success,
                  ),
                );
              },
            ),
            _sheetOption(
              context,
              isDark,
              icon: AppIcons.trash,
              label: 'Remove Card',
              color: AppColors.error,
              onTap: () {
                sheetCtx.pop();
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Card removed'),
                    backgroundColor: AppColors.error,
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  void _showBankOptions(BuildContext context, LinkedBank bank, bool isDark) {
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
          children: [
            _sheetHandle(isDark),
            const SizedBox(height: 16),
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: AppColors.emerald.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(
                    AppIcons.bank,
                    color: AppColors.emerald,
                    size: 22,
                  ),
                ),
                const SizedBox(width: 12),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      bank.name,
                      style: Theme.of(context).textTheme.titleSmall,
                    ),
                    Text(
                      bank.accountNo,
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 16),
            const Divider(height: 1),
            const SizedBox(height: 8),
            _sheetOption(
              context,
              isDark,
              icon: AppIcons.trash,
              label: 'Remove Bank Account',
              color: AppColors.error,
              onTap: () {
                sheetCtx.pop();
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Bank account removed'),
                    backgroundColor: AppColors.error,
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  void _showAddCardSheet(BuildContext context, bool isDark) {
    final numberCtrl = TextEditingController();
    final expiryCtrl = TextEditingController();
    final cvvCtrl = TextEditingController();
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
            Center(child: _sheetHandle(isDark)),
            const SizedBox(height: 16),
            Text('Add Card', style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 14),
            TextField(
              controller: numberCtrl,
              keyboardType: TextInputType.number,
              decoration: InputDecoration(
                labelText: 'Card Number',
                hintText: '0000 0000 0000 0000',
                prefixIcon: Icon(AppIcons.card, size: 18),
              ),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: expiryCtrl,
                    decoration: const InputDecoration(
                      labelText: 'Expiry',
                      hintText: 'MM/YY',
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: TextField(
                    controller: cvvCtrl,
                    obscureText: true,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                      labelText: 'CVV',
                      hintText: '•••',
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            SizedBox(
              width: double.infinity,
              child: FilledButton(
                onPressed: () {
                  sheetCtx.pop();
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Card added successfully'),
                      backgroundColor: AppColors.success,
                    ),
                  );
                },
                child: const Text('Add Card'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showAddBankSheet(BuildContext context, bool isDark) {
    final accountCtrl = TextEditingController();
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
            Center(child: _sheetHandle(isDark)),
            const SizedBox(height: 16),
            Text(
              'Add Bank Account',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 14),
            TextField(
              controller: accountCtrl,
              keyboardType: TextInputType.number,
              decoration: InputDecoration(
                labelText: 'Account Number',
                hintText: '0000000000',
                prefixIcon: Icon(AppIcons.bank, size: 18),
              ),
            ),
            const SizedBox(height: 20),
            SizedBox(
              width: double.infinity,
              child: FilledButton(
                onPressed: () {
                  sheetCtx.pop();
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Bank account linked'),
                      backgroundColor: AppColors.success,
                    ),
                  );
                },
                child: const Text('Link Account'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showSpendingLimitSheet(BuildContext context, bool isDark) {
    final limitCtrl = TextEditingController();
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
            Center(child: _sheetHandle(isDark)),
            const SizedBox(height: 16),
            Text(
              'Daily Spending Limit',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 6),
            Text(
              'Set a maximum daily spend from your Child wallet. You\'ll be notified when the limit is reached.',
              style: Theme.of(context).textTheme.bodySmall,
            ),
            const SizedBox(height: 14),
            TextField(
              controller: limitCtrl,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                prefixText: '₦ ',
                hintText: '0',
                labelText: 'Daily limit amount',
              ),
              style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 20),
            SizedBox(
              width: double.infinity,
              child: FilledButton(
                onPressed: () {
                  sheetCtx.pop();
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Spending limit set'),
                      backgroundColor: AppColors.success,
                    ),
                  );
                },
                child: const Text('Set Limit'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _sheetHandle(bool isDark) => Container(
    width: 36,
    height: 4,
    decoration: BoxDecoration(
      color: isDark ? AppColors.borderDark : AppColors.borderLight,
      borderRadius: BorderRadius.circular(2),
    ),
  );

  Widget _sheetOption(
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

  void _showWalletMenu(BuildContext context, bool isDark) {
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
          children: [
            _sheetHandle(isDark),
            const SizedBox(height: 16),
            _sheetOption(
              context,
              isDark,
              icon: AppIcons.download,
              label: 'Export Statement',
              onTap: () {
                sheetCtx.pop();
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Statement will be emailed to you'),
                    backgroundColor: AppColors.success,
                  ),
                );
              },
            ),
            _sheetOption(
              context,
              isDark,
              icon: AppIcons.refresh,
              label: 'Refresh Balance',
              onTap: () {
                sheetCtx.pop();
                context.read<WalletBloc>().add(const WalletLoaded());
              },
            ),
            _sheetOption(
              context,
              isDark,
              icon: AppIcons.help,
              label: 'Wallet Help',
              onTap: () {
                sheetCtx.pop();
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Opening help centre…')),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}
