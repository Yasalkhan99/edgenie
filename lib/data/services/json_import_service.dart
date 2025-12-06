import 'dart:convert';
import 'package:flutter/services.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../core/config/supabase_config.dart';
import '../models/past_paper_question_model.dart';
import '../models/question_model.dart';

/// Service to import questions from local JSON past paper files
class JsonImportService {
  final SupabaseClient _supabase = SupabaseConfig.client;

  /// Import all questions from a JSON file
  Future<int> importFromJsonFile(String assetPath, String subjectCode) async {
    print('📥 Importing questions from: $assetPath');
    
    try {
      // Load JSON file from assets
      print('🔍 Attempting to load asset: $assetPath');
      var jsonString = await rootBundle.loadString(assetPath);
      print('✅ Asset loaded, length: ${jsonString.length} characters');
      
      // Remove markdown code block syntax if present
      jsonString = jsonString.trim();
      if (jsonString.startsWith('```json')) {
        print('🔧 Removing ```json prefix');
        jsonString = jsonString.substring(7); // Remove ```json
      }
      if (jsonString.startsWith('```')) {
        print('🔧 Removing ``` prefix');
        jsonString = jsonString.substring(3); // Remove ```
      }
      if (jsonString.endsWith('```')) {
        print('🔧 Removing ``` suffix');
        jsonString = jsonString.substring(0, jsonString.length - 3); // Remove trailing ```
      }
      jsonString = jsonString.trim();
      
      print('🔍 Parsing JSON...');
      final List<dynamic> jsonList = json.decode(jsonString);
      
      print('📄 Loaded ${jsonList.length} questions from JSON');
      
      // Parse questions
      final questions = jsonList
          .map((json) => PastPaperQuestion.fromJson(json as Map<String, dynamic>))
          .toList();
      
      // Get subject and topics
      final subject = await _getSubjectByCode(subjectCode);
      if (subject == null) {
        print('❌ Subject not found for code: $subjectCode');
        return 0;
      }
      
      final topics = await _getTopicsForSubject(subject['id']);
      print('📚 Found ${topics.length} topics for subject');
      
      // Import questions
      int importedCount = 0;
      for (final ppQuestion in questions) {
        try {
          // Find matching topic
          final topicName = PastPaperQuestion.mapUnitToTopic(ppQuestion.unit);
          final topic = topics.firstWhere(
            (t) => t['name'] == topicName,
            orElse: () => topics.first, // Fallback to first topic
          );
          
          // Create question record
          final questionData = {
            'topic_id': topic['id'],
            'question_text': ppQuestion.getFullQuestionText(),
            'question_type': 'MCQ', // Default to MCQ
            'options': ppQuestion.generateOptions(),
            'correct_answer': ppQuestion.generateOptions()[0], // Placeholder
            'explanation': 'From ${ppQuestion.questionNumber}. Topics: ${ppQuestion.subTopics.join(", ")}',
            'difficulty': ppQuestion.determineDifficulty(),
            'paper_source': ppQuestion.questionNumber,
            'marks': ppQuestion.parts.isEmpty ? 1 : ppQuestion.parts.length,
          };
          
          await _supabase.from('questions').insert(questionData);
          importedCount++;
          
        } catch (e) {
          print('⚠️ Failed to import question ${ppQuestion.questionNumber}: $e');
        }
      }
      
      // Update topic counts
      await _updateTopicCounts(topics.map((t) => t['id'] as String).toList());
      
      print('✅ Successfully imported $importedCount/${questions.length} questions');
      return importedCount;
      
    } catch (e) {
      print('❌ Error importing JSON: $e');
      rethrow;
    }
  }

  /// Import questions from multiple JSON files
  Future<Map<String, int>> importMultipleFiles(
    Map<String, String> assetPaths,
  ) async {
    final results = <String, int>{};
    
    for (final entry in assetPaths.entries) {
      try {
        final count = await importFromJsonFile(entry.value, entry.key);
        results[entry.key] = count;
        
        // Small delay between imports
        await Future.delayed(const Duration(milliseconds: 500));
      } catch (e) {
        print('❌ Failed to import ${entry.key}: $e');
        results[entry.key] = 0;
      }
    }
    
    return results;
  }

  /// Get subject by code
  Future<Map<String, dynamic>?> _getSubjectByCode(String code) async {
    try {
      final response = await _supabase
          .from('subjects')
          .select()
          .eq('code', code)
          .maybeSingle();
      return response;
    } catch (e) {
      print('❌ Error getting subject: $e');
      return null;
    }
  }

  /// Get topics for a subject
  Future<List<Map<String, dynamic>>> _getTopicsForSubject(String subjectId) async {
    try {
      final response = await _supabase
          .from('topics')
          .select('id, name')
          .eq('subject_id', subjectId)
          .order('order_index');
      return List<Map<String, dynamic>>.from(response);
    } catch (e) {
      print('❌ Error getting topics: $e');
      return [];
    }
  }

  /// Update topic question counts
  Future<void> _updateTopicCounts(List<String> topicIds) async {
    for (final topicId in topicIds) {
      try {
        final count = await _supabase
            .from('questions')
            .count()
            .eq('topic_id', topicId);
        
        await _supabase
            .from('topics')
            .update({'total_questions': count})
            .eq('id', topicId);
      } catch (e) {
        print('⚠️ Failed to update count for topic $topicId: $e');
      }
    }
  }

  /// Clear all questions for a subject (useful for re-importing)
  Future<void> clearQuestionsForSubject(String subjectCode) async {
    print('🗑️ Clearing questions for subject: $subjectCode');
    
    final subject = await _getSubjectByCode(subjectCode);
    if (subject == null) return;
    
    final topics = await _getTopicsForSubject(subject['id']);
    final topicIds = topics.map((t) => t['id'] as String).toList();
    
    for (final topicId in topicIds) {
      await _supabase
          .from('questions')
          .delete()
          .eq('topic_id', topicId);
    }
    
    await _updateTopicCounts(topicIds);
    print('✅ Cleared questions for $subjectCode');
  }
}

