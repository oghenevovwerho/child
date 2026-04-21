import 'package:child/core/theme/app_theme.dart';
import 'package:fluentui_system_icons/fluentui_system_icons.dart';
import 'package:flutter/material.dart';

// Student model
class Student {
  final String id;
  final String name;
  final String grade;
  final String section;
  final String rollNumber;
  final String avatarUrl;
  final String email;
  final double gpa;
  final int attendancePercent;

  const Student({
    required this.id,
    required this.name,
    required this.grade,
    required this.section,
    required this.rollNumber,
    required this.avatarUrl,
    required this.email,
    required this.gpa,
    required this.attendancePercent,
  });
}

// Subject model
class Subject {
  // final SubjectStatus status;
  // final double progress;

  final String id;
  final String name;
  final String teacher;
  final String room;
  final Color color;
  final IconData icon;
  final double currentGrade;
  final String letterGrade;
  final int totalClasses;
  final int attendedClasses;
  final List<String> topics;

  const Subject({
    required this.id,
    required this.name,
    required this.teacher,
    required this.room,
    required this.color,
    required this.icon,
    required this.currentGrade,
    required this.letterGrade,
    required this.totalClasses,
    required this.attendedClasses,
    required this.topics,
  });

  double get attendanceRate =>
      totalClasses == 0 ? 0 : attendedClasses / totalClasses;
}

// Assignment model
enum AssignmentStatus { pending, submitted, graded, overdue, upcoming }

class Assignment {
  final String id;
  final String title;
  final String subjectId;
  final String subjectName;
  final Color subjectColor;
  final String description;
  final DateTime dueDate;
  final AssignmentStatus status;
  final double? score;
  final double? maxScore;
  final String? teacherFeedback;
  final int priority; // 1=high, 2=medium, 3=low

  const Assignment({
    required this.id,
    required this.title,
    required this.subjectId,
    required this.subjectName,
    required this.subjectColor,
    required this.description,
    required this.dueDate,
    required this.status,
    this.score,
    this.maxScore,
    this.teacherFeedback,
    required this.priority,
  });

  bool get isOverdue =>
      dueDate.isBefore(DateTime.now()) && status == AssignmentStatus.pending;

  int get daysUntilDue => dueDate.difference(DateTime.now()).inDays;
}

// Grade model
class GradeEntry {
  final String id;
  final String subjectId;
  final String subjectName;
  final Color subjectColor;
  final String title;
  final String type; // exam, quiz, assignment, project
  final double score;
  final double maxScore;
  final DateTime date;
  final String? feedback;

  const GradeEntry({
    required this.id,
    required this.subjectId,
    required this.subjectName,
    required this.subjectColor,
    required this.title,
    required this.type,
    required this.score,
    required this.maxScore,
    required this.date,
    this.feedback,
  });

  double get percentage => score / maxScore * 100;

  String get letterGrade {
    final p = percentage;
    if (p >= 90) return 'A+';
    if (p >= 85) return 'A';
    if (p >= 80) return 'B+';
    if (p >= 75) return 'B';
    if (p >= 70) return 'C+';
    if (p >= 65) return 'C';
    if (p >= 60) return 'D';
    return 'F';
  }
}

// Schedule model
class ClassSchedule {
  final String id;
  final String subjectId;
  final String subjectName;
  final Color subjectColor;
  final String teacher;
  final String room;
  final int dayOfWeek; // 1=Monday ... 7=Sunday
  final TimeOfDay startTime;
  final TimeOfDay endTime;

  const ClassSchedule({
    required this.id,
    required this.subjectId,
    required this.subjectName,
    required this.subjectColor,
    required this.teacher,
    required this.room,
    required this.dayOfWeek,
    required this.startTime,
    required this.endTime,
  });
}

// Notification model
class AppNotification {
  final String id;
  final String title;
  final String body;
  final DateTime createdAt;
  final bool isRead;
  final String type; // assignment, grade, announcement

  const AppNotification({
    required this.id,
    required this.title,
    required this.body,
    required this.createdAt,
    required this.isRead,
    required this.type,
  });
}

