import 'package:child/core/utils/extensions.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

// ---------------------------------------------------------------------------
// School Fee Models
// ---------------------------------------------------------------------------
enum FeeCategory {
  tuition,
  boarding,
  uniform,
  books,
  sports,
  excursion,
  lab,
  exam,
  pta,
  bus,
  library,
  medical,
  technology,
  other,
}

extension FeeCategoryX on FeeCategory {
  String get label {
    switch (this) {
      case FeeCategory.tuition:
        return 'School Fees';
      case FeeCategory.boarding:
        return 'Boarding';
      case FeeCategory.uniform:
        return 'Uniform & Kits';
      case FeeCategory.books:
        return 'Textbooks';
      case FeeCategory.sports:
        return 'Sports Levy';
      case FeeCategory.excursion:
        return 'Excursion';
      case FeeCategory.lab:
        return 'Lab Fees';
      case FeeCategory.exam:
        return 'Exam Fees';
      case FeeCategory.pta:
        return 'PTA Levy';
      case FeeCategory.bus:
        return 'School Bus';
      case FeeCategory.library:
        return 'Library';
      case FeeCategory.medical:
        return 'Medical';
      case FeeCategory.technology:
        return 'Tech Levy';
      case FeeCategory.other:
        return 'Other';
    }
  }

  Color get color {
    switch (this) {
      case FeeCategory.tuition:
        return const Color(0xFF7C3AED);
      case FeeCategory.boarding:
        return const Color(0xFF0EA5E9);
      case FeeCategory.uniform:
        return const Color(0xFF059669);
      case FeeCategory.books:
        return const Color(0xFFF59E0B);
      case FeeCategory.sports:
        return const Color(0xFFEF4444);
      case FeeCategory.excursion:
        return const Color(0xFF8B5CF6);
      case FeeCategory.lab:
        return const Color(0xFF0F766E);
      case FeeCategory.exam:
        return const Color(0xAAAB26AE);
      case FeeCategory.pta:
        return const Color(0xFFF97316);
      case FeeCategory.bus:
        return const Color(0xFF1565C0);
      case FeeCategory.library:
        return const Color(0xFF7C2D12);
      case FeeCategory.medical:
        return const Color(0xFFBE185D);
      case FeeCategory.technology:
        return const Color(0xFF1D4ED8);
      case FeeCategory.other:
        return const Color(0xFF6B7280);
    }
  }

  IconData get icon {
    switch (this) {
      case FeeCategory.tuition:
        return Icons.school_rounded;
      case FeeCategory.boarding:
        return Icons.hotel_rounded;
      case FeeCategory.uniform:
        return Icons.checkroom_rounded;
      case FeeCategory.books:
        return Icons.menu_book_rounded;
      case FeeCategory.sports:
        return Icons.sports_soccer_rounded;
      case FeeCategory.excursion:
        return Icons.directions_bus_rounded;
      case FeeCategory.lab:
        return Icons.science_rounded;
      case FeeCategory.exam:
        return Icons.assignment_rounded;
      case FeeCategory.pta:
        return Icons.groups_rounded;
      case FeeCategory.bus:
        return Icons.airport_shuttle_rounded;
      case FeeCategory.library:
        return Icons.local_library_rounded;
      case FeeCategory.medical:
        return Icons.medical_services_rounded;
      case FeeCategory.technology:
        return Icons.computer_rounded;
      case FeeCategory.other:
        return Icons.receipt_long_rounded;
    }
  }
}

class FeeLineItem extends Equatable {
  final String id;
  final FeeCategory category;
  final String description;
  final num amount;
  final String currency;
  final String dueDate;
  final String createdAt;

  String get processingSummary {
    final processingFee = 0.02 * amount + 100;
    return "2% of "
        "\u20A6${(amount).toStringAsFixed(2)} + \u20A6100 = \u20A6$processingFee";
  }

  num get totalWithOperations {
    final stampDuty = 50;
    final processingFee = 0.02 * amount + 100;
    return amount + processingFee + stampDuty;
  }

  String get formattedAmount => '${_sym(currency)}${amount.toStringAsFixed(2)}';

  const FeeLineItem({
    required this.id,
    required this.category,
    required this.description,
    required this.amount,
    this.currency = 'NGN',
    required this.createdAt,
    required this.dueDate,
  });

