import 'package:badges/badges.dart' as badges;
import 'package:child/core/utils/app_icons.dart';
import 'package:child/core/theme/app_theme.dart';
import 'package:child/features/payment/fee_item_bloc.dart';
import 'package:child/features/payment/payment_bloc.dart';
import 'package:child/features/payment/payment_models.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:url_launcher/url_launcher.dart';

class PaymentProcessingScreen extends StatefulWidget {
  final PaymentChannel channel;
  final List<SavedCard> savedCards;
  final void Function(TransactionVerification? v, String reference) onSuccess;
  final VoidCallback onBack;

  const PaymentProcessingScreen({
    super.key,
    required this.channel,
    required this.savedCards,
    required this.onSuccess,
    required this.onBack,
  });

  @override
  State<PaymentProcessingScreen> createState() =>
      _PaymentProcessingScreenState();
}

class _PaymentProcessingScreenState extends State<PaymentProcessingScreen>
    with TickerProviderStateMixin {
  // Form state
  final _cardNumCtrl = TextEditingController();
  final _cardCvvCtrl = TextEditingController();
  final _cardExpCtrl = TextEditingController();
  final _bankAccCtrl = TextEditingController();
  final _phoneCtrl = TextEditingController();
  final _challengeCtrl = TextEditingController();

  bool _obscureCvv = true;
  bool _bankDropdown = false;
  BaseBank? _selectedBank;
  UssdDetails? _selectedUssd;
  String? _selectedMoMoCode, _selectedMoMoName;
  String? _selectedQrProvider;
  SavedCard? _selectedSavedCard;
  CardDetails? _pendingCard;

  bool _headerExpanded = true;
  final ScrollController _scroll = ScrollController();

  late AnimationController _entranceCtrl;
  late Animation<double> _entranceFade;

  @override
  void initState() {
    super.initState();
    _entranceCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 450),
    );
    _entranceFade = CurvedAnimation(
      parent: _entranceCtrl,
      curve: Curves.easeOut,
    );
    _entranceCtrl.forward();

    _scroll.addListener(() {
      final shouldExpand = _scroll.offset < 50;
      if (shouldExpand != _headerExpanded) {
        setState(() => _headerExpanded = shouldExpand);
      }
    });

    // Load banks from Paystack API dynamically
    // if (widget.channel == PaymentChannel.bank || widget.channel == PaymentChannel.ussd) {
    //   context.read<PaymentBloc>().add(const PaymentBanksRequested());
    // }
  }

  @override
  void dispose() {
    _cardNumCtrl.dispose();
    _cardCvvCtrl.dispose();
    _cardExpCtrl.dispose();
    _bankAccCtrl.dispose();
    _phoneCtrl.dispose();
    _challengeCtrl.dispose();
    _entranceCtrl.dispose();
    _scroll.dispose();
    super.dispose();
  }

  bool get _canSubmit {
    switch (widget.channel) {
      case PaymentChannel.card:
        return _selectedSavedCard != null || _pendingCard != null;
      case PaymentChannel.bank:
        return _selectedBank != null && _bankAccCtrl.text.length == 10;
      case PaymentChannel.ussd:
        return _selectedUssd != null;
      case PaymentChannel.mobileMoney:
        return _selectedMoMoCode != null && _phoneCtrl.text.length >= 9;
      case PaymentChannel.qr:
        return _selectedQrProvider != null;
      default:
        return true;
    }
  }

  void _submit(BuildContext ctx) {
    final bloc = ctx.read<PaymentBloc>();
    final item = ctx.read<FeeItemBloc>().state;
    final ch = widget.channel;
    if (_selectedSavedCard != null) {
      bloc.add(
        PaymentInitiated(
          amount: item.totalWithOperations,
          channel: ch,
          savedCard: _selectedSavedCard,
        ),
      );
      return;
    }
    bloc.add(
      PaymentInitiated(
        amount: item.totalWithOperations,
        channel: ch,
        card: ch == PaymentChannel.card ? _pendingCard : null,
        bank: ch == PaymentChannel.bank && _selectedBank != null
            ? BankDetails(
                code: _selectedBank!.code,
                accountNumber: _bankAccCtrl.text,
                bankName: _selectedBank!.name,
              )
            : null,
        ussd: ch == PaymentChannel.ussd ? _selectedUssd : null,
        mobileMoney:
            ch == PaymentChannel.mobileMoney && _selectedMoMoCode != null
            ? MobileMoneyDetails(
                phone: _phoneCtrl.text,
                provider: _selectedMoMoCode!,
                providerName: _selectedMoMoName ?? '',
              )
            : null,
        qr: ch == PaymentChannel.qr && _selectedQrProvider != null
            ? QrDetails(provider: _selectedQrProvider!)
            : null,
        bankTransfer: ch == PaymentChannel.bankTransfer
            ? BankTransferDetails()
            : null,
        eft: ch == PaymentChannel.eft ? const EftDetails() : null,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final color = widget.channel.color;

    return BlocConsumer<PaymentBloc, PaymentState>(
      listener: (ctx, state) {
        if (state is PaymentSuccess) {
          widget.onSuccess(state.verification, state.reference);
        }
      },
      builder: (ctx, state) {
        return Scaffold(
          backgroundColor: isDark ? AppColors.darkBg : const Color(0xFFF0EDFF),
          body: FadeTransition(
            opacity: _entranceFade,
            child: Column(
              children: [
                // ── Pinned header ──────────────────────────────────────────
                _ProcessingHeader(
                  channel: widget.channel,
                  isDark: isDark,
                  expanded: _headerExpanded,
                  canGoBack: state is! PaymentLoading,
                  onBack: widget.onBack,
                ),
                // ── Scrollable body ────────────────────────────────────────
                Expanded(
                  child: SingleChildScrollView(
                    controller: _scroll,
                    padding: const EdgeInsets.all(8),
                    child: _buildBody(ctx, state, isDark, color),
                  ),
                ),
                // ── Pinned bottom bar ──────────────────────────────────────
                _buildBottomBar(ctx, state, isDark, color),
              ],
            ),
          ),
        );
      },
    );
  }

  // ── Body switcher ──────────────────────────────────────────────────────────
  Widget _buildBody(
    BuildContext ctx,
    PaymentState state,
    bool isDark,
    Color color,
  ) {
    if (state is PaymentLoading) {
      return _LoadingCard(
        message: state.message ?? 'Processing...',
        color: color,
        isDark: isDark,
      );
    }
    _challengeCtrl.clear();
    if (state is PaymentRequiresPin) {
      return _ChallengeCard(
        title: 'Enter Card PIN',
        subtitle: state.message,
        icon: AppIcons.lockFilled,
        color: AppColors.primary,
        isDark: isDark,
        ctrl: _challengeCtrl,
        isObscure: true,
        maxLen: 6,
        keyboard: TextInputType.number,
        formatters: [FilteringTextInputFormatter.digitsOnly],
      );
    }
    if (state is PaymentRequiresOtp) {
      return _ChallengeCard(
        title: 'OTP Verification',
        subtitle: state.message,
        icon: AppIcons.sms,
        color: AppColors.info,
        isDark: isDark,
        ctrl: _challengeCtrl,
        isObscure: false,
        maxLen: 7,
        keyboard: TextInputType.number,
        formatters: [FilteringTextInputFormatter.digitsOnly],
      );
    }
    if (state is PaymentRequiresBirthday) {
      return _ChallengeCard(
        title: 'Date of Birth',
        subtitle: state.message,
        icon: AppIcons.cake,
        color: AppColors.amber,
        isDark: isDark,
        ctrl: _challengeCtrl,
        isObscure: false,
        maxLen: 10,
        keyboard: TextInputType.datetime,
        hintText: 'YYYY-MM-DD',
        formatters: [],
      );
    }
    if (state is PaymentRequiresPhone) {
      return _ChallengeCard(
        title: 'Phone Number',
        subtitle: state.message,
        icon: AppIcons.phoneFilled,
        color: AppColors.momoChannel,
        isDark: isDark,
        ctrl: _challengeCtrl,
        isObscure: false,
        maxLen: 15,
        keyboard: TextInputType.phone,
        formatters: [FilteringTextInputFormatter.digitsOnly],
      );
    }
    if (state is PaymentRequiresAddress) {
      return _AddressCard(
        isDark: isDark,
        subtitle: state.message,
        onSubmit: (a, c, s, z) => ctx.read<PaymentBloc>().add(
          PaymentAddressSubmitted(address: a, city: c, state: s, zipcode: z),
        ),
      );
    }
    if (state is PaymentOffline) {
      return _OfflineCard(
        state: state,
        channel: widget.channel,
        isDark: isDark,
        onVerify: () => ctx.read<PaymentBloc>().add(
          PaymentVerificationRequested(state.chargeResponse.reference),
        ),
        onPoll: () => ctx.read<PaymentBloc>().add(
          PaymentPolled(state.chargeResponse.reference),
        ),
      );
    }
    if (state is PaymentFailure) {
      return _FailureCard(
        message: state.message,
        isDark: isDark,
        onRetry: () => ctx.read<PaymentBloc>().add(const PaymentReset()),
      );
    }

    // Idle — show appropriate form; pass banks from state
    final banks = state is PaymentIdle ? state.banks : <PayStackBank>[];
    final banksLoading = state is PaymentIdle ? state.banksLoading : false;
    return _buildChannelForm(isDark, color, banks, banksLoading);
  }

  Widget _buildChannelForm(
    bool isDark,
    Color color,
    List<PayStackBank> banks,
    bool banksLoading,
  ) {
    switch (widget.channel) {
      case PaymentChannel.card:
        return _CardForm(
          isDark: isDark,
          savedCards: widget.savedCards,
          numCtrl: _cardNumCtrl,
          cvvCtrl: _cardCvvCtrl,
          expCtrl: _cardExpCtrl,
          obscureCvv: _obscureCvv,
          selectedSaved: _selectedSavedCard,
          onObscureToggle: () => setState(() => _obscureCvv = !_obscureCvv),
          onCardChanged: () {
            setState(() {});
            final parts = _cardExpCtrl.text.split('/');
            if (_cardNumCtrl.text.replaceAll(' ', '').length >= 16 &&
                _cardCvvCtrl.text.length >= 3 &&
                parts.length == 2) {
              _pendingCard = CardDetails(
                number: _cardNumCtrl.text,
                cvv: _cardCvvCtrl.text,
                expiryMonth: parts[0].trim(),
                expiryYear: parts[1].trim(),
              );
            }
          },
          onSavedSelected: (c) => setState(() {
            _selectedSavedCard = c;
            _pendingCard = null;
          }),
        );
      case PaymentChannel.bank:
        return _BankForm(
          isDark: isDark,
          accountCtrl: _bankAccCtrl,
          banksLoading: banksLoading,
          selectedBank: _selectedBank,
          showDropdown: _bankDropdown,
          onDropdownToggle: () async {
            setState(() => _bankDropdown = !_bankDropdown);
            showModalBottomSheet(
              anchorPoint: Offset(0, 10),
              showDragHandle: true,
              clipBehavior: Clip.antiAliasWithSaveLayer,
              enableDrag: true,
              sheetAnimationStyle: AnimationStyle(
                duration: Duration(milliseconds: 750),
              ),
              constraints: BoxConstraints(
                maxHeight: MediaQuery.of(context).size.height / 2,
              ),
              context: context,
              builder: (context) {
                return ListView.builder(
                  shrinkWrap: true,
                  itemCount: directDebitBanks.length,
                  itemBuilder: (_, i) {
                    final bank = directDebitBanks[i];
                    final isSel = bank.name == _selectedBank?.name;
                    return ListTile(
                      dense: true,
                      tileColor: isSel ? color.withAlpha(18) : null,
                      leading: Container(
                        width: 42,
                        height: 35,
                        decoration: BoxDecoration(
                          color: color.withAlpha(isDark ? 38 : 18),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Center(
                          child: Text(
                            bank.initial,
                            style: Theme.of(context).textTheme.titleLarge
                                ?.copyWith(
                                  color: color,
                                  fontWeight: FontWeight.w800,
                                ),
                          ),
                        ),
                      ),
                      title: Text(
                        bank.name,
                        style: Theme.of(context).textTheme.titleLarge,
                      ),
                      trailing: isSel
                          ? Icon(
                              AppIcons.checkCircleFill,
                              size: 24,
                              color: color,
                            )
                          : null,
                      onTap: () {
                        Navigator.pop(context);
                        setState(() {
                          _selectedBank = bank;
                          _bankDropdown = false;
                        });
                      },
                    );
                  },
                );
              },
            );
          },
          onBankSelected: (b) => setState(() {
            _selectedBank = b;
            _bankDropdown = false;
          }),
          onAccountChanged: () => setState(() {}),
        );
      case PaymentChannel.ussd:
        return _UssdForm(
          isDark: isDark,
          selected: _selectedUssd,
          onSelected: (u) => setState(() => _selectedUssd = u),
        );
      case PaymentChannel.mobileMoney:
        return _MoMoForm(
          isDark: isDark,
          phoneCtrl: _phoneCtrl,
          selectedCode: _selectedMoMoCode,
          selectedName: _selectedMoMoName,
          onProviderSelected: (code, name) => setState(() {
            _selectedMoMoCode = code;
            _selectedMoMoName = name;
          }),
          onPhoneChanged: () => setState(() {}),
        );
      case PaymentChannel.qr:
        return _QrForm(
          isDark: isDark,
          selected: _selectedQrProvider,
          onSelected: (p) => setState(() => _selectedQrProvider = p),
        );
      case PaymentChannel.bankTransfer:
        return _InfoBanner(
          icon: AppIcons.swap,
          color: AppColors.transferChannel,
          isDark: isDark,
          title: 'Bank Transfer',
          body:
              "Tap \"Pay\" and we'll generate a dedicated virtual account number "
              'for this payment. Transfer the exact amount to complete your '
              'school fee payment.',
        );
      case PaymentChannel.applePay:
        return _InfoBanner(
          icon: AppIcons.phoneIphone,
          color: Colors.black87,
          isDark: isDark,
          title: 'Apple Pay',
          body:
              'Tap "Pay" to authenticate with Face ID or Touch ID. '
              'Your card details stay private and are never shared with the school.',
        );
      case PaymentChannel.eft:
        return _InfoBanner(
          icon: AppIcons.accountTree,
          color: AppColors.eftChannel,
          isDark: isDark,
          title: 'EFT Payment',
          body:
              "You'll be redirected to complete an Electronic Funds Transfer "
              'via your South African bank.',
        );
      case PaymentChannel.payAttitude:
        return _InfoBanner(
          icon: AppIcons.touchApp,
          color: const Color(0xFFDC2626),
          isDark: isDark,
          title: 'PayAttitude',
          body:
              "Tap \"Pay\" and you'll receive a push notification on your "
              'registered phone to authorize this school fee payment.',
        );
    }
  }

  // ── Bottom bar ─────────────────────────────────────────────────────────────
  Widget _buildBottomBar(
    BuildContext ctx,
    PaymentState state,
    bool isDark,
    Color color,
  ) {
    final isOffline = state is PaymentOffline;
    final isSuccess = state is PaymentSuccess;
    final isAddress = state is PaymentRequiresAddress;
    if (isOffline || isSuccess || isAddress) return const SizedBox.shrink();

    final isLoading = state is PaymentLoading;
    final isChallenge =
        state is PaymentRequiresPin ||
        state is PaymentRequiresOtp ||
        state is PaymentRequiresBirthday ||
        state is PaymentRequiresPhone;
    final String label;
    VoidCallback? onPressed;

    if (isChallenge) {
      label = 'Submit';
      onPressed = isLoading
          ? null
          : () {
              if (state is PaymentRequiresPin) {
                ctx.read<PaymentBloc>().add(
                  PaymentPinSubmitted(_challengeCtrl.text),
                );
              } else if (state is PaymentRequiresOtp) {
                ctx.read<PaymentBloc>().add(
                  PaymentOtpSubmitted(_challengeCtrl.text),
                );
              } else if (state is PaymentRequiresBirthday) {
                ctx.read<PaymentBloc>().add(
                  PaymentBirthdaySubmitted(_challengeCtrl.text),
                );
              } else if (state is PaymentRequiresPhone) {
                ctx.read<PaymentBloc>().add(
                  PaymentPhoneSubmitted(_challengeCtrl.text),
                );
              }
            };
    } else {
      final item = ctx.read<FeeItemBloc>().state;
      label = 'Pay ${item.totalWithOperations}';
      onPressed = (_canSubmit && !isLoading) ? () => _submit(ctx) : null;
    }

    return Container(
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkCard : Colors.white,
        border: Border(
          top: BorderSide(
            color: isDark ? AppColors.darkBorder : const Color(0xFFE8E4FF),
          ),
        ),
        boxShadow: [
          BoxShadow(
            color: color.withAlpha(isDark ? 45 : 25),
            blurRadius: 18,
            offset: const Offset(0, -4),
          ),
        ],
      ),
      padding: EdgeInsets.fromLTRB(
        8,
        6,
        8,
        MediaQuery.of(ctx).padding.bottom + 2,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          SizedBox(
            width: double.infinity,
            height: 50,
            child: ElevatedButton(
              onPressed: isLoading ? null : onPressed,
              style: ElevatedButton.styleFrom(
                backgroundColor: onPressed != null
                    ? color
                    : color.withAlpha(75),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
                elevation: 0,
              ),
              child: isLoading
                  ? SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(
                        color: Colors.white,
                        strokeWidth: 2.5,
                      ),
                    )
                  : Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          AppIcons.lockFilled,
                          color: Colors.white,
                          size: 20,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          label,
                          style: Theme.of(ctx).textTheme.titleLarge?.copyWith(
                            color: Colors.white,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
            ),
          ),
          const SizedBox(height: 3),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(AppIcons.shieldFilled, size: 11, color: AppColors.success),
              const SizedBox(width: 4),
              Text(
                'Secured by Paystack · 256-bit SSL',
                style: Theme.of(ctx).textTheme.labelSmall?.copyWith(
                  color: isDark
                      ? AppColors.textSecDark
                      : AppColors.textSecLight,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// PINNED PROCESSING HEADER
// ─────────────────────────────────────────────────────────────────────────────
class _ProcessingHeader extends StatelessWidget {
  final PaymentChannel channel;
  final bool isDark, expanded, canGoBack;
  final VoidCallback onBack;

  const _ProcessingHeader({
    required this.channel,
    required this.isDark,
    required this.expanded,
    required this.canGoBack,
    required this.onBack,
  });

  @override
  Widget build(BuildContext context) {
    final color = channel.color;
    final item = context.read<FeeItemBloc>().state;
    return AnimatedContainer(
      duration: const Duration(milliseconds: 280),
      curve: Curves.easeOutCubic,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [color, Color.lerp(color, Colors.black, 0.22)!],
        ),
      ),
      child: SafeArea(
        bottom: false,
        child: Stack(
          children: [
            Positioned(right: -30, top: -30, child: _c(130, 0.08)),
            Positioned(left: -15, bottom: -15, child: _c(80, 0.05)),
            AnimatedPadding(
              duration: const Duration(milliseconds: 280),
              curve: Curves.easeOutCubic,
              padding: EdgeInsets.fromLTRB(8, 12, 8, expanded ? 16 : 12),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      GestureDetector(
                        onTap: canGoBack ? onBack : null,
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 200),
                          width: 36,
                          height: 36,
                          decoration: BoxDecoration(
                            color: Colors.white.withAlpha(canGoBack ? 28 : 15),
                            borderRadius: BorderRadius.circular(9),
                          ),
                          child: Icon(
                            canGoBack
                                ? AppIcons.arrowBackIos
                                : AppIcons.lockFilled,
                            color: Colors.white.withAlpha(
                              canGoBack ? 255 : 160,
                            ),
                            size: 16,
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: Colors.white.withAlpha(22),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Icon(
                          channel.icon,
                          color: Colors.white,
                          size: 20,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              channel.label,
                              style: Theme.of(context).textTheme.headlineMedium
                                  ?.copyWith(
                                    color: Colors.white,
                                    fontWeight: FontWeight.w800,
                                  ),
                            ),
                            if (!expanded)
                              Text(
                                item.formattedAmount,
                                style: Theme.of(context).textTheme.labelLarge
                                    ?.copyWith(
                                      color: Colors.white.withAlpha(200),
                                      fontWeight: FontWeight.w700,
                                    ),
                              )
                            else
                              Text(
                                channel.subtitle,
                                style: Theme.of(context).textTheme.labelLarge
                                    ?.copyWith(
                                      color: Colors.white.withAlpha(180),
                                    ),
                              ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  // Expanded order strip
                  AnimatedCrossFade(
                    duration: const Duration(milliseconds: 250),
                    crossFadeState: expanded
                        ? CrossFadeState.showFirst
                        : CrossFadeState.showSecond,
                    firstChild: Padding(
                      padding: const EdgeInsets.only(top: 12),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 9,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.white.withAlpha(18),
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(color: Colors.white.withAlpha(32)),
                        ),
                        child: Row(
                          children: [
                            Icon(
                              AppIcons.schoolFilled,
                              color: Colors.white,
                              size: 28,
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Pending fees',
                                    style: Theme.of(context)
                                        .textTheme
                                        .headlineMedium
                                        ?.copyWith(
                                          color: Colors.white,
                                          fontWeight: FontWeight.w700,
                                        ),
                                  ),
                                  Text(
                                    "Tobore Humble",
                                    style: Theme.of(context)
                                        .textTheme
                                        .labelLarge
                                        ?.copyWith(
                                          color: Colors.white.withAlpha(180),
                                        ),
                                  ),
                                ],
                              ),
                            ),
                            badges.Badge(
                              badgeContent: Text(
                                channel.processingTime,
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 10,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              position: badges.BadgePosition.topEnd(
                                end: -2,
                                top: -10,
                              ),
                              badgeStyle: badges.BadgeStyle(
                                badgeColor: Colors.white.withAlpha(55),
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 4,
                                  vertical: 2,
                                ),
                              ),
                              child: Text(
                                "${item.totalWithOperations}",
                                style: Theme.of(context)
                                    .textTheme
                                    .headlineMedium
                                    ?.copyWith(
                                      color: Colors.white,
                                      fontWeight: FontWeight.w800,
                                    ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    secondChild: const SizedBox.shrink(),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _c(double s, double o) => Container(
    width: s,
    height: s,
    decoration: BoxDecoration(
      shape: BoxShape.circle,
      color: Colors.white.withAlpha((o * 255).round()),
    ),
  );
}

// ─────────────────────────────────────────────────────────────────────────────
// CARD FORM
// ─────────────────────────────────────────────────────────────────────────────
class _CardForm extends StatelessWidget {
  final bool isDark;
  final List<SavedCard> savedCards;
  final TextEditingController numCtrl, cvvCtrl, expCtrl;
  final bool obscureCvv;
  final SavedCard? selectedSaved;
  final VoidCallback onObscureToggle, onCardChanged;
  final ValueChanged<SavedCard> onSavedSelected;

  const _CardForm({
    required this.isDark,
    required this.savedCards,
    required this.numCtrl,
    required this.cvvCtrl,
    required this.expCtrl,
    required this.obscureCvv,
    required this.selectedSaved,
    required this.onObscureToggle,
    required this.onCardChanged,
    required this.onSavedSelected,
  });

  String get _brand {
    final d = numCtrl.text.replaceAll(' ', '');
    if (d.startsWith('4')) return 'VISA';
    if (d.startsWith('5') || d.startsWith('2')) return 'MASTER CARD';
    if (d.startsWith('6')) return 'VERVE';
    if (d.startsWith('3')) return 'AMEX';
    return '';
  }

  @override
  Widget build(BuildContext context) {
    final tt = Theme.of(context).textTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (savedCards.isNotEmpty) ...[
          Text(
            'Saved Cards',
            style: tt.titleSmall?.copyWith(fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 8),
          ...savedCards.map(
            (c) => _SavedTile(
              card: c,
              isSelected: selectedSaved == c,
              isDark: isDark,
              onTap: () => onSavedSelected(c),
            ),
          ),
          const SizedBox(height: 14),
          _divider(context, 'Or enter new card'),
          const SizedBox(height: 14),
        ],
        _CardPreview(number: numCtrl.text, expiry: expCtrl.text, brand: _brand),
        const SizedBox(height: 18),
        Text(
          'Card Number',
          style: tt.labelMedium?.copyWith(
            fontWeight: FontWeight.w600,
            color: isDark ? AppColors.textSecDark : AppColors.textSecLight,
          ),
        ),
        const SizedBox(height: 6),
        _tf(
          context,
          numCtrl,
          isDark,
          style: tt.bodyLarge?.copyWith(
            color: isDark ? AppColors.textSecDark : AppColors.textSecLight,
          ),
          hint: '0000  0000  0000  0000',
          keyboard: TextInputType.number,
          formatters: [FilteringTextInputFormatter.digitsOnly, _CardNumFmt()],
          maxLen: 22,
          //22
          suffix: _brand.isNotEmpty
              ? Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  child: Text(
                    _brand,
                    style: tt.labelSmall?.copyWith(
                      color: AppColors.primary,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                )
              : null,
          onChange: (_) => onCardChanged(),
        ),
        const SizedBox(height: 11),
        Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Expiry',
                    style: tt.labelMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                      color: isDark
                          ? AppColors.textSecDark
                          : AppColors.textSecLight,
                    ),
                  ),
                  const SizedBox(height: 6),
                  _tf(
                    context,
                    expCtrl,
                    isDark,
                    hint: 'MM / YY',
                    keyboard: TextInputType.number,
                    formatters: [_ExpiryFmt()],
                    maxLen: 7,
                    onChange: (_) => onCardChanged(),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 11),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'CVV',
                    style: tt.labelMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                      color: isDark
                          ? AppColors.textSecDark
                          : AppColors.textSecLight,
                    ),
                  ),
                  const SizedBox(height: 6),
                  _tf(
                    context,
                    cvvCtrl,
                    isDark,
                    hint: '•••',
                    keyboard: TextInputType.number,
                    obscure: obscureCvv,
                    formatters: [FilteringTextInputFormatter.digitsOnly],
                    maxLen: 3,
                    suffix: IconButton(
                      icon: Icon(
                        obscureCvv
                            ? AppIcons.visibility
                            : AppIcons.visibilityOff,
                        size: 17,
                      ),
                      onPressed: onObscureToggle,
                    ),
                    onChange: (_) => onCardChanged(),
                  ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        _secNote(context, isDark),
      ],
    );
  }

  Widget _divider(BuildContext ctx, String label) => Row(
    children: [
      const Expanded(child: Divider()),
      Padding(
        padding: const EdgeInsets.symmetric(horizontal: 11),
        child: Text(
          label,
          style: Theme.of(ctx).textTheme.labelSmall?.copyWith(
            color: ctx.isDark ? AppColors.textSecDark : AppColors.textSecLight,
          ),
        ),
      ),
      const Expanded(child: Divider()),
    ],
  );

  Widget _secNote(BuildContext ctx, bool dark) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 9),
    decoration: BoxDecoration(
      color: AppColors.success.withAlpha(dark ? 22 : 14),
      borderRadius: BorderRadius.circular(9),
      border: Border.all(color: AppColors.success.withAlpha(60)),
    ),
    child: Row(
      children: [
        Icon(AppIcons.shieldFilled, size: 13, color: AppColors.success),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            'All card details that are entered are 256-bit SSL encrypted',
            style: Theme.of(
              ctx,
            ).textTheme.labelSmall?.copyWith(color: AppColors.success),
          ),
        ),
      ],
    ),
  );
}

class _CardPreview extends StatelessWidget {
  final String number, expiry, brand;

  const _CardPreview({
    required this.number,
    required this.expiry,
    required this.brand,
  });

  @override
  Widget build(BuildContext context) {
    final display = number.isEmpty ? '**** **** **** ****' : number;
    return Container(
      height: 165,
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [AppColors.primary, AppColors.secondary],
        ),
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withAlpha(90),
            blurRadius: 24,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Stack(
        children: [
          Positioned(right: -40, top: -40, child: _c(155, 0.1)),
          Positioned(right: 40, bottom: -50, child: _c(110, 0.07)),
          Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'PAYMENT CARD',
                      style: Theme.of(context).textTheme.labelSmall?.copyWith(
                        color: Colors.white.withAlpha(170),
                        letterSpacing: 2,
                        fontSize: 9,
                      ),
                    ),
                    if (brand.isNotEmpty)
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 9,
                          vertical: 3,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.white.withAlpha(30),
                          borderRadius: BorderRadius.circular(5),
                        ),
                        child: Text(
                          brand,
                          style: Theme.of(context).textTheme.labelSmall
                              ?.copyWith(
                                color: Colors.white,
                                fontWeight: FontWeight.w800,
                              ),
                        ),
                      ),
                  ],
                ),
                const Spacer(),
                Text(
                  display,
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    color: Colors.white,
                    letterSpacing: 3,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'VALID THRU',
                          style: Theme.of(context).textTheme.labelSmall
                              ?.copyWith(
                                color: Colors.white.withAlpha(155),
                                letterSpacing: 1.5,
                                fontSize: 8,
                              ),
                        ),
                        Text(
                          expiry.isEmpty ? 'MM/YY' : expiry,
                          style: Theme.of(context).textTheme.titleSmall
                              ?.copyWith(
                                color: Colors.white,
                                fontWeight: FontWeight.w700,
                              ),
                        ),
                      ],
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

  Widget _c(double s, double o) => Container(
    width: s,
    height: s,
    decoration: BoxDecoration(
      shape: BoxShape.circle,
      color: Colors.white.withAlpha((o * 255).round()),
    ),
  );
}

class _SavedTile extends StatelessWidget {
  final SavedCard card;
  final bool isSelected, isDark;
  final VoidCallback onTap;

  const _SavedTile({
    required this.card,
    required this.isSelected,
    required this.isDark,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        margin: const EdgeInsets.only(bottom: 8),
        padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 11),
        decoration: BoxDecoration(
          color: isSelected
              ? AppColors.primary.withAlpha(isDark ? 28 : 14)
              : (isDark ? AppColors.darkCard : Colors.white),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isSelected
                ? AppColors.primary.withAlpha(160)
                : (isDark ? AppColors.darkBorder : AppColors.lightBorder),
            width: isSelected ? 1.5 : 1,
          ),
        ),
        child: Row(
          children: [
            Icon(AppIcons.creditCard, color: AppColors.primary, size: 20),
            const SizedBox(width: 11),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    card.maskedNumber,
                    style: Theme.of(context).textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  Text(
                    '${card.cardType.toUpperCase()} · ${card.bank} · ${card.expiry}',
                    style: Theme.of(context).textTheme.labelSmall?.copyWith(
                      color: isDark
                          ? AppColors.textSecDark
                          : AppColors.textSecLight,
                    ),
                  ),
                ],
              ),
            ),
            if (isSelected)
              Icon(
                AppIcons.checkCircleFill,
                size: 18,
                color: AppColors.primary,
              ),
          ],
        ),
      ),
    );
  }
}

