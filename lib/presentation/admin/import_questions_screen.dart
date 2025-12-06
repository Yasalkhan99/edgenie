import 'package:flutter/material.dart';
import '../../core/theme/app_theme.dart';
import '../../data/services/json_import_service.dart';
import '../../data/services/asset_scanner_service.dart';

/// Admin screen to import questions from JSON files
class ImportQuestionsScreen extends StatefulWidget {
  const ImportQuestionsScreen({super.key});

  @override
  State<ImportQuestionsScreen> createState() => _ImportQuestionsScreenState();
}

class _ImportQuestionsScreenState extends State<ImportQuestionsScreen> {
  final JsonImportService _importService = JsonImportService();
  bool _isImporting = false;
  String _statusMessage = '';
  final List<ImportResult> _results = [];
  String? _selectedSubject;
  int _selectedYearStart = 2010;
  int _selectedYearEnd = 2012; // Import 3 years at a time by default

  // Available JSON files to import
  late final Map<String, List<String>> _availableFiles;

  @override
  void initState() {
    super.initState();
    _availableFiles = AssetScannerService.getAllJsonFiles();
    _selectedSubject = _availableFiles.keys.first;
    
    print('📚 Available subjects: ${_availableFiles.keys.toList()}');
    print('📦 Total files for ${_availableFiles.keys.first}: ${_availableFiles[_availableFiles.keys.first]?.length}');
    if (_availableFiles[_availableFiles.keys.first]?.isNotEmpty == true) {
      print('📁 First 3 files:');
      for (var i = 0; i < 3 && i < _availableFiles[_availableFiles.keys.first]!.length; i++) {
        print('   ${i + 1}. ${_availableFiles[_availableFiles.keys.first]![i]}');
      }
    }
  }

