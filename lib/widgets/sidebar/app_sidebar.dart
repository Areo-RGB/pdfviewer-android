import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../models/models.dart';
import '../../providers/providers.dart';
import '../../screens/pdf_viewer_screen.dart';
import '../../utils/constants.dart';

/// Collapsible sidebar with favorites, recent, and sections
class AppSidebar extends StatelessWidget {
  const AppSidebar({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: AppColors.sidebarBackground,
        border: Border(
          right: BorderSide(color: AppColors.border, width: 1),
        ),
      ),
      child: Column(
        children: [
          Expanded(
            child: ListView(
              padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
              children: const [
                _FavoritesSection(),
                Divider(height: 1, color: AppColors.borderLight),
                _RecentSection(),
                Divider(height: 1, color: AppColors.borderLight),
                _SectionsSection(),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Favorites section in sidebar
class _FavoritesSection extends StatelessWidget {
  const _FavoritesSection();

  @override
  Widget build(BuildContext context) {
    final favoritesProvider = context.watch<FavoritesProvider>();
    final libraryProvider = context.watch<LibraryProvider>();

    final favoritePdfs = libraryProvider.allPdfs
        .where((pdf) => favoritesProvider.isFavorite(pdf.id))
        .toList();

    return ExpansionTile(
      leading: const Icon(
        Icons.star_rounded,
        color: AppColors.favoriteActive,
        size: 20,
      ),
      title: const Text(
        'Favorites',
        style: TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.w500,
          color: AppColors.textPrimary,
        ),
      ),
      initiallyExpanded: true,
      children: favoritePdfs.isEmpty
          ? [
              Padding(
                padding: const EdgeInsets.all(AppSpacing.md),
                child: Text(
                  'No favorites yet',
                  style: TextStyle(
                    color: AppColors.textMuted,
                    fontSize: 13,
                  ),
                ),
              ),
            ]
          : favoritePdfs
                .asMap()
                .entries
                .map((e) => _PdfListTile(
                      pdf: e.value,
                      pdfList: favoritePdfs,
                      index: e.key,
                    ))
                .toList(),
    );
  }
}

/// Recent section in sidebar
class _RecentSection extends StatelessWidget {
  const _RecentSection();

  @override
  Widget build(BuildContext context) {
    final recentProvider = context.watch<RecentProvider>();
    final libraryProvider = context.watch<LibraryProvider>();

    final recentPdfs = recentProvider.recentPdfIds
        .map((id) => libraryProvider.getPdfById(id))
        .where((pdf) => pdf != null)
        .cast<PdfDocument>()
        .take(5)
        .toList();

    return ExpansionTile(
      leading: const Icon(
        Icons.history_rounded,
        color: AppColors.secondary,
        size: 20,
      ),
      title: const Text(
        'Recent',
        style: TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.w500,
          color: AppColors.textPrimary,
        ),
      ),
      initiallyExpanded: false,
      children: recentPdfs.isEmpty
          ? [
              Padding(
                padding: const EdgeInsets.all(AppSpacing.md),
                child: Text(
                  'No recent PDFs',
                  style: TextStyle(
                    color: AppColors.textMuted,
                    fontSize: 13,
                  ),
                ),
              ),
            ]
          : recentPdfs
                .asMap()
                .entries
                .map((e) => _PdfListTile(
                      pdf: e.value,
                      pdfList: recentPdfs,
                      index: e.key,
                    ))
                .toList(),
    );
  }
}

/// Sections (Age Groups > Sessions > Drills)
class _SectionsSection extends StatelessWidget {
  const _SectionsSection();

  @override
  Widget build(BuildContext context) {
    final libraryProvider = context.watch<LibraryProvider>();
    final sidebarProvider = context.watch<SidebarProvider>();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.md,
            AppSpacing.md,
            AppSpacing.md,
            AppSpacing.sm,
          ),
          child: Text(
            'SECTIONS',
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              color: AppColors.textMuted,
              letterSpacing: 1,
            ),
          ),
        ),
        ...libraryProvider.ageGroups.map((ageGroup) {
          final isExpanded = sidebarProvider.isAgeGroupExpanded(ageGroup.id);

          return Column(
            children: [
              ListTile(
                leading: Icon(
                  isExpanded
                      ? Icons.folder_open_outlined
                      : Icons.folder_outlined,
                  color: AppColors.primary,
                  size: 20,
                ),
                title: Text(
                  ageGroup.displayName,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                    color: AppColors.textPrimary,
                  ),
                ),
                trailing: Icon(
                  isExpanded
                      ? Icons.keyboard_arrow_up_rounded
                      : Icons.keyboard_arrow_down_rounded,
                  color: AppColors.textMuted,
                  size: 20,
                ),
                onTap: () {
                  sidebarProvider.toggleAgeGroup(ageGroup.id);
                  libraryProvider.selectAgeGroup(ageGroup.id);
                },
              ),
              if (isExpanded)
                ...ageGroup.sessions.map((session) {
                  final isSessionExpanded = sidebarProvider.isSessionExpanded(
                    session.id,
                  );

                  return Column(
                    children: [
                      Padding(
                        padding: const EdgeInsets.only(left: AppSpacing.lg),
                        child: ListTile(
                          leading: Icon(
                            isSessionExpanded
                                ? Icons.article_rounded
                                : Icons.article_outlined,
                            size: 18,
                            color: AppColors.secondary,
                          ),
                          title: Text(
                            session.displayName,
                            style: const TextStyle(
                              fontSize: 13,
                              color: AppColors.textSecondary,
                            ),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                          trailing: Icon(
                            isSessionExpanded
                                ? Icons.keyboard_arrow_up_rounded
                                : Icons.keyboard_arrow_down_rounded,
                            size: 18,
                            color: AppColors.textMuted,
                          ),
                          dense: true,
                          onTap: () {
                            sidebarProvider.toggleSession(session.id);
                            libraryProvider.selectSession(session.id);
                          },
                        ),
                      ),
                      if (isSessionExpanded)
                        ...session.sortedDrills.asMap().entries.map((e) {
                          return Padding(
                            padding: const EdgeInsets.only(left: 48),
                            child: _PdfListTile(
                              pdf: e.value,
                              pdfList: session.sortedDrills,
                              index: e.key,
                              dense: true,
                            ),
                          );
                        }),
                    ],
                  );
                }),
            ],
          );
        }),
      ],
    );
  }
}