const directDebitBanks = [
  DirectDebitBank(name: "Access Bank", code: "044"),
  DirectDebitBank(name: "Citibank Nigeria", code: "023"),
  DirectDebitBank(name: "Ecobank Nigeria", code: "050"),
  DirectDebitBank(name: "Fidelity Bank", code: "070"),
  DirectDebitBank(name: "First Bank of Nigeria", code: "011"),
  DirectDebitBank(name: "First City Monument Bank", code: "214"),
  DirectDebitBank(name: "Globus Bank", code: "00103"),
  DirectDebitBank(name: "Guaranty Trust Bank", code: "058"),
  DirectDebitBank(name: "Heritage Bank", code: "030"),
  DirectDebitBank(name: "Jaiz Bank", code: "301"),
  DirectDebitBank(name: "Keystone Bank", code: "082"),
  DirectDebitBank(name: "Polaris Bank", code: "076"),
  DirectDebitBank(name: "PremiumTrust Bank", code: "105"),
  DirectDebitBank(name: "Providus Bank", code: "101"),
  DirectDebitBank(name: "Stanbic IBTC Bank", code: "221"),
  DirectDebitBank(name: "Standard Chartered Bank", code: "068"),
  DirectDebitBank(name: "Sterling Bank", code: "232"),
  DirectDebitBank(name: "Suntrust Bank", code: "100"),
  DirectDebitBank(name: "Titan Bank", code: "102"),
  DirectDebitBank(name: "Union Bank of Nigeria", code: "032"),
  DirectDebitBank(name: "United Bank For Africa", code: "033"),
  DirectDebitBank(name: "Unity Bank", code: "215"),
  DirectDebitBank(name: "Wema Bank", code: "035"),
  DirectDebitBank(name: "Zenith Bank", code: "057"),
];

