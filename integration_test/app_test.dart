import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:restaurant_app/main.dart' as app;

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  group('End-to-End Test', () {
    testWidgets('App should boot and display the main structure', (tester) async {
      await app.main();
      await tester.pumpAndSettle();

      // Verify if the MaterialApp is in the widget tree
      expect(find.byType(MaterialApp), findsOneWidget);
      
      // Verify if a Scaffold is present (indicating a screen is loaded)
      expect(find.byType(Scaffold), findsWidgets);
    });
  });
}