  @override
  List<Object?> get props => [id, amount];
}

enum AcademicTerm { first, second, third }

extension AcademicTermX on AcademicTerm {
  String get label {
    switch (this) {
      case AcademicTerm.first:
        return '1st Term';
      case AcademicTerm.second:
        return '2nd Term';
      case AcademicTerm.third:
        return '3rd Term';
    }
  }
}

class StudentInfo extends Equatable {
  final String id;
  final String fullName;
  final String admissionNumber;
  final String className;
  final String? section;
  final String? parentEmail;
  final String? parentPhone;
  final String? avatarInitials;

  const StudentInfo({
    required this.id,
    required this.fullName,
    required this.admissionNumber,
    required this.className,
    this.section,
    this.parentEmail,
    this.parentPhone,
    this.avatarInitials,
  });

  String get initials {
    if (avatarInitials != null) return avatarInitials!;
    final parts = fullName.trim().split(' ');
    if (parts.length >= 2) return '${parts[0][0]}${parts[1][0]}'.toUpperCase();
    return fullName.substring(0, 2).toUpperCase();
  }

  @override
  List<Object?> get props => [id, admissionNumber];
}

class SchoolInfo extends Equatable {
  final String name;
  final String address;
  final String? logoAsset;
  final String? motto;
  final Color primaryColor;

  const SchoolInfo({
    required this.name,
    required this.address,
    this.logoAsset,
    this.motto,
    this.primaryColor = const Color(0xFF7C3AED),
  });

  @override
  List<Object?> get props => [name];
}

String _sym(String c) {
  switch (c.toUpperCase()) {
    case 'NGN':
      return '₦';
    case 'GHS':
      return 'GH₵';
    case 'ZAR':
      return 'R';
    case 'KES':
      return 'KSh';
    case 'USD':
      return '\$';
    default:
      return c;
  }
}

final formatDate = DateFormat("MMMM dd, yyyy").format;

List<FeeLineItem> sampleFees = [
  FeeLineItem(
    id: 'FEE-001',
    category: FeeCategory.tuition,
    createdAt: DateFormat("MMMM dd, yyyy").format(DateTime.now()),
    description: 'Tuition Fee — 2nd Term',
    amount: 200,
    dueDate: DateFormat("MMMM dd, yyyy").format(DateTime.now()),
  ),
  FeeLineItem(
    id: 'FEE-019',
    category: FeeCategory.exam,
    createdAt: "02 Feb 2025",
    description: '1st Term unpaid exam fee',
    amount: 500,
    dueDate: formatDate(DateTime.now().subtract(Duration(days: 3))),
  ),
  FeeLineItem(
    id: 'FEE-002',
    category: FeeCategory.exam,
    createdAt: DateFormat("MMMM dd, yyyy").format(DateTime.now()),
    description: 'Mid-Term Assessment Fee',
    amount: 1200,
    dueDate: DateFormat("MMMM dd, yyyy").format(DateTime.now()),
  ),
  FeeLineItem(
    id: 'FEE-003',
    category: FeeCategory.pta,
    createdAt: "01 Feb 2025",
    description: 'PTA Development Levy',
    amount: 1300,
    dueDate: formatDate(DateTime.now().subtract(Duration(days: 4))),
  ),
  FeeLineItem(
    id: 'FEE-004',
    category: FeeCategory.sports,
    createdAt: DateFormat("MMMM dd, yyyy").format(DateTime.now()),
    description: 'Sports & Extra-Curricular',
    amount: 300,
    dueDate: formatDate(DateTime.now().add(Duration(days: 5))),
  ),
  FeeLineItem(
    id: 'FEE-005',
    category: FeeCategory.technology,
    createdAt: "01 Feb 2025",
    description: 'ICT & Technology Levy',
    amount: 200,
    dueDate: formatDate(DateTime.now().subtract(Duration(days: 3))),
  ),
  FeeLineItem(
    id: 'FEE-006',
    category: FeeCategory.library,
    createdAt: "01 Feb 2025",
    description: 'Library & Resource Fee',
    amount: 34000,
    dueDate: formatDate(DateTime.now().add(Duration(days: 3))),
  ),
];