// ─────────────────────────────────────────────────────────────────────────────
// BANK FORM — uses Paystack API banks
// ─────────────────────────────────────────────────────────────────────────────
class _BankForm extends StatelessWidget {
  final bool isDark, showDropdown, banksLoading;
  final TextEditingController accountCtrl;
  final BaseBank? selectedBank;
  final VoidCallback onDropdownToggle, onAccountChanged;
  final ValueChanged<BaseBank> onBankSelected;

  const _BankForm({
    required this.isDark,
    required this.accountCtrl,
    required this.banksLoading,
    required this.selectedBank,
    required this.showDropdown,
    required this.onDropdownToggle,
    required this.onBankSelected,
    required this.onAccountChanged,
  });

  @override
  Widget build(BuildContext context) {
    final color = AppColors.bankChannel;
    final tt = Theme.of(context).textTheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Select Bank',
          style: tt.titleMedium?.copyWith(
            fontWeight: FontWeight.w600,
            color: isDark ? AppColors.textSecDark : AppColors.textSecLight,
          ),
        ),
        const SizedBox(height: 4),
        GestureDetector(
          onTap: onDropdownToggle,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 16),
            decoration: BoxDecoration(
              color: isDark ? AppColors.darkSurface : AppColors.lightBg,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(
                color: showDropdown
                    ? color
                    : (isDark ? AppColors.darkBorder : AppColors.lightBorder),
                width: showDropdown ? 1.5 : 1,
              ),
            ),
            child: Row(
              children: [
                Icon(AppIcons.accountBalance, size: 20, color: color),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    selectedBank?.name ?? 'Select your bank',
                    style: tt.bodyLarge?.copyWith(
                      color: selectedBank == null
                          ? (isDark
                                ? AppColors.textSecDark
                                : AppColors.textSecLight)
                          : null,
                    ),
                  ),
                ),
                Icon(
                  showDropdown ? AppIcons.expandLess : AppIcons.expandMore,
                  size: 20,
                  color: isDark
                      ? AppColors.textSecDark
                      : AppColors.textSecLight,
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 18),
        Text(
          'Account Number',
          style: tt.titleMedium?.copyWith(
            fontWeight: FontWeight.w600,
            color: isDark ? AppColors.textSecDark : AppColors.textSecLight,
          ),
        ),
        const SizedBox(height: 4),
        _tf(
          context,
          accountCtrl,
          isDark,
          hint: '0123456789',
          keyboard: TextInputType.number,
          formatters: [
            FilteringTextInputFormatter.digitsOnly,
            LengthLimitingTextInputFormatter(10),
          ],
          maxLen: 10,
          onChange: (_) => onAccountChanged(),
        ),
        const SizedBox(height: 8),
        _infoNote(
          context,
          color,
          isDark,
          'Authorization approval will be sent to your bank',
        ),
      ],
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// USSD FORM — uses Paystack API USSD banks
// ─────────────────────────────────────────────────────────────────────────────
class _UssdForm extends StatelessWidget {
  final bool isDark;
  final UssdDetails? selected;
  final ValueChanged<UssdDetails> onSelected;

