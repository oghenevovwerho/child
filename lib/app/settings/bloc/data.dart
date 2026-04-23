import 'package:child/core/theme/app_theme.dart';
import 'package:flutter/material.dart';
import 'package:uuid/uuid.dart';

// ── UUID generator (singleton) ────────────────────────────────────────────────
const _uuid = Uuid();

/// Generates a v4 UUID string. Used for new transaction references, session
/// IDs, and any locally-created record identifiers.
String generateId() => _uuid.v4();

/// Generates a short 8-character transaction reference (uppercase hex prefix).
String generateRef() => 'TXN-${_uuid.v4().substring(0, 8).toUpperCase()}';

// ── User / Auth ──────────────────────────────────────────────────────────────

enum AuthStatus { authenticated, unauthenticated, loading }

class UserModel {
  const UserModel({
    required this.id,
    required this.name,
    required this.email,
    required this.phone,
    required this.avatarInitials,
    required this.role,
    this.isPremium = false,
    this.isEmailVerified = false,
    this.isPhoneVerified = false,
    this.twoFactorEnabled = false,
    this.biometricEnabled = false,
    this.linkedChildIds = const [],
    this.schoolId,
  });

  final String id;
  final String name;
  final String email;
  final String phone;
  final String avatarInitials;
  final String role;
  final bool isPremium;
  final bool isEmailVerified;
  final bool isPhoneVerified;
  final bool twoFactorEnabled;
  final bool biometricEnabled;
  final List<String> linkedChildIds;
  final String? schoolId;
}

// ── School ───────────────────────────────────────────────────────────────────

class SchoolModel {
  const SchoolModel({
    required this.id,
    required this.name,
    required this.address,
    required this.city,
    required this.state,
    required this.country,
    required this.phone,
    required this.email,
    required this.website,
    required this.principalName,
    required this.type,
    required this.established,
    required this.totalStudents,
    required this.totalTeachers,
    required this.accreditation,
    required this.motto,
    this.logoInitials = 'SC',
    this.rating = 4.5,
    this.linkedChildIds = const [],
  });

  final String id;
  final String name;
  final String address;
  final String city;
  final String state;
  final String country;
  final String phone;
  final String email;
  final String website;
  final String principalName;
  final String type;
  final int established;
  final int totalStudents;
  final int totalTeachers;
  final String accreditation;
  final String motto;
  final String logoInitials;
  final double rating;
  final List<String> linkedChildIds;
}

// ── Child ─────────────────────────────────────────────────────────────────────

class ChildModel {
  const ChildModel({
    required this.id,
    required this.name,
    required this.age,
    required this.grade,
    required this.className,
    required this.schoolId,
    required this.admissionNo,
    required this.avatarInitials,
    required this.subjectColor,
    this.attendancePercent = 95.0,
    this.gpa = 3.8,
  });

  final String id;
  final String name;
  final int age;
  final String grade;
  final String className;
  final String schoolId;
  final String admissionNo;
  final String avatarInitials;
  final Color subjectColor;
  final double attendancePercent;
  final double gpa;
}

// ── Transactions ─────────────────────────────────────────────────────────────

enum TransactionType { credit, debit }

enum TransactionCategory {
  tuition,
  feeding,
  transport,
  uniform,
  books,
  exam,
  activity,
  other,
}

class TransactionModel {
  const TransactionModel({
    required this.id,
    required this.title,
    required this.description,
    required this.amount,
    required this.type,
    required this.category,
    required this.date,
    required this.childId,
    required this.status,
    this.reference,
  });

  final String id;
  final String title;
  final String description;
  final double amount;
  final TransactionType type;
  final TransactionCategory category;
  final DateTime date;
  final String childId;
  final String status;
  final String? reference;

  Color get categoryColor {
    switch (category) {
      case TransactionCategory.tuition:
        return AppColors.indigo;
      case TransactionCategory.feeding:
        return AppColors.emerald;
      case TransactionCategory.transport:
        return AppColors.sky;
      case TransactionCategory.uniform:
        return AppColors.violet;
      case TransactionCategory.books:
        return AppColors.orange;
      case TransactionCategory.exam:
        return AppColors.rose;
      case TransactionCategory.activity:
        return AppColors.amber;
      case TransactionCategory.other:
        return AppColors.primary;
    }
  }

