import 'package:hive/hive.dart';

part 'bookmark.g.dart';

/// A bookmark for a specific page in a PDF
@HiveType(typeId: 0)
class Bookmark extends HiveObject {
  @HiveField(0)
  final String id;

  @HiveField(1)
  final String pdfId;

  @HiveField(2)
  final int pageNumber;

  @HiveField(3)
  final String? label;

  @HiveField(4)
  final DateTime createdAt;

  Bookmark({
    required this.id,
    required this.pdfId,
    required this.pageNumber,
    this.label,
    required this.createdAt,
  });

  factory Bookmark.create({
    required String pdfId,
    required int pageNumber,
    String? label,
  }) {
    return Bookmark(
      id: '${pdfId}_$pageNumber',
      pdfId: pdfId,
      pageNumber: pageNumber,
      label: label,
      createdAt: DateTime.now(),
    );
  }
}
