import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/providers.dart';
import '../utils/constants.dart';
import '../widgets/sidebar/app_sidebar.dart';
import '../widgets/pdf_grid/pdf_grid_view.dart';
import 'pdf_viewer_screen.dart';
import 'search_screen.dart';

/// Main home screen with sidebar and PDF grid
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Update sidebar state based on screen width
    final width = MediaQuery.sizeOf(context).width;
    context.read<SidebarProvider>().updateForScreenWidth(width);
  }

  /// Check if we should use drawer (modal) vs inline sidebar
  bool _useDrawer(double screenWidth) {
    return screenWidth < AppBreakpoints.compact;
  }

  /// Get responsive sidebar width based on screen size
  double _getSidebarWidth(double screenWidth) {
    if (screenWidth >= AppBreakpoints.expanded) {
      return AppBreakpoints.sidebarExpanded;
    } else if (screenWidth >= AppBreakpoints.medium) {
      return AppBreakpoints.sidebarMedium;
    }
    return AppBreakpoints.sidebarCompact;
  }

  void _handleMenuTap(bool useDrawer, SidebarProvider sidebarProvider) {
    if (useDrawer) {
      _scaffoldKey.currentState?.openDrawer();
    } else {
      sidebarProvider.toggleSidebar();
    }
  }

  @override
  Widget build(BuildContext context) {
    final libraryProvider = context.watch<LibraryProvider>();
    final sidebarProvider = context.watch<SidebarProvider>();
    final screenWidth = MediaQuery.sizeOf(context).width;
    final useDrawer = _useDrawer(screenWidth);
    final sidebarWidth = _getSidebarWidth(screenWidth);

    return Scaffold(
      key: _scaffoldKey,
      // Use modal drawer on phones for better UX
      drawer: useDrawer
          ? Drawer(
              width: screenWidth * 0.85, // 85% of screen width
              child: const SafeArea(child: AppSidebar()),
            )
          : null,
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.menu_rounded),
          onPressed: () => _handleMenuTap(useDrawer, sidebarProvider),
        ),
        title: Text(
          AppConstants.appName,
          style: const TextStyle(
            fontWeight: FontWeight.w600,
            fontSize: 18,
          ),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.search_rounded),
            onPressed: () {
              Navigator.of(
                context,
              ).push(MaterialPageRoute(builder: (_) => const SearchScreen()));
            },
          ),
          const SizedBox(width: AppSpacing.xs),
        ],
      ),
      body: libraryProvider.isLoading
          ? Center(
              child: CircularProgressIndicator(
                strokeWidth: 2,
                color: AppColors.primary,
              ),
            )
          : libraryProvider.error != null
          ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.error_outline_rounded,
                    size: 48,
                    color: AppColors.error,
                  ),
                  const SizedBox(height: AppSpacing.md),
                  Text(
                    'Error: ${libraryProvider.error}',
                    style: TextStyle(color: AppColors.textSecondary),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  ElevatedButton(
                    onPressed: () => libraryProvider.loadLibrary(),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(AppRadius.sm),
                      ),
                    ),
                    child: const Text('Retry'),
                  ),
                ],
              ),
            )
          : Row(
              children: [
                // Inline sidebar for tablets/desktop (not used on phones)
                if (!useDrawer)
                  AnimatedContainer(
                    duration: AppConstants.sidebarAnimDuration,
                    width: sidebarProvider.isOpen ? sidebarWidth : 0,
                    child: sidebarProvider.isOpen
                        ? const AppSidebar()
                        : const SizedBox.shrink(),
                  ),
                // Main content with max width constraint
                Expanded(
                  child: Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(
                        maxWidth: AppBreakpoints.maxContentWidth,
                      ),
                      child: PdfGridView(
                        pdfs: libraryProvider.currentPdfs,
                        onPdfTap: (pdf) {
                          // Close drawer if open on phones
                          if (useDrawer) {
                            Navigator.of(context).pop();
                          }
                          final pdfList = libraryProvider.currentPdfs;
                          final index = pdfList.indexOf(pdf);
                          Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (_) => PdfViewerScreen(
                                pdf: pdf,
                                pdfList: pdfList,
                                initialIndex: index >= 0 ? index : null,
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                  ),
                ),
              ],
            ),
    );
  }
}
