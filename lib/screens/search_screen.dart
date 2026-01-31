import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/models.dart';
import '../providers/providers.dart';
import '../utils/constants.dart';
import 'pdf_viewer_screen.dart';

/// Search screen for finding PDFs
class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final TextEditingController _searchController = TextEditingController();
  List<PdfDocument> _searchResults = [];

  @override
  void initState() {
    super.initState();
    // Show all PDFs initially
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final libraryProvider = context.read<LibraryProvider>();
      setState(() {
        _searchResults = libraryProvider.allPdfs;
      });
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _onSearchChanged(String query) {
    final libraryProvider = context.read<LibraryProvider>();
    setState(() {
      _searchResults = libraryProvider.searchPdfs(query);
    });
  }

  @override
  Widget build(BuildContext context) {
    final favoritesProvider = context.watch<FavoritesProvider>();

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: TextField(
          controller: _searchController,
          autofocus: true,
          style: const TextStyle(
            fontSize: 16,
            color: AppColors.textPrimary,
          ),
          decoration: InputDecoration(
            hintText: 'Search drills...',
            hintStyle: TextStyle(
              color: AppColors.textMuted,
              fontWeight: FontWeight.normal,
            ),
            border: InputBorder.none,
          ),
          onChanged: _onSearchChanged,
        ),
        actions: [
          if (_searchController.text.isNotEmpty)
            IconButton(
              icon: const Icon(Icons.close_rounded),
              onPressed: () {
                _searchController.clear();
                _onSearchChanged('');
              },
            ),
          const SizedBox(width: AppSpacing.xs),
        ],
      ),
      body: _searchResults.isEmpty
          ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.search_off_rounded,
                    size: 56,
                    color: AppColors.textMuted,
                  ),
                  const SizedBox(height: AppSpacing.md),
                  Text(
                    'No results found',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w500,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
            )
          : ListView.separated(
              padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
              itemCount: _searchResults.length,
              separatorBuilder: (context, index) => const Divider(
                height: 1,
                color: AppColors.borderLight,
              ),
              itemBuilder: (context, index) {
                final pdf = _searchResults[index];
                final isFavorite = favoritesProvider.isFavorite(pdf.id);

                return ListTile(
                  leading: Icon(
                    pdf.phaseType == DrillPhaseType.complete
                        ? Icons.picture_as_pdf_outlined
                        : Icons.description_outlined,
                    color: pdf.phaseType == DrillPhaseType.complete
                        ? AppColors.primary
                        : AppColors.secondary,
                    size: 22,
                  ),
                  title: Text(
                    pdf.title,
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  subtitle: Text(
                    '${pdf.sessionName.replaceAll('_', ' ')} • ${pdf.phaseType.displayName}',
                    style: const TextStyle(
                      fontSize: 12,
                      color: AppColors.textMuted,
                    ),
                  ),
                  trailing: IconButton(
                    icon: Icon(
                      isFavorite
                          ? Icons.star_rounded
                          : Icons.star_outline_rounded,
                      color: isFavorite
                          ? AppColors.favoriteActive
                          : AppColors.favoriteInactive,
                      size: 20,
                    ),
                    onPressed: () {
                      favoritesProvider.toggleFavorite(pdf.id);
                    },
                  ),
                  onTap: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => PdfViewerScreen(pdf: pdf),
                      ),
                    );
                  },
                );
              },
            ),
    );
  }
}
