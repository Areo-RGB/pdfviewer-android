import 'training_session.dart';

/// Represents an age group (e.g., D-Junioren, E-Junioren)
class AgeGroup {
  final String id;
  final String name;
  final String displayName;
  final List<TrainingSession> sessions;

  const AgeGroup({
    required this.id,
    required this.name,
    required this.displayName,
    required this.sessions,
  });

  /// Total number of PDFs in this age group
  int get totalPdfs => sessions.fold(0, (sum, s) => sum + s.drills.length);
}
