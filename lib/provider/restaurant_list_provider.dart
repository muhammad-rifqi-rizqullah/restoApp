import 'package:flutter/material.dart';
import '../data/api_service.dart';
import '../models/restaurant.dart';
import 'result_state.dart';

class RestaurantListProvider extends ChangeNotifier {
  final ApiService apiService;
  ResultState<List<Restaurant>> _state = const ResultLoading();

  RestaurantListProvider({required this.apiService}) {
    fetchRestaurantList();
  }

  ResultState<List<Restaurant>> get state => _state;

  Future<void> fetchRestaurantList() async {
    _state = const ResultLoading();
    notifyListeners();
    try {
      final restaurants = await apiService.getRestaurantList();
      _state = ResultSuccess(restaurants);
    } catch (_) {
      _state = const ResultError(
        'Tidak dapat memuat data. Periksa koneksi internet Anda dan coba lagi.',
      );
    }
    notifyListeners();
  }
}