  String get categoryLabel {
    switch (category) {
      case TransactionCategory.tuition:
        return 'Tuition';
      case TransactionCategory.feeding:
        return 'Feeding';
      case TransactionCategory.transport:
        return 'Transport';
      case TransactionCategory.uniform:
        return 'Uniform';
      case TransactionCategory.books:
        return 'Books';
      case TransactionCategory.exam:
        return 'Exam';
      case TransactionCategory.activity:
        return 'Activity';
      case TransactionCategory.other:
        return 'Other';
    }
  }
}

// ── Notification Settings ────────────────────────────────────────────────────

class NotificationSettings {
  const NotificationSettings({
    this.pushEnabled = true,
    this.emailEnabled = true,
    this.smsEnabled = false,
    this.paymentAlerts = true,
    this.attendanceAlerts = true,
    this.gradeAlerts = true,
    this.announcementAlerts = true,
    this.reminderAlerts = true,
  });

  final bool pushEnabled;
  final bool emailEnabled;
  final bool smsEnabled;
  final bool paymentAlerts;
  final bool attendanceAlerts;
  final bool gradeAlerts;
  final bool announcementAlerts;
  final bool reminderAlerts;

  NotificationSettings copyWith({
    bool? pushEnabled,
    bool? emailEnabled,
    bool? smsEnabled,
    bool? paymentAlerts,
    bool? attendanceAlerts,
    bool? gradeAlerts,
    bool? announcementAlerts,
    bool? reminderAlerts,
  }) {
    return NotificationSettings(
      pushEnabled: pushEnabled ?? this.pushEnabled,
      emailEnabled: emailEnabled ?? this.emailEnabled,
      smsEnabled: smsEnabled ?? this.smsEnabled,
      paymentAlerts: paymentAlerts ?? this.paymentAlerts,
      attendanceAlerts: attendanceAlerts ?? this.attendanceAlerts,
      gradeAlerts: gradeAlerts ?? this.gradeAlerts,
      announcementAlerts: announcementAlerts ?? this.announcementAlerts,
      reminderAlerts: reminderAlerts ?? this.reminderAlerts,
    );
  }
}

// ── Dummy Data ────────────────────────────────────────────────────────────────

abstract final class DummyData {
  static const currentUser = UserModel(
    id: 'u001',
    name: 'Adaeze Okafor',
    email: 'adaeze.okafor@gmail.com',
    phone: '+234 812 345 6789',
    avatarInitials: 'AO',
    role: 'Parent',
    isPremium: true,
    isEmailVerified: true,
    isPhoneVerified: false,
    twoFactorEnabled: true,
    biometricEnabled: true,
    linkedChildIds: ['c001', 'c002'],
    schoolId: 's001',
  );

  static const school = SchoolModel(
    id: 's001',
    name: 'Greenfield International Academy',
    address: '14 Adelabu Street, Surulere',
    city: 'Lagos',
    state: 'Lagos State',
    country: 'Nigeria',
    phone: '+234 1 234 5678',
    email: 'info@greenfieldacademy.edu.ng',
    website: 'www.greenfieldacademy.edu.ng',
    principalName: 'Dr. Chibuike Mensah',
    type: 'Private International',
    established: 2002,
    totalStudents: 1240,
    totalTeachers: 87,
    accreditation: 'WAEC · NECO · British Council',
    motto: 'Excellence in Learning, Character in Living',
    logoInitials: 'GA',
    rating: 4.8,
    linkedChildIds: ['c001', 'c002'],
  );

  static const children = [
    ChildModel(
      id: 'c001',
      name: 'Chukwuemeka Okafor',
      age: 12,
      grade: 'JSS 2',
      className: 'JSS 2 Gold',
      schoolId: 's001',
      admissionNo: 'GIA/2021/0847',
      avatarInitials: 'CO',
      subjectColor: AppColors.indigo,
      attendancePercent: 97.5,
      gpa: 4.1,
    ),
    ChildModel(
      id: 'c002',
      name: 'Adaora Okafor',
      age: 9,
      grade: 'Primary 4',
      className: 'Pry 4 Pearl',
      schoolId: 's001',
      admissionNo: 'GIA/2023/1102',
      avatarInitials: 'AO',
      subjectColor: AppColors.rose,
      attendancePercent: 93.2,
      gpa: 3.9,
    ),
  ];

