import 'package:flutter/foundation.dart';

import '../utils/constants.dart';

/// Provider for managing sidebar expansion state
class SidebarProvider extends ChangeNotifier {
  bool _isOpen = true;
  bool _userHasToggled = false;
  double _lastScreenWidth = 0;
  final Set<String> _expandedAgeGroups = {};
  final Set<String> _expandedSessions = {};

  bool get isOpen => _isOpen;
  bool get userHasToggled => _userHasToggled;
  Set<String> get expandedAgeGroups => _expandedAgeGroups;
  Set<String> get expandedSessions => _expandedSessions;

  /// Update sidebar state based on screen width (call from build)
  void updateForScreenWidth(double width) {
    // Only auto-adjust if user hasn't manually toggled in this session
    // or if crossing a major breakpoint
    final crossedBreakpoint = (_lastScreenWidth < AppBreakpoints.medium && width >= AppBreakpoints.medium) ||
        (_lastScreenWidth >= AppBreakpoints.medium && width < AppBreakpoints.medium);

    if (crossedBreakpoint || _lastScreenWidth == 0) {
      final shouldBeOpen = width >= AppBreakpoints.medium;
      if (_isOpen != shouldBeOpen && !_userHasToggled) {
        _isOpen = shouldBeOpen;
        notifyListeners();
      }
    }
    _lastScreenWidth = width;
  }

  /// Toggle sidebar open/closed (marks as user-toggled)
  void toggleSidebar() {
    _isOpen = !_isOpen;
    _userHasToggled = true;
    notifyListeners();
  }

  /// Open sidebar
  void openSidebar() {
    if (!_isOpen) {
      _isOpen = true;
      notifyListeners();
    }
  }

  /// Close sidebar
  void closeSidebar() {
    if (_isOpen) {
      _isOpen = false;
      notifyListeners();
    }
  }

  /// Reset user toggle preference (e.g., on major layout changes)
  void resetUserPreference() {
    _userHasToggled = false;
  }

  /// Toggle age group expansion
  void toggleAgeGroup(String ageGroupId) {
    if (_expandedAgeGroups.contains(ageGroupId)) {
      _expandedAgeGroups.remove(ageGroupId);
    } else {
      _expandedAgeGroups.add(ageGroupId);
    }
    notifyListeners();
  }

  /// Check if age group is expanded
  bool isAgeGroupExpanded(String ageGroupId) {
    return _expandedAgeGroups.contains(ageGroupId);
  }

  /// Toggle session expansion
  void toggleSession(String sessionId) {
    if (_expandedSessions.contains(sessionId)) {
      _expandedSessions.remove(sessionId);
    } else {
      _expandedSessions.add(sessionId);
    }
    notifyListeners();
  }

  /// Check if session is expanded
  bool isSessionExpanded(String sessionId) {
    return _expandedSessions.contains(sessionId);
  }

  /// Expand all
  void expandAll(List<String> ageGroupIds, List<String> sessionIds) {
    _expandedAgeGroups.addAll(ageGroupIds);
    _expandedSessions.addAll(sessionIds);
    notifyListeners();
  }

  /// Collapse all
  void collapseAll() {
    _expandedAgeGroups.clear();
    _expandedSessions.clear();
    notifyListeners();
  }
}
