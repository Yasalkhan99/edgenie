/// Model for parsing past paper JSON files
class PastPaperQuestion {
  final String questionNumber;
  final String? questionText;
  final String? image;
  final String unit;
  final String topic;
  final List<String> subTopics;
  final List<QuestionPart> parts;

  PastPaperQuestion({
    required this.questionNumber,
    this.questionText,
    this.image,
    required this.unit,
    required this.topic,
    required this.subTopics,
    required this.parts,
  });

  factory PastPaperQuestion.fromJson(Map<String, dynamic> json) {
    return PastPaperQuestion(
      questionNumber: json['QuestionNumber'] as String,
      questionText: json['Question_text'] as String?,
      image: json['image'] as String?,
      unit: json['Unit'] as String,
      topic: json['Topic'] as String,
      subTopics: (json['Sub_topic'] as List?)
          ?.map((e) => e.toString())
          .toList() ?? [],
      parts: (json['Parts'] as List?)
          ?.map((e) => QuestionPart.fromJson(e as Map<String, dynamic>))
          .toList() ?? [],
    );
  }

  /// Map JSON unit names to app topic names
  static String mapUnitToTopic(String unit) {
    final mapping = {
      'Number': 'Number',
      'Algebra and graphs': 'Algebra',
      'Coordinate geometry': 'Algebra',
      'Geometry': 'Geometry',
      'Statistics': 'Statistics',
      'Trigonometry': 'Trigonometry',
      'Mensuration': 'Geometry',
      'Vectors and transformations': 'Geometry',
      'Probability': 'Statistics',
    };
    return mapping[unit] ?? 'Algebra'; // Default to Algebra
  }

  /// Determine difficulty based on question characteristics
  String determineDifficulty() {
    if (parts.length > 2) return 'Hard';
    if (parts.length == 2) return 'Medium';
    if (parts.isEmpty && questionText != null && questionText!.length > 100) {
      return 'Medium';
    }
    return 'Easy';
  }

  /// Generate MCQ options from the question
  List<String> generateOptions() {
    // For now, generate placeholder options
    // In a real implementation, you'd extract from mark schemes
    return ['Option A', 'Option B', 'Option C', 'Option D'];
  }

  /// Get full question text combining main text and parts
  String getFullQuestionText() {
    if (parts.isEmpty) {
      return questionText ?? 'Question text not available';
    }
    
    final buffer = StringBuffer();
    if (questionText != null && questionText!.isNotEmpty) {
      buffer.writeln(questionText);
      buffer.writeln();
    }
    
    for (var i = 0; i < parts.length; i++) {
      final part = parts[i];
      buffer.write('${part.partLabel}) ');
      buffer.writeln(part.partText);
      if (i < parts.length - 1) buffer.writeln();
    }
    
    return buffer.toString().trim();
  }
}

class QuestionPart {
  final String partLabel;
  final String partText;
  final String? image;

  QuestionPart({
    required this.partLabel,
    required this.partText,
    this.image,
  });

  factory QuestionPart.fromJson(Map<String, dynamic> json) {
    return QuestionPart(
      partLabel: json['part_label'] as String,
      partText: json['part_text'] as String,
      image: json['image'] as String?,
    );
  }
}

