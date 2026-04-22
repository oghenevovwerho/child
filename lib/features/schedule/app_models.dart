import 'package:flutter/material.dart';

// ─── School Event ──────────────────────────────────────────────────────────

enum SchoolEventType {
  holiday,
  exam,
  sports,
  cultural,
  ptm,
  trip,
  assembly,
  deadline,
  other,
}

class SchoolEvent {
  final String id;
  final String title;
  final String? description;
  final DateTime date;
  final DateTime? endDate;
  final SchoolEventType type;
  final Color color;
  final bool isAllDay;
  final String? location;
  final String? organizer;

  const SchoolEvent({
    required this.id,
    required this.title,
    this.description,
    required this.date,
    this.endDate,
    required this.type,
    required this.color,
    this.isAllDay = true,
    this.location,
    this.organizer,
  });
}

// ─── Timetable ─────────────────────────────────────────────────────────────

class TimetableEntry {
  final String id;
  final String subject;
  final String teacher;
  final String room;
  final int dayOfWeek; // 1=Mon … 7=Sun
  final TimeOfDay startTime;
  final TimeOfDay endTime;
  final Color subjectColor;

  const TimetableEntry({
    required this.id,
    required this.subject,
    required this.teacher,
    required this.room,
    required this.dayOfWeek,
    required this.startTime,
    required this.endTime,
    required this.subjectColor,
  });

  String get startTimeFormatted =>
      '${startTime.hour.toString().padLeft(2, '0')}:${startTime.minute.toString().padLeft(2, '0')}';
  String get endTimeFormatted =>
      '${endTime.hour.toString().padLeft(2, '0')}:${endTime.minute.toString().padLeft(2, '0')}';

  int get durationMinutes =>
      (endTime.hour * 60 + endTime.minute) -
      (startTime.hour * 60 + startTime.minute);
}

// ─── School Term ───────────────────────────────────────────────────────────

class SchoolTerm {
  final String id;
  final String name;
  final DateTime startDate;
  final DateTime endDate;
  final Color color;
  final bool isCurrent;

  const SchoolTerm({
    required this.id,
    required this.name,
    required this.startDate,
    required this.endDate,
    required this.color,
    this.isCurrent = false,
  });

  int get totalDays => endDate.difference(startDate).inDays + 1;
  int get elapsedDays => DateTime.now().isAfter(startDate)
      ? DateTime.now().difference(startDate).inDays.clamp(0, totalDays)
      : 0;
  double get progress => elapsedDays / totalDays;
}

// ─── Assignment ────────────────────────────────────────────────────────────

enum AssignmentStatus { pending, submitted, graded, overdue }

class Assignment {
  final String id;
  final String title;
  final String subject;
  final DateTime dueDate;
  final AssignmentStatus status;
  final Color subjectColor;
  final int? grade;
  final String teacher;

  const Assignment({
    required this.id,
    required this.title,
    required this.subject,
    required this.dueDate,
    required this.status,
    required this.subjectColor,
    this.grade,
    required this.teacher,
  });

  bool get isUrgent =>
      status == AssignmentStatus.pending &&
      dueDate.difference(DateTime.now()).inDays <= 2;
}

// ─── Exam Schedule ─────────────────────────────────────────────────────────

class ExamSchedule {
  final String id;
  final String subject;
  final DateTime date;
  final TimeOfDay startTime;
  final TimeOfDay endTime;
  final String room;
  final String examType;
  final Color subjectColor;

  const ExamSchedule({
    required this.id,
    required this.subject,
    required this.date,
    required this.startTime,
    required this.endTime,
    required this.room,
    required this.examType,
    required this.subjectColor,
  });

  int get daysUntil => date.difference(DateTime.now()).inDays;
}

// ─── Dummy Data ────────────────────────────────────────────────────────────

class SchedulesDummyData {
  static final now = DateTime.now();

