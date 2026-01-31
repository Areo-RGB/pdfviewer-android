import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:pdfrx/pdfrx.dart';
import 'package:provider/provider.dart';

import '../models/pdf_document.dart' as models;
import '../providers/providers.dart';
import '../utils/constants.dart';
import '../widgets/viewer/bookmark_dialog.dart';

/// Full-screen PDF viewer with horizontal swipe to switch documents
class PdfViewerScreen extends StatefulWidget {
  final models.PdfDocument pdf;
  final List<models.PdfDocument>? pdfList;
  final int? initialIndex;

  const PdfViewerScreen({
    super.key,
    required this.pdf,
    this.pdfList,
    this.initialIndex,
  });

  @override
  State<PdfViewerScreen> createState() => _PdfViewerScreenState();
}

class _PdfViewerScreenState extends State<PdfViewerScreen> {
  late PageController _pageController;
  late List<models.PdfDocument> _pdfList;
  late int _currentDocIndex;

  // Per-document state (we keep controllers for smooth transitions)
  final Map<int, PdfViewerController> _controllers = {};
  final Map<int, int> _currentPages = {};
  final Map<int, int> _totalPages = {};

  bool _showControls = false;
  bool _coverMode = false; // true = fill screen (cover), false = fit page (contain)
  Timer? _hideTimer;

  models.PdfDocument get _currentPdf => _pdfList[_currentDocIndex];
  int get _currentPage => _currentPages[_currentDocIndex] ?? 1;
  int get _totalPagesForDoc => _totalPages[_currentDocIndex] ?? 0;