// Dummy data
class DummyData {
  static final Student student = Student(
    id: 'S001',
    name: 'Alex Johnson',
    grade: '10',
    section: 'A',
    rollNumber: '2024-1042',
    avatarUrl: 'https://i.pravatar.cc/150?img=12',
    email: 'alex.j@school.edu',
    gpa: 3.7,
    attendancePercent: 92,
  );

  // final String nextClass;
  // final double progress; // 0.0 – 1.0
  // final SubjectStatus status;

  static final List<Subject> subjects = [
    Subject(
      id: 'sub1',
      name: 'Mathematics',
      teacher: 'Mr. Williams',
      room: 'Room 201',
      color: AppColors.mathColor,
      icon: FluentIcons.calculator_24_filled,
      currentGrade: 87.5,
      letterGrade: 'B+',
      totalClasses: 40,
      attendedClasses: 38,
      topics: ['Algebra', 'Trigonometry', 'Calculus', 'Statistics', 'Geometry'],
    ),
    Subject(
      id: 'sub2',
      name: 'Science',
      teacher: 'Ms. Chen',
      room: 'Lab 102',
      color: AppColors.scienceColor,
      icon: FluentIcons.molecule_24_filled,
      currentGrade: 91.0,
      letterGrade: 'A',
      totalClasses: 38,
      attendedClasses: 36,
      topics: ['Physics', 'Chemistry', 'Biology', 'Earth Science'],
    ),
    Subject(
      id: 'sub3',
      name: 'English',
      teacher: 'Mrs. Thompson',
      room: 'Room 105',
      color: AppColors.englishColor,
      icon: FluentIcons.book_open_24_filled,
      currentGrade: 94.0,
      letterGrade: 'A',
      totalClasses: 42,
      attendedClasses: 40,
      topics: ['Literature', 'Grammar', 'Writing', 'Speaking'],
    ),
    Subject(
      id: 'sub4',
      name: 'History',
      teacher: 'Mr. Martinez',
      room: 'Room 310',
      color: AppColors.historyColor,
      icon: FluentIcons.history_24_filled,
      currentGrade: 83.0,
      letterGrade: 'B',
      totalClasses: 36,
      attendedClasses: 33,
      topics: ['World History', 'Modern Era', 'Civics', 'Geography'],
    ),
    Subject(
      id: 'sub5',
      name: 'Art',
      teacher: 'Ms. Rivera',
      room: 'Art Studio',
      color: AppColors.artColor,
      icon: FluentIcons.paint_brush_24_filled,
      currentGrade: 97.0,
      letterGrade: 'A+',
      totalClasses: 30,
      attendedClasses: 30,
      topics: ['Drawing', 'Painting', 'Sculpture', 'Digital Art'],
    ),
    Subject(
      id: 'sub6',
      name: 'Physical Ed.',
      teacher: 'Coach Davis',
      room: 'Gymnasium',
      color: AppColors.peColor,
      icon: FluentIcons.run_24_filled,
      currentGrade: 89.0,
      letterGrade: 'B+',
      totalClasses: 28,
      attendedClasses: 26,
      topics: ['Fitness', 'Team Sports', 'Swimming', 'Athletics'],
    ),
  ];

