import 'pdf_document.dart';

/// Represents a training session containing multiple drill phases
class TrainingSession {
  final String id;
  final String name;
  final String displayName;
  final String ageGroup;
  final List<PdfDocument> drills;

  const TrainingSession({
    required this.id,
    required this.name,
    required this.displayName,
    required this.ageGroup,
    required this.drills,
  });

  /// Get drills sorted by phase type
  List<PdfDocument> get sortedDrills {
    final sorted = List<PdfDocument>.from(drills);
    sorted.sort(
      (a, b) => a.phaseType.sortOrder.compareTo(b.phaseType.sortOrder),
    );
    return sorted;
  }

  /// Get the complete session PDF if available
  PdfDocument? get completeSessionPdf {
    try {
      return drills.firstWhere((d) => d.phaseType == DrillPhaseType.complete);
    } catch (_) {
      return null;
    }
  }

  /// Get individual drill phases (excluding complete session)
  List<PdfDocument> get individualDrills {
    return sortedDrills
        .where((d) => d.phaseType != DrillPhaseType.complete)
        .toList();
  }
}
