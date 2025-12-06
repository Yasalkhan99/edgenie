import 'package:supabase_flutter/supabase_flutter.dart';
import '../../core/config/supabase_config.dart';
import '../models/user_progress_model.dart';

class ProgressRepository {
  final SupabaseClient _supabase = SupabaseConfig.client;

  // Watch user progress (real-time)
  Stream<UserProgress> watchUserProgress(String userId, String subjectId) {
    return _supabase
        .from('user_progress')
        .stream(primaryKey: ['id']).map((data) {
          final filtered = data.where((item) => 
            item['user_id'] == userId && item['subject_id'] == subjectId
          ).toList();
          if (filtered.isEmpty) return UserProgress.empty();
          return UserProgress.fromJson(filtered.first);
        });
  }

  // Watch all user progress
  Stream<List<UserProgress>> watchAllUserProgress(String userId) {
    return _supabase
        .from('user_progress')
        .stream(primaryKey: ['id']).map((data) {
          final filtered = data.where((item) => item['user_id'] == userId).toList();
          return filtered.map((json) => UserProgress.fromJson(json)).toList();
        });
  }

  // Get overall progress
  Future<Map<String, dynamic>> getOverallProgress(String userId) async {
    final response = await _supabase
        .from('user_progress')
        .select('*, subjects!inner(name, code)')
        .eq('user_id', userId);

    int totalAttempted = 0;
    int totalCorrect = 0;

    for (var item in response) {
      totalAttempted += item['total_attempted'] as int;
      totalCorrect += item['total_correct'] as int;
    }

    return {
      'total_attempted': totalAttempted,
      'total_correct': totalCorrect,
      'by_subject': response,
    };
  }

  // Update progress after quiz completion
  Future<void> updateProgress({
    required String userId,
    required String topicId,
    required String subjectId,
    required int correctAnswers,
    required int totalQuestions,
  }) async {
    // Check if progress exists
    final existing = await _supabase
        .from('user_progress')
        .select()
        .eq('user_id', userId)
        .eq('topic_id', topicId)
        .maybeSingle();

    if (existing == null) {
      // Create new progress
      final accuracy = (correctAnswers / totalQuestions * 100);
      await _supabase.from('user_progress').insert({
        'user_id': userId,
        'subject_id': subjectId,
        'topic_id': topicId,
        'total_attempted': totalQuestions,
        'total_correct': correctAnswers,
        'accuracy': accuracy,
        'last_attempt_at': DateTime.now().toIso8601String(),
        'created_at': DateTime.now().toIso8601String(),
        'updated_at': DateTime.now().toIso8601String(),
      });
    } else {
      // Update existing progress
      final newTotal = (existing['total_attempted'] as int) + totalQuestions;
      final newCorrect = (existing['total_correct'] as int) + correctAnswers;
      final newAccuracy = (newCorrect / newTotal * 100);

      await _supabase.from('user_progress').update({
        'total_attempted': newTotal,
        'total_correct': newCorrect,
        'accuracy': newAccuracy,
        'last_attempt_at': DateTime.now().toIso8601String(),
        'updated_at': DateTime.now().toIso8601String(),
      }).eq('id', existing['id']);
    }
  }

  // Get subject progress
  Future<List<UserProgress>> getSubjectProgress(String userId, String subjectId) async {
    final response = await _supabase
        .from('user_progress')
        .select()
        .eq('user_id', userId)
        .eq('subject_id', subjectId);

    return (response as List).map((json) => UserProgress.fromJson(json)).toList();
  }

  // Get topic progress
  Future<UserProgress?> getTopicProgress(String userId, String topicId) async {
    final response = await _supabase
        .from('user_progress')
        .select()
        .eq('user_id', userId)
        .eq('topic_id', topicId)
        .maybeSingle();

    if (response == null) return null;
    return UserProgress.fromJson(response);
  }

  // Get statistics
  Future<Map<String, dynamic>> getStatistics(String userId) async {
    final progress = await getOverallProgress(userId);
    
    // Get streak info from profiles
    final profile = await _supabase
        .from('profiles')
        .select()
        .eq('id', userId)
        .single();

    return {
      'total_attempted': progress['total_attempted'],
      'total_correct': progress['total_correct'],
      'accuracy': progress['total_attempted'] > 0
          ? (progress['total_correct'] / progress['total_attempted'] * 100)
          : 0.0,
      'current_streak': profile['current_streak'] ?? 0,
      'total_points': profile['total_points'] ?? 0,
    };
  }
}

