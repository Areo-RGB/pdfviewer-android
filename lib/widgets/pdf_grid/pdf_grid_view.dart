import 'package:flutter/material.dart';
import 'package:pdfrx/pdfrx.dart';
import 'package:provider/provider.dart';

import '../../models/models.dart' as models;
import '../../providers/favorites_provider.dart';
import '../../utils/constants.dart';

/// Grid view displaying PDF cards
class PdfGridView extends StatelessWidget {
  final List<models.PdfDocument> pdfs;
  final void Function(models.PdfDocument pdf) onPdfTap;

  const PdfGridView({super.key, required this.pdfs, required this.onPdfTap});

  /// Calculate grid columns based on available width
  int _getColumnCount(double availableWidth) {
    if (availableWidth >= AppBreakpoints.medium) {
      return 4; // Expanded: 4 columns
    } else if (availableWidth >= AppBreakpoints.compact) {
      return 3; // Medium: 3 columns
    }
    return 2; // Compact: 2 columns
  }

  @override
  Widget build(BuildContext context) {
    if (pdfs.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.folder_open_outlined,
              size: 56,
              color: AppColors.textMuted,
            ),
            const SizedBox(height: AppSpacing.md),
            Text(
              'No PDFs found',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w500,
                color: AppColors.textSecondary,
              ),
            ),
            const SizedBox(height: AppSpacing.xs),
            Text(
              'Select a section from the sidebar',
              style: TextStyle(
                fontSize: 14,
                color: AppColors.textMuted,
              ),
            ),
          ],
        ),
      );
    }

    // Use LayoutBuilder to measure actual available space (not full window)
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        final crossAxisCount = _getColumnCount(width);
        final padding = AppBreakpoints.getPadding(width);
        final spacing = AppBreakpoints.getGridSpacing(width);
        final aspectRatio = AppBreakpoints.getCardAspectRatio(width);

        return GridView.builder(
          padding: EdgeInsets.all(padding),
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: crossAxisCount,
            childAspectRatio: aspectRatio,
            crossAxisSpacing: spacing,
            mainAxisSpacing: spacing,
          ),
          itemCount: pdfs.length,
          itemBuilder: (context, index) {
            return PdfCard(
              pdf: pdfs[index],
              onTap: () => onPdfTap(pdfs[index]),
              isCompact: width < 400,
            );
          },
        );
      },
    );
  }
}

/// Individual PDF card in the grid
class PdfCard extends StatelessWidget {
  final models.PdfDocument pdf;
  final VoidCallback onTap;
  final bool isCompact;

  const PdfCard({
    super.key,
    required this.pdf,
    required this.onTap,
    this.isCompact = false,
  });

  @override
  Widget build(BuildContext context) {
    final favoritesProvider = context.watch<FavoritesProvider>();
    final isFavorite = favoritesProvider.isFavorite(pdf.id);

    // Responsive sizing
    final buttonSize = isCompact ? 36.0 : 40.0;
    final iconSize = isCompact ? 16.0 : 18.0;
    final titleSize = isCompact ? 12.0 : 13.0;
    final subtitleSize = isCompact ? 10.0 : 11.0;
    final badgeSize = isCompact ? 9.0 : 10.0;
    final cardPadding = isCompact ? AppSpacing.xs : AppSpacing.sm;

    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppRadius.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // PDF Thumbnail
            Expanded(
              flex: 3,
              child: Container(
                color: AppColors.surfaceAlt,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    // PDF first page thumbnail
                    ClipRRect(
                      borderRadius: const BorderRadius.only(
                        topLeft: Radius.circular(AppRadius.md),
                        topRight: Radius.circular(AppRadius.md),
                      ),
                      child: PdfDocumentViewBuilder.asset(
                        pdf.assetPath,
                        builder: (context, document) {
                          if (document == null) {
                            // Loading state
                            return Center(
                              child: SizedBox(
                                width: 24,
                                height: 24,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: AppColors.secondary,
                                ),
                              ),
                            );
                          }
                          return PdfPageView(
                            document: document,
                            pageNumber: 1,
                            alignment: Alignment.center,
                          );
                        },
                      ),
                    ),
                    // Favorite button overlay - sized for touch accessibility
                    Positioned(
                      top: AppSpacing.xs,
                      right: AppSpacing.xs,
                      child: GestureDetector(
                        onTap: () => favoritesProvider.toggleFavorite(pdf.id),
                        child: Container(
                          width: buttonSize,
                          height: buttonSize,
                          decoration: BoxDecoration(
                            color: Colors.black.withValues(alpha: 0.3),
                            borderRadius: BorderRadius.circular(AppRadius.sm),
                          ),
                          child: Icon(
                            isFavorite
                                ? Icons.star_rounded
                                : Icons.star_outline_rounded,
                            size: iconSize,
                            color: isFavorite ? Colors.white : Colors.white70,
                          ),
                        ),
                      ),
                    ),
                    // Phase type badge
                    if (pdf.phaseType == models.DrillPhaseType.complete)
                      Positioned(
                        bottom: cardPadding,
                        left: cardPadding,
                        child: Container(
                          padding: EdgeInsets.symmetric(
                            horizontal: isCompact ? AppSpacing.xs : AppSpacing.sm,
                            vertical: AppSpacing.xs,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.primary,
                            borderRadius: BorderRadius.circular(AppRadius.xs),
                          ),
                          child: Text(
                            'COMPLETE',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: badgeSize,
                              fontWeight: FontWeight.w600,
                              letterSpacing: 0.5,
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),
            // PDF info
            Expanded(
              flex: 2,
              child: Padding(
                padding: EdgeInsets.all(cardPadding),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      pdf.title,
                      style: TextStyle(
                        fontWeight: FontWeight.w500,
                        fontSize: titleSize,
                        color: AppColors.textPrimary,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const Spacer(),
                    Text(
                      pdf.phaseType.displayName,
                      style: TextStyle(
                        fontSize: subtitleSize,
                        color: AppColors.textMuted,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
