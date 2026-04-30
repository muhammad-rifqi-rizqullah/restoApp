import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../provider/restaurant_list_provider.dart';
import '../provider/home_index_provider.dart';
import '../provider/result_state.dart';
import '../widgets/restaurant_card.dart';
import 'favorite_screen.dart';
import 'settings_screen.dart';
import 'search_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  static const List<String> _titles = ['Restaurant', 'Favorit', 'Pengaturan'];

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Consumer<HomeIndexProvider>(
      builder: (context, indexProvider, _) {
        final currentIndex = indexProvider.currentIndex;
        return Scaffold(
          appBar: AppBar(
            title: Text(_titles[currentIndex]),
            actions: currentIndex == 0
                ? [
                    IconButton(
                      icon: const Icon(Icons.search),
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => const SearchScreen(),
                          ),
                        );
                      },
                    ),
                  ]
                : null,
          ),
          body: IndexedStack(
            index: currentIndex,
            children: [
              _buildRestaurantList(theme),
              const FavoriteScreen(),
              const SettingsScreen(),
            ],
          ),
          bottomNavigationBar: BottomNavigationBar(
            currentIndex: currentIndex,
            onTap: (index) => indexProvider.setIndex(index),
            selectedItemColor: theme.colorScheme.primary,
            items: const [
              BottomNavigationBarItem(
                icon: Icon(Icons.restaurant),
                label: 'Restoran',
              ),
              BottomNavigationBarItem(
                icon: Icon(Icons.favorite),
                label: 'Favorit',
              ),
              BottomNavigationBarItem(
                icon: Icon(Icons.settings),
                label: 'Pengaturan',
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildRestaurantList(ThemeData theme) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
          child: Text(
            'Recommendation restaurant for you!',
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.secondary,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
        Expanded(
          child: Consumer<RestaurantListProvider>(
            builder: (context, provider, _) {
              return switch (provider.state) {
                ResultLoading() => const Center(
                  child: CircularProgressIndicator(),
                ),
                ResultError(message: final msg) => Center(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.wifi_off_rounded,
                          size: 64,
                          color: theme.colorScheme.error,
                        ),
                        const SizedBox(height: 16),
                        Text(
                          'Gagal memuat data',
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          msg,
                          textAlign: TextAlign.center,
                          style: theme.textTheme.bodySmall,
                        ),
                        const SizedBox(height: 16),
                        FilledButton.icon(
                          onPressed: () => provider.fetchRestaurantList(),
                          icon: const Icon(Icons.refresh),
                          label: const Text('Coba Lagi'),
                        ),
                      ],
                    ),
                  ),
                ),
                ResultSuccess(data: final restaurants) => RefreshIndicator(
                  onRefresh: () => provider.fetchRestaurantList(),
                  child: ListView.builder(
                    padding: const EdgeInsets.only(top: 4, bottom: 16),
                    itemCount: restaurants.length,
                    itemBuilder: (context, index) {
                      final restaurant = restaurants[index];
                      return RestaurantCard(
                        restaurant: restaurant,
                        heroTag: 'home-${restaurant.id}',
                      );
                    },
                  ),
                ),
              };
            },
          ),
        ),
      ],
    );
  }
}