// ---------------------------------------------------------------------------
// Payment Channels
// ---------------------------------------------------------------------------
enum PaymentChannel {
  card,
  bank,
  ussd,
  mobileMoney,
  qr,
  bankTransfer,
  applePay,
  eft,
  payAttitude,
}

extension PaymentChannelX on PaymentChannel {
  String get label {
    switch (this) {
      case PaymentChannel.card:
        return 'Debit / Credit Card';
      case PaymentChannel.bank:
        return 'Bank Account (Direct)';
      case PaymentChannel.ussd:
        return 'USSD';
      case PaymentChannel.mobileMoney:
        return 'Mobile Money';
      case PaymentChannel.qr:
        return 'QR Code';
      case PaymentChannel.bankTransfer:
        return 'Bank Transfer';
      case PaymentChannel.applePay:
        return 'Apple Pay';
      case PaymentChannel.eft:
        return 'EFT (South Africa)';
      case PaymentChannel.payAttitude:
        return 'PayAttitude';
    }
  }

  String get shortLabel {
    switch (this) {
      case PaymentChannel.card:
        return 'Card';
      case PaymentChannel.bank:
        return 'Bank';
      case PaymentChannel.ussd:
        return 'USSD';
      case PaymentChannel.mobileMoney:
        return 'MoMo';
      case PaymentChannel.qr:
        return 'QR';
      case PaymentChannel.bankTransfer:
        return 'Transfer';
      case PaymentChannel.applePay:
        return 'Apple Pay';
      case PaymentChannel.eft:
        return 'EFT';
      case PaymentChannel.payAttitude:
        return 'PayAttitude';
    }
  }

  String get subtitle {
    switch (this) {
      case PaymentChannel.card:
        return 'Visa · Mastercard · Verve · Amex';
      case PaymentChannel.bank:
        return 'Direct bank debit — Nigeria';
      case PaymentChannel.ussd:
        return '*737# · *919# · *822# · more';
      case PaymentChannel.mobileMoney:
        return 'MTN · Airtel · Vodafone · M-Pesa';
      case PaymentChannel.qr:
        return 'Scan-to-pay instantly';
      case PaymentChannel.bankTransfer:
        return 'Generate a virtual account';
      case PaymentChannel.applePay:
        return 'Face ID · Touch ID';
      case PaymentChannel.eft:
        return 'South African EFT payments';
      case PaymentChannel.payAttitude:
        return 'Pay with your phone number';
    }
  }

  String get apiKey {
    switch (this) {
      case PaymentChannel.card:
        return 'card';
      case PaymentChannel.bank:
        return 'bank';
      case PaymentChannel.ussd:
        return 'ussd';
      case PaymentChannel.mobileMoney:
        return 'mobile_money';
      case PaymentChannel.qr:
        return 'qr';
      case PaymentChannel.bankTransfer:
        return 'bank_transfer';
      case PaymentChannel.applePay:
        return 'apple_pay';
      case PaymentChannel.eft:
        return 'eft';
      case PaymentChannel.payAttitude:
        return 'payattitude';
    }
  }

  Color get color {
    switch (this) {
      case PaymentChannel.card:
        return const Color(0xFF4F46E5);
      case PaymentChannel.bank:
        return const Color(0xFF059669);
      case PaymentChannel.ussd:
        return const Color(0xFFD97706);
      case PaymentChannel.mobileMoney:
        return const Color(0xFF0EA5E9);
      case PaymentChannel.qr:
        return const Color(0xFF7C3AED);
      case PaymentChannel.bankTransfer:
        return const Color(0xFFE91E63);
      case PaymentChannel.applePay:
        return const Color(0xFF1C1C1E);
      case PaymentChannel.eft:
        return const Color(0xFF0F766E);
      case PaymentChannel.payAttitude:
        return const Color(0xFFDC2626);
    }
  }

  IconData get icon {
    switch (this) {
      case PaymentChannel.card:
        return Icons.credit_card_rounded;
      case PaymentChannel.bank:
        return Icons.account_balance_rounded;
      case PaymentChannel.ussd:
        return Icons.dialpad_rounded;
      case PaymentChannel.mobileMoney:
        return Icons.account_balance_wallet_rounded;
      case PaymentChannel.qr:
        return Icons.qr_code_scanner_rounded;
      case PaymentChannel.bankTransfer:
        return Icons.swap_horiz_rounded;
      case PaymentChannel.applePay:
        return Icons.phone_iphone_rounded;
      case PaymentChannel.eft:
        return Icons.account_tree_rounded;
      case PaymentChannel.payAttitude:
        return Icons.touch_app_rounded;
    }
  }

