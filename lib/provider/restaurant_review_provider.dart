import 'package:flutter/material.dart';
import '../data/api_service.dart';
import '../models/restaurant.dart';
import 'result_state.dart';

class RestaurantReviewProvider extends ChangeNotifier {
  final ApiService apiService;
  ResultState<List<CustomerReview>>? _state;

  RestaurantReviewProvider({required this.apiService});

  ResultState<List<CustomerReview>>? get state => _state;

  Future<void> postReview({
    required String id,
    required String name,
    required String review,
  }) async {
    _state = const ResultLoading();
    notifyListeners();
    try {
      final reviews = await apiService.postReview(
        id: id,
        name: name,
        review: review,
      );
      _state = ResultSuccess(reviews);
    } catch (_) {
      _state = const ResultError(
        'Gagal mengirim ulasan. Periksa koneksi internet Anda dan coba lagi.',
      );
    }
    notifyListeners();
  }

  void reset() {
    _state = null;
    notifyListeners();
  }
}
