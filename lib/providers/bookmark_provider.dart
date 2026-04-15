import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/business.dart';

class BookmarkProvider extends ChangeNotifier {
  static const String _prefKey = 'bookmarked_business_ids';
  final List<String> _bookmarkedIds = [];
  final List<Business> _bookmarkedBusinesses = [];

  List<Business> get bookmarks => List.unmodifiable(_bookmarkedBusinesses);
  bool isBookmarked(String id) => _bookmarkedIds.contains(id);
  int get bookmarkCount => _bookmarkedIds.length;

  Future<void> loadBookmarks() async {
    final prefs = await SharedPreferences.getInstance();
    _bookmarkedIds.clear();
    _bookmarkedIds.addAll(prefs.getStringList(_prefKey) ?? []);
    notifyListeners();
  }

  Future<void> toggleBookmark(Business b) async {
    if (isBookmarked(b.id)) {
      _bookmarkedIds.remove(b.id);
      _bookmarkedBusinesses.removeWhere((x) => x.id == b.id);
    } else {
      _bookmarkedIds.add(b.id);
      if (!_bookmarkedBusinesses.any((x) => x.id == b.id)) {
        _bookmarkedBusinesses.add(b);
      }
    }
    await _save();
    notifyListeners();
  }

  Future<void> removeBookmark(String id) async {
    if (_bookmarkedIds.remove(id)) {
      _bookmarkedBusinesses.removeWhere((x) => x.id == id);
      await _save();
      notifyListeners();
    }
  }

  void updateBookmarkedBusiness(Business b) {
    final i = _bookmarkedBusinesses.indexWhere((x) => x.id == b.id);
    if (i != -1) {
      _bookmarkedBusinesses[i] = b;
      notifyListeners();
    }
  }

  Future<void> _save() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(_prefKey, List.from(_bookmarkedIds));
  }
}
