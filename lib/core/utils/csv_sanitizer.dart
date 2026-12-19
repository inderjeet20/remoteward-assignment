/// Sanitizes string values before CSV serialization to prevent
/// CSV Formula Injection (DDE / spreadsheet formula execution).
class CsvSanitizer {
  static const List<String> _dangerousPrefixes = ['=', '+', '-', '@', '\t', '\r'];

  static String sanitize(String input) {
    final trimmed = input.trim();
    if (trimmed.isEmpty) return '';
    for (final prefix in _dangerousPrefixes) {
      if (trimmed.startsWith(prefix)) {
        return "'$trimmed";
      }
    }
    return trimmed;
  }
}
