import 'package:flutter/foundation.dart';
import 'package:hive_flutter/hive_flutter.dart';
import '../models/bookmark.dart';
import '../utils/constants.dart';

/// Provider for managing page-level bookmarks
class BookmarksProvider extends ChangeNotifier {
  late Box<Bookmark> _box;

  BookmarksProvider() {
    _box = Hive.box<Bookmark>(AppConstants.bookmarksBoxName);
  }

  /// Get all bookmarks
  List<Bookmark> get allBookmarks => _box.values.toList();

  /// Get bookmarks for a specific PDF
  List<Bookmark> getBookmarksForPdf(String pdfId) {
    return _box.values.where((b) => b.pdfId == pdfId).toList()
      ..sort((a, b) => a.pageNumber.compareTo(b.pageNumber));
  }

  /// Check if a page is bookmarked
  bool isPageBookmarked(String pdfId, int pageNumber) {
    final id = '${pdfId}_$pageNumber';
    return _box.containsKey(id);
  }

  /// Add a bookmark
  Future<void> addBookmark({
    required String pdfId,
    required int pageNumber,
    String? label,
  }) async {
    final bookmark = Bookmark.create(
      pdfId: pdfId,
      pageNumber: pageNumber,
      label: label,
    );
    await _box.put(bookmark.id, bookmark);
    notifyListeners();
  }

  /// Remove a bookmark
  Future<void> removeBookmark(String pdfId, int pageNumber) async {
    final id = '${pdfId}_$pageNumber';
    await _box.delete(id);
    notifyListeners();
  }

  /// Toggle bookmark for a page
  Future<void> toggleBookmark({
    required String pdfId,
    required int pageNumber,
    String? label,
  }) async {
    if (isPageBookmarked(pdfId, pageNumber)) {
      await removeBookmark(pdfId, pageNumber);
    } else {
      await addBookmark(pdfId: pdfId, pageNumber: pageNumber, label: label);
    }
  }

  /// Update bookmark label
  Future<void> updateBookmarkLabel(
    String pdfId,
    int pageNumber,
    String? label,
  ) async {
    final id = '${pdfId}_$pageNumber';
    final existing = _box.get(id);
    if (existing != null) {
      final updated = Bookmark(
        id: existing.id,
        pdfId: existing.pdfId,
        pageNumber: existing.pageNumber,
        label: label,
        createdAt: existing.createdAt,
      );
      await _box.put(id, updated);
      notifyListeners();
    }
  }

  /// Clear all bookmarks for a PDF
  Future<void> clearBookmarksForPdf(String pdfId) async {
    final toDelete = _box.values
        .where((b) => b.pdfId == pdfId)
        .map((b) => b.id)
        .toList();
    for (final id in toDelete) {
      await _box.delete(id);
    }
    notifyListeners();
  }
}
