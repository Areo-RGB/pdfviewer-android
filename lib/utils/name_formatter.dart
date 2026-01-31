import '../models/pdf_document.dart';

/// Utility class for formatting folder names to display names
class NameFormatter {
  /// Convert age group folder name to display name
  /// e.g., "d-junioren" -> "D-Junioren"
  static String formatAgeGroup(String folderName) {
    if (folderName.isEmpty) return folderName;

    // Handle "d-junioren" and "e-junioren" format
    final parts = folderName.split('-');
    if (parts.length == 2) {
      return '${parts[0].toUpperCase()}-${_capitalize(parts[1])}';
    }

    return _capitalize(folderName.replaceAll('_', ' '));
  }

  /// Convert session folder name to display name
  /// e.g., "1_gegen_1_mit_Anschlussaktion" -> "1 gegen 1 mit Anschlussaktion"
  static String formatSessionName(String folderName) {
    return folderName.replaceAll('_', ' ');
  }

  /// Convert phase folder name to display name and extract type
  /// e.g., "Aufwärmen_1_Felderwechsel" -> "Aufwärmen 1 - Felderwechsel"
  static String formatPhaseName(String folderName) {
    final name = folderName.replaceAll('_', ' ');

    // Special handling for "Komplette Einheit PDF"
    if (name.contains('Komplette Einheit')) {
      return 'Komplette Einheit';
    }

    // Check if it matches pattern like "Aufwärmen 1 Something"
    final regex = RegExp(r'^(Aufwärmen|Hauptteil|Schlussteil)\s*(\d*)\s*(.*)$');
    final match = regex.firstMatch(name);

    if (match != null) {
      final type = match.group(1) ?? '';
      final number = match.group(2) ?? '';
      final description = match.group(3)?.trim() ?? '';

      if (description.isNotEmpty) {
        return '$type $number - $description'.trim().replaceAll('  ', ' ');
      }
      return '$type $number'.trim();
    }

    return name;
  }

  /// Determine drill phase type from folder name
  static DrillPhaseType getPhaseType(String folderName) {
    final lower = folderName.toLowerCase();

    if (lower.contains('komplette_einheit') ||
        lower.contains('komplette einheit')) {
      return DrillPhaseType.complete;
    }
    if (lower.startsWith('aufwärmen_1') || lower.startsWith('aufwaermen_1')) {
      return DrillPhaseType.warmUp1;
    }
    if (lower.startsWith('aufwärmen_2') || lower.startsWith('aufwaermen_2')) {
      return DrillPhaseType.warmUp2;
    }
    if (lower.startsWith('hauptteil_1')) {
      return DrillPhaseType.mainPart1;
    }
    if (lower.startsWith('hauptteil_2')) {
      return DrillPhaseType.mainPart2;
    }
    if (lower.startsWith('schlussteil')) {
      return DrillPhaseType.closing;
    }

    return DrillPhaseType.unknown;
  }

  static String _capitalize(String s) {
    if (s.isEmpty) return s;
    return s[0].toUpperCase() + s.substring(1);
  }
}
