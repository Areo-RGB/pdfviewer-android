import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../utils/constants.dart';

/// Provider for managing favorite PDFs
class FavoritesProvider extends ChangeNotifier {
  Set<String> _favoriteIds = {};

  Set<String> get favoriteIds => _favoriteIds;

  /// Check if a PDF is a favorite
  bool isFavorite(String pdfId) => _favoriteIds.contains(pdfId);

  /// Load favorites from storage
  Future<void> loadFavorites() async {
    final prefs = await SharedPreferences.getInstance();
    final favorites = prefs.getStringList(AppConstants.favoritesKey) ?? [];
    _favoriteIds = favorites.toSet();
    notifyListeners();
  }

  /// Toggle favorite status
  Future<void> toggleFavorite(String pdfId) async {
    if (_favoriteIds.contains(pdfId)) {
      _favoriteIds.remove(pdfId);
    } else {
      _favoriteIds.add(pdfId);
    }
    notifyListeners();
    await _saveFavorites();
  }

  /// Add to favorites
  Future<void> addFavorite(String pdfId) async {
    if (!_favoriteIds.contains(pdfId)) {
      _favoriteIds.add(pdfId);
      notifyListeners();
      await _saveFavorites();
    }
  }

  /// Remove from favorites
  Future<void> removeFavorite(String pdfId) async {
    if (_favoriteIds.contains(pdfId)) {
      _favoriteIds.remove(pdfId);
      notifyListeners();
      await _saveFavorites();
    }
  }

  Future<void> _saveFavorites() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(AppConstants.favoritesKey, _favoriteIds.toList());
  }
}
