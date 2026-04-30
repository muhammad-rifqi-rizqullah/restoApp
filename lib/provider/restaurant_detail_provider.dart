import 'package:flutter/material.dart';
import '../data/api_service.dart';
import '../models/restaurant.dart';
import 'result_state.dart';

class RestaurantDetailProvider extends ChangeNotifier {
  final ApiService apiService;
  ResultState<RestaurantDetail> _state = const ResultLoading();

  RestaurantDetailProvider({required this.apiService});

  ResultState<RestaurantDetail> get state => _state;

  Future<void> fetchRestaurantDetail(String id) async {
    _state = const ResultLoading();
    notifyListeners();
    try {
      final detail = await apiService.getRestaurantDetail(id);
      _state = ResultSuccess(detail);
    } catch (_) {
      _state = const ResultError(
        'Tidak dapat memuat detail restoran. Periksa koneksi internet Anda dan coba lagi.',
      );
    }
    notifyListeners();
  }
}
