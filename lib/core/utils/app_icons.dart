import 'dart:io';

import 'package:fluentui_system_icons/fluentui_system_icons.dart';
import 'package:flutter/material.dart';

// All icons use FluentUI by default.
// Fluent has Filled + Regular variants — we use Filled for active/selected
// and Regular for inactive/outline states, matching the Fluent design language.
class AppIcons {
  AppIcons._();

  //Subject icons
  static const IconData mathFilled = FluentIcons.calculator_24_filled;
  static const IconData scienceFilled = FluentIcons.beaker_24_filled;
  static const IconData englishFilled = FluentIcons.book_24_filled;
  static const IconData historyFilled = FluentIcons.history_24_filled;
  static const IconData artFilled = FluentIcons.color_24_filled;
  static const IconData peFilled = FluentIcons.sport_soccer_24_filled;
  static const IconData mathRegular = FluentIcons.calculator_24_regular;
  static const IconData scienceRegular = FluentIcons.beaker_24_regular;
  static const IconData englishRegular = FluentIcons.book_24_regular;
  static const IconData historyRegular = FluentIcons.history_24_regular;
  static const IconData artRegular = FluentIcons.color_24_regular;
  static const IconData peRegular = FluentIcons.sport_soccer_24_regular;

  // Navigation
  static const IconData homeOutlined = FluentIcons.home_24_regular;
  static const IconData dashboard = FluentIcons.grid_24_filled;
  static const IconData subjects = FluentIcons.book_24_filled;
  static const IconData subjectsOut = FluentIcons.book_24_regular;
  static const IconData assignments = FluentIcons.clipboard_task_24_filled;
  static const IconData assignmentsOut = FluentIcons.clipboard_task_24_regular;
  static const IconData gradesOut = Icons.bar_chart_rounded;
  static const IconData grades = Icons.bar_chart_rounded;
  static const IconData schedule = FluentIcons.calendar_ltr_24_filled;
  static const IconData scheduleOut = FluentIcons.calendar_ltr_24_regular;
  static const IconData profile = FluentIcons.person_circle_24_filled;
  static const IconData profileOut = FluentIcons.person_circle_24_regular;

  // Actions
  static const IconData notifications = FluentIcons.alert_24_filled;
  static const IconData notificationsOut = FluentIcons.alert_24_regular;
  static const IconData settings = FluentIcons.settings_24_filled;
  static const IconData settingsOut = FluentIcons.settings_24_regular;
  static const IconData search = FluentIcons.search_24_regular;
  static const IconData add = FluentIcons.add_24_filled;
  static const IconData edit = FluentIcons.edit_24_filled;
  static const IconData delete = FluentIcons.delete_24_filled;
  static const IconData download = FluentIcons.arrow_download_24_regular;
  static const IconData upload = FluentIcons.arrow_upload_24_regular;
  static const IconData attach = FluentIcons.attach_24_regular;
  static const IconData link = FluentIcons.link_24_regular;
  static const IconData copy = FluentIcons.copy_24_regular;
  static const IconData filter = FluentIcons.filter_24_regular;
  static const IconData more = FluentIcons.more_horizontal_24_regular;
  static const IconData moreVertical = FluentIcons.more_vertical_24_regular;
  static const IconData refresh = FluentIcons.arrow_sync_24_regular;
  static const IconData close = FluentIcons.dismiss_24_regular;
  static const IconData forward = FluentIcons.arrow_right_24_regular;
  static const IconData chevronRight = FluentIcons.chevron_right_24_regular;
  static const IconData chevronDown = FluentIcons.chevron_down_24_regular;

  // Status
  static const IconData checkmark = FluentIcons.checkmark_24_filled;
  static const IconData checkCircle = FluentIcons.checkmark_circle_24_filled;
  static const IconData info = FluentIcons.info_24_filled;
  static const IconData warning = FluentIcons.warning_24_filled;
  static const IconData error = FluentIcons.dismiss_circle_24_filled;
  static const IconData success = FluentIcons.checkmark_circle_24_filled;
  static const IconData lock = FluentIcons.lock_closed_24_filled;
  static const IconData lockOpen = FluentIcons.lock_open_24_filled;
  static const IconData eye = FluentIcons.eye_24_filled;
  static const IconData eyeOff = FluentIcons.eye_off_24_filled;

