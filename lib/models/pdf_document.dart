/// Represents a single PDF document in the library
class PdfDocument {
  final String id;
  final String title;
  final String assetPath;
  final String ageGroup;
  final String sessionName;
  final String phaseName;
  final DrillPhaseType phaseType;

  const PdfDocument({
    required this.id,
    required this.title,
    required this.assetPath,
    required this.ageGroup,
    required this.sessionName,
    required this.phaseName,
    required this.phaseType,
  });

  /// Create a unique ID from the asset path
  static String generateId(String assetPath) {
    return assetPath.hashCode.toRadixString(16);
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is PdfDocument &&
          runtimeType == other.runtimeType &&
          id == other.id;

  @override
  int get hashCode => id.hashCode;
}

/// Types of drill phases in a training session
enum DrillPhaseType {
  warmUp1, // Aufwärmen 1
  warmUp2, // Aufwärmen 2
  mainPart1, // Hauptteil 1
  mainPart2, // Hauptteil 2
  closing, // Schlussteil
  complete, // Komplette Einheit
  unknown,
}

extension DrillPhaseTypeExtension on DrillPhaseType {
  String get displayName {
    switch (this) {
      case DrillPhaseType.warmUp1:
        return 'Aufwärmen 1';
      case DrillPhaseType.warmUp2:
        return 'Aufwärmen 2';
      case DrillPhaseType.mainPart1:
        return 'Hauptteil 1';
      case DrillPhaseType.mainPart2:
        return 'Hauptteil 2';
      case DrillPhaseType.closing:
        return 'Schlussteil';
      case DrillPhaseType.complete:
        return 'Komplette Einheit';
      case DrillPhaseType.unknown:
        return 'Übung';
    }
  }

  int get sortOrder {
    switch (this) {
      case DrillPhaseType.warmUp1:
        return 0;
      case DrillPhaseType.warmUp2:
        return 1;
      case DrillPhaseType.mainPart1:
        return 2;
      case DrillPhaseType.mainPart2:
        return 3;
      case DrillPhaseType.closing:
        return 4;
      case DrillPhaseType.complete:
        return 5;
      case DrillPhaseType.unknown:
        return 6;
    }
  }
}
