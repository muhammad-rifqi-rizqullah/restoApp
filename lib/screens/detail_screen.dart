import 'package:flutter/material.dart';
import 'package:readmore/readmore.dart';
import 'package:provider/provider.dart';
import '../models/restaurant.dart';
import '../provider/restaurant_detail_provider.dart';
import '../provider/restaurant_review_provider.dart';
import '../provider/favorite_provider.dart';
import '../provider/result_state.dart';

class DetailScreen extends StatefulWidget {
  final String restaurantId;
  final String? heroTag;

  const DetailScreen({super.key, required this.restaurantId, this.heroTag});

  @override
  State<DetailScreen> createState() => _DetailScreenState();
}

class _DetailScreenState extends State<DetailScreen> {
  final _nameController = TextEditingController();
  final _reviewController = TextEditingController();

  @override
  void initState() {
    super.initState();
    Future.microtask(() {
      if (!mounted) return;
      context.read<RestaurantDetailProvider>().fetchRestaurantDetail(
        widget.restaurantId,
      );
    });
  }

  @override
  void dispose() {
    _nameController.dispose();
    _reviewController.dispose();
    super.dispose();
  }

  Future<void> _submitReview() async {
    final name = _nameController.text.trim();
    final review = _reviewController.text.trim();
    if (name.isEmpty || review.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Nama dan ulasan tidak boleh kosong')),
      );
      return;
    }
    final reviewProvider = context.read<RestaurantReviewProvider>();
    await reviewProvider.postReview(
      id: widget.restaurantId,
      name: name,
      review: review,
    );
    if (!mounted) return;
    if (reviewProvider.state is ResultSuccess) {
      _nameController.clear();
      _reviewController.clear();
      FocusScope.of(context).unfocus();
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Ulasan berhasil dikirim!')));
      context.read<RestaurantDetailProvider>().fetchRestaurantDetail(
        widget.restaurantId,
      );
      reviewProvider.reset();
    } else if (reviewProvider.state is ResultError) {
      final msg = (reviewProvider.state as ResultError).message;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
      reviewProvider.reset();
    }
  }

  void _toggleFavorite(RestaurantDetail restaurant) {
    final favoriteProvider = context.read<FavoriteProvider>();
    final simpleRestaurant = Restaurant(
      id: restaurant.id,
      name: restaurant.name,
      description: restaurant.description,
      pictureId: restaurant.pictureId,
      city: restaurant.city,
      rating: restaurant.rating,
    );
    if (favoriteProvider.isFavorite(restaurant.id)) {
      favoriteProvider.removeFavorite(restaurant.id);
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Dihapus dari favorit')));
    } else {
      favoriteProvider.addFavorite(simpleRestaurant);
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Ditambahkan ke favorit')));
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      body: Consumer<RestaurantDetailProvider>(
        builder: (context, provider, _) {
          return switch (provider.state) {
            ResultLoading() => const Center(child: CircularProgressIndicator()),
            ResultError(message: final msg) => Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.error_outline,
                      size: 64,
                      color: theme.colorScheme.error,
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'Gagal memuat detail',
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(msg, textAlign: TextAlign.center),
                    const SizedBox(height: 16),
                    FilledButton.icon(
                      onPressed: () =>
                          provider.fetchRestaurantDetail(widget.restaurantId),
                      icon: const Icon(Icons.refresh),
                      label: const Text('Coba Lagi'),
                    ),
                  ],
                ),
              ),
            ),
            ResultSuccess(data: final restaurant) => _buildDetailContent(
              restaurant,
              theme,
            ),
          };
        },
      ),
      floatingActionButton:
          Consumer2<RestaurantDetailProvider, FavoriteProvider>(
            builder: (context, detailProvider, favoriteProvider, _) {
              if (detailProvider.state is! ResultSuccess<RestaurantDetail>) {
                return const SizedBox.shrink();
              }
              final restaurant =
                  (detailProvider.state as ResultSuccess<RestaurantDetail>)
                      .data;
              final isFav = favoriteProvider.isFavorite(restaurant.id);
              return FloatingActionButton(
                onPressed: () => _toggleFavorite(restaurant),
                backgroundColor: theme.colorScheme.surface,
                foregroundColor: theme.colorScheme.onSurface,
                child: Icon(
                  isFav ? Icons.favorite : Icons.favorite_border,
                  color: isFav ? Colors.red : theme.colorScheme.onSurface,
                ),
              );
            },
          ),
    );
  }

  Widget _buildDetailContent(RestaurantDetail restaurant, ThemeData theme) {
    return CustomScrollView(
      slivers: [
        SliverAppBar(
          expandedHeight: 250,
          pinned: true,
          leading: Padding(
            padding: const EdgeInsets.all(8.0),
            child: CircleAvatar(
              backgroundColor: Colors.black45,
              child: IconButton(
                icon: const Icon(Icons.arrow_back, color: Colors.white),
                onPressed: () => Navigator.pop(context),
              ),
            ),
          ),
          flexibleSpace: FlexibleSpaceBar(
            title: Text(
              restaurant.name,
              style: const TextStyle(
                color: Colors.white,
                shadows: [
                  Shadow(blurRadius: 10, color: Colors.black87),
                  Shadow(blurRadius: 20, color: Colors.black54),
                ],
              ),
            ),
            background: Hero(
              tag: widget.heroTag ?? 'restaurant-${restaurant.id}',
              child: Stack(
                fit: StackFit.expand,
                children: [
                  Image.network(
                    'https://restaurant-api.dicoding.dev/images/medium/${restaurant.pictureId}',
                    fit: BoxFit.cover,
                    errorBuilder: (_, error, stackTrace) => Container(
                      color: theme.colorScheme.surfaceContainerHighest,
                      child: const Icon(Icons.restaurant, size: 80),
                    ),
                  ),
                  const DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [Colors.transparent, Colors.black54],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(
                      Icons.location_on,
                      color: theme.colorScheme.secondary,
                      size: 18,
                    ),
                    const SizedBox(width: 4),
                    Expanded(
                      child: Text(
                        '${restaurant.address}, ${restaurant.city}',
                        style: theme.textTheme.bodyMedium,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Icon(Icons.star, color: Colors.amber.shade700, size: 18),
                    const SizedBox(width: 4),
                    Text(
                      restaurant.rating.toString(),
                      style: theme.textTheme.bodyMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(width: 12),
                    ...restaurant.categories.map<Widget>(
                      (c) => Padding(
                        padding: const EdgeInsets.only(right: 6),
                        child: Chip(
                          label: Text(
                            c.name,
                            style: const TextStyle(fontSize: 11),
                          ),
                          padding: EdgeInsets.zero,
                          visualDensity: VisualDensity.compact,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Text(
                  'Deskripsi',
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 6),
                ReadMoreText(
                  restaurant.description,
                  trimLines: 3,
                  trimMode: TrimMode.Line,
                  trimCollapsedText: ' Baca selengkapnya',
                  trimExpandedText: ' Sembunyikan',
                  style: theme.textTheme.bodySmall?.copyWith(height: 1.5),
                  moreStyle: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    color: theme.colorScheme.primary,
                  ),
                  lessStyle: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    color: theme.colorScheme.primary,
                  ),
                ),
                const SizedBox(height: 20),
                Text(
                  'Menu Makanan',
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
                SizedBox(
                  height: 36,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    itemCount: restaurant.foods.length,
                    separatorBuilder: (_, i) => const SizedBox(width: 8),
                    itemBuilder: (context, index) {
                      return Chip(
                        label: Text(
                          restaurant.foods[index],
                          style: const TextStyle(fontSize: 12),
                        ),
                        backgroundColor: theme.colorScheme.secondary.withValues(
                          alpha: 0.15,
                        ),
                        padding: EdgeInsets.zero,
                        visualDensity: VisualDensity.compact,
                      );
                    },
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  'Menu Minuman',
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
                SizedBox(
                  height: 36,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    itemCount: restaurant.drinks.length,
                    separatorBuilder: (_, i) => const SizedBox(width: 8),
                    itemBuilder: (context, index) {
                      return Chip(
                        label: Text(
                          restaurant.drinks[index],
                          style: const TextStyle(fontSize: 12),
                        ),
                        backgroundColor: theme.colorScheme.primary.withValues(
                          alpha: 0.15,
                        ),
                        padding: EdgeInsets.zero,
                        visualDensity: VisualDensity.compact,
                      );
                    },
                  ),
                ),
                const SizedBox(height: 24),
                Text(
                  'Ulasan Pelanggan',
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
                _buildReviewForm(theme),
                const SizedBox(height: 12),
                Consumer<RestaurantReviewProvider>(
                  builder: (context, reviewProv, _) {
                    if (reviewProv.state is ResultLoading) {
                      return const Padding(
                        padding: EdgeInsets.all(8),
                        child: Center(child: CircularProgressIndicator()),
                      );
                    }
                    return const SizedBox.shrink();
                  },
                ),
                ...restaurant.customerReviews.map<Widget>((review) {
                  return Card(
                    margin: const EdgeInsets.only(bottom: 8),
                    child: Padding(
                      padding: const EdgeInsets.all(12),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              CircleAvatar(
                                radius: 16,
                                backgroundColor: theme.colorScheme.primary,
                                child: Text(
                                  review.name[0].toUpperCase(),
                                  style: TextStyle(
                                    color: theme.colorScheme.onPrimary,
                                    fontWeight: FontWeight.bold,
                                    fontSize: 14,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      review.name,
                                      style: theme.textTheme.bodyMedium
                                          ?.copyWith(
                                            fontWeight: FontWeight.bold,
                                          ),
                                    ),
                                    Text(
                                      review.date,
                                      style: theme.textTheme.bodySmall
                                          ?.copyWith(
                                            color: theme.colorScheme.onSurface
                                                .withValues(alpha: 0.5),
                                          ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          Text(review.review, style: theme.textTheme.bodySmall),
                        ],
                      ),
                    ),
                  );
                }),
                const SizedBox(height: 80),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildReviewForm(ThemeData theme) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'Tulis Ulasan',
              style: theme.textTheme.bodyMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: _nameController,
              decoration: const InputDecoration(
                hintText: 'Nama Anda',
                prefixIcon: Icon(Icons.person_outline),
                isDense: true,
              ),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: _reviewController,
              maxLines: 2,
              decoration: const InputDecoration(
                hintText: 'Tulis ulasan Anda...',
                prefixIcon: Icon(Icons.rate_review_outlined),
                isDense: true,
              ),
            ),
            const SizedBox(height: 8),
            FilledButton.icon(
              onPressed: _submitReview,
              icon: const Icon(Icons.send, size: 18),
              label: const Text('Kirim Ulasan'),
            ),
          ],
        ),
      ),
    );
  }
}
