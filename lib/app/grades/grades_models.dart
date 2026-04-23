import 'package:flutter/material.dart';

// ─────────────────────────────────────────────
// Enums
// ─────────────────────────────────────────────

enum GradeLetter { aPlusPlus, aPlus, a, aMinus, bPlus, b, bMinus, cPlus, c, d, f }

enum TrendDirection { up, down, flat }

enum AssignmentType { homework, quiz, test, project, midterm, final_, lab, presentation }

enum Term { fall2024, spring2025 }

// ─────────────────────────────────────────────
// Models
// ─────────────────────────────────────────────

class SubjectGrade {
  final String id;
  final String name;
  final String teacher;
  final Color color;
  final IconData icon;
  final double currentGrade;
  final double previousGrade;
  final GradeLetter letter;
  final TrendDirection trend;
  final String room;
  final int creditHours;
  final List<AssignmentGrade> assignments;
  final List<double> weeklyProgress; // 8-week sparkline
  final String period;

  const SubjectGrade({
    required this.id,
    required this.name,
    required this.teacher,
    required this.color,
    required this.icon,
    required this.currentGrade,
    required this.previousGrade,
    required this.letter,
    required this.trend,
    required this.room,
    required this.creditHours,
    required this.assignments,
    required this.weeklyProgress,
    required this.period,
  });
}

class AssignmentGrade {
  final String name;
  final AssignmentType type;
  final double score;
  final double maxScore;
  final DateTime dueDate;
  final bool isGraded;
  final double weight;

  const AssignmentGrade({
    required this.name,
    required this.type,
    required this.score,
    required this.maxScore,
    required this.dueDate,
    required this.isGraded,
    required this.weight,
  });

  double get percentage => isGraded ? (score / maxScore) * 100 : 0;
}

class GradeSummary {
  final double gpa;
  final double previousGpa;
  final int totalCredits;
  final int rank;
  final int totalStudents;
  final Term term;
  final Map<GradeLetter, int> gradeDistribution;

  const GradeSummary({
    required this.gpa,
    required this.previousGpa,
    required this.totalCredits,
    required this.rank,
    required this.totalStudents,
    required this.term,
    required this.gradeDistribution,
  });
}

// ─────────────────────────────────────────────
// Helpers
// ─────────────────────────────────────────────

extension GradeLetterExt on GradeLetter {
  String get display {
    switch (this) {
      case GradeLetter.aPlusPlus:
        return 'A++';
      case GradeLetter.aPlus:
        return 'A+';
      case GradeLetter.a:
        return 'A';
      case GradeLetter.aMinus:
        return 'A-';
      case GradeLetter.bPlus:
        return 'B+';
      case GradeLetter.b:
        return 'B';
      case GradeLetter.bMinus:
        return 'B-';
      case GradeLetter.cPlus:
        return 'C+';
      case GradeLetter.c:
        return 'C';
      case GradeLetter.d:
        return 'D';
      case GradeLetter.f:
        return 'F';
    }
  }
}

extension AssignmentTypeExt on AssignmentType {
  String get label {
    switch (this) {
      case AssignmentType.homework:
        return 'HW';
      case AssignmentType.quiz:
        return 'QZ';
      case AssignmentType.test:
        return 'TEST';
      case AssignmentType.project:
        return 'PROJ';
      case AssignmentType.midterm:
        return 'MID';
      case AssignmentType.final_:
        return 'FINAL';
      case AssignmentType.lab:
        return 'LAB';
      case AssignmentType.presentation:
        return 'PRES';
    }
  }

  Color get color {
    switch (this) {
      case AssignmentType.homework:
        return const Color(0xFF6366F1);
      case AssignmentType.quiz:
        return const Color(0xFF0EA5E9);
      case AssignmentType.test:
        return const Color(0xFFEF4444);
      case AssignmentType.project:
        return const Color(0xFF10B981);
      case AssignmentType.midterm:
        return const Color(0xFFF97316);
      case AssignmentType.final_:
        return const Color(0xFFE91E63);
      case AssignmentType.lab:
        return const Color(0xFF7C3AED);
      case AssignmentType.presentation:
        return const Color(0xFFF59E0B);
    }
  }
}

// ─────────────────────────────────────────────
// Dummy Data
// ─────────────────────────────────────────────