  static final List<Assignment> assignments = [
    Assignment(
      id: 'a1',
      title: 'Calculus Problem Set 5',
      subjectId: 'sub1',
      subjectName: 'Mathematics',
      subjectColor: AppColors.mathColor,
      description:
          'Complete problems 1-20 from Chapter 7 on Integration by Parts. Show all working.',
      dueDate: DateTime.now().add(const Duration(days: 2)),
      status: AssignmentStatus.pending,
      maxScore: 100,
      priority: 1,
    ),
    Assignment(
      id: 'a2',
      title: 'Chemistry Lab Report',
      subjectId: 'sub2',
      subjectName: 'Science',
      subjectColor: AppColors.scienceColor,
      description:
          'Write a full lab report on the titration experiment conducted in class on Tuesday.',
      dueDate: DateTime.now().add(const Duration(days: 5)),
      status: AssignmentStatus.pending,
      maxScore: 50,
      priority: 2,
    ),
    Assignment(
      id: 'a3',
      title: 'Essay: The Great Gatsby',
      subjectId: 'sub3',
      subjectName: 'English',
      subjectColor: AppColors.englishColor,
      description:
          'Write a 1000-word analytical essay on the themes of the '
          'American Dream in The Great Gatsby.',
      dueDate: DateTime.now().add(const Duration(days: 7)),
      status: AssignmentStatus.submitted,
      maxScore: 100,
      priority: 2,
    ),
    Assignment(
      id: 'a4',
      title: 'WWII Research Paper',
      subjectId: 'sub4',
      subjectName: 'History',
      subjectColor: AppColors.historyColor,
      description:
          'Research paper on the causes and consequences of World War II. Minimum 1500 words.',
      dueDate: DateTime.now().subtract(const Duration(days: 2)),
      status: AssignmentStatus.graded,
      score: 78,
      maxScore: 100,
      teacherFeedback:
          'Good research but needs stronger thesis statement. Citation format needs improvement.',
      priority: 1,
    ),
    Assignment(
      id: 'a5',
      title: 'Portfolio Project',
      subjectId: 'sub5',
      subjectName: 'Art',
      subjectColor: AppColors.artColor,
      description:
          'Compile your 5 best artworks from this semester with artist statements for each.',
      dueDate: DateTime.now().add(const Duration(days: 14)),
      status: AssignmentStatus.upcoming,
      maxScore: 150,
      priority: 3,
    ),
    Assignment(
      id: 'a6',
      title: 'Fitness Assessment',
      subjectId: 'sub6',
      subjectName: 'Physical Ed.',
      subjectColor: AppColors.peColor,
      description:
          'Complete the fitness assessment including strength, endurance and flexibility tests.',
      dueDate: DateTime.now().subtract(const Duration(days: 5)),
      status: AssignmentStatus.graded,
      score: 45,
      maxScore: 50,
      teacherFeedback:
          'Excellent performance! Great improvement from last term.',
      priority: 2,
    ),
  ];

  static final List<GradeEntry> grades = [
    GradeEntry(
      id: 'g1',
      subjectId: 'sub1',
      subjectName: 'Mathematics',
      subjectColor: AppColors.mathColor,
      title: 'Midterm Exam',
      type: 'exam',
      score: 87,
      maxScore: 100,
      date: DateTime.now().subtract(const Duration(days: 30)),
      feedback: 'Great work on algebraic expressions.',
    ),
    GradeEntry(
      id: 'g2',
      subjectId: 'sub2',
      subjectName: 'Science',
      subjectColor: AppColors.scienceColor,
      title: 'Lab Practical',
      type: 'exam',
      score: 46,
      maxScore: 50,
      date: DateTime.now().subtract(const Duration(days: 25)),
      feedback: 'Excellent lab technique.',
    ),
    GradeEntry(
      id: 'g3',
      subjectId: 'sub3',
      subjectName: 'English',
      subjectColor: AppColors.englishColor,
      title: 'Poetry Analysis Quiz',
      type: 'quiz',
      score: 28,
      maxScore: 30,
      date: DateTime.now().subtract(const Duration(days: 20)),
    ),
    GradeEntry(
      id: 'g4',
      subjectId: 'sub4',
      subjectName: 'History',
      subjectColor: AppColors.historyColor,
      title: 'WWII Research Paper',
      type: 'assignment',
      score: 78,
      maxScore: 100,
      date: DateTime.now().subtract(const Duration(days: 2)),
      feedback: 'Good research but thesis needs work.',
    ),
    GradeEntry(
      id: 'g5',
      subjectId: 'sub1',
      subjectName: 'Mathematics',
      subjectColor: AppColors.mathColor,
      title: 'Trigonometry Quiz',
      type: 'quiz',
      score: 18,
      maxScore: 20,
      date: DateTime.now().subtract(const Duration(days: 15)),
    ),
    GradeEntry(
      id: 'g6',
      subjectId: 'sub5',
      subjectName: 'Art',
      subjectColor: AppColors.artColor,
      title: 'Watercolor Project',
      type: 'project',
      score: 48,
      maxScore: 50,
      date: DateTime.now().subtract(const Duration(days: 10)),
      feedback: 'Beautiful use of color and texture!',
    ),
    GradeEntry(
      id: 'g7',
      subjectId: 'sub6',
      subjectName: 'Physical Ed.',
      subjectColor: AppColors.peColor,
      title: 'Fitness Assessment',
      type: 'exam',
      score: 45,
      maxScore: 50,
      date: DateTime.now().subtract(const Duration(days: 5)),
      feedback: 'Excellent improvement from last term!',
    ),
    GradeEntry(
      id: 'g8',
      subjectId: 'sub2',
      subjectName: 'Science',
      subjectColor: AppColors.scienceColor,
      title: 'Chemistry Quiz',
      type: 'quiz',
      score: 19,
      maxScore: 25,
      date: DateTime.now().subtract(const Duration(days: 8)),
    ),
  ];