  bool get isInstant {
    switch (this) {
      case PaymentChannel.card:
      case PaymentChannel.applePay:
        return true;
      default:
        return false;
    }
  }

  String get processingTime {
    switch (this) {
      case PaymentChannel.card:
        return 'Instant';
      case PaymentChannel.bank:
        return 'Instant';
      case PaymentChannel.ussd:
        return '1–3 min';
      case PaymentChannel.mobileMoney:
        return '1–5 min';
      case PaymentChannel.qr:
        return '< 1 min';
      case PaymentChannel.bankTransfer:
        return '5–15 min';
      case PaymentChannel.applePay:
        return 'Instant';
      case PaymentChannel.eft:
        return '1–2 hours';
      case PaymentChannel.payAttitude:
        return '1–3 min';
    }
  }
}

// ---------------------------------------------------------------------------
// Card / Bank / USSD / MoMo details
// ---------------------------------------------------------------------------
class CardDetails extends Equatable {
  final String number;
  final String cvv;
  final String expiryMonth;
  final String expiryYear;
  final String? pin;

  const CardDetails({
    required this.number,
    required this.cvv,
    required this.expiryMonth,
    required this.expiryYear,
    this.pin,
  });

  Map<String, dynamic> toJson() => {
    'number': number.replaceAll(' ', ''),
    'cvv': cvv,
    'expiry_month': expiryMonth,
    'expiry_year': expiryYear,
  };

  String get brand {
    final d = number.replaceAll(' ', '');
    if (d.startsWith('4')) return 'Visa';
    if (d.startsWith('5') || d.startsWith('2')) return 'Mastercard';
    if (d.startsWith('6')) return 'Verve';
    if (d.startsWith('3')) return 'Amex';
    return '';
  }

  @override
  List<Object?> get props => [number, cvv, expiryMonth, expiryYear];
}

class BankDetails extends Equatable {
  final String code;
  final String accountNumber;
  final String? bankName;

  const BankDetails({
    required this.code,
    required this.accountNumber,
    this.bankName,
  });

  Map<String, dynamic> toJson() => {
    'code': code,
    'account_number': accountNumber,
  };

  @override
  List<Object?> get props => [code, accountNumber];
}

class UssdDetails extends Equatable {
  final String type;
  final String bankName;
  final String shortCode;

  const UssdDetails({
    required this.type,
    required this.bankName,
    required this.shortCode,
  });

  Map<String, dynamic> toJson() => {'type': type};

  @override
  List<Object?> get props => [type];
}

const List<UssdDetails> kUssdBanks = [
  UssdDetails(type: '737', bankName: 'GTBank', shortCode: '*737#'),
  UssdDetails(type: '770', bankName: 'Fidelity Bank', shortCode: '*770#'),
  UssdDetails(type: '822', bankName: 'Sterling Bank', shortCode: '*822#'),
  UssdDetails(type: '894', bankName: 'First Bank', shortCode: '*894#'),
  UssdDetails(type: '909', bankName: 'Stanbic IBTC', shortCode: '*909#'),
  UssdDetails(type: '919', bankName: 'UBA', shortCode: '*919#'),
  UssdDetails(type: '966', bankName: 'Zenith Bank', shortCode: '*966#'),
];

class MobileMoneyDetails extends Equatable {
  final String phone;
  final String provider;
  final String providerName;

  const MobileMoneyDetails({
    required this.phone,
    required this.provider,
    required this.providerName,
  });

  Map<String, dynamic> toJson() => {'phone': phone, 'provider': provider};

  @override
  List<Object?> get props => [phone, provider];
}

const List<Map<String, String>> kMoMoProviders = [
  {'code': 'mtn', 'name': 'MTN', 'country': 'Ghana · Kenya'},
  {'code': 'atl', 'name': 'Airtel', 'country': 'Ghana'},
  {'code': 'vod', 'name': 'Vodafone', 'country': 'Ghana'},
  {'code': 'mpesa', 'name': 'M-Pesa', 'country': 'Kenya'},
  {'code': 'orange', 'name': 'Orange', 'country': "Côte d'Ivoire"},
  {'code': 'wave', 'name': 'Wave', 'country': "Côte d'Ivoire"},
  {'code': 'mpesa_offline', 'name': 'M-Pesa Offline', 'country': 'Kenya'},
];

