import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:restaurant_app/models/restaurant.dart';
import 'package:restaurant_app/widgets/restaurant_card.dart';

void main() {
  final testRestaurant = Restaurant(
    id: 'test-id-123',
    name: 'Restoran Uji Coba',
    description: 'Deskripsi restoran uji coba',
    pictureId: '14',
    city: 'Jakarta',
    rating: 4.5,
  );

  group('RestaurantCard Widget', () {
    testWidgets('should display restaurant name, city, and rating', (
      tester,
    ) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: ListView(
              children: [RestaurantCard(restaurant: testRestaurant)],
            ),
          ),
        ),
      );

      expect(find.text('Restoran Uji Coba'), findsOneWidget);
      expect(find.text('Jakarta'), findsOneWidget);
      expect(find.text('4.5'), findsOneWidget);
    });

    testWidgets('should have an InkWell for tap navigation', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: ListView(
              children: [RestaurantCard(restaurant: testRestaurant)],
            ),
          ),
        ),
      );

      expect(find.byType(InkWell), findsOneWidget);
    });

    testWidgets('should display location and star icons', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: ListView(
              children: [RestaurantCard(restaurant: testRestaurant)],
            ),
          ),
        ),
      );

      expect(find.byIcon(Icons.location_on), findsOneWidget);
      expect(find.byIcon(Icons.star), findsOneWidget);
    });
  });
}
