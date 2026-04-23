import 'package:flutter/material.dart';

// ─── Subject Model ─────────────────────────────────────────────────────────

class SubjectModel {
  final String id;
  final String name;
  final String category;
  final String emoji;
  final Color primaryColor;
  final Color secondaryColor;
  final int totalLessons;
  final int completedLessons;
  final double progressPercent;
  final String teacher;
  final String nextLesson;
  final DateTime nextLessonTime;
  final int streakDays;
  final int xp;
  final String difficulty;
  final List<String> recentTopics;
  final int assignmentsDue;
  final double grade;

  const SubjectModel({
    required this.id,
    required this.name,
    required this.category,
    required this.emoji,
    required this.primaryColor,
    required this.secondaryColor,
    required this.totalLessons,
    required this.completedLessons,
    required this.progressPercent,
    required this.teacher,
    required this.nextLesson,
    required this.nextLessonTime,
    required this.streakDays,
    required this.xp,
    required this.difficulty,
    required this.recentTopics,
    required this.assignmentsDue,
    required this.grade,
  });
}

// ─── Task Enums ────────────────────────────────────────────────────────────

enum TaskPriority { low, medium, high, urgent }

enum TaskStatus { notStarted, inProgress, done, overdue }

enum TaskType { worksheet, writing, project, study, labWork, reading, quiz }

// ─── Task Model ────────────────────────────────────────────────────────────

class TaskModel {
  final String id;
  final String title;
  final String description;
  final String subjectId;
  final String subjectName;
  final String subjectEmoji;
  final Color subjectColor;
  final Color subjectSecondaryColor;
  final DateTime dueDate;
  final TaskPriority priority;
  final TaskStatus status;
  final TaskType type;
  final int points;
  final int attachmentsCount;
  final List<String> steps;
  final int completedSteps;
  final String teacher;

  const TaskModel({
    required this.id,
    required this.title,
    required this.description,
    required this.subjectId,
    required this.subjectName,
    required this.subjectEmoji,
    required this.subjectColor,
    required this.subjectSecondaryColor,
    required this.dueDate,
    required this.priority,
    required this.status,
    required this.type,
    required this.points,
    required this.attachmentsCount,
    required this.steps,
    required this.completedSteps,
    required this.teacher,
  });

  double get stepProgress =>
      steps.isEmpty ? 0 : completedSteps / steps.length;

  bool get isDone => status == TaskStatus.done;
  bool get isOverdue => status == TaskStatus.overdue;

  TaskModel copyWith({
    TaskStatus? status,
    int? completedSteps,
  }) {
    return TaskModel(
      id: id,
      title: title,
      description: description,
      subjectId: subjectId,
      subjectName: subjectName,
      subjectEmoji: subjectEmoji,
      subjectColor: subjectColor,
      subjectSecondaryColor: subjectSecondaryColor,
      dueDate: dueDate,
      priority: priority,
      status: status ?? this.status,
      type: type,
      points: points,
      attachmentsCount: attachmentsCount,
      steps: steps,
      completedSteps: completedSteps ?? this.completedSteps,
      teacher: teacher,
    );
  }
}

// ─── Dummy Data ────────────────────────────────────────────────────────────