  // Theme
  static const IconData darkMode = FluentIcons.weather_moon_24_filled;
  static const IconData lightMode = FluentIcons.weather_sunny_24_filled;
  static const IconData systemMode = FluentIcons.phone_24_regular;

  // Academic
  static const IconData trophy = FluentIcons.trophy_24_filled;
  static const IconData starFilled = FluentIcons.star_24_filled;
  static const IconData star = FluentIcons.star_24_regular;
  static const IconData report = FluentIcons.document_bullet_list_24_filled;
  static const IconData teacher = FluentIcons.person_board_24_filled;
  static const IconData student = FluentIcons.hat_graduation_24_filled;
  static const IconData classroom = FluentIcons.building_24_filled;
  static const IconData performance = FluentIcons.chart_multiple_24_filled;
  static const IconData attendance = FluentIcons.person_available_24_filled;
  static const IconData calculator = FluentIcons.calculator_24_filled;
  static const IconData calendar = FluentIcons.calendar_24_filled;
  static const IconData clock = FluentIcons.clock_24_filled;
  static const IconData clockOut = FluentIcons.clock_24_regular;
  static const IconData flag = FluentIcons.flag_24_filled;
  static const IconData flagOut = FluentIcons.flag_24_regular;
  static const IconData pin = FluentIcons.pin_24_filled;
  static const IconData pinOut = FluentIcons.pin_24_regular;
  static const IconData target = FluentIcons.target_24_filled;
  static const IconData sparkle = FluentIcons.sparkle_24_filled;
  static const IconData fire = FluentIcons.fire_24_filled;
  static const IconData lightning = FluentIcons.flash_24_filled;

  // Subjects
  static const IconData math = FluentIcons.calculator_24_filled;
  static const IconData science = FluentIcons.molecule_24_filled;
  static const IconData english = FluentIcons.book_open_24_filled;
  static const IconData history = FluentIcons.history_24_filled;
  static const IconData art = FluentIcons.paint_brush_24_filled;
  static const IconData pe = FluentIcons.run_24_filled;

  // Communication
  static const IconData chat = FluentIcons.chat_24_filled;
  static const IconData mail = FluentIcons.mail_24_filled;
  static const IconData phone = FluentIcons.call_24_filled;
  static const IconData camera = FluentIcons.camera_24_filled;
  static const IconData image = FluentIcons.image_24_filled;

  // Misc
  static const IconData location = FluentIcons.location_24_filled;
  static const IconData time = FluentIcons.timer_24_filled;
  static const IconData person = FluentIcons.person_24_filled;
  static const IconData personOut = FluentIcons.person_24_regular;
  static const IconData group = FluentIcons.people_24_filled;
  static const IconData shield = FluentIcons.shield_24_filled;
  static const IconData globe = FluentIcons.globe_24_regular;
  static const IconData signOut = FluentIcons.sign_out_24_regular;
  static const IconData apps = FluentIcons.apps_24_filled;

  static const IconData streak = FluentIcons.fire_24_filled;
  static const IconData streakRegular = FluentIcons.fire_24_regular;
  static const IconData xp = FluentIcons.sparkle_24_filled;
  static const IconData level = FluentIcons.hat_graduation_24_filled;
  static const IconData bolt = FluentIcons.flash_24_filled;
  static const IconData boltRegular = FluentIcons.flash_24_regular;

  static const IconData chart = FluentIcons.data_bar_vertical_24_regular;
  static const IconData chartFilled = FluentIcons.data_bar_vertical_24_filled;
  static const IconData assignment =
      FluentIcons.clipboard_task_list_rtl_24_regular;
  static const IconData assignmentFilled =
      FluentIcons.clipboard_task_list_rtl_24_filled;
  static const IconData bookOpen = FluentIcons.book_open_24_regular;
  static const IconData bookOpenFilled = FluentIcons.book_open_24_filled;
  static const IconData tune = FluentIcons.options_24_regular;
  static const IconData tuneFilled = FluentIcons.options_24_filled;
  static const IconData gridView = FluentIcons.grid_24_regular;
  static const IconData gridViewFilled = FluentIcons.grid_24_filled;
  static const IconData listView = FluentIcons.text_bullet_list_24_regular;
  static const IconData listViewFilled = FluentIcons.text_bullet_list_24_filled;