  static List<SchoolEvent> get events => [
    SchoolEvent(
      id: 'e1',
      title: 'Mid-Term Exams Begin',
      description: 'All classes will have mid-term assessments this week.',
      date: DateTime(now.year, now.month, now.day + 3),
      endDate: DateTime(now.year, now.month, now.day + 7),
      type: SchoolEventType.exam,
      color: const Color(0xFFEF4444),
    ),
    SchoolEvent(
      id: 'e2',
      title: 'Parent-Teacher Meeting',
      description:
          'Annual PTM. Parents are requested to attend with ward reports.',
      date: DateTime(now.year, now.month, now.day + 10),
      type: SchoolEventType.ptm,
      color: const Color(0xFF7C3AED),
      location: 'Main Hall',
      organizer: 'Principal\'s Office',
    ),
    SchoolEvent(
      id: 'e3',
      title: 'Inter-House Sports Day',
      description: 'Annual sports competition between all four houses.',
      date: DateTime(now.year, now.month, now.day + 14),
      type: SchoolEventType.sports,
      color: const Color(0xFF10B981),
      location: 'School Sports Ground',
    ),
    SchoolEvent(
      id: 'e4',
      title: 'Public Holiday',
      description: 'National Democracy Day — school closed.',
      date: DateTime(now.year, now.month, now.day + 18),
      type: SchoolEventType.holiday,
      color: const Color(0xFFF59E0B),
    ),
    SchoolEvent(
      id: 'e5',
      title: 'Cultural Festival',
      description: 'Students showcase diverse Nigerian cultural heritage.',
      date: DateTime(now.year, now.month, now.day + 21),
      type: SchoolEventType.cultural,
      color: const Color(0xFF0EA5E9),
      location: 'Assembly Ground',
    ),
    SchoolEvent(
      id: 'e6',
      title: 'Field Trip — Lekki Conservation',
      description: 'Grade 8 nature walk and conservation study.',
      date: DateTime(now.year, now.month, now.day + 25),
      type: SchoolEventType.trip,
      color: const Color(0xFF10B981),
      location: 'Lekki Conservation Centre',
    ),
    SchoolEvent(
      id: 'e7',
      title: 'Science Project Deadline',
      date: DateTime(now.year, now.month, now.day + 5),
      type: SchoolEventType.deadline,
      color: const Color(0xFFF97316),
    ),
    SchoolEvent(
      id: 'e8',
      title: 'Morning Assembly',
      date: DateTime(now.year, now.month, now.day),
      type: SchoolEventType.assembly,
      color: const Color(0xFF4F46E5),
      isAllDay: false,
    ),
    SchoolEvent(
      id: 'e9',
      title: 'End of Term',
      description: 'Second term ends. Result day follows.',
      date: DateTime(now.year, now.month + 1, 15),
      type: SchoolEventType.holiday,
      color: const Color(0xFFE91E63),
    ),
  ];