  @override
  void initState() {
    super.initState();

    // Initialize document list and index
    if (widget.pdfList != null && widget.pdfList!.isNotEmpty) {
      _pdfList = widget.pdfList!;
      _currentDocIndex = widget.initialIndex ??
          _pdfList.indexWhere((p) => p.id == widget.pdf.id).clamp(0, _pdfList.length - 1);
    } else {
      _pdfList = [widget.pdf];
      _currentDocIndex = 0;
    }

    _pageController = PageController(initialPage: _currentDocIndex);

    // Enter fullscreen mode
    WidgetsBinding.instance.addPostFrameCallback((_) {
      SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);
      context.read<RecentProvider>().recordView(_currentPdf.id);
      _toggleControls();
    });
  }

  @override
  void dispose() {
    _cancelHideTimer();
    _pageController.dispose();
    _controllers.clear();
    super.dispose();
  }

  PdfViewerController _getController(int index) {
    return _controllers.putIfAbsent(index, () => PdfViewerController());
  }

  void _onDocumentChanged(int index) {
    if (index != _currentDocIndex) {
      setState(() {
        _currentDocIndex = index;
      });
      context.read<RecentProvider>().recordView(_currentPdf.id);
      _onInteraction();
    }
  }

  bool get _hasPrevDocument => _currentDocIndex > 0;
  bool get _hasNextDocument => _currentDocIndex < _pdfList.length - 1;

  void _goToPrevDocument() {
    if (_hasPrevDocument) {
      _pageController.previousPage(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
    }
  }

  void _goToNextDocument() {
    if (_hasNextDocument) {
      _pageController.nextPage(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
    }
  }

  void _startHideTimer() {
    _cancelHideTimer();
    _hideTimer = Timer(const Duration(seconds: 3), () {
      if (mounted && _showControls) {
        setState(() {
          _showControls = false;
        });
      }
    });
  }

  void _cancelHideTimer() {
    _hideTimer?.cancel();
    _hideTimer = null;
  }

  void _toggleControls() {
    setState(() {
      _showControls = !_showControls;
      if (_showControls) {
        _startHideTimer();
      } else {
        _cancelHideTimer();
      }
    });
  }

  void _onInteraction() {
    if (_showControls) {
      _startHideTimer();
    }
  }

  void _toggleCoverMode() {
    // Clear the controller for current doc so it gets recreated with new key
    _controllers.remove(_currentDocIndex);

    setState(() {
      _coverMode = !_coverMode;
    });
    _onInteraction();
  }

  double _calculateCoverZoom(PdfViewerController controller, double fallbackZoom) {
    if (!controller.isReady) {
      return fallbackZoom;
    }

    final viewSize = controller.viewSize;
    if (viewSize.width <= 0 || viewSize.height <= 0) {
      return fallbackZoom;
    }

    final pageNumber = controller.pageNumber ?? 1;
    final pageLayouts = controller.layout.pageLayouts;
    if (pageNumber < 1 || pageNumber > pageLayouts.length) {
      return fallbackZoom;
    }

    final pageRect = pageLayouts[pageNumber - 1];
    if (pageRect.width <= 0 || pageRect.height <= 0) {
      return fallbackZoom;
    }

    final zoomX = viewSize.width / pageRect.width;
    final zoomY = viewSize.height / pageRect.height;
    final pageCoverZoom = zoomX > zoomY ? zoomX : zoomY;
    return pageCoverZoom.isFinite ? pageCoverZoom : fallbackZoom;
  }

  void _applyCoverModeZoom(PdfViewerController controller) {
    if (!_coverMode || !controller.isReady) {
      return;
    }

    final viewSize = controller.viewSize;
    if (viewSize.width <= 0 || viewSize.height <= 0) {
      return;
    }

    final pageNumber = controller.pageNumber ?? 1;
    final pageLayouts = controller.layout.pageLayouts;
    if (pageNumber < 1 || pageNumber > pageLayouts.length) {
      return;
    }

    final pageRect = pageLayouts[pageNumber - 1];
    if (pageRect.width <= 0 || pageRect.height <= 0) {
      return;
    }

    final zoomX = viewSize.width / pageRect.width;
    final zoomY = viewSize.height / pageRect.height;
    final targetZoom = zoomX > zoomY ? zoomX : zoomY;
    if (!targetZoom.isFinite) {
      return;
    }

    if ((controller.currentZoom - targetZoom).abs() < 0.001) {
      return;
    }

    controller.setZoom(pageRect.center, targetZoom, duration: Duration.zero);
  }

  void _showBookmarkDialog() {
    final bookmarksProvider = context.read<BookmarksProvider>();
    final isBookmarked = bookmarksProvider.isPageBookmarked(
      _currentPdf.id,
      _currentPage,
    );

    showDialog(
      context: context,
      builder: (context) => BookmarkDialog(
        pdfId: _currentPdf.id,
        pageNumber: _currentPage,
        isBookmarked: isBookmarked,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final favoritesProvider = context.watch<FavoritesProvider>();
    final isFavorite = favoritesProvider.isFavorite(_currentPdf.id);
    final hasMultipleDocs = _pdfList.length > 1;

    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        children: [
          // PageView for horizontal document switching
          PageView.builder(
            controller: _pageController,
            itemCount: _pdfList.length,
            onPageChanged: _onDocumentChanged,
            // Only allow swiping when there are multiple documents
            physics: hasMultipleDocs
                ? const ClampingScrollPhysics()
                : const NeverScrollableScrollPhysics(),
            itemBuilder: (context, index) {
              final pdf = _pdfList[index];
              final controller = _getController(index);

              return PdfViewer.asset(
                pdf.assetPath,
                controller: controller,
                // Use key to force rebuild when cover mode changes
                key: ValueKey('pdf_${pdf.id}_cover_$_coverMode'),
                params: PdfViewerParams(
                  backgroundColor: Colors.grey[900]!,
                  maxScale: 5.0,
                  minScale: _coverMode ? 1.0 : 0.5,
                  panAxis: PanAxis.free,
                  scrollByMouseWheel: 0.5,
                  pageDropShadow: _coverMode
                      ? null // No shadow in cover mode
                      : BoxShadow(
                          color: Colors.black.withValues(alpha: 0.3),
                          blurRadius: 8,
                          spreadRadius: 2,
                        ),
                  margin: _coverMode ? 0 : 8.0,
                  // Calculate initial zoom based on mode
                  // Signature: (PdfDocument document, PdfViewerController controller, double fitZoom, double coverZoom)
                  calculateInitialZoom: _coverMode
                      ? (document, controller, fitZoom, coverZoom) =>
                            _calculateCoverZoom(controller, coverZoom)
                      : null,
                  onGeneralTap: (context, controller, details) {
                    _toggleControls();
                    return false;
                  },
                  onInteractionStart: (details) {
                    _onInteraction();
                  },
                  onPageChanged: (pageNumber) {
                    setState(() {
                      _currentPages[index] = pageNumber ?? 1;
                    });
                    _onInteraction();
                    context.read<RecentProvider>().updateLastPage(
                      pdf.id,
                      _currentPages[index] ?? 1,
                    );
                  },
                  onViewerReady: (document, controller) {
                    setState(() {
                      _totalPages[index] = document.pages.length;
                    });
                    final lastPage = context.read<RecentProvider>().getLastPage(pdf.id);
                    if (lastPage != null &&
                        lastPage > 1 &&
                        lastPage <= document.pages.length) {
                      controller.goToPage(pageNumber: lastPage).then((_) {
                        if (!mounted) {
                          return;
                        }
                        Future.microtask(() => _applyCoverModeZoom(controller));
                      });
                    } else {
                      Future.microtask(() => _applyCoverModeZoom(controller));
                    }
                  },
                  viewerOverlayBuilder: (context, size, handleLinkTap) => [
                    PdfViewerScrollThumb(
                      controller: controller,
                      orientation: ScrollbarOrientation.right,
                      thumbSize: const Size(40, 25),
                      thumbBuilder: (context, thumbSize, pageNumber, ctrl) {
                        return Container(
                          decoration: BoxDecoration(
                            color: Colors.black54,
                            borderRadius: BorderRadius.circular(AppRadius.xs),
                          ),
                          child: Center(
                            child: Text(
                              '${pageNumber ?? 1}',
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 11,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                  ],
                ),
              );
            },
          ),

          // Top bar
          AnimatedPositioned(
            duration: const Duration(milliseconds: 250),
            curve: Curves.easeOut,
            top: _showControls ? 0 : -120,
            left: 0,
            right: 0,
            child: AnimatedOpacity(
              duration: const Duration(milliseconds: 250),
              opacity: _showControls ? 1.0 : 0.0,
              child: Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      Colors.black.withValues(alpha: 0.7),
                      Colors.transparent,
                    ],
                  ),
                ),
                child: SafeArea(
                  bottom: false,
                  child: AppBar(
                    backgroundColor: Colors.transparent,
                    elevation: 0,
                    leading: IconButton(
                      icon: const Icon(
                        Icons.arrow_back_rounded,
                        color: Colors.white,
                      ),
                      onPressed: () => Navigator.of(context).pop(),
                    ),
                    title: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          _currentPdf.title,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                        Row(
                          children: [
                            Text(
                              _currentPdf.sessionName.replaceAll('_', ' '),
                              style: TextStyle(
                                color: Colors.white.withValues(alpha: 0.7),
                                fontSize: 12,
                              ),
                              overflow: TextOverflow.ellipsis,
                            ),
                            if (hasMultipleDocs) ...[
                              const SizedBox(width: 8),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 6,
                                  vertical: 2,
                                ),
                                decoration: BoxDecoration(
                                  color: Colors.white.withValues(alpha: 0.2),
                                  borderRadius: BorderRadius.circular(4),
                                ),
                                child: Text(
                                  '${_currentDocIndex + 1}/${_pdfList.length}',
                                  style: const TextStyle(
                                    color: Colors.white70,
                                    fontSize: 10,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ),
                            ],
                          ],
                        ),
                      ],
                    ),
                    actions: [
                      // Favorite button
                      IconButton(
                        icon: Icon(
                          isFavorite
                              ? Icons.star_rounded
                              : Icons.star_outline_rounded,
                          color: isFavorite ? Colors.white : Colors.white70,
                        ),
                        onPressed: () {
                          _onInteraction();
                          favoritesProvider.toggleFavorite(_currentPdf.id);
                        },
                      ),
                      // Bookmark button
                      IconButton(
                        icon: const Icon(
                          Icons.bookmark_add_outlined,
                          color: Colors.white,
                        ),
                        onPressed: () {
                          _onInteraction();
                          _showBookmarkDialog();
                        },
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),

          // Bottom controls
          AnimatedPositioned(
            duration: const Duration(milliseconds: 250),
            curve: Curves.easeOut,
            bottom: _showControls ? 0 : -120,
            left: 0,
            right: 0,
            child: AnimatedOpacity(
              duration: const Duration(milliseconds: 250),
              opacity: _showControls ? 1.0 : 0.0,
              child: Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.bottomCenter,
                    end: Alignment.topCenter,
                    colors: [
                      Colors.black.withValues(alpha: 0.7),
                      Colors.transparent,
                    ],
                  ),
                ),
                child: SafeArea(
                  top: false,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      // Document navigation (if multiple documents)
                      if (hasMultipleDocs)
                        Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 4,
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              IconButton(
                                icon: Icon(
                                  Icons.skip_previous_rounded,
                                  color: _hasPrevDocument
                                      ? Colors.white
                                      : Colors.white38,
                                ),
                                onPressed: _hasPrevDocument
                                    ? () {
                                        _onInteraction();
                                        _goToPrevDocument();
                                      }
                                    : null,
                                tooltip: 'Previous document',
                              ),
                              const SizedBox(width: 8),
                              Text(
                                'Doc ${_currentDocIndex + 1} of ${_pdfList.length}',
                                style: const TextStyle(
                                  color: Colors.white70,
                                  fontSize: 12,
                                ),
                              ),
                              const SizedBox(width: 8),
                              IconButton(
                                icon: Icon(
                                  Icons.skip_next_rounded,
                                  color: _hasNextDocument
                                      ? Colors.white
                                      : Colors.white38,
                                ),
                                onPressed: _hasNextDocument
                                    ? () {
                                        _onInteraction();
                                        _goToNextDocument();
                                      }
                                    : null,
                                tooltip: 'Next document',
                              ),
                            ],
                          ),
                        ),
                      // Page controls
                      Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 8,
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            // Zoom controls
                            Row(
                              children: [
                                // Cover/Contain mode toggle
                                IconButton(
                                  icon: Icon(
                                    _coverMode
                                        ? Icons.fullscreen_exit_rounded
                                        : Icons.fullscreen_rounded,
                                    color: Colors.white,
                                  ),
                                  onPressed: _toggleCoverMode,
                                  tooltip: _coverMode ? 'Fit page' : 'Fill screen',
                                ),
                                IconButton(
                                  icon: const Icon(
                                    Icons.remove_rounded,
                                    color: Colors.white,
                                  ),
                                  onPressed: () {
                                    _onInteraction();
                                    _getController(_currentDocIndex).zoomDown();
                                  },
                                ),
                                IconButton(
                                  icon: const Icon(
                                    Icons.add_rounded,
                                    color: Colors.white,
                                  ),
                                  onPressed: () {
                                    _onInteraction();
                                    _getController(_currentDocIndex).zoomUp();
                                  },
                                ),
                              ],
                            ),
                            // Page indicator
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: AppSpacing.md,
                                vertical: AppSpacing.sm,
                              ),
                              decoration: BoxDecoration(
                                color: Colors.black54,
                                borderRadius: BorderRadius.circular(AppRadius.full),
                              ),
                              child: Text(
                                'Page $_currentPage / $_totalPagesForDoc',
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 13,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ),
                            // Page navigation
                            Row(
                              children: [
                                IconButton(
                                  icon: Icon(
                                    Icons.chevron_left_rounded,
                                    color: _currentPage > 1
                                        ? Colors.white
                                        : Colors.white38,
                                  ),
                                  onPressed: _currentPage > 1
                                      ? () {
                                          _onInteraction();
                                          final controller = _getController(_currentDocIndex);
                                          controller
                                              .goToPage(
                                                pageNumber: _currentPage - 1,
                                              )
                                              .then((_) {
                                            if (!mounted) {
                                              return;
                                            }
                                            _applyCoverModeZoom(controller);
                                          });
                                        }
                                      : null,
                                ),
                                IconButton(
                                  icon: Icon(
                                    Icons.chevron_right_rounded,
                                    color: _currentPage < _totalPagesForDoc
                                        ? Colors.white
                                        : Colors.white38,
                                  ),
                                  onPressed: _currentPage < _totalPagesForDoc
                                      ? () {
                                          _onInteraction();
                                          final controller = _getController(_currentDocIndex);
                                          controller
                                              .goToPage(
                                                pageNumber: _currentPage + 1,
                                              )
                                              .then((_) {
                                            if (!mounted) {
                                              return;
                                            }
                                            _applyCoverModeZoom(controller);
                                          });
                                        }
                                      : null,
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),

          // Edge swipe indicators (when multiple documents)
          if (hasMultipleDocs && _showControls) ...[
            if (_hasPrevDocument)
              Positioned(
                left: 0,
                top: 0,
                bottom: 0,
                child: Center(
                  child: Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: Colors.black.withValues(alpha: 0.3),
                      borderRadius: const BorderRadius.only(
                        topRight: Radius.circular(8),
                        bottomRight: Radius.circular(8),
                      ),
                    ),
                    child: const Icon(
                      Icons.chevron_left_rounded,
                      color: Colors.white54,
                      size: 24,
                    ),
                  ),
                ),
              ),
            if (_hasNextDocument)
              Positioned(
                right: 0,
                top: 0,
                bottom: 0,
                child: Center(
                  child: Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: Colors.black.withValues(alpha: 0.3),
                      borderRadius: const BorderRadius.only(
                        topLeft: Radius.circular(8),
                        bottomLeft: Radius.circular(8),
                      ),
                    ),
                    child: const Icon(
                      Icons.chevron_right_rounded,
                      color: Colors.white54,
                      size: 24,
                    ),
                  ),
                ),
              ),
          ],
        ],
      ),
    );
  }
}