  Future<void> _importFile(String subjectCode, String filePath) async {
    setState(() {
      _isImporting = true;
      _statusMessage = 'Importing from $filePath...';
    });

    try {
      final count = await _importService.importFromJsonFile(filePath, subjectCode);
      
      setState(() {
        _results.add(ImportResult(
          subjectCode: subjectCode,
          filePath: filePath,
          questionsImported: count,
          success: true,
        ));
        _statusMessage = '✅ Successfully imported $count questions';
      });

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('✅ Imported $count questions from $subjectCode'),
            backgroundColor: AppTheme.successColor,
          ),
        );
      }
    } catch (e) {
      setState(() {
        _results.add(ImportResult(
          subjectCode: subjectCode,
          filePath: filePath,
          questionsImported: 0,
          success: false,
          error: e.toString(),
        ));
        _statusMessage = '❌ Failed to import: $e';
      });

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('❌ Failed to import: $e'),
            backgroundColor: AppTheme.errorColor,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isImporting = false;
        });
      }
    }
  }

  Future<void> _importAll() async {
    for (final entry in _availableFiles.entries) {
      final files = _filterFilesByYear(entry.value);
      for (final filePath in files.take(20)) { // Import first 20 files
        await _importFile(entry.key, filePath);
        if (!_isImporting) break; // User cancelled
      }
    }
  }

  Future<void> _importSelectedSubjectAndYear() async {
    if (_selectedSubject == null) return;

    final files = _filterFilesByYear(_availableFiles[_selectedSubject!]!);
    
    print('📦 Filtered files: ${files.length}');
    print('📁 Sample paths:');
    for (var i = 0; i < files.length && i < 3; i++) {
      print('   - ${files[i]}');
    }
    
    setState(() {
      _isImporting = true;
      _statusMessage = 'Importing ${files.length} files from $_selectedSubject...';
    });

    int imported = 0;
    int failed = 0;
    
    for (final filePath in files) {
      try {
        print('📥 Attempting to import: $filePath');
        final count = await _importService.importFromJsonFile(filePath, _selectedSubject!);
        
        if (count > 0) {
          imported++;
          setState(() {
            _results.add(ImportResult(
              subjectCode: _selectedSubject!,
              filePath: filePath,
              questionsImported: count,
              success: true,
            ));
          });
        } else {
          failed++;
          print('⚠️ No questions imported from $filePath');
        }
        
        if (!mounted) break;
      } catch (e) {
        failed++;
        print('❌ Import failed for $filePath: $e');
        setState(() {
          _results.add(ImportResult(
            subjectCode: _selectedSubject!,
            filePath: filePath,
            questionsImported: 0,
            success: false,
            error: e.toString(),
          ));
        });
      }
    }

    if (mounted) {
      setState(() {
        _isImporting = false;
        _statusMessage = '✅ Imported $imported files, $failed failed';
      });
    }
  }

  List<String> _filterFilesByYear(List<String> files) {
    print('🔍 Filtering ${files.length} files by year range: $_selectedYearStart - $_selectedYearEnd');
    
    final filtered = files.where((path) {
      final yearMatch = RegExp(r'/(\d{4})/').firstMatch(path);
      if (yearMatch == null) {
        print('⚠️ No year found in path: $path');
        return false;
      }
      
      final year = int.parse(yearMatch.group(1)!);
      final inRange = year >= _selectedYearStart && year <= _selectedYearEnd;
      
      if (!inRange && files.indexOf(path) < 3) {
        print('📅 Year $year not in range ($_selectedYearStart - $_selectedYearEnd): $path');
      }
      
      return inRange;
    }).toList();
    
    print('✅ Filtered to ${filtered.length} files');
    return filtered;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Import Past Paper Questions'),
        backgroundColor: AppTheme.primaryColor,
        foregroundColor: Colors.white,
      ),
      body: Column(
        children: [
          // Status Card
          if (_statusMessage.isNotEmpty)
            Container(
              margin: const EdgeInsets.all(16),
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: _isImporting 
                    ? AppTheme.primaryColor.withOpacity(0.1)
                    : AppTheme.successColor.withOpacity(0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                children: [
                  if (_isImporting)
                    const SizedBox(
                      width: 24,
                      height: 24,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  else
                    const Icon(Icons.check_circle, color: AppTheme.successColor),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      _statusMessage,
                      style: const TextStyle(fontWeight: FontWeight.w500),
                    ),
                  ),
                ],
              ),
            ),

          // Subject Selection & Batch Import
          Padding(
            padding: const EdgeInsets.all(16),
            child: Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Quick Import',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 16),

                    // Subject selector
                    DropdownButtonFormField<String>(
                      value: _selectedSubject,
                      decoration: const InputDecoration(
                        labelText: 'Select Subject',
                        border: OutlineInputBorder(),
                      ),
                      items: _availableFiles.keys.map((code) {
                        return DropdownMenuItem(
                          value: code,
                          child: Text(AssetScannerService.getSubjectName(code)),
                        );
                      }).toList(),
                      onChanged: (value) {
                        setState(() {
                          _selectedSubject = value;
                        });
                      },
                    ),
                    const SizedBox(height: 16),

                    // Year range
                    Text('Year Range: $_selectedYearStart - $_selectedYearEnd'),
                    RangeSlider(
                      values: RangeValues(
                        _selectedYearStart.toDouble(),
                        _selectedYearEnd.toDouble(),
                      ),
                      min: 2010,
                      max: 2025,
                      divisions: 15,
                      labels: RangeLabels(
                        _selectedYearStart.toString(),
                        _selectedYearEnd.toString(),
                      ),
                      onChanged: _isImporting ? null : (values) {
                        setState(() {
                          _selectedYearStart = values.start.round();
                          _selectedYearEnd = values.end.round();
                        });
                      },
                    ),
                    const SizedBox(height: 16),

                    // Import button
                    SizedBox(
                      width: double.infinity,
                      height: 48,
                      child: ElevatedButton.icon(
                        onPressed: _isImporting ? null : _importSelectedSubjectAndYear,
                        icon: _isImporting
                            ? const SizedBox(
                                width: 20,
                                height: 20,
                                child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                              )
                            : const Icon(Icons.download),
                        label: Text(
                          _isImporting 
                              ? 'Importing...' 
                              : 'Import Selected Years',
                          style: const TextStyle(fontSize: 16),
                        ),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppTheme.primaryColor,
                          foregroundColor: Colors.white,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),

          // Available Subjects Summary
          Expanded(
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                const Text(
                  'Available Subjects:',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 16),

                ..._availableFiles.entries.map((entry) {
                  final subjectCode = entry.key;
                  final totalFiles = entry.value.length;
                  final importedFiles = _results.where((r) => 
                    r.subjectCode == subjectCode && r.success
                  ).length;

                  return Card(
                    margin: const EdgeInsets.only(bottom: 12),
                    child: ListTile(
                      leading: CircleAvatar(
                        backgroundColor: AppTheme.primaryColor.withOpacity(0.1),
                        child: Text(
                          subjectCode,
                          style: const TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                            color: AppTheme.primaryColor,
                          ),
                        ),
                      ),
                      title: Text(AssetScannerService.getSubjectName(subjectCode)),
                      subtitle: Text(
                        importedFiles > 0
                            ? '$importedFiles / $totalFiles files imported'
                            : '$totalFiles files available',
                      ),
                      trailing: importedFiles > 0
                          ? const Icon(Icons.check_circle, color: AppTheme.successColor)
                          : const Icon(Icons.cloud_upload_outlined),
                    ),
                  );
                }),

                // Import Results
                if (_results.isNotEmpty) ...[
                  const Divider(),
                  const SizedBox(height: 16),
                  const Text(
                    'Import Results:',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Total files processed: ${_results.length}',
                    style: const TextStyle(color: AppTheme.textSecondary),
                  ),
                  Text(
                    'Successful: ${_results.where((r) => r.success).length}',
                    style: const TextStyle(color: AppTheme.successColor),
                  ),
                  Text(
                    'Total questions: ${_results.fold<int>(0, (sum, r) => sum + r.questionsImported)}',
                    style: const TextStyle(color: AppTheme.primaryColor, fontWeight: FontWeight.bold),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class ImportResult {
  final String subjectCode;
  final String filePath;
  final int questionsImported;
  final bool success;
  final String? error;

  ImportResult({
    required this.subjectCode,
    required this.filePath,
    required this.questionsImported,
    required this.success,
    this.error,
  });
}