class QrDetails extends Equatable {
  final String provider;

  const QrDetails({required this.provider});

  Map<String, dynamic> toJson() => {'provider': provider};

  @override
  List<Object?> get props => [provider];
}

class BankTransferDetails extends Equatable {
  final String? accountExpiresAt;
  final String preferredBank,
      country,
      phone,
      lastName,
      firstName,
      middleName,
      email;

  const BankTransferDetails({
    this.preferredBank = "Paystack-Titan",
    this.email = "oghenevovwerho.eha@gmail.com",
    this.firstName = "Tobore",
    this.lastName = "Oghenevovwerho",
    this.middleName = "Sankara",
    this.phone = "09138497195",
    this.country = "NG",
    this.accountExpiresAt,
  });

  Map<String, dynamic> toJson() => {
    'account_expires_at':
        accountExpiresAt ??
        DateTime.now().add(Duration(minutes: 20)).toIso8601String(),
    "email": email,
    "first_name": firstName,
    "middle_name": middleName,
    "last_name": lastName,
    "phone": phone,
    "preferred_bank": preferredBank,
    "country": country,
  };

  @override
  List<Object?> get props => [accountExpiresAt];
}

class EftDetails extends Equatable {
  const EftDetails();

  Map<String, dynamic> toJson() => {};

  @override
  List<Object?> get props => [];
}

// ---------------------------------------------------------------------------
// Charge Request / Response
// ---------------------------------------------------------------------------
class ChargeRequest extends Equatable {
  final String email;
  final num amount;
  final String currency;
  final String reference;
  final PaymentChannel channel;
  final CardDetails? card;
  final BankDetails? bank;
  final UssdDetails? ussd;
  final MobileMoneyDetails? mobileMoney;
  final QrDetails? qr;
  final BankTransferDetails? bankTransfer;
  final EftDetails? eft;
  final Map<String, dynamic>? metadata;

  const ChargeRequest({
    required this.email,
    required this.amount,
    required this.currency,
    required this.reference,
    required this.channel,
    this.card,
    this.bank,
    this.ussd,
    this.mobileMoney,
    this.qr,
    this.bankTransfer,
    this.eft,
    this.metadata,
  });

  Map<String, dynamic> toJson() {
    final body = <String, dynamic>{
      'email': email,
      'amount': amount,
      'currency': currency,
      'reference': reference,
    };
    if (card != null) body['card'] = card!.toJson();
    if (bank != null) body['bank'] = bank!.toJson();
    if (ussd != null) body['ussd'] = ussd!.toJson();
    if (mobileMoney != null) body['mobile_money'] = mobileMoney!.toJson();
    if (qr != null) body['qr'] = qr!.toJson();
    if (bankTransfer != null) body['bank_transfer'] = bankTransfer!.toJson();
    if (metadata != null) body['metadata'] = metadata;
    return body;
  }

  @override
  List<Object?> get props => [email, amount, reference, channel];
}

enum ChargeStatus {
  success,
  sendPin,
  sendPhone,
  sendBirthday,
  sendOtp,
  sendAddress,
  payOffline,
  failed,
  pending,
  abandoned,
}

extension ChargeStatusX on ChargeStatus {
  static ChargeStatus fromString(String s) {
    switch (s) {
      case 'success':
        return ChargeStatus.success;
      case 'send_pin':
        return ChargeStatus.sendPin;
      case 'send_phone':
        return ChargeStatus.sendPhone;
      case 'send_birthday':
        return ChargeStatus.sendBirthday;
      case 'send_otp':
        return ChargeStatus.sendOtp;
      case 'send_address':
        return ChargeStatus.sendAddress;
      case 'pay_offline':
        return ChargeStatus.payOffline;
      case 'failed':
        return ChargeStatus.failed;
      case 'pending':
        return ChargeStatus.pending;
      default:
        return ChargeStatus.pending;
    }
  }
}