/// Simple PDF list tile for sidebar
class _PdfListTile extends StatelessWidget {
  final PdfDocument pdf;
  final List<PdfDocument>? pdfList;
  final int? index;
  final bool dense;

  const _PdfListTile({
    required this.pdf,
    this.pdfList,
    this.index,
    this.dense = false,
  });

  @override
  Widget build(BuildContext context) {
    final favoritesProvider = context.watch<FavoritesProvider>();
    final isFavorite = favoritesProvider.isFavorite(pdf.id);

    return ListTile(
      leading: Icon(
        pdf.phaseType == DrillPhaseType.complete
            ? Icons.picture_as_pdf_outlined
            : Icons.description_outlined,
        size: dense ? 16 : 20,
        color: pdf.phaseType == DrillPhaseType.complete
            ? AppColors.primary
            : AppColors.secondary,
      ),
      title: Text(
        pdf.title,
        style: TextStyle(
          fontSize: dense ? 12 : 13,
          color: AppColors.textSecondary,
        ),
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      ),
      trailing: isFavorite
          ? const Icon(
              Icons.star_rounded,
              color: AppColors.favoriteActive,
              size: 14,
            )
          : null,
      dense: dense,
      onTap: () {
        // Close drawer if we're in one (phones)
        final scaffold = Scaffold.maybeOf(context);
        if (scaffold?.hasDrawer ?? false) {
          Navigator.of(context).pop();
        }
        Navigator.of(context).push(
          MaterialPageRoute(
            builder: (_) => PdfViewerScreen(
              pdf: pdf,
              pdfList: pdfList,
              initialIndex: index,
            ),
          ),
        );
      },
    );
  }
}