  static bool get _isIOS => Platform.isIOS;

  // Navigation
  static IconData get home =>
      _isIOS ? FluentIcons.home_24_regular : FluentIcons.home_24_regular;

  static IconData get homeFilled =>
      _isIOS ? FluentIcons.home_24_filled : FluentIcons.home_24_filled;

  // Payment
  static IconData get payments => FluentIcons.payment_32_regular;

  static IconData get paymentFilled => FluentIcons.payment_32_filled;

  static IconData get card => FluentIcons.card_ui_24_regular;

  static IconData get cardFilled => FluentIcons.card_ui_24_filled;

  static IconData get bank => FluentIcons.building_bank_24_regular;

  static IconData get bankFilled => FluentIcons.building_bank_24_filled;

  static IconData get wallet => FluentIcons.wallet_24_regular;

  static IconData get walletFilled => FluentIcons.wallet_24_filled;

  static IconData get money => FluentIcons.money_24_regular;

  static IconData get moneyFilled => FluentIcons.money_24_filled;

  static IconData get transfer => FluentIcons.arrow_swap_24_regular;

  static IconData get transferFilled => FluentIcons.arrow_swap_24_filled;

  static IconData get qrCode => FluentIcons.qr_code_24_regular;

  static IconData get qrCodeFilled => FluentIcons.qr_code_24_filled;

  static IconData get phoneFilled => FluentIcons.phone_24_filled;

  static IconData get applePay => FluentIcons.phone_24_regular;

  static IconData get eft => FluentIcons.arrow_routing_24_regular;

  //from payment
  // Actions
  static IconData get check => FluentIcons.checkmark_24_regular;

  static IconData get checkFilled => FluentIcons.checkmark_circle_24_filled;

  static IconData get back => _isIOS
      ? FluentIcons.chevron_left_24_regular
      : FluentIcons.arrow_left_24_regular;

  static IconData get share => _isIOS
      ? FluentIcons.share_ios_24_regular
      : FluentIcons.share_android_24_regular;

  static IconData get lockFilled => FluentIcons.lock_closed_24_filled;

  static IconData get shieldFilled => FluentIcons.shield_24_filled;

  static IconData get loading => FluentIcons.arrow_sync_24_regular;

  // Content
  static IconData get personFilled => FluentIcons.person_24_filled;

  static IconData get mailFilled => FluentIcons.mail_24_filled;

  static IconData get chevronUp => FluentIcons.chevron_up_24_regular;

  static IconData get receipt => FluentIcons.receipt_24_regular;

  static IconData get receiptFilled => FluentIcons.receipt_24_filled;

  static IconData get settingsFilled => FluentIcons.settings_24_filled;

  static IconData get sparkleFilled => FluentIcons.sparkle_24_filled;

  static IconData get arrowBack => FluentIcons.arrow_left_24_regular;

  static IconData get arrowBackIos => FluentIcons.chevron_left_24_regular;

  static IconData get school => FluentIcons.hat_graduation_24_regular;

  static IconData get schoolFilled => FluentIcons.hat_graduation_24_filled;

  // Extended school / payment icons
  static IconData get sms => FluentIcons.chat_bubbles_question_24_regular;

  static IconData get cake => FluentIcons.dust_24_regular;

  static IconData get visibility => FluentIcons.eye_24_regular;

  static IconData get visibilityOff => FluentIcons.eye_off_24_regular;

  static IconData get checkCircleFill => FluentIcons.checkmark_circle_24_filled;

  static IconData get radioOff => FluentIcons.radio_button_24_regular;

  static IconData get expandLess => FluentIcons.chevron_up_24_regular;

  static IconData get expandMore => FluentIcons.chevron_down_24_regular;

  static IconData get pending => FluentIcons.clock_24_regular;

  static IconData get supportAgent => FluentIcons.person_support_24_regular;

  static IconData get home2 => FluentIcons.home_24_filled;

  static IconData get dialpad => FluentIcons.dialpad_24_regular;

  static IconData get dialpadFilled => FluentIcons.dialpad_24_filled;

  static IconData get swap => FluentIcons.arrow_swap_24_regular;

  static IconData get swapFilled => FluentIcons.arrow_swap_24_filled;

