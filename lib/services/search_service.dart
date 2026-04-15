import '../models/business.dart';
import 'database_service.dart';

/// Handles search and filter logic.
class SearchService {
  final DatabaseService _dbService = DatabaseService.instance;

  /// Search businesses with multiple filters
  Future<List<Business>> search({
    String? query,
    String? category,
    String? subCategory,
    String? province,
    String? district,
    String? municipality,
    String? status,
    String? tags,
  }) async {
    return _dbService.searchBusinesses(
      query: query,
      category: category,
      province: province,
      district: district,
    );
  }

  /// Search by tags (comma-separated)
  Future<List<Business>> searchByTags(List<String> tags) async {
    final db = await _dbService.database;

    final results = <Business>[];

    for (final tag in tags) {
      final rows = await db.query(
        'businesses',
        where: 'tags LIKE ?',
        whereArgs: ['%$tag%'],
      );
      results.addAll(rows.map(Business.fromMap));
    }

    // Remove duplicates
    final uniqueIds = <String>{};
    return results.where((b) {
      if (uniqueIds.contains(b.id)) return false;
      uniqueIds.add(b.id);
      return true;
    }).toList();
  }
}
