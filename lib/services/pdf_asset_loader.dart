import 'package:flutter/services.dart';
import '../models/models.dart';
import '../utils/name_formatter.dart';

/// Service for loading PDF documents from assets
class PdfAssetLoader {
  /// Asset manifest entries for PDFs
  static const String _assetBase = 'assets/pdfs';

  /// Hardcoded library structure (since AssetManifest can't traverse directories)
  /// In production, this would be generated at build time or loaded from a JSON file
  static Future<List<AgeGroup>> loadLibrary() async {
    return [_createDJuniorenGroup(), _createEJuniorenGroup()];
  }

  static AgeGroup _createDJuniorenGroup() {
    const ageGroupName = 'd-junioren';
    const sessionName = '1_gegen_1_mit_Anschlussaktion';

    final drills = [
      _createPdf(
        ageGroupName,
        sessionName,
        'Aufwärmen_1_Felderwechsel',
        '122130-400-d-au1-01.pdf',
      ),
      _createPdf(
        ageGroupName,
        sessionName,
        'Aufwärmen_2_Pass_und_Dribbelstaffel',
        '122131-400-d-au2-01.pdf',
      ),
      _createPdf(
        ageGroupName,
        sessionName,
        'Hauptteil_1_3_Zonen_Spiel_I',
        '122132-400-d-ha1-01.pdf',
      ),
      _createPdf(
        ageGroupName,
        sessionName,
        'Hauptteil_2_3_Zonen_Spiel_II',
        '122133-400-d-ha2-01.pdf',
      ),
      _createPdf(
        ageGroupName,
        sessionName,
        'Schlussteil_4_gegen_4_mit_Anspielern',
        '122134-400-d-st1-01.pdf',
      ),
      _createPdf(
        ageGroupName,
        sessionName,
        'Komplette_Einheit_PDF',
        '1_gegen_1_mit_Anschlussaktion.pdf',
      ),
    ];

    final session = TrainingSession(
      id: '${ageGroupName}_$sessionName',
      name: sessionName,
      displayName: NameFormatter.formatSessionName(sessionName),
      ageGroup: ageGroupName,
      drills: drills,
    );

    return AgeGroup(
      id: ageGroupName,
      name: ageGroupName,
      displayName: NameFormatter.formatAgeGroup(ageGroupName),
      sessions: [session],
    );
  }

  static AgeGroup _createEJuniorenGroup() {
    const ageGroupName = 'e-junioren';
    const sessionName = '1_gegen_1_in_der_Verteidigung';

    final drills = [
      _createPdf(
        ageGroupName,
        sessionName,
        'Aufwärmen_1_Koordinations_Training',
        '164202-437-e-au1-01.pdf',
      ),
      _createPdf(
        ageGroupName,
        sessionName,
        'Aufwärmen_2_Ball_Training',
        '164203-437-e-au2-01.pdf',
      ),
      _createPdf(
        ageGroupName,
        sessionName,
        'Hauptteil_1_Zuruf_Zweikampf',
        '164204-437-e-ha1-01.pdf',
      ),
      _createPdf(
        ageGroupName,
        sessionName,
        'Hauptteil_2_Zuruf_Torschuss',
        '164205-437-e-ha2-01.pdf',
      ),
      _createPdf(
        ageGroupName,
        sessionName,
        'Schlussteil_Zuruf_Spiel',
        '164206-437-e-st1-01.pdf',
      ),
      _createPdf(
        ageGroupName,
        sessionName,
        'Komplette_Einheit_PDF',
        '1_gegen_1_in_der_Verteidigung.pdf',
      ),
    ];

    final session = TrainingSession(
      id: '${ageGroupName}_$sessionName',
      name: sessionName,
      displayName: NameFormatter.formatSessionName(sessionName),
      ageGroup: ageGroupName,
      drills: drills,
    );

    return AgeGroup(
      id: ageGroupName,
      name: ageGroupName,
      displayName: NameFormatter.formatAgeGroup(ageGroupName),
      sessions: [session],
    );
  }

  static PdfDocument _createPdf(
    String ageGroup,
    String sessionName,
    String phaseName,
    String fileName,
  ) {
    final assetPath = '$_assetBase/$ageGroup/$sessionName/$phaseName/$fileName';
    return PdfDocument(
      id: PdfDocument.generateId(assetPath),
      title: NameFormatter.formatPhaseName(phaseName),
      assetPath: assetPath,
      ageGroup: ageGroup,
      sessionName: sessionName,
      phaseName: phaseName,
      phaseType: NameFormatter.getPhaseType(phaseName),
    );
  }

  /// Load PDF bytes from asset path
  static Future<ByteData> loadPdfBytes(String assetPath) async {
    return await rootBundle.load(assetPath);
  }
}