class ChargeResponse extends Equatable {
  final bool status;
  final String message;
  final ChargeStatus chargeStatus;
  final String reference;
  final String? displayText;
  final String? ussdCode;
  final String? qrImageData;
  final String? accountNumber;
  final String? bankName;
  final String? openUrl;
  final String? accountName;

  const ChargeResponse({
    required this.status,
    required this.message,
    required this.chargeStatus,
    required this.reference,
    this.displayText,
    this.openUrl,
    this.ussdCode,
    this.qrImageData,
    this.accountNumber,
    this.bankName,
    this.accountName,
  });

  factory ChargeResponse.fromJson(Map<String, dynamic> json) {
    "+++++++++++++++++++++++".print;
    json.print;
    "+++++++++++++++++++++++".print;
    final data = json['data'] as Map<String, dynamic>? ?? {};
    return ChargeResponse(
      status: json['status'] as bool? ?? false,
      message: data['message'] ?? json['message'] as String? ?? '',
      chargeStatus: ChargeStatusX.fromString(data['status'] as String? ?? ''),
      openUrl: json['data'] != null ? json['data']['url'] : null,
      reference: data['reference'] as String? ?? '',
      displayText: data['display_text'] as String?,
      ussdCode: data['ussd_code'] as String?,
      qrImageData: data['qr_code'] as String?,
      accountNumber:
          data['account_number'] ?? data['generated_account_number'] as String?,
      accountName: data['account_name'] as String?,
      bankName: data['bank'] != null
          ? data['bank']['name']
          : data['bank_name'] as String?,
    );
  }

  @override
  String toString() {
    return {
      'status': status,
      'message': message,
      'chargeStatus': chargeStatus,
      'reference': reference,
      'displayText': displayText,
      'ussdCode': ussdCode,
      'qrImageData': qrImageData,
      'accountNumber': accountNumber,
      'bankName': bankName,
      'accountName': accountName,
      'openUrl': openUrl,
    }.toString();
  }

  @override
  List<Object?> get props => [status, chargeStatus, reference];
}

class TransactionVerification extends Equatable {
  final bool status;
  final String message;
  final String txStatus;
  final int amount;
  final String currency;
  final String reference;
  final String? customerEmail;
  final String? channel;
  final String? paidAt;
  final Map<String, dynamic>? raw;

  const TransactionVerification({
    required this.status,
    required this.message,
    required this.txStatus,
    required this.amount,
    required this.currency,
    required this.reference,
    this.customerEmail,
    this.channel,
    this.paidAt,
    this.raw,
  });

  factory TransactionVerification.fromJson(Map<String, dynamic> json) {
    final data = json['data'] as Map<String, dynamic>? ?? {};
    final customer = data['customer'] as Map<String, dynamic>? ?? {};

    return TransactionVerification(
      status: json['status'] as bool? ?? false,
      message: data['message'] ?? json['message'] as String? ?? '',
      txStatus: data['status'] as String? ?? '',
      amount: data['amount'] as int? ?? 0,
      currency: data['currency'] as String? ?? 'NGN',
      reference: data['reference'] as String? ?? '',
      customerEmail: customer['email'] as String?,
      channel: data['channel'] as String?,
      paidAt: data['paid_at'] as String?,
      raw: json,
    );
  }

  bool get isSuccess => txStatus == 'success';

  @override
  List<Object?> get props => [status, txStatus, reference];
}

// Submit helpers
class SubmitPinRequest {
  final String reference;
  final String pin;

  const SubmitPinRequest({required this.reference, required this.pin});

  Map<String, dynamic> toJson() => {'reference': reference, 'pin': pin};
}

class SubmitOtpRequest {
  final String reference;
  final String otp;

  const SubmitOtpRequest({required this.reference, required this.otp});

  Map<String, dynamic> toJson() => {'reference': reference, 'otp': otp};
}

class SubmitBirthdayRequest {
  final String reference;
  final String birthday;

  const SubmitBirthdayRequest({
    required this.reference,
    required this.birthday,
  });

  Map<String, dynamic> toJson() => {
    'reference': reference,
    'birthday': birthday,
  };
}

class SubmitPhoneRequest {
  final String reference;
  final String phone;

  const SubmitPhoneRequest({required this.reference, required this.phone});

  Map<String, dynamic> toJson() => {'reference': reference, 'phone': phone};
}

