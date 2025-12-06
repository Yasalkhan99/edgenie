/// Service to scan and list all available past paper JSON files
class AssetScannerService {
  /// Get all available JSON files organized by subject code
  static Map<String, List<String>> getAllJsonFiles() {
    final files = <String, List<String>>{};

    // Mathematics 4024 (2010-2025)
    files['4024'] = _generateFilePaths('4024', 2010, 2025, 4);
    
    // Chemistry 5070 (2010-2025)  
    files['5070'] = _generateFilePaths('5070', 2010, 2025, 8);
    
    // Biology 5090 (2010-2025)
    files['5090'] = _generateFilePaths('5090', 2010, 2025, 8);
    
    // Additional Mathematics 7110 (if available)
    // files['7110'] = _generateFilePaths('7110', 2010, 2025, 4);
    
    // Further Mathematics 7707 (if available)
    // files['7707'] = _generateFilePaths('7707', 2010, 2025, 4);

    return files;
  }

  /// Generate file paths for a subject across years
  static List<String> _generateFilePaths(
    String code,
    int startYear,
    int endYear,
    int papersPerSession,
  ) {
    final paths = <String>[];
    
    for (int year = startYear; year <= endYear; year++) {
      final yearShort = year.toString().substring(2); // e.g., "10" for 2010

      // May/June session
      for (int paper = 1; paper <= papersPerSession; paper++) {
        final variant = paper > 2 ? (paper - 2).toString() : paper.toString();
        final paperNum = paper > 2 ? '2' : '1';
        
        paths.add(
          'assets/Past Papers/Past Papers/$code/$year/May June/${code}_s${yearShort}_qp_$paperNum$variant.json'
        );
      }

      // Oct/Nov session
      for (int paper = 1; paper <= papersPerSession; paper++) {
        final variant = paper > 2 ? (paper - 2).toString() : paper.toString();
        final paperNum = paper > 2 ? '2' : '1';
        
        paths.add(
          'assets/Past Papers/Past Papers/$code/$year/Oct Nov/${code}_w${yearShort}_qp_$paperNum$variant.json'
        );
      }
    }

    return paths;
  }

  /// Get subject name by code
  static String getSubjectName(String code) {
    final names = {
      '4024': 'Mathematics (4024)',
      '5070': 'Chemistry (5070)',
      '5090': 'Biology (5090)',
      '7110': 'Additional Mathematics (7110)',
      '7707': 'Further Mathematics (7707)',
    };
    return names[code] ?? 'Subject $code';
  }

  /// Get display name for a file
  static String getFileDisplayName(String filePath) {
    final parts = filePath.split('/');
    if (parts.length < 3) return filePath;
    
    final fileName = parts.last;
    final session = parts[parts.length - 2];
    final year = parts[parts.length - 3];
    
    return '$year - $session - $fileName';
  }
}

