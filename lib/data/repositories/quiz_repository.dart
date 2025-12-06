import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:uuid/uuid.dart';
import '../../core/config/supabase_config.dart';
import '../models/question_model.dart';
import '../models/quiz_model.dart';
import '../models/subject_model.dart';
import '../models/topic_model.dart';
import 'past_paper_repository.dart';

class QuizRepository {
  final SupabaseClient _supabase = SupabaseConfig.client;
  final _uuid = const Uuid();

  // Get all subjects
  Future<List<Subject>> getSubjects({String? level}) async {
    print('🔍 QuizRepository: Fetching subjects${level != null ? ' for level: $level' : ''}');
    var query = _supabase.from('subjects').select();

    if (level != null) {
      query = query.eq('level', level);
    }

    try {
      final response = await query;
      print('🔍 QuizRepository: Raw response: $response');
      final subjects = (response as List).map((json) => Subject.fromJson(json)).toList();
      print('🔍 QuizRepository: Parsed ${subjects.length} subjects');
      return subjects;
    } catch (e) {
      print('❌ QuizRepository: Error fetching subjects: $e');
      rethrow;
    }
  }

  // Get topics by subject
  Future<List<Topic>> getTopicsBySubject(String subjectId) async {
    final response = await _supabase
        .from('topics')
        .select()
        .eq('subject_id', subjectId)
        .order('order_index');
    
    return (response as List).map((json) => Topic.fromJson(json)).toList();
  }

  // Get questions by topic
  Future<List<Question>> getQuestionsByTopic(
    String topicId, {
    int? limit,
    String? difficulty,
  }) async {
    print('🔍 QuizRepository: Fetching questions for topic: $topicId, limit: $limit, difficulty: $difficulty');
    var query = _supabase.from('questions').select().eq('topic_id', topicId);

    if (difficulty != null && difficulty != 'all') {
      query = query.eq('difficulty', difficulty);
    }

    try {
      final response = await (limit != null ? query.limit(limit) : query);
      print('🔍 QuizRepository: Raw response type: ${response.runtimeType}');
      print('🔍 QuizRepository: Raw response length: ${(response as List).length}');

      if ((response as List).isEmpty) {
        print('⚠️ QuizRepository: No questions found for topic: $topicId');
        print('   - Check if questions table has data');
        print('   - Check if topic_id matches: $topicId');
      }

      final questions = (response as List).map((json) => Question.fromJson(json)).toList();
      print('🔍 QuizRepository: Successfully parsed ${questions.length} questions');

      for (var i = 0; i < questions.length && i < 3; i++) {
        print('   - Question ${i+1}: ${questions[i].questionText.substring(0, questions[i].questionText.length > 50 ? 50 : questions[i].questionText.length)}...');
      }

      return questions;
    } catch (e) {
      print('❌ QuizRepository: Error fetching questions: $e');
      rethrow;
    }
  }

  // Generate quiz from topic
  Future<Quiz> generateQuiz({
    required String topicId,
    required int numberOfQuestions,
    String difficulty = 'all',
  }) async {
    print('🔄 QuizRepository: Generating quiz for topic: $topicId, questions: $numberOfQuestions');
    final userId = _supabase.auth.currentUser!.id;

    // Get random questions
    var questions = await getQuestionsByTopic(
      topicId,
      limit: numberOfQuestions,
      difficulty: difficulty,
    );

    // If no questions available, extract from past papers
    if (questions.isEmpty) {
      print('📚 QuizRepository: No questions found, extracting from past papers...');

      // Get topic and subject info
      final topicInfo = await _getTopicInfo(topicId);
      if (topicInfo != null) {
        final subjectName = topicInfo['subject_name'];
        final level = topicInfo['level'];
        if (subjectName != null && level != null) {
          final pastPaperRepo = PastPaperRepository();
          questions = await pastPaperRepo.extractQuestions(
            subject: subjectName,
            level: level,
            maxQuestions: numberOfQuestions,
          );
        }

        // Try again after extraction
        if (questions.isEmpty) {
          questions = await getQuestionsByTopic(
            topicId,
            limit: numberOfQuestions,
            difficulty: difficulty,
          );
        }
      }
    }

    print('✅ QuizRepository: Final question count: ${questions.length}');

    // Shuffle questions
    questions.shuffle();

    // Create quiz record
    final quizId = _uuid.v4();
    final quizData = {
      'id': quizId,
      'user_id': userId,
      'topic_id': topicId,
      'title': 'Practice Quiz',
      'total_questions': questions.length,
      'created_at': DateTime.now().toIso8601String(),
    };

    await _supabase.from('quizzes').insert(quizData);

    return Quiz(
      id: quizId,
      userId: userId,
      topicId: topicId,
      title: 'Practice Quiz',
      totalQuestions: questions.length,
      questions: questions,
      createdAt: DateTime.now(),
    );
  }

  // Start quiz attempt
  Future<String> startQuizAttempt(String quizId, int totalQuestions) async {
    final userId = _supabase.auth.currentUser!.id;
    final attemptId = _uuid.v4();

    await _supabase.from('quiz_attempts').insert({
      'id': attemptId,
      'quiz_id': quizId,
      'user_id': userId,
      'status': 'in_progress',
      'total_questions': totalQuestions,
      'score': 0,
      'correct_answers': 0,
      'started_at': DateTime.now().toIso8601String(),
      'answers': {},
    });

    return attemptId;
  }