class SubmitAddressRequest {
  final String reference;
  final String address;
  final String city;
  final String state;
  final String zipcode;

  const SubmitAddressRequest({
    required this.reference,
    required this.address,
    required this.city,
    required this.state,
    required this.zipcode,
  });

  Map<String, dynamic> toJson() => {
    'reference': reference,
    'address': address,
    'city': city,
    'state': state,
    'zipcode': zipcode,
  };
}

// Saved card
class SavedCard extends Equatable {
  final String authorizationCode;
  final String last4;
  final String expMonth;
  final String expYear;
  final String cardType;
  final String bank;
  final bool reusable;

  const SavedCard({
    required this.authorizationCode,
    required this.last4,
    required this.expMonth,
    required this.expYear,
    required this.cardType,
    required this.bank,
    required this.reusable,
  });

  factory SavedCard.fromJson(Map<String, dynamic> j) => SavedCard(
    authorizationCode: j['authorization_code'] as String? ?? '',
    last4: j['last4'] as String? ?? '',
    expMonth: j['exp_month'] as String? ?? '',
    expYear: j['exp_year'] as String? ?? '',
    cardType: j['card_type'] as String? ?? '',
    bank: j['bank'] as String? ?? '',
    reusable: j['reusable'] as bool? ?? false,
  );

  String get maskedNumber => '**** **** **** $last4';

  String get expiry => '$expMonth/$expYear';

  @override
  List<Object?> get props => [authorizationCode, last4];
}

class BaseBank extends Equatable {
  final String code, name;

  const BaseBank({required this.name, required this.code});

  @override
  List<Object?> get props => [name, code];

  String get initial {
    if (name.isEmpty) return "";
    return name.split(" ").map((word) => word[0]).join("").toUpperCase();
  }

  @override
  String toString() {
    return "$name: $code";
  }
}

class DirectDebitBank extends BaseBank {
  const DirectDebitBank({required super.name, required super.code});
}

//---------------------------------------------------------------------------
//Paystack Bank — from API
// ---------------------------------------------------------------------------
class PayStackBank extends BaseBank {
  final String id;
  final String? slug;
  final bool active;
  final bool ussd;
  final String? ussdTemplate;
  final String? longCode;
  final String country;
  final String currency;

  const PayStackBank({
    required this.id,
    required super.name,
    required super.code,
    this.slug,
    this.active = true,
    this.ussd = false,
    this.ussdTemplate,
    this.longCode,
    this.country = 'Nigeria',
    this.currency = 'NGN',
  });

  factory PayStackBank.fromJson(Map<String, dynamic> j) => PayStackBank(
    id: j['id']?.toString() ?? '',
    name: j['name'] as String? ?? '',
    code: j['code'] as String? ?? '',
    slug: j['slug'] as String?,
    active: j['active'] as bool? ?? true,
    ussd: j['ussd'] as bool? ?? false,
    ussdTemplate: j['ussd_template'] as String?,
    longCode: j['longcode'] as String?,
    country: j['country'] as String? ?? 'Nigeria',
    currency: j['currency'] as String? ?? 'NGN',
  );

  /// Derive the USSD short code from ussdTemplate e.g. "*737*" → "*737#"
  String? get shortCode {
    if (ussdTemplate == null) return null;
    final match = RegExp(r'\*(\d+)').firstMatch(ussdTemplate!);
    if (match != null) return '*${match.group(1)}#';
    return null;
  }

  /// UssdDetails from this bank — type is the numeric part e.g. "737"
  UssdDetails? toUssdDetails() {
    final tpl = ussdTemplate;
    if (tpl == null) return null;
    final match = RegExp(r'\*(\d+)').firstMatch(tpl);
    if (match == null) return null;
    return UssdDetails(
      type: match.group(1)!,
      bankName: name,
      shortCode: shortCode ?? '*${match.group(1)}#',
    );
  }

  @override
  List<Object?> get props => [id, code];

  @override
  String toString() {
    return {
      'id': '"$id"',
      'name': '"$name"',
      'code': '"$code"',
      'slug': '"$slug"',
      'active': '"$active"',
      'ussd': '"$ussd"',
      'ussdTemplate': '"$ussdTemplate"',
      'longCode': '"$longCode"',
      'country': '"$country"',
      'currency': '"$currency"',
    }.toString();
  }
}