  static IconData get phoneIphone => FluentIcons.phone_24_regular;

  static IconData get accountTree => FluentIcons.flowchart_24_regular;

  static IconData get touchApp => FluentIcons.tap_single_24_regular;

  static IconData get school2 => FluentIcons.hat_graduation_24_filled;

  static IconData get receipt2 => FluentIcons.receipt_24_filled;

  static IconData get infoOutline => FluentIcons.info_24_regular;

  static IconData get qrScanner => FluentIcons.qr_code_24_regular;

  static IconData get creditCard => FluentIcons.card_ui_24_regular;

  static IconData get accountBalance => FluentIcons.building_bank_24_regular;

  static IconData get swap2 => FluentIcons.arrow_swap_24_regular;

  static IconData get calendarToday => FluentIcons.calendar_today_24_regular;

  static IconData get groups => FluentIcons.people_24_regular;

  static IconData get person2 => FluentIcons.person_24_regular;

  static IconData get mailOutline => FluentIcons.mail_24_regular;

  // From here up is for payment

  //for tasks screen
  static const IconData homeActive = FluentIcons.home_24_filled;
  static const IconData homeInactive = FluentIcons.home_24_regular;

  static const IconData subjectsActive = FluentIcons.book_24_filled;
  static const IconData subjectsInactive = FluentIcons.book_24_regular;

  static const IconData assignmentsActive =
      FluentIcons.clipboard_task_24_filled;
  static const IconData assignmentsInactive =
      FluentIcons.clipboard_task_24_regular;

  static const IconData profileActive = FluentIcons.person_24_filled;
  static const IconData profileInactive = FluentIcons.person_24_regular;

  static const IconData progressActive =
      FluentIcons.data_bar_vertical_24_filled;
  static const IconData progressInactive =
      FluentIcons.data_bar_vertical_24_regular;

  // ── Actions ──────────────────────────────────────────────────────
  static const IconData searchFilled = FluentIcons.search_24_filled;
  static const IconData filterFilled = FluentIcons.filter_24_filled;
  static const IconData notification = FluentIcons.alert_24_regular;
  static const IconData notificationFilled = FluentIcons.alert_24_filled;

  static const IconData trophyRegular = FluentIcons.trophy_24_regular;
  static const IconData checkmarkRegular =
      FluentIcons.checkmark_circle_24_regular;
  static const IconData clockFilled = FluentIcons.clock_24_filled;
  static const IconData calendarFilled = FluentIcons.calendar_24_filled;
  static const IconData people = FluentIcons.people_24_regular;
  static const IconData peopleFilled = FluentIcons.people_24_filled;

  // ── Subjects ──────────────────────────────────────────────────────────────
  static const IconData music = FluentIcons.music_note_2_24_regular;
  static const IconData musicFilled = FluentIcons.music_note_2_24_filled;

  // ── Theme ─────────────────────────────────────────────────────────────────
  static const IconData darkModeFilled = FluentIcons.weather_moon_24_filled;
  static const IconData lightModeFilled = FluentIcons.weather_sunny_24_filled;

  // ── Misc ─────────────────────────────────────────────────────────────────
  static const IconData scheduleFilled = FluentIcons.timer_24_filled;
  static const IconData personOutline = FluentIcons.person_24_regular;

  // ── Task status & priority ────────────────────────────────────────────────
  static const IconData today = FluentIcons.calendar_today_24_regular;
  static const IconData todayFilled = FluentIcons.calendar_today_24_filled;
  static const IconData warningRegular = FluentIcons.warning_24_regular;
  static const IconData listAlt = FluentIcons.clipboard_bullet_list_20_regular;
  static const IconData priorityHigh = FluentIcons.arrow_up_24_filled;
  static const IconData priorityMedium = FluentIcons.subtract_24_regular;
  static const IconData priorityLow = FluentIcons.arrow_down_24_filled;
  static const IconData priorityUrgent = FluentIcons.alert_urgent_24_filled;

  static const settingsActive = FluentIcons.settings_24_filled;
  static const settingsInactive = FluentIcons.settings_24_regular;
  static const personActive = FluentIcons.person_24_filled;
  static const personInactive = FluentIcons.person_24_regular;
  static const walletActive = FluentIcons.wallet_24_filled;
  static const walletInactive = FluentIcons.wallet_24_regular;
  static const schoolActive = FluentIcons.building_bank_24_filled;
  static const schoolInactive = FluentIcons.building_bank_24_regular;

