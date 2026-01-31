import 'package:flutter/foundation.dart';
import '../models/models.dart';
import '../services/pdf_asset_loader.dart';

/// Provider for managing the PDF library structure
class LibraryProvider extends ChangeNotifier {
  List<AgeGroup> _ageGroups = [];
  Map<String, PdfDocument> _pdfMap = {};
  bool _isLoading = true;
  String? _error;

  // Current selection state
  String? _selectedAgeGroupId;
  String? _selectedSessionId;

  List<AgeGroup> get ageGroups => _ageGroups;
  bool get isLoading => _isLoading;
  String? get error => _error;
  String? get selectedAgeGroupId => _selectedAgeGroupId;
  String? get selectedSessionId => _selectedSessionId;

  /// Get a PDF by its ID
  PdfDocument? getPdfById(String id) => _pdfMap[id];

  /// Get all PDFs in the library
  List<PdfDocument> get allPdfs => _pdfMap.values.toList();

  /// Get PDFs for current selection
  List<PdfDocument> get currentPdfs {
    if (_selectedSessionId != null) {
      return _getSessionPdfs(_selectedSessionId!);
    } else if (_selectedAgeGroupId != null) {
      return _getAgeGroupPdfs(_selectedAgeGroupId!);
    }
    return allPdfs;
  }

  List<PdfDocument> _getAgeGroupPdfs(String ageGroupId) {
    final ageGroup = _ageGroups.firstWhere(
      (ag) => ag.id == ageGroupId,
      orElse: () => throw Exception('Age group not found'),
    );
    return ageGroup.sessions.expand((s) => s.drills).toList();
  }

  List<PdfDocument> _getSessionPdfs(String sessionId) {
    for (final ageGroup in _ageGroups) {
      for (final session in ageGroup.sessions) {
        if (session.id == sessionId) {
          return session.sortedDrills;
        }
      }
    }
    return [];
  }

  /// Load the PDF library
  Future<void> loadLibrary() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _ageGroups = await PdfAssetLoader.loadLibrary();

      // Build PDF map for quick lookups
      _pdfMap = {};
      for (final ageGroup in _ageGroups) {
        for (final session in ageGroup.sessions) {
          for (final pdf in session.drills) {
            _pdfMap[pdf.id] = pdf;
          }
        }
      }

      _isLoading = false;
    } catch (e) {
      _error = e.toString();
      _isLoading = false;
    }

    notifyListeners();
  }

  /// Select an age group
  void selectAgeGroup(String? ageGroupId) {
    _selectedAgeGroupId = ageGroupId;
    _selectedSessionId = null;
    notifyListeners();
  }

  /// Select a session
  void selectSession(String? sessionId) {
    _selectedSessionId = sessionId;
    if (sessionId != null) {
      // Find and set the age group for this session
      for (final ageGroup in _ageGroups) {
        for (final session in ageGroup.sessions) {
          if (session.id == sessionId) {
            _selectedAgeGroupId = ageGroup.id;
            break;
          }
        }
      }
    }
    notifyListeners();
  }

  /// Clear selection
  void clearSelection() {
    _selectedAgeGroupId = null;
    _selectedSessionId = null;
    notifyListeners();
  }

  /// Search PDFs by title
  List<PdfDocument> searchPdfs(String query) {
    if (query.isEmpty) return allPdfs;

    final lowerQuery = query.toLowerCase();
    return allPdfs.where((pdf) {
      return pdf.title.toLowerCase().contains(lowerQuery) ||
          pdf.sessionName.toLowerCase().contains(lowerQuery) ||
          pdf.phaseName.toLowerCase().contains(lowerQuery);
    }).toList();
  }
}