  const _UssdForm({
    required this.isDark,
    required this.selected,
    required this.onSelected,
  });

  // Fallback USSD banks if API returns nothing with USSD support
  static const _fallback = kUssdBanks;

  @override
  Widget build(BuildContext context) {
    final tt = Theme.of(context).textTheme;
    final color = AppColors.ussdChannel;

    // Use API USSD banks if available, otherwise fall back
    final ussdList = _fallback;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Select Your Bank',
          style: tt.displaySmall?.copyWith(fontWeight: FontWeight.w700),
        ),
        Text(
          "Dial the USSD code generated for payment",
          style: tt.bodyLarge?.copyWith(
            color: isDark ? AppColors.textSecDark : AppColors.textSecLight,
          ),
        ),
        const SizedBox(height: 14),
        ...ussdList.map((u) {
          final isSelected = selected == u;
          return GestureDetector(
            onTap: () => onSelected(u),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 180),
              margin: const EdgeInsets.only(bottom: 4),
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: isSelected
                    ? color.withAlpha(isDark ? 28 : 16)
                    : (isDark ? AppColors.darkCard : Colors.white),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: isSelected
                      ? color.withAlpha(160)
                      : (isDark ? AppColors.darkBorder : AppColors.lightBorder),
                  width: isSelected ? 1.5 : 1,
                ),
              ),
              child: Row(
                children: [
                  Container(
                    width: 48,
                    height: 48,
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: isSelected
                            ? [color, color.withAlpha(200)]
                            : [Colors.grey.shade600, Colors.grey.shade400],
                      ),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          AppIcons.dialpadFilled,
                          color: Colors.white,
                          size: 24,
                        ),
                        Text(
                          u.shortCode,
                          style: tt.labelMedium?.copyWith(
                            color: Colors.white,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          u.bankName,
                          style: tt.titleLarge?.copyWith(
                            fontWeight: FontWeight.w700,
                            color: isSelected ? color : null,
                          ),
                        ),
                        SizedBox(height: 2),
                        Text(
                          'Dial ${u.shortCode}',
                          style: tt.bodyMedium?.copyWith(
                            fontWeight: FontWeight.w500,
                            color: isDark
                                ? AppColors.textSecDark
                                : AppColors.textSecLight,
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (isSelected)
                    Icon(AppIcons.checkCircleFill, size: 20, color: color)
                  else
                    Icon(
                      AppIcons.radioOff,
                      size: 20,
                      color: isDark
                          ? AppColors.darkBorder
                          : AppColors.lightBorder,
                    ),
                ],
              ),
            ),
          );
        }),
      ],
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// MOMO FORM
// ─────────────────────────────────────────────────────────────────────────────
class _MoMoForm extends StatelessWidget {
  final bool isDark;
  final TextEditingController phoneCtrl;
  final String? selectedCode, selectedName;
  final void Function(String, String) onProviderSelected;
  final VoidCallback onPhoneChanged;

