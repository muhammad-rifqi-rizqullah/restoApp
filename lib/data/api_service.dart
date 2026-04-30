import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/restaurant.dart';

class ApiService {
  static const String _baseUrl = 'https://restaurant-api.dicoding.dev';

  Future<List<Restaurant>> getRestaurantList() async {
    final response = await http.get(Uri.parse('$_baseUrl/list'));
    if (response.statusCode == 200) {
      final data = json.decode(response.body) as Map<String, dynamic>;
      final list = data['restaurants'] as List;
      return list
          .map((r) => Restaurant.fromJson(r as Map<String, dynamic>))
          .toList();
    } else {
      throw Exception('Gagal memuat daftar restoran');
    }
  }

  Future<RestaurantDetail> getRestaurantDetail(String id) async {
    final response = await http.get(Uri.parse('$_baseUrl/detail/$id'));
    if (response.statusCode == 200) {
      final data = json.decode(response.body) as Map<String, dynamic>;
      return RestaurantDetail.fromJson(
        data['restaurant'] as Map<String, dynamic>,
      );
    } else {
      throw Exception('Gagal memuat detail restoran');
    }
  }

  Future<List<Restaurant>> searchRestaurants(String query) async {
    final uri = Uri.parse('$_baseUrl/search').replace(
      queryParameters: {'q': query},
    );
    final response = await http.get(uri);
    if (response.statusCode == 200) {
      final data = json.decode(response.body) as Map<String, dynamic>;
      final list = data['restaurants'] as List;
      return list
          .map((r) => Restaurant.fromJson(r as Map<String, dynamic>))
          .toList();
    } else {
      throw Exception('Gagal mencari restoran');
    }
  }

  Future<List<CustomerReview>> postReview({
    required String id,
    required String name,
    required String review,
  }) async {
    final response = await http.post(
      Uri.parse('$_baseUrl/review'),
      headers: {'Content-Type': 'application/json'},
      body: json.encode({'id': id, 'name': name, 'review': review}),
    );
    if (response.statusCode == 201 || response.statusCode == 200) {
      final data = json.decode(response.body) as Map<String, dynamic>;
      final reviews = data['customerReviews'] as List;
      return reviews
          .map((r) => CustomerReview.fromJson(r as Map<String, dynamic>))
          .toList();
    } else {
      throw Exception('Gagal mengirim ulasan');
    }
  }
}
