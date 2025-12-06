class AppConstants {
  // App Info
  static const String appName = 'EdGenie';
  static const String appVersion = '1.0.0';
  static const String appTagline = 'Your Cambridge Exam Companion';

  // Supabase Tables
  static const String profilesTable = 'profiles';
  static const String subjectsTable = 'subjects';
  static const String topicsTable = 'topics';
  static const String questionsTable = 'questions';
  static const String quizzesTable = 'quizzes';
  static const String quizAttemptsTable = 'quiz_attempts';
  static const String userProgressTable = 'user_progress';
  static const String badgesTable = 'badges';
  static const String userBadgesTable = 'user_badges';
  static const String dailyStreaksTable = 'daily_streaks';

  // Quiz Settings
  static const int defaultQuizSize = 10;
  static const int maxQuizSize = 50;
  static const int minQuizSize = 5;

  // Progress Thresholds
  static const int streakGoal = 7;
  static const double passPercentage = 60.0;
  static const double excellentPercentage = 85.0;

  // Storage Keys
  static const String isOnboardedKey = 'is_onboarded';
  static const String themeKey = 'theme_mode';
  static const String languageKey = 'language';
}