  const _MoMoForm({
    required this.isDark,
    required this.phoneCtrl,
    required this.selectedCode,
    required this.selectedName,
    required this.onProviderSelected,
    required this.onPhoneChanged,
  });

  @override
  Widget build(BuildContext context) {
    final color = AppColors.momoChannel;
    final tt = Theme.of(context).textTheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Mobile Money Provider',
          style: tt.titleSmall?.copyWith(fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 11),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: kMoMoProviders.map((p) {
            final isSel = p['code'] == selectedCode;
            return GestureDetector(
              onTap: () => onProviderSelected(p['code']!, p['name']!),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 180),
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 9,
                ),
                decoration: BoxDecoration(
                  color: isSel
                      ? color.withAlpha(isDark ? 38 : 22)
                      : (isDark ? AppColors.darkCard : Colors.white),
                  borderRadius: BorderRadius.circular(11),
                  border: Border.all(
                    color: isSel
                        ? color.withAlpha(180)
                        : (isDark
                              ? AppColors.darkBorder
                              : AppColors.lightBorder),
                    width: isSel ? 1.5 : 1,
                  ),
                ),
                child: Column(
                  children: [
                    Text(
                      p['name']!,
                      style: tt.titleSmall?.copyWith(
                        fontWeight: FontWeight.w700,
                        color: isSel ? color : null,
                      ),
                    ),
                    Text(
                      p['country']!,
                      style: tt.labelSmall?.copyWith(
                        color: isDark
                            ? AppColors.textSecDark
                            : AppColors.textSecLight,
                        fontSize: 9,
                      ),
                    ),
                  ],
                ),
              ),
            );
          }).toList(),
        ),
        const SizedBox(height: 14),
        Text(
          'Phone Number',
          style: tt.labelMedium?.copyWith(
            fontWeight: FontWeight.w600,
            color: isDark ? AppColors.textSecDark : AppColors.textSecLight,
          ),
        ),
        const SizedBox(height: 6),
        _tf(
          context,
          phoneCtrl,
          isDark,
          hint: '+233 XX XXX XXXX',
          keyboard: TextInputType.phone,
          formatters: [FilteringTextInputFormatter.digitsOnly],
          maxLen: 15,
          onChange: (_) => onPhoneChanged(),
        ),
        const SizedBox(height: 11),
        _infoNote(
          context,
          color,
          isDark,
          'A payment prompt will be sent to your mobile phone. Approve it to pay.',
        ),
      ],
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// QR FORM
// ─────────────────────────────────────────────────────────────────────────────
class _QrForm extends StatelessWidget {
  final bool isDark;
  final String? selected;
  final ValueChanged<String> onSelected;

