// Bulk import ALL JSON files - Direct solution
// Run: dart run bulk_import.dart

import 'dart:io';
import 'dart:convert';

void main() async {
  print('🚀 Starting BULK IMPORT from all JSON files...\n');
  
  final baseDir = Directory('assets/Past Papers/Past Papers');
  final subjects = ['4024', '5070', '5090', '9701', '0580'];
  
  // Topic mapping for each subject (VERIFIED IDs from database)
  final topicMaps = {
    '4024': {
      'Number': '6b7d6a3f-d998-41f4-8bb1-a3b94fdcef5e',
      'Algebra': '0267c389-60ed-4cf5-b8c3-74987e85f58c',
      'Geometry': '27352b0f-659c-44f8-aea8-6b692604a38e',
      'Statistics': '71c926ac-4a58-4547-b16b-d68eb0146c86',
      'Trigonometry': '43b861e3-cf03-429d-a989-c2f68918f7e0',
    },
    '5070': {
      'Atomic Structure': 'aaa76eb4-63c7-470e-9047-0ed5fafb276c',
      'Chemical Bonding': 'cc91d4fb-e0fd-4cd5-8037-ac46629500ae',
      'Organic Chemistry': 'c31feeda-33ae-4cfc-b3ce-2188c9e4c145',
      'Acids and Bases': '61095eb5-a9ff-4883-9253-b0bc6dc596c1',
      'Rates of Reaction': '68aba605-3942-47ed-8e07-5842b65a994d',
    },
    '5090': {
      'Mechanics': '14c94344-916d-459b-a5db-d68a949eb9ab',
      'Electricity': '64164c15-348e-4f9d-bb4d-6f583a846127',
      'Waves': 'c2a09b26-7549-4b9e-8735-d2a1e53d40a0',
      'Thermal Physics': '70b3fb4e-d8ba-46d6-9ba7-0cdce68813dc',
      'Nuclear Physics': '1b6f588f-510e-426a-b1ca-1bb7b3303089',
    },
    '9701': {
      'Cell Structure': 'd1d4e765-a3c5-407d-ae29-1ed5f8ca4e09',
      'Biological Molecules': '6e641fc1-271f-4f41-89c9-d0e01488a40d',
      'Enzymes': '78b73274-3469-4b8e-a3a0-9c244955bbc7',
      'Genetics': '9a42a203-deba-4064-a888-2c47a2628557',
      'Ecology': '01e24c12-bd8f-44cc-a17d-80823ec1bd5d',
    },
  };
  
  int totalFiles = 0;
  int totalQuestions = 0;
  final allSqlStatements = <String>[];
  
  for (final subject in subjects) {
    if (!topicMaps.containsKey(subject)) {
      print('⚠️  Skipping $subject (no topic mapping)');
      continue;
    }
    
    final subjectDir = Directory('${baseDir.path}/$subject');
    if (!await subjectDir.exists()) {
      print('⚠️  Directory not found: ${subjectDir.path}');
      continue;
    }
    
    print('📚 Processing $subject...');
    
    await for (final entity in subjectDir.list(recursive: true)) {
      if (entity is File && entity.path.endsWith('.json')) {
        try {
          var content = await entity.readAsString();
          
          // Clean markdown syntax
          content = content.replaceAll('```json', '').replaceAll('```', '').trim();
          
          if (content.isEmpty) continue;
          
          final List<dynamic> questions = json.decode(content);
          totalFiles++;
          
          for (var q in questions) {
            final unit = q['Unit'] as String? ?? 'Unknown';
            final topic = q['Topic'] as String? ?? '';
            final questionNumber = q['QuestionNumber'] as String? ?? 'Q${totalQuestions + 1}';
            final questionText = q['Question_text'] ?? '';
            final parts = q['Parts'] as List? ?? [];
            
            // Build full question text
            final fullText = StringBuffer();
            if (questionText.toString().isNotEmpty) {
              fullText.writeln(questionText);
            }
            
            for (var part in parts) {
              final label = part['part_label'] ?? '';
              final text = part['part_text'] ?? '';
              if (text.toString().isNotEmpty) {
                fullText.writeln('$label) $text');
              }
            }
            
            if (fullText.isEmpty) continue;
            
            // Map to topic ID
            String? topicId;
            final topicMap = topicMaps[subject]!;
            
            // Simple keyword matching
            for (var entry in topicMap.entries) {
              final topicName = entry.key.toLowerCase();
              final unitLower = unit.toLowerCase();
              final topicLower = topic.toLowerCase();
              
              if (unitLower.contains(topicName.toLowerCase()) ||
                  topicLower.contains(topicName.toLowerCase()) ||
                  topicName.contains(unitLower) ||
                  topicName.contains(topicLower)) {
                topicId = entry.value;
                break;
              }
            }
            
            // Default to first topic if no match
            if (topicId == null) {
              topicId = topicMap.values.first;
            }
            
            final difficulty = parts.length > 2 ? 'Hard' : (parts.length == 2 ? 'Medium' : 'Easy');
            final escapedText = fullText.toString()
                .replaceAll("'", "''")
                .replaceAll('\n', '\\n')
                .trim();
            
            if (escapedText.length > 5) {
              allSqlStatements.add(
                "INSERT INTO questions (topic_id, question_text, question_type, options, correct_answer, explanation, difficulty, paper_source, marks) "
                "VALUES ('$topicId'::uuid, E'$escapedText', 'MCQ', '[\"A\", \"B\", \"C\", \"D\"]'::jsonb, 'A', 'From $questionNumber', '$difficulty', '$questionNumber', ${parts.isEmpty ? 1 : parts.length}) "
                "ON CONFLICT DO NOTHING;"
              );
              totalQuestions++;
            }
          }
          
        } catch (e) {
          print('❌ Error in ${entity.path}: $e');
        }
      }
    }
  }
  
  print('\n📊 Summary:');
  print('   Files processed: $totalFiles');
  print('   Questions extracted: $totalQuestions');
  
  // Write to SQL file
  final outputFile = File('bulk_import.sql');
  await outputFile.writeAsString(allSqlStatements.join('\n'));
  
  print('\n✅ SQL file created: bulk_import.sql');
  print('📝 Now run this in Supabase SQL editor or via CLI');
}