  // Auth
  static const fingerprint = FluentIcons.fingerprint_24_filled;
  static const shieldOutline = FluentIcons.shield_24_regular;
  static const key = FluentIcons.key_24_filled;
  static const twoFactor = FluentIcons.phone_key_24_filled;
  static const logout = FluentIcons.sign_out_24_filled;
  static const login =
      FluentIcons.person_24_regular; //in the absence of sign in

  // Profile & Account
  static const peopleFill = FluentIcons.people_team_24_filled;
  static const child = FluentIcons.people_community_24_filled;
  static const avatar = FluentIcons.person_circle_24_filled;
  static const badge = FluentIcons.badge_24_filled;
  static const verified = FluentIcons.checkmark_circle_24_filled;

  // School
  static const schoolOutline = FluentIcons.building_bank_24_regular;
  static const building = FluentIcons.building_24_filled;
  static const certificate = FluentIcons.certificate_24_filled;
  static const book = FluentIcons.book_24_filled;
  static const class_ = FluentIcons.class_24_filled;
  static const starOutline = FluentIcons.star_24_regular;
  static const linkExternal = FluentIcons.open_24_filled;

  // Transactions & Finance
  static const transaction = FluentIcons.arrow_swap_24_filled;
  static const moneyIn = FluentIcons.arrow_down_24_filled;
  static const moneyOut = FluentIcons.arrow_up_24_filled;
  static const gift = FluentIcons.gift_24_filled;

  // Settings misc
  static const notificationOff = FluentIcons.alert_off_24_filled;
  static const theme = FluentIcons.dark_theme_24_filled;
  static const language = FluentIcons.translate_24_filled;
  static const privacy = FluentIcons.eye_off_24_filled;
  static const help = FluentIcons.question_circle_24_filled;
  static const feedback = FluentIcons.chat_bubbles_question_24_filled;
  static const rate = FluentIcons.star_emphasis_24_filled;
  static const terms = FluentIcons.document_text_24_filled;
  static const trash = FluentIcons.delete_24_filled;
  static const mapPin = FluentIcons.map_24_filled;

  static IconData get scheduleActive => FluentIcons.calendar_ltr_24_filled;

  static IconData get gradesActive => FluentIcons.badge_24_filled;
  static IconData get timetable => FluentIcons.grid_24_regular;
  static IconData get timetableFilled => FluentIcons.grid_24_filled;
  static IconData get clockRegular => FluentIcons.clock_24_regular;
  static IconData get event => FluentIcons.calendar_star_24_regular;
  static IconData get eventFilled => FluentIcons.calendar_star_24_filled;

  static IconData get addFilled => FluentIcons.add_circle_24_filled;
  static IconData get bell => FluentIcons.alert_24_regular;
  static IconData get bellFilled => FluentIcons.alert_24_filled;
  static IconData get bellOff => FluentIcons.alert_off_24_regular;
  static IconData get chevronLeft => FluentIcons.chevron_left_24_regular;

  // Subjects
  static IconData get arts => FluentIcons.paint_brush_24_regular;
  static IconData get civic => FluentIcons.flag_24_regular;
  static IconData get technology => FluentIcons.laptop_24_regular;
  static IconData get religion => FluentIcons.heart_24_regular;
  static IconData get homeEcon => FluentIcons.food_24_regular;

  // Events
  static IconData get exam => FluentIcons.task_list_ltr_24_regular;
  static IconData get holiday => FluentIcons.beach_24_regular;
  static IconData get sports => FluentIcons.sport_24_regular;
  static IconData get cultural => FluentIcons.diversity_24_regular;
  static IconData get ptm => FluentIcons.people_24_regular;
  static IconData get trip => FluentIcons.vehicle_bus_24_regular;
  static IconData get assembly => FluentIcons.people_community_24_regular;
  static IconData get deadline => FluentIcons.clock_alarm_24_regular;

  // Misc
  static IconData get door => FluentIcons.door_28_regular;
  static IconData get timeAndDate => FluentIcons.calendar_clock_24_regular;
}
