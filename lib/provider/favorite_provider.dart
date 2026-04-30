import 'package:flutter/material.dart';
import '../data/database_helper.dart';
import '../models/restaurant.dart';

class FavoriteProvider extends ChangeNotifier {
  final DatabaseHelper _dbHelper;
  List<Restaurant> _favorites = [];

  FavoriteProvider({DatabaseHelper? dbHelper})
    : _dbHelper = dbHelper ?? DatabaseHelper() {
    loadFavorites();
  }

  List<Restaurant> get favorites => _favorites;

  Future<void> loadFavorites() async {
    _favorites = await _dbHelper.getFavorites();
    notifyListeners();
  }

  Future<void> addFavorite(Restaurant restaurant) async {
    await _dbHelper.insertFavorite(restaurant);
    await loadFavorites();
  }

  Future<void> removeFavorite(String id) async {
    await _dbHelper.removeFavorite(id);
    await loadFavorites();
  }

  bool isFavorite(String id) {
    return _favorites.any((r) => r.id == id);
  }
}
