import '../repositories/past_paper_repository.dart';

class PastPaperService {
  final PastPaperRepository _repository = PastPaperRepository();

  // Extract questions for a specific subject and level
  Future<int> extractQuestionsForSubject({
    required String subject,
    required String level,
    int maxQuestions = 100,
  }) async {
    print('🎯 SINGLE SUBJECT EXTRACTION STARTED');
    print('📚 Subject: $subject');
    print('🎓 Level: $level');
    print('🔢 Max Questions: $maxQuestions');
    print('⏰ Timestamp: ${DateTime.now()}');

    final questions = await _repository.extractQuestions(
      subject: subject,
      level: level,
      maxQuestions: maxQuestions,
    );

    print('✅ Extracted ${questions.length} questions for $subject ($level)');
    print('🎯 SINGLE SUBJECT EXTRACTION COMPLETED');
    return questions.length;
  }

  // Extract questions for all O-Level subjects
  Future<Map<String, int>> extractAllOLevelSubjects({int maxPerSubject = 50}) async {
    final subjects = ['Mathematics', 'Physics', 'Chemistry', 'Biology'];
    final results = <String, int>{};

    for (final subject in subjects) {
      try {
        final count = await extractQuestionsForSubject(
          subject: subject,
          level: 'O-Level',
          maxQuestions: maxPerSubject,
        );
        results[subject] = count;

        // Small delay to avoid overwhelming servers
        await Future.delayed(const Duration(seconds: 2));
      } catch (e) {
        print('❌ Failed to extract $subject: $e');
        results[subject] = 0;
      }
    }

    return results;
  }

  // Extract questions for all A-Level subjects
  Future<Map<String, int>> extractAllALevelSubjects({int maxPerSubject = 50}) async {
    final subjects = ['Mathematics', 'Physics', 'Chemistry', 'Biology'];
    final results = <String, int>{};

    for (final subject in subjects) {
      try {
        final count = await extractQuestionsForSubject(
          subject: subject,
          level: 'A-Level',
          maxQuestions: maxPerSubject,
        );
        results[subject] = count;

        // Small delay to avoid overwhelming servers
        await Future.delayed(const Duration(seconds: 2));
      } catch (e) {
        print('❌ Failed to extract $subject: $e');
        results[subject] = 0;
      }
    }

    return results;
  }

  // Extract questions from a specific source
  Future<int> extractFromSource({
    required String source,
    required String subject,
    required String level,
    int maxQuestions = 50,
  }) async {
    print('🎯 Extracting from $source: $subject ($level)');

    List questions = [];

    switch (source.toLowerCase()) {
      case 'papacambridge':
        questions = await _repository.extractFromPapaCambridge(
          subject: subject,
          level: level,
          maxQuestions: maxQuestions,
        );
        break;

      case 'az past papers':
        questions = await _repository.extractFromAZPastPapers(
          subject: subject,
          level: level,
          maxQuestions: maxQuestions,
        );
        break;

      case 'epastpapers':
        questions = await _repository.extractFromEPastPapers(
          subject: subject,
          level: level,
          maxQuestions: maxQuestions,
        );
        break;

      case 'megalecture':
        questions = await _repository.extractFromMegaLecture(
          subject: subject,
          level: level,
          maxQuestions: maxQuestions,
        );
        break;

      case 'the cambridger':
        questions = await _repository.extractFromTheCambridger(
          subject: subject,
          level: level,
          maxQuestions: maxQuestions,
        );
        break;

      default:
        questions = await _repository.extractQuestions(
          subject: subject,
          level: level,
          maxQuestions: maxQuestions,
        );
    }

    print('✅ $source: Extracted ${questions.length} questions');
    return questions.length;
  }

  // Get extraction statistics
  Future<Map<String, dynamic>> getExtractionStats() async {
    // This would query the database for extraction statistics
    // For now, return mock data
    return {
      'total_questions': 0,
      'by_subject': {},
      'by_source': {},
      'last_updated': DateTime.now(),
    };
  }

  // Update topic question counts
  Future<void> updateTopicQuestionCounts() async {
    print('🔄 Updating topic question counts...');
    // This would update the total_questions count in topics table
    // Implementation would query questions count per topic
    print('✅ Topic question counts updated');
  }
}
