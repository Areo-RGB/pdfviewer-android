import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../providers/bookmarks_provider.dart';
import '../../utils/constants.dart';

/// Dialog for adding/removing page bookmarks
class BookmarkDialog extends StatefulWidget {
  final String pdfId;
  final int pageNumber;
  final bool isBookmarked;

  const BookmarkDialog({
    super.key,
    required this.pdfId,
    required this.pageNumber,
    required this.isBookmarked,
  });

  @override
  State<BookmarkDialog> createState() => _BookmarkDialogState();
}

class _BookmarkDialogState extends State<BookmarkDialog> {
  late TextEditingController _labelController;

  @override
  void initState() {
    super.initState();
    _labelController = TextEditingController();
  }

  @override
  void dispose() {
    _labelController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadius.lg),
      ),
      title: Text(
        widget.isBookmarked ? 'Remove Bookmark' : 'Add Bookmark',
        style: const TextStyle(
          fontWeight: FontWeight.w600,
          fontSize: 18,
          color: AppColors.textPrimary,
        ),
      ),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Page ${widget.pageNumber}',
            style: const TextStyle(
              color: AppColors.textSecondary,
              fontSize: 14,
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          if (!widget.isBookmarked)
            TextField(
              controller: _labelController,
              style: const TextStyle(
                fontSize: 14,
                color: AppColors.textPrimary,
              ),
              decoration: InputDecoration(
                labelText: 'Label (optional)',
                labelStyle: const TextStyle(color: AppColors.textMuted),
                hintText: 'e.g., Important section',
                hintStyle: const TextStyle(color: AppColors.textMuted),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(AppRadius.sm),
                  borderSide: const BorderSide(color: AppColors.border),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(AppRadius.sm),
                  borderSide: const BorderSide(color: AppColors.border),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(AppRadius.sm),
                  borderSide: const BorderSide(color: AppColors.primary),
                ),
              ),
              maxLength: 50,
            ),
          if (widget.isBookmarked)
            const Text(
              'Do you want to remove this bookmark?',
              style: TextStyle(color: AppColors.textMuted),
            ),
        ],
      ),
      actions: [
        TextButton(
          style: TextButton.styleFrom(
            foregroundColor: AppColors.textSecondary,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(AppRadius.sm),
            ),
          ),
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
        FilledButton(
          style: FilledButton.styleFrom(
            backgroundColor: AppColors.primary,
            foregroundColor: Colors.white,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(AppRadius.sm),
            ),
          ),
          onPressed: () async {
            final provider = context.read<BookmarksProvider>();

            if (widget.isBookmarked) {
              await provider.removeBookmark(widget.pdfId, widget.pageNumber);
            } else {
              await provider.addBookmark(
                pdfId: widget.pdfId,
                pageNumber: widget.pageNumber,
                label: _labelController.text.isEmpty
                    ? null
                    : _labelController.text,
              );
            }

            if (context.mounted) {
              Navigator.of(context).pop();
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(
                    widget.isBookmarked
                        ? 'Bookmark removed'
                        : 'Bookmark added for page ${widget.pageNumber}',
                  ),
                  behavior: SnackBarBehavior.floating,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(AppRadius.sm),
                  ),
                  duration: const Duration(seconds: 2),
                ),
              );
            }
          },
          child: Text(widget.isBookmarked ? 'Remove' : 'Add'),
        ),
      ],
    );
  }
}