  static final List<ClassSchedule> schedule = [
    // Monday
    ClassSchedule(
      id: 'sc1',
      subjectId: 'sub1',
      subjectName: 'Mathematics',
      subjectColor: AppColors.mathColor,
      teacher: 'Mr. Williams',
      room: 'Room 201',
      dayOfWeek: 1,
      startTime: const TimeOfDay(hour: 8, minute: 0),
      endTime: const TimeOfDay(hour: 9, minute: 0),
    ),
    ClassSchedule(
      id: 'sc2',
      subjectId: 'sub2',
      subjectName: 'Science',
      subjectColor: AppColors.scienceColor,
      teacher: 'Ms. Chen',
      room: 'Lab 102',
      dayOfWeek: 1,
      startTime: const TimeOfDay(hour: 9, minute: 15),
      endTime: const TimeOfDay(hour: 10, minute: 15),
    ),
    ClassSchedule(
      id: 'sc3',
      subjectId: 'sub3',
      subjectName: 'English',
      subjectColor: AppColors.englishColor,
      teacher: 'Mrs. Thompson',
      room: 'Room 105',
      dayOfWeek: 1,
      startTime: const TimeOfDay(hour: 10, minute: 30),
      endTime: const TimeOfDay(hour: 11, minute: 30),
    ),
    ClassSchedule(
      id: 'sc4',
      subjectId: 'sub4',
      subjectName: 'History',
      subjectColor: AppColors.historyColor,
      teacher: 'Mr. Martinez',
      room: 'Room 310',
      dayOfWeek: 1,
      startTime: const TimeOfDay(hour: 13, minute: 0),
      endTime: const TimeOfDay(hour: 14, minute: 0),
    ),
    // Tuesday
    ClassSchedule(
      id: 'sc5',
      subjectId: 'sub5',
      subjectName: 'Art',
      subjectColor: AppColors.artColor,
      teacher: 'Ms. Rivera',
      room: 'Art Studio',
      dayOfWeek: 2,
      startTime: const TimeOfDay(hour: 8, minute: 0),
      endTime: const TimeOfDay(hour: 9, minute: 30),
    ),
    ClassSchedule(
      id: 'sc6',
      subjectId: 'sub6',
      subjectName: 'Physical Ed.',
      subjectColor: AppColors.peColor,
      teacher: 'Coach Davis',
      room: 'Gymnasium',
      dayOfWeek: 2,
      startTime: const TimeOfDay(hour: 10, minute: 0),
      endTime: const TimeOfDay(hour: 11, minute: 0),
    ),
    ClassSchedule(
      id: 'sc7',
      subjectId: 'sub1',
      subjectName: 'Mathematics',
      subjectColor: AppColors.mathColor,
      teacher: 'Mr. Williams',
      room: 'Room 201',
      dayOfWeek: 2,
      startTime: const TimeOfDay(hour: 11, minute: 15),
      endTime: const TimeOfDay(hour: 12, minute: 15),
    ),
    // Wednesday
    ClassSchedule(
      id: 'sc8',
      subjectId: 'sub2',
      subjectName: 'Science',
      subjectColor: AppColors.scienceColor,
      teacher: 'Ms. Chen',
      room: 'Lab 102',
      dayOfWeek: 3,
      startTime: const TimeOfDay(hour: 8, minute: 0),
      endTime: const TimeOfDay(hour: 9, minute: 30),
    ),
    ClassSchedule(
      id: 'sc9',
      subjectId: 'sub3',
      subjectName: 'English',
      subjectColor: AppColors.englishColor,
      teacher: 'Mrs. Thompson',
      room: 'Room 105',
      dayOfWeek: 3,
      startTime: const TimeOfDay(hour: 10, minute: 0),
      endTime: const TimeOfDay(hour: 11, minute: 0),
    ),
    // Thursday
    ClassSchedule(
      id: 'sc10',
      subjectId: 'sub4',
      subjectName: 'History',
      subjectColor: AppColors.historyColor,
      teacher: 'Mr. Martinez',
      room: 'Room 310',
      dayOfWeek: 4,
      startTime: const TimeOfDay(hour: 8, minute: 0),
      endTime: const TimeOfDay(hour: 9, minute: 0),
    ),
    ClassSchedule(
      id: 'sc11',
      subjectId: 'sub1',
      subjectName: 'Mathematics',
      subjectColor: AppColors.mathColor,
      teacher: 'Mr. Williams',
      room: 'Room 201',
      dayOfWeek: 4,
      startTime: const TimeOfDay(hour: 9, minute: 15),
      endTime: const TimeOfDay(hour: 10, minute: 15),
    ),
    ClassSchedule(
      id: 'sc12',
      subjectId: 'sub6',
      subjectName: 'Physical Ed.',
      subjectColor: AppColors.peColor,
      teacher: 'Coach Davis',
      room: 'Gymnasium',
      dayOfWeek: 4,
      startTime: const TimeOfDay(hour: 11, minute: 0),
      endTime: const TimeOfDay(hour: 12, minute: 0),
    ),
    // Friday
    ClassSchedule(
      id: 'sc13',
      subjectId: 'sub5',
      subjectName: 'Art',
      subjectColor: AppColors.artColor,
      teacher: 'Ms. Rivera',
      room: 'Art Studio',
      dayOfWeek: 5,
      startTime: const TimeOfDay(hour: 8, minute: 0),
      endTime: const TimeOfDay(hour: 9, minute: 30),
    ),
    ClassSchedule(
      id: 'sc14',
      subjectId: 'sub3',
      subjectName: 'English',
      subjectColor: AppColors.englishColor,
      teacher: 'Mrs. Thompson',
      room: 'Room 105',
      dayOfWeek: 5,
      startTime: const TimeOfDay(hour: 10, minute: 0),
      endTime: const TimeOfDay(hour: 11, minute: 0),
    ),
    ClassSchedule(
      id: 'sc15',
      subjectId: 'sub2',
      subjectName: 'Science',
      subjectColor: AppColors.scienceColor,
      teacher: 'Ms. Chen',
      room: 'Lab 102',
      dayOfWeek: 5,
      startTime: const TimeOfDay(hour: 13, minute: 0),
      endTime: const TimeOfDay(hour: 14, minute: 0),
    ),
  ];

  static final List<AppNotification> notifications = [
    AppNotification(
      id: 'n1',
      title: 'Assignment Due Tomorrow',
      body: 'Calculus Problem Set 5 is due tomorrow at 11:59 PM.',
      createdAt: DateTime.now().subtract(const Duration(hours: 2)),
      isRead: false,
      type: 'assignment',
    ),
    AppNotification(
      id: 'n2',
      title: 'Grade Posted',
      body: 'Your grade for WWII Research Paper has been posted: 78/100.',
      createdAt: DateTime.now().subtract(const Duration(hours: 5)),
      isRead: false,
      type: 'grade',
    ),
    AppNotification(
      id: 'n3',
      title: 'School Announcement',
      body:
          'Parent-Teacher meetings scheduled for next Friday. Check the schedule.',
      createdAt: DateTime.now().subtract(const Duration(days: 1)),
      isRead: true,
      type: 'announcement',
    ),
    AppNotification(
      id: 'n4',
      title: 'Quiz Tomorrow',
      body: 'Chemistry quiz scheduled for tomorrow. Topics: Acids & Bases.',
      createdAt: DateTime.now().subtract(const Duration(days: 1, hours: 3)),
      isRead: true,
      type: 'assignment',
    ),
  ];
}
