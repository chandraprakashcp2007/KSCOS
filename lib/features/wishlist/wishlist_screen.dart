import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_colors.dart';
import '../../core/router/app_router.dart';
import '../../shared/repositories/wishlist_repository.dart';

class WishlistScreen extends ConsumerWidget {
  const WishlistScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final saved = ref.watch(wishlistProvider);
    return Scaffold(
      backgroundColor: AppColors.obsidianCanvas,
      appBar: AppBar(
        title: const Text('Saved items'),
        backgroundColor: AppColors.graphiteSurface,
        actions: [
          IconButton(
            tooltip: 'Clear wishlist',
            onPressed: saved.asData?.value.isNotEmpty == true
                ? () => _clear(context, ref)
                : null,
            icon: const Icon(Icons.delete_sweep_outlined),
          ),
        ],
      ),
      body: saved.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (_, _) => Center(
          child: FilledButton.icon(
            onPressed: () => ref.invalidate(wishlistProvider),
            icon: const Icon(Icons.refresh_rounded),
            label: const Text('Could not load saved items · retry'),
          ),
        ),
        data: (items) => items.isEmpty
            ? const _EmptyWishlist()
            : ListView.separated(
                padding: const EdgeInsets.all(16),
                itemCount: items.length,
                separatorBuilder: (_, _) => const SizedBox(height: 8),
                itemBuilder: (context, index) {
                  final item = items[index];
                  return Card(
                    color: AppColors.charcoalCard,
                    child: ListTile(
                      leading: const Icon(
                        Icons.favorite_rounded,
                        color: AppColors.goldChampagne,
                      ),
                      title: Text(item.name),
                      onTap: () =>
                          context.push(AppRoutes.shopDetailPath(item.shopId)),
                      subtitle: Text(
                        '${item.category} · saved at ₹${item.price.toStringAsFixed(0)}\n'
                        'Price and availability are checked again in the shop.',
                      ),
                      isThreeLine: true,
                      trailing: IconButton(
                        tooltip: 'Remove ${item.name}',
                        onPressed: () =>
                            ref.read(wishlistProvider.notifier).remove(item.id),
                        icon: const Icon(Icons.close_rounded),
                      ),
                    ),
                  );
                },
              ),
      ),
    );
  }

  Future<void> _clear(BuildContext context, WidgetRef ref) async {
    await ref.read(wishlistProvider.notifier).clear();
  }
}

class _EmptyWishlist extends StatelessWidget {
  const _EmptyWishlist();

  @override
  Widget build(BuildContext context) => const Center(
    child: Padding(
      padding: EdgeInsets.all(32),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.favorite_border_rounded,
            size: 48,
            color: AppColors.goldChampagne,
          ),
          SizedBox(height: 12),
          Text(
            'No saved items yet',
            style: TextStyle(
              color: AppColors.textPrimary,
              fontSize: 18,
              fontWeight: FontWeight.w700,
            ),
          ),
          SizedBox(height: 6),
          Text(
            'Tap the heart on a shop item to keep it here.',
            textAlign: TextAlign.center,
            style: TextStyle(color: AppColors.textSecondary),
          ),
        ],
      ),
    ),
  );
}