class DummyData {
  static final List<SubjectModel> subjects = [
    SubjectModel(
      id: 'math',
      name: 'Mathematics',
      category: 'STEM',
      emoji: '📐',
      primaryColor: const Color(0xFF4F46E5),
      secondaryColor: const Color(0xFF818CF8),
      totalLessons: 48,
      completedLessons: 31,
      progressPercent: 0.65,
      teacher: 'Mr. Ahmed',
      nextLesson: 'Quadratic Equations',
      nextLessonTime: DateTime.now().add(const Duration(hours: 2)),
      streakDays: 14,
      xp: 2340,
      difficulty: 'Hard',
      recentTopics: ['Algebra', 'Geometry', 'Trigonometry'],
      assignmentsDue: 2,
      grade: 87.5,
    ),
    SubjectModel(
      id: 'science',
      name: 'Science',
      category: 'STEM',
      emoji: '🔬',
      primaryColor: const Color(0xFF059669),
      secondaryColor: const Color(0xFF34D399),
      totalLessons: 40,
      completedLessons: 28,
      progressPercent: 0.70,
      teacher: 'Mrs. Okafor',
      nextLesson: 'Photosynthesis',
      nextLessonTime: DateTime.now().add(const Duration(hours: 5)),
      streakDays: 7,
      xp: 1980,
      difficulty: 'Medium',
      recentTopics: ['Biology', 'Chemistry', 'Physics'],
      assignmentsDue: 1,
      grade: 92.0,
    ),
    SubjectModel(
      id: 'english',
      name: 'English',
      category: 'Language',
      emoji: '📚',
      primaryColor: const Color(0xFFDB2777),
      secondaryColor: const Color(0xFFF472B6),
      totalLessons: 36,
      completedLessons: 20,
      progressPercent: 0.56,
      teacher: 'Ms. Johnson',
      nextLesson: 'Creative Writing',
      nextLessonTime: DateTime.now().add(const Duration(hours: 1)),
      streakDays: 21,
      xp: 3100,
      difficulty: 'Medium',
      recentTopics: ['Grammar', 'Literature', 'Poetry'],
      assignmentsDue: 3,
      grade: 78.0,
    ),
    SubjectModel(
      id: 'history',
      name: 'History',
      category: 'Humanities',
      emoji: '🏛️',
      primaryColor: const Color(0xFFD97706),
      secondaryColor: const Color(0xFFFBBF24),
      totalLessons: 32,
      completedLessons: 18,
      progressPercent: 0.56,
      teacher: 'Mr. Ibrahim',
      nextLesson: 'World War II',
      nextLessonTime: DateTime.now().add(const Duration(hours: 24)),
      streakDays: 5,
      xp: 1450,
      difficulty: 'Easy',
      recentTopics: ['Ancient Egypt', 'Roman Empire', 'Middle Ages'],
      assignmentsDue: 0,
      grade: 85.0,
    ),
    SubjectModel(
      id: 'art',
      name: 'Visual Art',
      category: 'Creative',
      emoji: '🎨',
      primaryColor: const Color(0xFF7C3AED),
      secondaryColor: const Color(0xFFA78BFA),
      totalLessons: 24,
      completedLessons: 19,
      progressPercent: 0.79,
      teacher: 'Ms. Adeyemi',
      nextLesson: 'Watercolor Basics',
      nextLessonTime: DateTime.now().add(const Duration(hours: 10)),
      streakDays: 30,
      xp: 4200,
      difficulty: 'Easy',
      recentTopics: ['Sketching', 'Color Theory', 'Portraits'],
      assignmentsDue: 1,
      grade: 96.5,
    ),
    SubjectModel(
      id: 'pe',
      name: 'Physical Ed.',
      category: 'Health',
      emoji: '⚽',
      primaryColor: const Color(0xFF0284C7),
      secondaryColor: const Color(0xFF38BDF8),
      totalLessons: 28,
      completedLessons: 22,
      progressPercent: 0.79,
      teacher: 'Coach Bello',
      nextLesson: 'Team Sports',
      nextLessonTime: DateTime.now().add(const Duration(hours: 3)),
      streakDays: 10,
      xp: 2800,
      difficulty: 'Easy',
      recentTopics: ['Football', 'Athletics', 'Swimming'],
      assignmentsDue: 0,
      grade: 94.0,
    ),
    SubjectModel(
      id: 'music',
      name: 'Music',
      category: 'Creative',
      emoji: '🎵',
      primaryColor: const Color(0xFFE91E63),
      secondaryColor: const Color(0xFFF48FB1),
      totalLessons: 20,
      completedLessons: 8,
      progressPercent: 0.40,
      teacher: 'Mr. Chukwu',
      nextLesson: 'Reading Sheet Music',
      nextLessonTime: DateTime.now().add(const Duration(hours: 48)),
      streakDays: 3,
      xp: 920,
      difficulty: 'Hard',
      recentTopics: ['Notes', 'Rhythm', 'Scales'],
      assignmentsDue: 2,
      grade: 72.0,
    ),
    SubjectModel(
      id: 'geography',
      name: 'Geography',
      category: 'Humanities',
      emoji: '🌍',
      primaryColor: const Color(0xFF0891B2),
      secondaryColor: const Color(0xFF67E8F9),
      totalLessons: 30,
      completedLessons: 15,
      progressPercent: 0.50,
      teacher: 'Mrs. Nwosu',
      nextLesson: 'Climate Zones',
      nextLessonTime: DateTime.now().add(const Duration(hours: 30)),
      streakDays: 6,
      xp: 1320,
      difficulty: 'Medium',
      recentTopics: ['Maps', 'Continents', 'Weather'],
      assignmentsDue: 1,
      grade: 80.5,
    ),
    SubjectModel(
      id: 'coding',
      name: 'Coding',
      category: 'STEM',
      emoji: '💻',
      primaryColor: const Color(0xFF1D4ED8),
      secondaryColor: const Color(0xFF60A5FA),
      totalLessons: 36,
      completedLessons: 12,
      progressPercent: 0.33,
      teacher: 'Mr. Eze',
      nextLesson: 'Loops & Functions',
      nextLessonTime: DateTime.now().add(const Duration(hours: 8)),
      streakDays: 9,
      xp: 1750,
      difficulty: 'Hard',
      recentTopics: ['Scratch', 'Python Basics', 'Algorithms'],
      assignmentsDue: 1,
      grade: 83.0,
    ),
    SubjectModel(
      id: 'french',
      name: 'French',
      category: 'Language',
      emoji: '🇫🇷',
      primaryColor: const Color(0xFF9333EA),
      secondaryColor: const Color(0xFFC084FC),
      totalLessons: 44,
      completedLessons: 30,
      progressPercent: 0.68,
      teacher: 'Mme. Dubois',
      nextLesson: 'Verbe Être',
      nextLessonTime: DateTime.now().add(const Duration(hours: 6)),
      streakDays: 18,
      xp: 2650,
      difficulty: 'Medium',
      recentTopics: ['Greetings', 'Numbers', 'Family'],
      assignmentsDue: 0,
      grade: 88.5,
    ),
  ];

