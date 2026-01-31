import 'package:flutter/foundation.dart';
import 'package:hive_flutter/hive_flutter.dart';
import '../models/recent_item.dart';
import '../utils/constants.dart';

/// Provider for tracking recently viewed PDFs
class RecentProvider extends ChangeNotifier {
  late Box<RecentItem> _box;

  RecentProvider() {
    _box = Hive.box<RecentItem>(AppConstants.recentBoxName);
  }

  /// Get recent items sorted by view time (most recent first)
  List<RecentItem> get recentItems {
    final items = _box.values.toList();
    items.sort((a, b) => b.viewedAt.compareTo(a.viewedAt));
    return items.take(AppConstants.maxRecentItems).toList();
  }

  /// Get recent PDF IDs
  List<String> get recentPdfIds => recentItems.map((r) => r.pdfId).toList();

  /// Record a PDF view
  Future<void> recordView(String pdfId, {int lastPage = 1}) async {
    final existing = _box.get(pdfId);

    if (existing != null) {
      // Update existing entry
      final updated = existing.copyWith(
        lastPage: lastPage,
        viewedAt: DateTime.now(),
      );
      await _box.put(pdfId, updated);
    } else {
      // Add new entry
      final item = RecentItem.create(pdfId: pdfId, lastPage: lastPage);
      await _box.put(pdfId, item);

      // Trim old entries if needed
      await _trimOldEntries();
    }

    notifyListeners();
  }

  /// Update the last viewed page
  Future<void> updateLastPage(String pdfId, int pageNumber) async {
    final existing = _box.get(pdfId);
    if (existing != null) {
      final updated = existing.copyWith(lastPage: pageNumber);
      await _box.put(pdfId, updated);
      notifyListeners();
    }
  }

  /// Get last viewed page for a PDF
  int? getLastPage(String pdfId) {
    return _box.get(pdfId)?.lastPage;
  }

  /// Remove from recent history
  Future<void> removeFromRecent(String pdfId) async {
    await _box.delete(pdfId);
    notifyListeners();
  }

  /// Clear all recent history
  Future<void> clearRecent() async {
    await _box.clear();
    notifyListeners();
  }

  Future<void> _trimOldEntries() async {
    final items = _box.values.toList();
    if (items.length > AppConstants.maxRecentItems) {
      items.sort((a, b) => a.viewedAt.compareTo(b.viewedAt));
      final toRemove = items.take(items.length - AppConstants.maxRecentItems);
      for (final item in toRemove) {
        await _box.delete(item.pdfId);
      }
    }
  }
}