class GradesDummyData {
  static final GradeSummary summary = GradeSummary(
    gpa: 3.82,
    previousGpa: 3.74,
    totalCredits: 18,
    rank: 12,
    totalStudents: 280,
    term: Term.spring2025,
    gradeDistribution: {
      GradeLetter.a: 3,
      GradeLetter.aPlus: 1,
      GradeLetter.bPlus: 2,
      GradeLetter.b: 0,
      GradeLetter.c: 0,
    },
  );

  static final List<SubjectGrade> subjects = [
    SubjectGrade(
      id: 'math',
      name: 'Advanced Math',
      teacher: 'Mr. Johnson',
      color: const Color(0xFF4F46E5),
      icon: Icons.calculate_rounded,
      currentGrade: 94.5,
      previousGrade: 91.2,
      letter: GradeLetter.a,
      trend: TrendDirection.up,
      room: 'B-204',
      creditHours: 4,
      period: '1st Period',
      weeklyProgress: [82, 85, 88, 87, 90, 91, 93, 94.5],
      assignments: [
        AssignmentGrade(
          name: 'Quadratic Equations Test',
          type: AssignmentType.test,
          score: 47,
          maxScore: 50,
          dueDate: DateTime(2025, 3, 28),
          isGraded: true,
          weight: 0.3,
        ),
        AssignmentGrade(
          name: 'Chapter 7 Homework',
          type: AssignmentType.homework,
          score: 19,
          maxScore: 20,
          dueDate: DateTime(2025, 4, 2),
          isGraded: true,
          weight: 0.1,
        ),
        AssignmentGrade(
          name: 'Midterm Exam',
          type: AssignmentType.midterm,
          score: 92,
          maxScore: 100,
          dueDate: DateTime(2025, 3, 15),
          isGraded: true,
          weight: 0.35,
        ),
        AssignmentGrade(
          name: 'Weekly Quiz #8',
          type: AssignmentType.quiz,
          score: 9,
          maxScore: 10,
          dueDate: DateTime(2025, 4, 8),
          isGraded: true,
          weight: 0.05,
        ),
        AssignmentGrade(
          name: 'Final Project',
          type: AssignmentType.project,
          score: 0,
          maxScore: 100,
          dueDate: DateTime(2025, 5, 10),
          isGraded: false,
          weight: 0.2,
        ),
      ],
    ),
    SubjectGrade(
      id: 'science',
      name: 'Biology',
      teacher: 'Ms. Rivera',
      color: const Color(0xFF10B981),
      icon: Icons.science_rounded,
      currentGrade: 88.0,
      previousGrade: 90.5,
      letter: GradeLetter.bPlus,
      trend: TrendDirection.down,
      room: 'C-112',
      creditHours: 4,
      period: '2nd Period',
      weeklyProgress: [91, 90, 92, 91, 89, 88, 87, 88],
      assignments: [
        AssignmentGrade(
          name: 'Cell Division Lab',
          type: AssignmentType.lab,
          score: 88,
          maxScore: 100,
          dueDate: DateTime(2025, 4, 1),
          isGraded: true,
          weight: 0.15,
        ),
        AssignmentGrade(
          name: 'Genetics Quiz',
          type: AssignmentType.quiz,
          score: 8,
          maxScore: 10,
          dueDate: DateTime(2025, 4, 5),
          isGraded: true,
          weight: 0.05,
        ),
        AssignmentGrade(
          name: 'Midterm',
          type: AssignmentType.midterm,
          score: 85,
          maxScore: 100,
          dueDate: DateTime(2025, 3, 14),
          isGraded: true,
          weight: 0.35,
        ),
        AssignmentGrade(
          name: 'Ecosystem Project',
          type: AssignmentType.project,
          score: 0,
          maxScore: 100,
          dueDate: DateTime(2025, 4, 20),
          isGraded: false,
          weight: 0.25,
        ),
      ],
    ),
    SubjectGrade(
      id: 'english',
      name: 'English Lit.',
      teacher: 'Mrs. Thompson',
      color: const Color(0xFFE91E63),
      icon: Icons.menu_book_rounded,
      currentGrade: 96.0,
      previousGrade: 94.1,
      letter: GradeLetter.aPlus,
      trend: TrendDirection.up,
      room: 'A-101',
      creditHours: 3,
      period: '3rd Period',
      weeklyProgress: [90, 91, 93, 94, 94, 95, 95, 96],
      assignments: [
        AssignmentGrade(
          name: 'Shakespeare Essay',
          type: AssignmentType.project,
          score: 97,
          maxScore: 100,
          dueDate: DateTime(2025, 3, 25),
          isGraded: true,
          weight: 0.25,
        ),
        AssignmentGrade(
          name: 'Vocab Test Ch. 9',
          type: AssignmentType.test,
          score: 19,
          maxScore: 20,
          dueDate: DateTime(2025, 4, 3),
          isGraded: true,
          weight: 0.1,
        ),
        AssignmentGrade(
          name: 'Reading Comprehension',
          type: AssignmentType.quiz,
          score: 10,
          maxScore: 10,
          dueDate: DateTime(2025, 4, 7),
          isGraded: true,
          weight: 0.05,
        ),
        AssignmentGrade(
          name: 'Oral Presentation',
          type: AssignmentType.presentation,
          score: 0,
          maxScore: 100,
          dueDate: DateTime(2025, 4, 18),
          isGraded: false,
          weight: 0.2,
        ),
      ],
    ),
    SubjectGrade(
      id: 'history',
      name: 'World History',
      teacher: 'Mr. Chen',
      color: const Color(0xFFF97316),
      icon: Icons.public_rounded,
      currentGrade: 82.5,
      previousGrade: 80.0,
      letter: GradeLetter.bMinus,
      trend: TrendDirection.up,
      room: 'D-305',
      creditHours: 3,
      period: '4th Period',
      weeklyProgress: [75, 78, 79, 80, 80, 81, 82, 82.5],
      assignments: [
        AssignmentGrade(
          name: 'WWI Research Paper',
          type: AssignmentType.project,
          score: 83,
          maxScore: 100,
          dueDate: DateTime(2025, 3, 30),
          isGraded: true,
          weight: 0.3,
        ),
        AssignmentGrade(
          name: 'Map Quiz',
          type: AssignmentType.quiz,
          score: 7,
          maxScore: 10,
          dueDate: DateTime(2025, 4, 6),
          isGraded: true,
          weight: 0.05,
        ),
        AssignmentGrade(
          name: 'Chapter 12 HW',
          type: AssignmentType.homework,
          score: 18,
          maxScore: 20,
          dueDate: DateTime(2025, 4, 9),
          isGraded: true,
          weight: 0.1,
        ),
      ],
    ),
    SubjectGrade(
      id: 'art',
      name: 'Visual Arts',
      teacher: 'Ms. Patel',
      color: const Color(0xFF7C3AED),
      icon: Icons.palette_rounded,
      currentGrade: 99.0,
      previousGrade: 98.0,
      letter: GradeLetter.aPlusPlus,
      trend: TrendDirection.up,
      room: 'E-001',
      creditHours: 2,
      period: '5th Period',
      weeklyProgress: [95, 96, 97, 97, 98, 98, 99, 99],
      assignments: [
        AssignmentGrade(
          name: 'Portfolio Review',
          type: AssignmentType.project,
          score: 99,
          maxScore: 100,
          dueDate: DateTime(2025, 3, 28),
          isGraded: true,
          weight: 0.4,
        ),
        AssignmentGrade(
          name: 'Sketch Homework',
          type: AssignmentType.homework,
          score: 20,
          maxScore: 20,
          dueDate: DateTime(2025, 4, 4),
          isGraded: true,
          weight: 0.1,
        ),
      ],
    ),
    SubjectGrade(
      id: 'pe',
      name: 'Physical Ed.',
      teacher: 'Coach Williams',
      color: const Color(0xFF0EA5E9),
      icon: Icons.sports_soccer_rounded,
      currentGrade: 91.0,
      previousGrade: 88.5,
      letter: GradeLetter.a,
      trend: TrendDirection.up,
      room: 'GYM',
      creditHours: 2,
      period: '6th Period',
      weeklyProgress: [85, 86, 87, 88, 88, 89, 90, 91],
      assignments: [
        AssignmentGrade(
          name: 'Fitness Test',
          type: AssignmentType.test,
          score: 91,
          maxScore: 100,
          dueDate: DateTime(2025, 3, 20),
          isGraded: true,
          weight: 0.5,
        ),
        AssignmentGrade(
          name: 'Participation Log',
          type: AssignmentType.homework,
          score: 18,
          maxScore: 20,
          dueDate: DateTime(2025, 4, 8),
          isGraded: true,
          weight: 0.3,
        ),
      ],
    ),
  ];
}