  static List<TimetableEntry> get timetable => [
    // Monday
    TimetableEntry(
      id: 't1',
      subject: 'Mathematics',
      teacher: 'Mr. Adeyemi',
      room: 'Room 12',
      dayOfWeek: 1,
      startTime: const TimeOfDay(hour: 8, minute: 0),
      endTime: const TimeOfDay(hour: 9, minute: 0),
      subjectColor: const Color(0xFF4F46E5),
    ),
    TimetableEntry(
      id: 't2',
      subject: 'English Language',
      teacher: 'Mrs. Okonkwo',
      room: 'Room 12',
      dayOfWeek: 1,
      startTime: const TimeOfDay(hour: 9, minute: 0),
      endTime: const TimeOfDay(hour: 10, minute: 0),
      subjectColor: const Color(0xFFE91E63),
    ),
    TimetableEntry(
      id: 't3',
      subject: 'Basic Science',
      teacher: 'Mr. Eze',
      room: 'Lab 2',
      dayOfWeek: 1,
      startTime: const TimeOfDay(hour: 10, minute: 30),
      endTime: const TimeOfDay(hour: 11, minute: 30),
      subjectColor: const Color(0xFF10B981),
    ),
    TimetableEntry(
      id: 't4',
      subject: 'Social Studies',
      teacher: 'Mrs. Bello',
      room: 'Room 12',
      dayOfWeek: 1,
      startTime: const TimeOfDay(hour: 12, minute: 30),
      endTime: const TimeOfDay(hour: 13, minute: 30),
      subjectColor: const Color(0xFFF97316),
    ),
    TimetableEntry(
      id: 't5',
      subject: 'Creative Arts',
      teacher: 'Mr. Lawal',
      room: 'Art Studio',
      dayOfWeek: 1,
      startTime: const TimeOfDay(hour: 14, minute: 0),
      endTime: const TimeOfDay(hour: 15, minute: 0),
      subjectColor: const Color(0xFF7C3AED),
    ),
    // Tuesday
    TimetableEntry(
      id: 't6',
      subject: 'Mathematics',
      teacher: 'Mr. Adeyemi',
      room: 'Room 12',
      dayOfWeek: 2,
      startTime: const TimeOfDay(hour: 8, minute: 0),
      endTime: const TimeOfDay(hour: 9, minute: 0),
      subjectColor: const Color(0xFF4F46E5),
    ),
    TimetableEntry(
      id: 't7',
      subject: 'Civic Education',
      teacher: 'Mrs. Afolabi',
      room: 'Room 12',
      dayOfWeek: 2,
      startTime: const TimeOfDay(hour: 9, minute: 0),
      endTime: const TimeOfDay(hour: 10, minute: 0),
      subjectColor: const Color(0xFF0EA5E9),
    ),
    TimetableEntry(
      id: 't8',
      subject: 'Physical Education',
      teacher: 'Mr. Idowu',
      room: 'Sports Field',
      dayOfWeek: 2,
      startTime: const TimeOfDay(hour: 10, minute: 30),
      endTime: const TimeOfDay(hour: 11, minute: 30),
      subjectColor: const Color(0xFF10B981),
    ),
    TimetableEntry(
      id: 't9',
      subject: 'Basic Technology',
      teacher: 'Mr. Chukwu',
      room: 'Tech Lab',
      dayOfWeek: 2,
      startTime: const TimeOfDay(hour: 12, minute: 30),
      endTime: const TimeOfDay(hour: 13, minute: 30),
      subjectColor: const Color(0xFFF59E0B),
    ),
    // Wednesday
    TimetableEntry(
      id: 't10',
      subject: 'English Language',
      teacher: 'Mrs. Okonkwo',
      room: 'Room 12',
      dayOfWeek: 3,
      startTime: const TimeOfDay(hour: 8, minute: 0),
      endTime: const TimeOfDay(hour: 9, minute: 0),
      subjectColor: const Color(0xFFE91E63),
    ),
    TimetableEntry(
      id: 't11',
      subject: 'Mathematics',
      teacher: 'Mr. Adeyemi',
      room: 'Room 12',
      dayOfWeek: 3,
      startTime: const TimeOfDay(hour: 9, minute: 0),
      endTime: const TimeOfDay(hour: 10, minute: 0),
      subjectColor: const Color(0xFF4F46E5),
    ),
    TimetableEntry(
      id: 't12',
      subject: 'Home Economics',
      teacher: 'Mrs. Sule',
      room: 'HE Room',
      dayOfWeek: 3,
      startTime: const TimeOfDay(hour: 10, minute: 30),
      endTime: const TimeOfDay(hour: 11, minute: 30),
      subjectColor: const Color(0xFFE91E63),
    ),
    TimetableEntry(
      id: 't13',
      subject: 'Religious Studies',
      teacher: 'Pastor Dada',
      room: 'Room 12',
      dayOfWeek: 3,
      startTime: const TimeOfDay(hour: 12, minute: 30),
      endTime: const TimeOfDay(hour: 13, minute: 30),
      subjectColor: const Color(0xFF7C3AED),
    ),
    // Thursday
    TimetableEntry(
      id: 't14',
      subject: 'Basic Science',
      teacher: 'Mr. Eze',
      room: 'Lab 2',
      dayOfWeek: 4,
      startTime: const TimeOfDay(hour: 8, minute: 0),
      endTime: const TimeOfDay(hour: 9, minute: 0),
      subjectColor: const Color(0xFF10B981),
    ),
    TimetableEntry(
      id: 't15',
      subject: 'Mathematics',
      teacher: 'Mr. Adeyemi',
      room: 'Room 12',
      dayOfWeek: 4,
      startTime: const TimeOfDay(hour: 9, minute: 0),
      endTime: const TimeOfDay(hour: 10, minute: 0),
      subjectColor: const Color(0xFF4F46E5),
    ),
    TimetableEntry(
      id: 't16',
      subject: 'Social Studies',
      teacher: 'Mrs. Bello',
      room: 'Room 12',
      dayOfWeek: 4,
      startTime: const TimeOfDay(hour: 10, minute: 30),
      endTime: const TimeOfDay(hour: 11, minute: 30),
      subjectColor: const Color(0xFFF97316),
    ),
    TimetableEntry(
      id: 't17',
      subject: 'English Language',
      teacher: 'Mrs. Okonkwo',
      room: 'Room 12',
      dayOfWeek: 4,
      startTime: const TimeOfDay(hour: 12, minute: 30),
      endTime: const TimeOfDay(hour: 13, minute: 30),
      subjectColor: const Color(0xFFE91E63),
    ),
    // Friday
    TimetableEntry(
      id: 't18',
      subject: 'Civic Education',
      teacher: 'Mrs. Afolabi',
      room: 'Room 12',
      dayOfWeek: 5,
      startTime: const TimeOfDay(hour: 8, minute: 0),
      endTime: const TimeOfDay(hour: 9, minute: 0),
      subjectColor: const Color(0xFF0EA5E9),
    ),
    TimetableEntry(
      id: 't19',
      subject: 'Creative Arts',
      teacher: 'Mr. Lawal',
      room: 'Art Studio',
      dayOfWeek: 5,
      startTime: const TimeOfDay(hour: 9, minute: 0),
      endTime: const TimeOfDay(hour: 10, minute: 0),
      subjectColor: const Color(0xFF7C3AED),
    ),
    TimetableEntry(
      id: 't20',
      subject: 'Basic Technology',
      teacher: 'Mr. Chukwu',
      room: 'Tech Lab',
      dayOfWeek: 5,
      startTime: const TimeOfDay(hour: 10, minute: 30),
      endTime: const TimeOfDay(hour: 11, minute: 30),
      subjectColor: const Color(0xFFF59E0B),
    ),
    TimetableEntry(
      id: 't21',
      subject: 'Physical Education',
      teacher: 'Mr. Idowu',
      room: 'Sports Field',
      dayOfWeek: 5,
      startTime: const TimeOfDay(hour: 12, minute: 30),
      endTime: const TimeOfDay(hour: 13, minute: 30),
      subjectColor: const Color(0xFF10B981),
    ),
  ];

