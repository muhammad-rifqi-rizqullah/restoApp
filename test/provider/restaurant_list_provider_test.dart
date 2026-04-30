import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/annotations.dart';
import 'package:mockito/mockito.dart';
import 'package:restaurant_app/data/api_service.dart';
import 'package:restaurant_app/models/restaurant.dart';
import 'package:restaurant_app/provider/restaurant_list_provider.dart';
import 'package:restaurant_app/provider/result_state.dart';

@GenerateNiceMocks([MockSpec<ApiService>()])
import 'restaurant_list_provider_test.mocks.dart';

void main() {
  late MockApiService mockApiService;
  late RestaurantListProvider provider;

  final sampleRestaurants = [
    Restaurant(
      id: 'rqdv5juczeskfw1e867',
      name: 'Melting Pot',
      description: 'Lorem ipsum dolor sit amet',
      pictureId: '14',
      city: 'Medan',
      rating: 4.2,
    ),
    Restaurant(
      id: 's1knt6za9kkfw1e867',
      name: 'Kafe Kopi',
      description: 'Tempat ngopi enak',
      pictureId: '25',
      city: 'Gorontalo',
      rating: 4.0,
    ),
  ];

  setUp(() {
    mockApiService = MockApiService();
  });

  group('RestaurantListProvider', () {
    test('initial state should be ResultLoading', () {
      when(mockApiService.getRestaurantList()).thenAnswer(
        (_) async =>
            Future.delayed(const Duration(seconds: 5), () => sampleRestaurants),
      );

      provider = RestaurantListProvider(apiService: mockApiService);

      expect(provider.state, isA<ResultLoading>());
    });

    test(
      'should return ResultSuccess with restaurant list when API succeeds',
      () async {
        when(
          mockApiService.getRestaurantList(),
        ).thenAnswer((_) async => sampleRestaurants);

        provider = RestaurantListProvider(apiService: mockApiService);

        await Future.delayed(const Duration(milliseconds: 500));

        expect(provider.state, isA<ResultSuccess<List<Restaurant>>>());
        final successState = provider.state as ResultSuccess<List<Restaurant>>;
        expect(successState.data.length, 2);
        expect(successState.data[0].name, 'Melting Pot');
        expect(successState.data[1].name, 'Kafe Kopi');
      },
    );

    test('should return ResultError when API call fails', () async {
      when(
        mockApiService.getRestaurantList(),
      ).thenThrow(Exception('No internet connection'));

      provider = RestaurantListProvider(apiService: mockApiService);

      await Future.delayed(const Duration(milliseconds: 500));

      expect(provider.state, isA<ResultError>());
      final errorState = provider.state as ResultError;
      expect(errorState.message, contains('Tidak dapat memuat data'));
    });

    test('fetchRestaurantList should set loading then success', () async {
      when(
        mockApiService.getRestaurantList(),
      ).thenAnswer((_) async => sampleRestaurants);

      provider = RestaurantListProvider(apiService: mockApiService);
      await Future.delayed(const Duration(milliseconds: 500));

      final states = <ResultState<List<Restaurant>>>[];
      provider.addListener(() {
        states.add(provider.state);
      });

      await provider.fetchRestaurantList();

      expect(states.length, 2);
      expect(states[0], isA<ResultLoading>());
      expect(states[1], isA<ResultSuccess<List<Restaurant>>>());
    });

    test(
      'fetchRestaurantList should set loading then error on failure',
      () async {
        when(
          mockApiService.getRestaurantList(),
        ).thenAnswer((_) async => sampleRestaurants);

        provider = RestaurantListProvider(apiService: mockApiService);
        await Future.delayed(const Duration(milliseconds: 500));

        when(
          mockApiService.getRestaurantList(),
        ).thenThrow(Exception('Server error'));

        final states = <ResultState<List<Restaurant>>>[];
        provider.addListener(() {
          states.add(provider.state);
        });

        await provider.fetchRestaurantList();

        expect(states.length, 2);
        expect(states[0], isA<ResultLoading>());
        expect(states[1], isA<ResultError>());
      },
    );
  });
}
