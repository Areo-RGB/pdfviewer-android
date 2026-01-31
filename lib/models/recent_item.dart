import 'package:hive/hive.dart';

part 'recent_item.g.dart';

/// Tracks recently viewed PDFs
@HiveType(typeId: 1)
class RecentItem extends HiveObject {
  @HiveField(0)
  final String pdfId;

  @HiveField(1)
  final int lastPage;

  @HiveField(2)
  final DateTime viewedAt;

  RecentItem({
    required this.pdfId,
    required this.lastPage,
    required this.viewedAt,
  });

  factory RecentItem.create({required String pdfId, int lastPage = 1}) {
    return RecentItem(
      pdfId: pdfId,
      lastPage: lastPage,
      viewedAt: DateTime.now(),
    );
  }

  RecentItem copyWith({String? pdfId, int? lastPage, DateTime? viewedAt}) {
    return RecentItem(
      pdfId: pdfId ?? this.pdfId,
      lastPage: lastPage ?? this.lastPage,
      viewedAt: viewedAt ?? this.viewedAt,
    );
  }
}