  static List<SchoolTerm> get terms => [
    SchoolTerm(
      id: 'term1',
      name: 'First Term',
      startDate: DateTime(now.year, 9, 11),
      endDate: DateTime(now.year, 12, 8),
      color: const Color(0xFF4F46E5),
    ),
    SchoolTerm(
      id: 'term2',
      name: 'Second Term',
      startDate: DateTime(now.year + (now.month > 9 ? 1 : 0), 1, 8),
      endDate: DateTime(now.year + (now.month > 9 ? 1 : 0), 4, 14),
      color: const Color(0xFF7C3AED),
      isCurrent: true,
    ),
    SchoolTerm(
      id: 'term3',
      name: 'Third Term',
      startDate: DateTime(now.year + (now.month > 9 ? 1 : 0), 5, 6),
      endDate: DateTime(now.year + (now.month > 9 ? 1 : 0), 7, 25),
      color: const Color(0xFF10B981),
    ),
  ];

  static List<Assignment> get assignments => [
    Assignment(
      id: 'a1',
      title: 'Algebra Problem Set 5',
      subject: 'Mathematics',
      dueDate: DateTime(now.year, now.month, now.day + 2),
      status: AssignmentStatus.pending,
      subjectColor: const Color(0xFF4F46E5),
      teacher: 'Mr. Adeyemi',
    ),
    Assignment(
      id: 'a2',
      title: 'Essay: Nigerian Independence',
      subject: 'Social Studies',
      dueDate: DateTime(now.year, now.month, now.day + 5),
      status: AssignmentStatus.pending,
      subjectColor: const Color(0xFFF97316),
      teacher: 'Mrs. Bello',
    ),
    Assignment(
      id: 'a3',
      title: 'Lab Report: Photosynthesis',
      subject: 'Basic Science',
      dueDate: DateTime(now.year, now.month, now.day + 1),
      status: AssignmentStatus.pending,
      subjectColor: const Color(0xFF10B981),
      teacher: 'Mr. Eze',
    ),
    Assignment(
      id: 'a4',
      title: 'Reading Comprehension Ch. 7',
      subject: 'English Language',
      dueDate: DateTime(now.year, now.month, now.day - 1),
      status: AssignmentStatus.submitted,
      subjectColor: const Color(0xFFE91E63),
      teacher: 'Mrs. Okonkwo',
    ),
    Assignment(
      id: 'a5',
      title: 'Pencil Portrait Drawing',
      subject: 'Creative Arts',
      dueDate: DateTime(now.year, now.month, now.day + 8),
      status: AssignmentStatus.pending,
      subjectColor: const Color(0xFF7C3AED),
      teacher: 'Mr. Lawal',
    ),
    Assignment(
      id: 'a6',
      title: 'Mid-Term Test',
      subject: 'Mathematics',
      dueDate: DateTime(now.year, now.month, now.day - 5),
      status: AssignmentStatus.graded,
      grade: 87,
      subjectColor: const Color(0xFF4F46E5),
      teacher: 'Mr. Adeyemi',
    ),
  ];