  const _QrForm({
    required this.isDark,
    required this.selected,
    required this.onSelected,
  });

  @override
  Widget build(BuildContext context) {
    final color = AppColors.qrChannel;
    final tt = Theme.of(context).textTheme;
    final opts = [
      {'code': 'visa', 'label': 'Visa QR', 'sub': 'Nigeria — any Visa app'},
      {
        'code': 'scan-to-pay',
        'label': 'Scan to Pay',
        'sub': 'South Africa — SnapScan & Masterpass',
      },
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'QR Code Method',
          style: tt.titleSmall?.copyWith(fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 13),
        ...opts.map((o) {
          final isSel = selected == o['code'];
          return GestureDetector(
            onTap: () => onSelected(o['code']!),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 180),
              margin: const EdgeInsets.only(bottom: 9),
              padding: const EdgeInsets.all(13),
              decoration: BoxDecoration(
                color: isSel
                    ? color.withAlpha(isDark ? 28 : 16)
                    : (isDark ? AppColors.darkCard : Colors.white),
                borderRadius: BorderRadius.circular(13),
                border: Border.all(
                  color: isSel
                      ? color.withAlpha(160)
                      : (isDark ? AppColors.darkBorder : AppColors.lightBorder),
                  width: isSel ? 1.5 : 1,
                ),
              ),
              child: Row(
                children: [
                  Container(
                    width: 46,
                    height: 46,
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: isSel
                            ? [color, color.withAlpha(200)]
                            : [Colors.grey.shade400, Colors.grey.shade300],
                      ),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(AppIcons.qrCode, color: Colors.white, size: 22),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          o['label']!,
                          style: tt.titleSmall?.copyWith(
                            fontWeight: FontWeight.w700,
                            color: isSel ? color : null,
                          ),
                        ),
                        Text(
                          o['sub']!,
                          style: tt.bodySmall?.copyWith(
                            color: isDark
                                ? AppColors.textSecDark
                                : AppColors.textSecLight,
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (isSel)
                    Icon(AppIcons.checkCircleFill, color: color, size: 20),
                ],
              ),
            ),
          );
        }),
      ],
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// INFO BANNER
// ─────────────────────────────────────────────────────────────────────────────
class _InfoBanner extends StatelessWidget {
  final IconData icon;
  final Color color;
  final bool isDark;
  final String title, body;

  const _InfoBanner({
    required this.icon,
    required this.color,
    required this.isDark,
    required this.title,
    required this.body,
  });

