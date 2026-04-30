import 'package:flutter/material.dart';
import '../data/api_service.dart';
import '../models/restaurant.dart';
import 'result_state.dart';

class RestaurantSearchProvider extends ChangeNotifier {
  final ApiService apiService;
  ResultState<List<Restaurant>>? _state;

  RestaurantSearchProvider({required this.apiService});

  ResultState<List<Restaurant>>? get state => _state;

  Future<void> searchRestaurants(String query) async {
    if (query.isEmpty) {
      _state = null;
      notifyListeners();
      return;
    }
    _state = const ResultLoading();
    notifyListeners();
    try {
      final restaurants = await apiService.searchRestaurants(query);
      _state = ResultSuccess(restaurants);
    } catch (_) {
      _state = const ResultError(
        'Pencarian gagal. Periksa koneksi internet Anda dan coba lagi.',
      );
    }
    notifyListeners();
  }
}