  static const List<String> subjectFilters = [
    'All',
    'STEM',
    'Language',
    'Humanities',
    'Creative',
    'Health',
  ];

  static const List<String> taskStatusFilters = [
    'All',
    'Today',
    'Upcoming',
    'Overdue',
    'Done',
  ];

  static final List<TaskModel> tasks = [
    TaskModel(
      id: 't1',
      title: 'Solve quadratic equations worksheet',
      description:
          'Complete pages 34–37 from the algebra workbook. Show all working steps clearly.',
      subjectId: 'math',
      subjectName: 'Mathematics',
      subjectEmoji: '📐',
      subjectColor: Color(0xFF4F46E5),
      subjectSecondaryColor: Color(0xFF818CF8),
      dueDate: DateTime.now().add(Duration(hours: 3)),
      priority: TaskPriority.high,
      status: TaskStatus.inProgress,
      type: TaskType.worksheet,
      points: 50,
      attachmentsCount: 2,
      steps: ['Read instructions', 'Solve section A', 'Solve section B', 'Check answers'],
      completedSteps: 2,
      teacher: 'Mr. Ahmed',
    ),
    TaskModel(
      id: 't2',
      title: 'Write a creative short story',
      description:
          'Write a 300-word story on the topic: "A day I will never forget". Use vivid descriptions.',
      subjectId: 'english',
      subjectName: 'English',
      subjectEmoji: '📚',
      subjectColor: Color(0xFFDB2777),
      subjectSecondaryColor: Color(0xFFF472B6),
      dueDate: DateTime.now().add(Duration(hours: 1, minutes: 30)),
      priority: TaskPriority.urgent,
      status: TaskStatus.notStarted,
      type: TaskType.writing,
      points: 75,
      attachmentsCount: 0,
      steps: ['Brainstorm ideas', 'Write draft', 'Proofread', 'Submit'],
      completedSteps: 0,
      teacher: 'Ms. Johnson',
    ),
    TaskModel(
      id: 't3',
      title: 'Photosynthesis diagram & notes',
      description:
          'Draw and label a full photosynthesis diagram. Include both light-dependent and light-independent reactions.',
      subjectId: 'science',
      subjectName: 'Science',
      subjectEmoji: '🔬',
      subjectColor: Color(0xFF059669),
      subjectSecondaryColor: Color(0xFF34D399),
      dueDate: DateTime.now().add(Duration(days: 1, hours: 2)),
      priority: TaskPriority.medium,
      status: TaskStatus.inProgress,
      type: TaskType.labWork,
      points: 60,
      attachmentsCount: 1,
      steps: ['Read chapter 5', 'Draw diagram', 'Label all parts', 'Add written notes'],
      completedSteps: 1,
      teacher: 'Mrs. Okafor',
    ),
    TaskModel(
      id: 't4',
      title: 'French vocabulary quiz prep',
      description:
          'Memorise 30 French words from Unit 4. Practice using the Quizlet flashcard set.',
      subjectId: 'french',
      subjectName: 'French',
      subjectEmoji: '🇫🇷',
      subjectColor: Color(0xFF9333EA),
      subjectSecondaryColor: Color(0xFFC084FC),
      dueDate: DateTime.now().add(Duration(days: 2)),
      priority: TaskPriority.medium,
      status: TaskStatus.notStarted,
      type: TaskType.study,
      points: 40,
      attachmentsCount: 0,
      steps: ['Review vocab list', 'Practice flashcards', 'Self-test'],
      completedSteps: 0,
      teacher: 'Mme. Dubois',
    ),
    TaskModel(
      id: 't5',
      title: 'Watercolour self-portrait',
      description:
          'Complete a watercolour portrait using techniques from class. A4 minimum size, submitted in person.',
      subjectId: 'art',
      subjectName: 'Visual Art',
      subjectEmoji: '🎨',
      subjectColor: Color(0xFF7C3AED),
      subjectSecondaryColor: Color(0xFFA78BFA),
      dueDate: DateTime.now().subtract(Duration(days: 1)),
      priority: TaskPriority.low,
      status: TaskStatus.done,
      type: TaskType.project,
      points: 100,
      attachmentsCount: 3,
      steps: ['Sketch outline', 'Apply base wash', 'Add details', 'Final touches', 'Submit'],
      completedSteps: 5,
      teacher: 'Ms. Adeyemi',
    ),
    TaskModel(
      id: 't6',
      title: 'WWII timeline poster',
      description:
          'Create a detailed timeline poster covering key events of World War II from 1939 to 1945.',
      subjectId: 'history',
      subjectName: 'History',
      subjectEmoji: '🏛️',
      subjectColor: Color(0xFFD97706),
      subjectSecondaryColor: Color(0xFFFBBF24),
      dueDate: DateTime.now().subtract(Duration(hours: 5)),
      priority: TaskPriority.urgent,
      status: TaskStatus.overdue,
      type: TaskType.project,
      points: 80,
      attachmentsCount: 0,
      steps: ['Research events', 'Organise timeline', 'Design poster', 'Present to class'],
      completedSteps: 2,
      teacher: 'Mr. Ibrahim',
    ),
    TaskModel(
      id: 't7',
      title: 'Python: number guessing game',
      description:
          'Write a number guessing game with higher/lower hints and a score counter in Python.',
      subjectId: 'coding',
      subjectName: 'Coding',
      subjectEmoji: '💻',
      subjectColor: Color(0xFF1D4ED8),
      subjectSecondaryColor: Color(0xFF60A5FA),
      dueDate: DateTime.now().add(Duration(days: 4)),
      priority: TaskPriority.medium,
      status: TaskStatus.notStarted,
      type: TaskType.project,
      points: 120,
      attachmentsCount: 1,
      steps: ['Plan logic', 'Write the code', 'Test the game', 'Submit on GitHub'],
      completedSteps: 0,
      teacher: 'Mr. Eze',
    ),
    TaskModel(
      id: 't8',
      title: 'Climate zones map labelling',
      description:
          'Label all major climate zones on a blank world map using colours and a legend key.',
      subjectId: 'geography',
      subjectName: 'Geography',
      subjectEmoji: '🌍',
      subjectColor: Color(0xFF0891B2),
      subjectSecondaryColor: Color(0xFF67E8F9),
      dueDate: DateTime.now().add(Duration(days: 1, hours: 3)),
      priority: TaskPriority.low,
      status: TaskStatus.inProgress,
      type: TaskType.worksheet,
      points: 45,
      attachmentsCount: 1,
      steps: ['Download blank map', 'Research zones', 'Colour and label', 'Add legend'],
      completedSteps: 2,
      teacher: 'Mrs. Nwosu',
    ),
    TaskModel(
      id: 't9',
      title: 'Practise scales C, G and D major',
      description:
          'Practise all three scales at 60, 80, and 100 BPM. Record a short video as proof.',
      subjectId: 'music',
      subjectName: 'Music',
      subjectEmoji: '🎵',
      subjectColor: Color(0xFFE91E63),
      subjectSecondaryColor: Color(0xFFF48FB1),
      dueDate: DateTime.now().subtract(Duration(days: 2)),
      priority: TaskPriority.low,
      status: TaskStatus.done,
      type: TaskType.study,
      points: 30,
      attachmentsCount: 0,
      steps: ['Warm up', 'C major', 'G major', 'D major', 'Record video'],
      completedSteps: 5,
      teacher: 'Mr. Chukwu',
    ),
    TaskModel(
      id: 't10',
      title: 'Read chapter 6 and summarise',
      description:
          'Read chapter 6 of "Animal Farm" and write a half-page summary of the key events.',
      subjectId: 'english',
      subjectName: 'English',
      subjectEmoji: '📚',
      subjectColor: Color(0xFFDB2777),
      subjectSecondaryColor: Color(0xFFF472B6),
      dueDate: DateTime.now().add(Duration(days: 3)),
      priority: TaskPriority.medium,
      status: TaskStatus.notStarted,
      type: TaskType.reading,
      points: 35,
      attachmentsCount: 0,
      steps: ['Read chapter', 'Take notes', 'Write summary'],
      completedSteps: 0,
      teacher: 'Ms. Johnson',
    ),
  ];
}