  // Get quiz
  Future<Quiz> getQuiz(String quizId) async {
    print('🔍 QuizRepository: Getting quiz: $quizId');

    // Get quiz basic info
    final quizResponse = await _supabase
        .from('quizzes')
        .select()
        .eq('id', quizId)
        .single();

    // Get questions for this quiz
    final questions = await getQuestionsByTopic(quizResponse['topic_id']);

    final quiz = Quiz(
      id: quizResponse['id'],
      userId: quizResponse['user_id'],
      topicId: quizResponse['topic_id'],
      title: quizResponse['title'] ?? 'Quiz',
      totalQuestions: questions.length,
      questions: questions,
      createdAt: DateTime.parse(quizResponse['created_at']),
    );

    print('✅ QuizRepository: Loaded quiz ${quiz.id} with ${quiz.questions.length} questions');
    return quiz;
  }

  // Get quiz attempt
  Future<QuizAttempt> getQuizAttempt(String attemptId) async {
    print('🔍 QuizRepository: Getting quiz attempt: $attemptId');
    final response = await _supabase
        .from('quiz_attempts')
        .select('*, quizzes(*)')
        .eq('id', attemptId)
        .single();

    final attempt = QuizAttempt.fromJson(response);
    print('✅ QuizRepository: Loaded attempt: ${attempt.id}, quiz: ${attempt.quizId}');
    return attempt;
  }

  // Watch quiz attempt (real-time)
  Stream<QuizAttempt> watchQuizAttempt(String attemptId) {
    return _supabase
        .from('quiz_attempts')
        .stream(primaryKey: ['id'])
        .eq('id', attemptId)
        .map((data) => QuizAttempt.fromJson(data.first));
  }

  // Submit answer
  Future<void> submitAnswer({
    required String attemptId,
    required String questionId,
    required String answer,
    required bool isCorrect,
  }) async {
    // Get current attempt
    final attempt = await _supabase
        .from('quiz_attempts')
        .select()
        .eq('id', attemptId)
        .single();

    Map<String, dynamic> answers = Map<String, dynamic>.from(attempt['answers'] ?? {});
    answers[questionId] = {
      'answer': answer,
      'is_correct': isCorrect,
      'timestamp': DateTime.now().toIso8601String(),
    };

    final correctCount = answers.values.where((v) => v['is_correct'] == true).length;
    final totalQuestions = attempt['total_questions'] as int;

    // Update attempt
    await _supabase.from('quiz_attempts').update({
      'answers': answers,
      'correct_answers': correctCount,
      'score': ((correctCount / totalQuestions) * 100).round(),
    }).eq('id', attemptId);
  }

  // Complete quiz
  Future<QuizAttempt> completeQuiz(String attemptId, int timeTakenSeconds) async {
    await _supabase.from('quiz_attempts').update({
      'status': 'completed',
      'completed_at': DateTime.now().toIso8601String(),
      'time_taken': timeTakenSeconds,
    }).eq('id', attemptId);

    // Update streak
    final userId = _supabase.auth.currentUser!.id;
    await _updateDailyStreak(userId);

    // Get final attempt data
    final response = await _supabase
        .from('quiz_attempts')
        .select()
        .eq('id', attemptId)
        .single();

    return QuizAttempt.fromJson(response);
  }

  // Update daily streak
  Future<void> _updateDailyStreak(String userId) async {
    final today = DateTime.now().toIso8601String().split('T')[0];

    final existing = await _supabase
        .from('daily_streaks')
        .select()
        .eq('user_id', userId)
        .eq('streak_date', today)
        .maybeSingle();

    if (existing == null) {
      await _supabase.from('daily_streaks').insert({
        'user_id': userId,
        'streak_date': today,
        'quizzes_completed': 1,
      });
    } else {
      await _supabase.from('daily_streaks').update({
        'quizzes_completed': (existing['quizzes_completed'] as int) + 1,
      }).eq('id', existing['id']);
    }
  }

  // Get user's quiz history
  Future<List<QuizAttempt>> getQuizHistory(String userId, {int limit = 10}) async {
    final response = await _supabase
        .from('quiz_attempts')
        .select()
        .eq('user_id', userId)
        .eq('status', 'completed')
        .order('completed_at', ascending: false)
        .limit(limit);

    return (response as List).map((json) => QuizAttempt.fromJson(json)).toList();
  }

  // Get current streak
  Future<int> getCurrentStreak(String userId) async {
    final response = await _supabase
        .from('daily_streaks')
        .select()
        .eq('user_id', userId)
        .order('streak_date', ascending: false)
        .limit(30);

    if (response.isEmpty) return 0;

    int streak = 0;
    DateTime? lastDate;

    for (var record in response) {
      final date = DateTime.parse(record['streak_date']);
      
      if (lastDate == null) {
        lastDate = date;
        streak = 1;
      } else {
        final difference = lastDate.difference(date).inDays;
        if (difference == 1) {
          streak++;
          lastDate = date;
        } else {
          break;
        }
      }
    }

    return streak;
  }

  // Get topic and subject information
  Future<Map<String, String>?> _getTopicInfo(String topicId) async {
    try {
      final response = await _supabase
          .from('topics')
          .select('name, subjects!inner(name, level)')
          .eq('id', topicId)
          .single();

      return {
        'topic_name': response['name'],
        'subject_name': response['subjects']['name'],
        'level': response['subjects']['level'],
      };
    } catch (e) {
      print('❌ QuizRepository: Error getting topic info: $e');
      return null;
    }
  }
}