  static final transactions = [
    TransactionModel(
      id: 't001',
      title: 'First Term Tuition',
      description: 'JSS 2 Gold - First Term 2024/2025',
      amount: 185000,
      type: TransactionType.debit,
      category: TransactionCategory.tuition,
      date: DateTime(2024, 9, 3),
      childId: 'c001',
      status: 'Completed',
      reference: 'TXN-20240903-A847',
    ),
    TransactionModel(
      id: 't002',
      title: 'School Feeding Sept',
      description: 'Monthly feeding fee - September',
      amount: 25000,
      type: TransactionType.debit,
      category: TransactionCategory.feeding,
      date: DateTime(2024, 9, 5),
      childId: 'c001',
      status: 'Completed',
      reference: 'TXN-20240905-F101',
    ),
    TransactionModel(
      id: 't003',
      title: 'Wallet Top-up',
      description: 'Bank transfer credited to wallet',
      amount: 300000,
      type: TransactionType.credit,
      category: TransactionCategory.other,
      date: DateTime(2024, 9, 1),
      childId: 'c001',
      status: 'Completed',
      reference: 'TXN-20240901-W200',
    ),
    TransactionModel(
      id: 't004',
      title: 'Pry 4 Pearl Tuition',
      description: 'Primary 4 Pearl - First Term 2024/2025',
      amount: 145000,
      type: TransactionType.debit,
      category: TransactionCategory.tuition,
      date: DateTime(2024, 9, 3),
      childId: 'c002',
      status: 'Completed',
      reference: 'TXN-20240903-B112',
    ),
    TransactionModel(
      id: 't005',
      title: 'Transport Subscription',
      description: 'Term bus pass - Surulere route',
      amount: 45000,
      type: TransactionType.debit,
      category: TransactionCategory.transport,
      date: DateTime(2024, 9, 4),
      childId: 'c001',
      status: 'Completed',
      reference: 'TXN-20240904-T055',
    ),
    TransactionModel(
      id: 't006',
      title: 'Exam Registration',
      description: 'WAEC mock registration fee',
      amount: 18500,
      type: TransactionType.debit,
      category: TransactionCategory.exam,
      date: DateTime(2024, 9, 10),
      childId: 'c001',
      status: 'Pending',
      reference: 'TXN-20240910-E033',
    ),
    TransactionModel(
      id: 't007',
      title: 'Activity Fee',
      description: 'Inter-school sports competition',
      amount: 12000,
      type: TransactionType.debit,
      category: TransactionCategory.activity,
      date: DateTime(2024, 9, 12),
      childId: 'c002',
      status: 'Completed',
      reference: 'TXN-20240912-AC07',
    ),
    TransactionModel(
      id: 't008',
      title: 'Uniform Purchase',
      description: '2x school uniform sets + PE kit',
      amount: 32000,
      type: TransactionType.debit,
      category: TransactionCategory.uniform,
      date: DateTime(2024, 8, 28),
      childId: 'c002',
      status: 'Completed',
      reference: 'TXN-20240828-U014',
    ),
    TransactionModel(
      id: 't009',
      title: 'Wallet Top-up',
      description: 'Bank transfer credited to wallet',
      amount: 100000,
      type: TransactionType.credit,
      category: TransactionCategory.other,
      date: DateTime(2024, 8, 25),
      childId: 'c001',
      status: 'Completed',
      reference: 'TXN-20240825-W195',
    ),
    TransactionModel(
      id: 't010',
      title: 'Textbooks Bundle',
      description: 'JSS2 core textbooks + workbooks',
      amount: 28500,
      type: TransactionType.debit,
      category: TransactionCategory.books,
      date: DateTime(2024, 8, 20),
      childId: 'c001',
      status: 'Completed',
      reference: 'TXN-20240820-BK09',
    ),
  ];
}