  @override
  Widget build(BuildContext context) {
    final tt = Theme.of(context).textTheme;
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: color.withAlpha(isDark ? 18 : 10),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: color.withAlpha(60)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 45,
                height: 45,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [color, color.withAlpha(200)],
                  ),
                  borderRadius: BorderRadius.circular(13),
                  boxShadow: [
                    BoxShadow(
                      color: color.withAlpha(70),
                      blurRadius: 10,
                      offset: const Offset(0, 3),
                    ),
                  ],
                ),
                child: Icon(icon, color: Colors.white, size: 24),
              ),
              const SizedBox(width: 13),
              Expanded(
                child: Text(
                  title,
                  style: tt.headlineLarge?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Text(
            body,
            style: tt.bodyLarge?.copyWith(
              color: isDark ? AppColors.textSecDark : Colors.black87,
            ),
          ),
          const SizedBox(height: 13),
          Row(
            children: [
              Icon(AppIcons.info, size: 18, color: AppColors.amber),
              const SizedBox(width: 7),
              Expanded(
                child: Text(
                  'Tap the Pay button below to proceed.',
                  style: tt.labelLarge?.copyWith(
                    color: AppColors.amber,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// CHALLENGE CARD
// ─────────────────────────────────────────────────────────────────────────────
class _ChallengeCard extends StatelessWidget {
  final String title, subtitle;
  final IconData icon;
  final Color color;
  final bool isDark;
  final TextEditingController ctrl;
  final bool isObscure;
  final int maxLen;
  final TextInputType keyboard;
  final String? hintText;
  final List<TextInputFormatter> formatters;

  const _ChallengeCard({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.color,
    required this.isDark,
    required this.ctrl,
    required this.isObscure,
    required this.maxLen,
    required this.keyboard,
    required this.formatters,
    this.hintText,
  });

  @override
  Widget build(BuildContext context) {
    final tt = Theme.of(context).textTheme;
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkCard : Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: color.withAlpha(120), width: 1.5),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 50,
                height: 50,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [color, color.withAlpha(200)],
                  ),
                  borderRadius: BorderRadius.circular(13),
                ),
                child: Icon(icon, color: Colors.white, size: 24),
              ),
              const SizedBox(width: 13),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: tt.titleMedium?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    Text(
                      subtitle,
                      style: tt.bodySmall?.copyWith(
                        color: isDark
                            ? AppColors.textSecDark
                            : AppColors.textSecLight,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 22),
          Center(
            child: SizedBox(
              width: double.infinity,
              child: TextField(
                controller: ctrl,
                obscureText: isObscure,
                keyboardType: keyboard,
                maxLength: maxLen,
                autofocus: true,
                textAlign: TextAlign.center,
                inputFormatters: formatters,
                style: tt.headlineLarge?.copyWith(
                  letterSpacing: isObscure ? 13 : 5,
                  fontWeight: FontWeight.w800,
                ),
                decoration: InputDecoration(
                  hintText: hintText ?? (isObscure ? '••••••' : ''),
                  counterText: '',
                  filled: true,
                  fillColor: isDark ? AppColors.darkSurface : AppColors.lightBg,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(11),
                    borderSide: BorderSide(color: color.withAlpha(90)),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(11),
                    borderSide: BorderSide(color: color.withAlpha(90)),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(11),
                    borderSide: BorderSide(color: color, width: 1.5),
                  ),
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 16,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// ADDRESS CARD
// ─────────────────────────────────────────────────────────────────────────────
class _AddressCard extends StatefulWidget {
  final bool isDark;
  final String subtitle;
  final void Function(String, String, String, String) onSubmit;

  const _AddressCard({
    required this.isDark,
    required this.subtitle,
    required this.onSubmit,
  });

  @override
  State<_AddressCard> createState() => _AddressCardState();
}

class _AddressCardState extends State<_AddressCard> {
  final _a = TextEditingController();
  final _c = TextEditingController();
  final _s = TextEditingController();
  final _z = TextEditingController();

  @override
  void dispose() {
    _a.dispose();
    _c.dispose();
    _s.dispose();
    _z.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final tt = Theme.of(context).textTheme;
    final color = AppColors.info;
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: widget.isDark ? AppColors.darkCard : Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: color.withAlpha(110), width: 1.5),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Billing Address',
            style: tt.titleMedium?.copyWith(fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 2),
          Text(
            widget.subtitle,
            style: tt.bodySmall?.copyWith(
              color: widget.isDark
                  ? AppColors.textSecDark
                  : AppColors.textSecLight,
            ),
          ),
          const SizedBox(height: 14),
          _tf(
            context,
            _a,
            widget.isDark,
            hint: 'Street address',
            keyboard: TextInputType.streetAddress,
            formatters: [],
            maxLen: 200,
          ),
          const SizedBox(height: 9),
          Row(
            children: [
              Expanded(
                child: _tf(
                  context,
                  _c,
                  widget.isDark,
                  hint: 'City',
                  keyboard: TextInputType.text,
                  formatters: [],
                  maxLen: 100,
                ),
              ),
              const SizedBox(width: 9),
              Expanded(
                child: _tf(
                  context,
                  _s,
                  widget.isDark,
                  hint: 'State',
                  keyboard: TextInputType.text,
                  formatters: [],
                  maxLen: 100,
                ),
              ),
            ],
          ),
          const SizedBox(height: 9),
          _tf(
            context,
            _z,
            widget.isDark,
            hint: 'ZIP / Postal code',
            keyboard: TextInputType.number,
            formatters: [FilteringTextInputFormatter.digitsOnly],
            maxLen: 10,
          ),
          const SizedBox(height: 14),
          SizedBox(
            width: double.infinity,
            height: 48,
            child: ElevatedButton.icon(
              onPressed: () =>
                  widget.onSubmit(_a.text, _c.text, _s.text, _z.text),
              icon: Icon(AppIcons.check, color: Colors.white, size: 16),
              label: Text(
                'Submit Address',
                style: tt.labelLarge?.copyWith(
                  color: Colors.white,
                  fontWeight: FontWeight.w700,
                ),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: color,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(11),
                ),
                elevation: 0,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// OFFLINE CARD
// ─────────────────────────────────────────────────────────────────────────────
class _OfflineCard extends StatelessWidget {
  final PaymentOffline state;
  final PaymentChannel channel;
  final bool isDark;
  final VoidCallback onVerify, onPoll;

  const _OfflineCard({
    required this.state,
    required this.channel,
    required this.isDark,
    required this.onVerify,
    required this.onPoll,
  });

  @override
  Widget build(BuildContext context) {
    final tt = Theme.of(context).textTheme;
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkCard : Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: AppColors.amber.withAlpha(100)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 50,
                height: 50,
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [AppColors.amber, Color(0xFFF97316)],
                  ),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Icon(AppIcons.pending, color: Colors.white, size: 30),
              ),
              const SizedBox(width: 13),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Action Required',
                      style: tt.displaySmall?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    Text(
                      'Complete payment on your device',
                      style: tt.bodySmall?.copyWith(
                        color: isDark
                            ? AppColors.textSecDark
                            : AppColors.textSecLight,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Builder(
            builder: (context) {
              if (state.chargeResponse.openUrl != null) {
                return Text("Click the link below to authorize debit");
              }
              return Text(
                state.chargeResponse.displayText ??
                    "Follow the instructions below",
                style: tt.bodyMedium?.copyWith(height: 1.6),
              );
            },
          ),

          if (state.chargeResponse.ussdCode != null) ...[
            const SizedBox(height: 14),
            _UssdCodeBox(code: state.chargeResponse.ussdCode!, isDark: isDark),
          ],
          if (state.chargeResponse.openUrl != null) ...[
            const SizedBox(height: 14),
            ElevatedButton(
              onPressed: () async {
                await launchUrl(Uri.parse(state.chargeResponse.openUrl!));
              },
              child: Text(state.chargeResponse.openUrl!),
            ),
          ],
          if (state.chargeResponse.accountNumber != null) ...[
            const SizedBox(height: 14),
            Builder(
              builder: (context) {
                return _VirtualAccountBox(
                  accountNumber: state.chargeResponse.accountNumber!,
                  bankName: state.chargeResponse.bankName,
                  accountName: state.chargeResponse.accountName,
                  isDark: isDark,
                );
              },
            ),
          ],
          const SizedBox(height: 18),
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: onPoll,
                  icon: Icon(AppIcons.refresh, size: 16),
                  label: Text(
                    'Check Status',
                    style: tt.labelMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppColors.amber,
                    side: const BorderSide(color: AppColors.amber),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(11),
                    ),
                    padding: const EdgeInsets.symmetric(vertical: 13),
                  ),
                ),
              ),
              const SizedBox(width: 11),
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: onVerify,
                  icon: Icon(
                    AppIcons.checkCircleFill,
                    size: 16,
                    color: Colors.white,
                  ),
                  label: Text(
                    "I've Paid",
                    style: tt.labelLarge?.copyWith(
                      color: Colors.white,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.success,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(11),
                    ),
                    padding: const EdgeInsets.symmetric(vertical: 13),
                    elevation: 0,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _UssdCodeBox extends StatelessWidget {
  final String code;
  final bool isDark;

  const _UssdCodeBox({required this.code, required this.isDark});

  @override
  Widget build(BuildContext context) {
    final tt = Theme.of(context).textTheme;
    return Container(
      padding: const EdgeInsets.all(13),
      decoration: BoxDecoration(
        color: AppColors.ussdChannel.withAlpha(isDark ? 28 : 16),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.ussdChannel.withAlpha(90)),
      ),
      child: Row(
        children: [
          Icon(AppIcons.dialpad, color: AppColors.ussdChannel, size: 18),
          const SizedBox(width: 11),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Dial this USSD code',
                  style: tt.labelSmall?.copyWith(
                    color: AppColors.ussdChannel,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                Text(
                  code,
                  style: tt.headlineSmall?.copyWith(
                    color: AppColors.ussdChannel,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ],
            ),
          ),
          IconButton(
            icon: Icon(AppIcons.copy, color: AppColors.ussdChannel, size: 18),
            onPressed: () {
              Clipboard.setData(ClipboardData(text: code));
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Copied to clipboard'),
                  duration: Duration(seconds: 1),
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}

class _VirtualAccountBox extends StatelessWidget {
  final String accountNumber;
  final String? bankName;
  final String? accountName;
  final bool isDark;

  const _VirtualAccountBox({
    required this.accountNumber,
    required this.accountName,
    required this.bankName,
    required this.isDark,
  });

  @override
  Widget build(BuildContext context) {
    final tt = Theme.of(context).textTheme;
    return Container(
      padding: const EdgeInsets.fromLTRB(12, 0, 2, 12),
      decoration: BoxDecoration(
        color: AppColors.transferChannel.withAlpha(isDark ? 28 : 16),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.transferChannel.withAlpha(90)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  accountNumber,
                  style: tt.displayMedium?.copyWith(
                    color: AppColors.transferChannel,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 3,
                  ),
                ),
              ),
              IconButton(
                icon: Icon(
                  AppIcons.copy,
                  color: AppColors.transferChannel,
                  size: 26,
                ),
                onPressed: () {
                  Clipboard.setData(ClipboardData(text: accountNumber));
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Account number copied'),
                      duration: Duration(seconds: 1),
                    ),
                  );
                },
              ),
            ],
          ),
          Column(
            crossAxisAlignment: .start,
            children: [
              if (bankName != null)
                Text('Bank: ${bankName!}', style: tt.titleLarge),
              if (accountName != null) ...[
                SizedBox(height: 2),
                Text('Account: ${accountName!}', style: tt.titleLarge),
              ],
            ],
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Icon(AppIcons.info, size: 14, color: AppColors.amber),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  'Transfer exact amount. Do not modify.',
                  style: tt.labelMedium?.copyWith(
                    color: AppColors.amber,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// FAILURE CARD
// ─────────────────────────────────────────────────────────────────────────────
class _FailureCard extends StatelessWidget {
  final String message;
  final bool isDark;
  final VoidCallback onRetry;

  const _FailureCard({
    required this.message,
    required this.isDark,
    required this.onRetry,
  });

  @override
  Widget build(BuildContext context) {
    final tt = Theme.of(context).textTheme;
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: AppColors.error.withAlpha(isDark ? 18 : 10),
        borderRadius: BorderRadius.circular(26),
        border: Border.all(color: AppColors.error.withAlpha(80)),
      ),
      child: Column(
        mainAxisAlignment: .center,
        crossAxisAlignment: .center,
        children: [
          Container(
            width: 55,
            height: 55,
            decoration: BoxDecoration(
              color: AppColors.error.withAlpha(isDark ? 38 : 22),
              shape: BoxShape.circle,
            ),
            child: Icon(AppIcons.error, color: AppColors.error, size: 38),
          ),
          const SizedBox(height: 14),
          Text(
            'Payment Failed',
            style: tt.displaySmall?.copyWith(
              color: AppColors.error,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            message,
            style: tt.bodyMedium?.copyWith(height: 1.6),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 20),
          ElevatedButton.icon(
            onPressed: onRetry,
            icon: Icon(AppIcons.refresh, color: Colors.white, size: 20),
            label: Text(
              'Try Again',
              style: tt.titleLarge?.copyWith(
                color: Colors.white,
                fontWeight: FontWeight.w700,
              ),
            ),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.error,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(11),
              ),
              padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 13),
              elevation: 0,
            ),
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// LOADING CARD
// ─────────────────────────────────────────────────────────────────────────────
class _LoadingCard extends StatefulWidget {
  final String message;
  final Color color;
  final bool isDark;

  const _LoadingCard({
    required this.message,
    required this.color,
    required this.isDark,
  });

  @override
  State<_LoadingCard> createState() => _LoadingCardState();
}

class _LoadingCardState extends State<_LoadingCard>
    with SingleTickerProviderStateMixin {
  late AnimationController _spin;

  @override
  void initState() {
    super.initState();
    _spin = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat();
  }

  @override
  void dispose() {
    _spin.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final tt = Theme.of(context).textTheme;
    return Container(
      // padding: const EdgeInsets.all(28),
      width: double.infinity,
      height: 225,
      decoration: BoxDecoration(
        color: widget.isDark ? AppColors.darkCard : Colors.white,
        borderRadius: BorderRadius.circular(26),
        border: Border.all(color: widget.color.withAlpha(80)),
      ),
      child: Column(
        mainAxisAlignment: .center,
        crossAxisAlignment: .center,
        children: [
          RotationTransition(
            turns: _spin,
            child: Container(
              width: 60,
              height: 60,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: SweepGradient(
                  colors: [widget.color.withAlpha(0), widget.color],
                ),
              ),
              child: Padding(
                padding: const EdgeInsets.all(3.5),
                child: Container(
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: widget.isDark ? AppColors.darkCard : Colors.white,
                  ),
                  child: SizedBox(height: 20, width: 20),
                ),
              ),
            ),
          ),
          const SizedBox(height: 18),
          Text(
            widget.message,
            style: tt.displaySmall?.copyWith(fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 5),
          Text(
            "Please don't close this screen",
            style: tt.titleMedium?.copyWith(
              color: widget.isDark
                  ? AppColors.textSecDark
                  : AppColors.textSecLight,
            ),
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// SHARED HELPERS
// ─────────────────────────────────────────────────────────────────────────────
Widget _tf(
  BuildContext ctx,
  TextEditingController ctrl,
  bool isDark, {
  required String hint,
  required TextInputType keyboard,
  required List<TextInputFormatter> formatters,
  required int maxLen,
  Widget? suffix,
  TextStyle? style,
  bool obscure = false,
  void Function(String)? onChange,
}) => TextField(
  controller: ctrl,
  keyboardType: keyboard,
  obscureText: obscure,
  inputFormatters: formatters,
  maxLength: maxLen,
  onChanged: onChange,
  style: style,
  decoration: InputDecoration(
    hintText: hint,
    counterText: '',
    suffixIcon: suffix,
    filled: true,
    fillColor: isDark ? AppColors.darkSurface : AppColors.lightBg,

    border: OutlineInputBorder(
      borderRadius: BorderRadius.circular(14),
      borderSide: BorderSide(
        color: isDark ? AppColors.darkBorder : AppColors.lightBorder,
      ),
    ),
    enabledBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(14),
      borderSide: BorderSide(
        color: isDark ? AppColors.darkBorder : AppColors.lightBorder,
      ),
    ),
    focusedBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(14),
      borderSide: const BorderSide(color: AppColors.primary, width: 1.5),
    ),
    contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 16),
  ),
);

Widget _infoNote(BuildContext ctx, Color color, bool isDark, String text) =>
    Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 14),
      decoration: BoxDecoration(
        color: color.withAlpha(isDark ? 22 : 13),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: color.withAlpha(65)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(AppIcons.infoOutline, size: 20, color: color),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              text,
              style: Theme.of(ctx).textTheme.labelLarge?.copyWith(color: color),
            ),
          ),
        ],
      ),
    );

extension _DarkCtx on BuildContext {
  bool get isDark => Theme.of(this).brightness == Brightness.dark;
}

// Formatters
class _CardNumFmt extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(TextEditingValue o, TextEditingValue n) {
    final digits = n.text.replaceAll(' ', '');
    final buf = StringBuffer();
    for (int i = 0; i < digits.length; i++) {
      if (i > 0 && i % 4 == 0) buf.write('  ');
      buf.write(digits[i]);
    }
    final str = buf.toString();
    return n.copyWith(
      text: str,
      selection: TextSelection.collapsed(offset: str.length),
    );
  }
}

class _ExpiryFmt extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(TextEditingValue o, TextEditingValue n) {
    final digits = n.text.replaceAll('/', '').replaceAll(' ', '');
    if (digits.length > 4) return o;
    String result = digits;
    if (digits.length >= 3) {
      result = '${digits.substring(0, 2)} / ${digits.substring(2)}';
    }
    return n.copyWith(
      text: result,
      selection: TextSelection.collapsed(offset: result.length),
    );
  }
}