  static List<ExamSchedule> get exams => [
    ExamSchedule(
      id: 'ex1',
      subject: 'Mathematics',
      date: DateTime(now.year, now.month, now.day + 3),
      startTime: const TimeOfDay(hour: 8, minute: 0),
      endTime: const TimeOfDay(hour: 10, minute: 0),
      room: 'Exam Hall A',
      examType: 'Mid-Term',
      subjectColor: const Color(0xFF4F46E5),
    ),
    ExamSchedule(
      id: 'ex2',
      subject: 'English Language',
      date: DateTime(now.year, now.month, now.day + 4),
      startTime: const TimeOfDay(hour: 8, minute: 0),
      endTime: const TimeOfDay(hour: 10, minute: 0),
      room: 'Exam Hall A',
      examType: 'Mid-Term',
      subjectColor: const Color(0xFFE91E63),
    ),
    ExamSchedule(
      id: 'ex3',
      subject: 'Basic Science',
      date: DateTime(now.year, now.month, now.day + 5),
      startTime: const TimeOfDay(hour: 10, minute: 30),
      endTime: const TimeOfDay(hour: 12, minute: 30),
      room: 'Exam Hall B',
      examType: 'Mid-Term',
      subjectColor: const Color(0xFF10B981),
    ),
    ExamSchedule(
      id: 'ex4',
      subject: 'Social Studies',
      date: DateTime(now.year, now.month, now.day + 6),
      startTime: const TimeOfDay(hour: 8, minute: 0),
      endTime: const TimeOfDay(hour: 10, minute: 0),
      room: 'Exam Hall A',
      examType: 'Mid-Term',
      subjectColor: const Color(0xFFF97316),
    ),
    ExamSchedule(
      id: 'ex5',
      subject: 'Civic Education',
      date: DateTime(now.year, now.month, now.day + 7),
      startTime: const TimeOfDay(hour: 10, minute: 30),
      endTime: const TimeOfDay(hour: 12, minute: 0),
      room: 'Exam Hall B',
      examType: 'Mid-Term',
      subjectColor: const Color(0xFF0EA5E9),
    ),
  ];
}
