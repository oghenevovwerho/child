// import 'dart:io';
// import 'package:fluentui_system_icons/fluentui_system_icons.dart';
// import 'package:flutter/widgets.dart';
//
// class AppIcons {
//   AppIcons._();
//
//   static bool get _isIOS => Platform.isIOS;
//
//   // Navigation
//   static IconData get home =>
//       _isIOS ? FluentIcons.home_24_regular : FluentIcons.home_24_regular;
//   static IconData get homeFilled =>
//       _isIOS ? FluentIcons.home_24_filled : FluentIcons.home_24_filled;
//
//   // Payment
//   static IconData get payment => FluentIcons.payment_24_regular;
//   static IconData get paymentFilled => FluentIcons.payment_24_filled;
//   static IconData get card => FluentIcons.card_ui_24_regular;
//   static IconData get cardFilled => FluentIcons.card_ui_24_filled;
//   static IconData get bank => FluentIcons.building_bank_24_regular;
//   static IconData get bankFilled => FluentIcons.building_bank_24_filled;
//   static IconData get wallet => FluentIcons.wallet_24_regular;
//   static IconData get walletFilled => FluentIcons.wallet_24_filled;
//   static IconData get money => FluentIcons.money_24_regular;
//   static IconData get moneyFilled => FluentIcons.money_24_filled;
//   static IconData get transfer =>
//       FluentIcons.arrow_swap_24_regular;
//   static IconData get transferFilled =>
//       FluentIcons.arrow_swap_24_filled;
//   static IconData get qrCode => FluentIcons.qr_code_24_regular;
//   static IconData get qrCodeFilled => FluentIcons.qr_code_24_filled;
//   static IconData get phone => FluentIcons.phone_24_regular;
//   static IconData get phoneFilled => FluentIcons.phone_24_filled;
//   static IconData get applePay => FluentIcons.phone_24_regular;
//   static IconData get eft => FluentIcons.arrow_routing_24_regular;
//
//   // Actions
//   static IconData get add => FluentIcons.add_24_regular;
//   static IconData get close => FluentIcons.dismiss_24_regular;
//   static IconData get check => FluentIcons.checkmark_24_regular;
//   static IconData get checkFilled => FluentIcons.checkmark_circle_24_filled;
//   static IconData get back =>
//       _isIOS ? FluentIcons.chevron_left_24_regular : FluentIcons.arrow_left_24_regular;
//   static IconData get edit => FluentIcons.edit_24_regular;
//   static IconData get delete => FluentIcons.delete_24_regular;
//   static IconData get copy => FluentIcons.copy_24_regular;
//   static IconData get share => _isIOS
//       ? FluentIcons.share_ios_24_regular
//       : FluentIcons.share_android_24_regular;
//   static IconData get lock => FluentIcons.lock_closed_24_regular;
//   static IconData get lockFilled => FluentIcons.lock_closed_24_filled;
//   static IconData get shield => FluentIcons.shield_24_regular;
//   static IconData get shieldFilled => FluentIcons.shield_24_filled;
//   static IconData get info => FluentIcons.info_24_regular;
//   static IconData get warning => FluentIcons.warning_24_regular;
//   static IconData get error => FluentIcons.error_circle_24_regular;
//   static IconData get success => FluentIcons.checkmark_circle_24_regular;
//   static IconData get loading => FluentIcons.arrow_sync_24_regular;
//
//   // Content
//   static IconData get person => FluentIcons.person_24_regular;
//   static IconData get personFilled => FluentIcons.person_24_filled;
//   static IconData get mail => FluentIcons.mail_24_regular;
//   static IconData get mailFilled => FluentIcons.mail_24_filled;
//   static IconData get eye => FluentIcons.eye_24_regular;
//   static IconData get eyeOff => FluentIcons.eye_off_24_regular;
//   static IconData get chevronRight => FluentIcons.chevron_right_24_regular;
//   static IconData get chevronDown => FluentIcons.chevron_down_24_regular;
//   static IconData get chevronUp => FluentIcons.chevron_up_24_regular;
//   static IconData get star => FluentIcons.star_24_regular;
//   static IconData get starFilled => FluentIcons.star_24_filled;
//   static IconData get history => FluentIcons.history_24_regular;
//   static IconData get historyFilled => FluentIcons.history_24_filled;
//   static IconData get receipt => FluentIcons.receipt_24_regular;
//   static IconData get receiptFilled => FluentIcons.receipt_24_filled;
//   static IconData get settings => FluentIcons.settings_24_regular;
//   static IconData get settingsFilled => FluentIcons.settings_24_filled;
//   static IconData get sparkle => FluentIcons.sparkle_24_regular;
//   static IconData get sparkleFilled => FluentIcons.sparkle_24_filled;
// }
//
//   // Extended school / payment icons
//   static IconData get school          => FluentIcons.hat_graduation_24_regular;
//   static IconData get schoolFilled    => FluentIcons.hat_graduation_24_filled;
//   static IconData get pin             => FluentIcons.number_symbol_24_regular;
//   static IconData get sms             => FluentIcons.chat_bubbles_question_24_regular;
//   static IconData get cake            => FluentIcons.dust_24_regular;
//   static IconData get visibility      => FluentIcons.eye_24_regular;
//   static IconData get visibilityOff   => FluentIcons.eye_off_24_regular;
//   static IconData get checkCircle     => FluentIcons.checkmark_circle_24_regular;
//   static IconData get checkCircleFill => FluentIcons.checkmark_circle_24_filled;
//   static IconData get radioOff        => FluentIcons.radio_button_24_regular;
//   static IconData get expandLess      => FluentIcons.chevron_up_24_regular;
//   static IconData get expandMore      => FluentIcons.chevron_down_24_regular;
//   static IconData get pending         => FluentIcons.clock_24_regular;
//   static IconData get refresh         => FluentIcons.arrow_counterclockwise_24_regular;
//   static IconData get download        => FluentIcons.arrow_download_24_regular;
//   static IconData get supportAgent    => FluentIcons.person_support_24_regular;
//   static IconData get home2           => FluentIcons.home_24_filled;
//   static IconData get dialpad         => FluentIcons.dialpad_24_regular;
//   static IconData get dialpadFilled   => FluentIcons.dialpad_24_filled;
//   static IconData get swap            => FluentIcons.arrow_swap_24_regular;
//   static IconData get swapFilled      => FluentIcons.arrow_swap_24_filled;
//   static IconData get phoneIphone     => FluentIcons.phone_24_regular;
//   static IconData get accountTree     => FluentIcons.flowchart_24_regular;
//   static IconData get touchApp        => FluentIcons.hand_tap_24_regular;
//   static IconData get arrowBack       => FluentIcons.arrow_left_24_regular;
//   static IconData get arrowBackIos    => FluentIcons.chevron_left_24_regular;
//   static IconData get school2         => FluentIcons.hat_graduation_24_filled;
//   static IconData get receipt2        => FluentIcons.receipt_24_filled;
//   static IconData get infoOutline     => FluentIcons.info_24_regular;
//   static IconData get qrScanner       => FluentIcons.qr_code_24_regular;
//   static IconData get creditCard      => FluentIcons.card_ui_24_regular;
//   static IconData get accountBalance  => FluentIcons.building_bank_24_regular;
//   static IconData get swap2           => FluentIcons.arrow_swap_24_regular;
//   static IconData get calendarToday   => FluentIcons.calendar_today_24_regular;
//   static IconData get groups          => FluentIcons.people_24_regular;
//   static IconData get person2         => FluentIcons.person_24_regular;
//   static IconData get mailOutline     => FluentIcons.mail_24_regular;
