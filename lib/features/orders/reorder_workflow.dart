import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_colors.dart';
import '../../core/router/app_router.dart';
import '../../core/theme/app_typography.dart';
import '../../shared/models/cart_item.dart';
import '../../shared/models/menu_item.dart';
import '../../shared/models/order.dart';
import '../../shared/providers/campus_providers.dart';

enum ReorderUnavailableReason {
  missingProduct,
  wrongShop,
  soldOut,
  invalidQuantity,
  variantChanged,
  invalidPrice,
}

class ReorderReviewLine {
  const ReorderReviewLine({
    required this.original,
    required this.currentItem,
    required this.reason,
  });

  final CartItem original;
  final MenuItem? currentItem;
  final ReorderUnavailableReason? reason;

  bool get isEligible => reason == null && currentItem != null;
}

class ReorderReviewPlan {
  const ReorderReviewPlan({
    required this.orderId,
    required this.shopId,
    required this.shopName,
    required this.lines,
  });

  final String orderId;
  final String shopId;
  final String shopName;
  final List<ReorderReviewLine> lines;

  factory ReorderReviewPlan.fromOrder(
    Order order,
    Iterable<MenuItem> currentCatalog,
  ) {
    final catalog = <String, MenuItem>{};
    for (final item in currentCatalog) {
      catalog.putIfAbsent(item.id, () => item);
    }
    final lines = order.items
        .map((original) {
          if (original.quantity < 1 || original.quantity > 99) {
            return ReorderReviewLine(
              original: original,
              currentItem: null,
              reason: ReorderUnavailableReason.invalidQuantity,
            );
          }
          final current = catalog[original.item.id];
          if (current == null) {
            return ReorderReviewLine(
              original: original,
              currentItem: null,
              reason: ReorderUnavailableReason.missingProduct,
            );
          }
          if (current.shopId != order.shopId ||
              original.item.shopId != order.shopId) {
            return ReorderReviewLine(
              original: original,
              currentItem: current,
              reason: ReorderUnavailableReason.wrongShop,
            );
          }
          if (!current.price.isFinite || current.price < 0) {
            return ReorderReviewLine(
              original: original,
              currentItem: current,
              reason: ReorderUnavailableReason.invalidPrice,
            );
          }
          if (!current.isAvailable) {
            return ReorderReviewLine(
              original: original,
              currentItem: current,
              reason: ReorderUnavailableReason.soldOut,
            );
          }
          if (!_variantStillExists(current, original.selectedOption)) {
            return ReorderReviewLine(
              original: original,
              currentItem: current,
              reason: ReorderUnavailableReason.variantChanged,
            );
          }
          return ReorderReviewLine(
            original: original,
            currentItem: current,
            reason: null,
          );
        })
        .toList(growable: false);
    return ReorderReviewPlan(
      orderId: order.id,
      shopId: order.shopId,
      shopName: order.shopName,
      lines: List.unmodifiable(lines),
    );
  }

  static bool _variantStillExists(MenuItem item, String? selected) {
    if (selected == null) return true;
    final options = item.customOptions;
    if (options == null) return false;
    final hasVariantOptions = options.values.any((value) => value is List);
    if (!hasVariantOptions) return false;
    return options.values
        .whereType<List>()
        .expand((values) => values)
        .whereType<String>()
        .contains(selected);
  }
}

class ReorderReviewScreen extends ConsumerStatefulWidget {
  const ReorderReviewScreen({super.key, required this.plan});

  final ReorderReviewPlan plan;

  @override
  ConsumerState<ReorderReviewScreen> createState() =>
      _ReorderReviewScreenState();
}

class _ReorderReviewScreenState extends ConsumerState<ReorderReviewScreen> {
  late final List<int> _quantities;
  late final Set<int> _removedLines;
  bool _submitting = false;

  @override
  void initState() {
    super.initState();
    _quantities = widget.plan.lines
        .map((line) => line.original.quantity.clamp(1, 99))
        .toList();
    _removedLines = <int>{};
  }

  @override
  Widget build(BuildContext context) {
    final eligibleCount = widget.plan.lines
        .asMap()
        .entries
        .where(
          (entry) =>
              entry.value.isEligible && !_removedLines.contains(entry.key),
        )
        .length;
    final unresolvedUnavailable = widget.plan.lines.asMap().entries.any(
      (entry) => !entry.value.isEligible && !_removedLines.contains(entry.key),
    );
    return Scaffold(
      backgroundColor: AppColors.obsidianCanvas,
      appBar: AppBar(
        title: const Text('Review reorder'),
        backgroundColor: AppColors.graphiteSurface,
      ),
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
              child: Column(
                children: [
                  Text(
                    'Current catalog for ${widget.plan.shopName}',
                    style: AppTypography.titleMedium.copyWith(
                      color: AppColors.goldChampagne,
                    ),
                  ),
                  const SizedBox(height: 4),
                  const Text(
                    'Availability is refreshed from the shop catalog. Final stock and price are checked again at checkout.',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: AppColors.textSecondary,
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: ListView.separated(
                padding: const EdgeInsets.all(16),
                itemCount: widget.plan.lines.length,
                separatorBuilder: (_, _) => const SizedBox(height: 8),
                itemBuilder: (context, index) => _buildLine(index),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(16),
              child: SizedBox(
                width: double.infinity,
                child: FilledButton.icon(
                  onPressed:
                      _submitting || eligibleCount == 0 || unresolvedUnavailable
                      ? null
                      : _addToCart,
                  icon: _submitting
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Icon(Icons.shopping_cart_checkout_rounded),
                  label: Text(
                    _submitting
                        ? 'Adding…'
                        : unresolvedUnavailable
                        ? 'Remove unavailable items to continue'
                        : 'Add $eligibleCount item(s) and open checkout',
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLine(int index) {
    final line = widget.plan.lines[index];
    final current = line.currentItem;
    final excluded = _removedLines.contains(index);
    final reason = line.reason;
    return Card(
      color: AppColors.charcoalCard,
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    current?.name ?? line.original.item.name,
                    style: const TextStyle(
                      color: AppColors.textPrimary,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                if (reason != null)
                  TextButton(
                    onPressed: () => setState(() => _removedLines.add(index)),
                    child: Text(excluded ? 'Removed' : 'Remove'),
                  ),
              ],
            ),
            Text(
              reason == null ? _priceDescription(line) : _reasonText(reason),
              style: TextStyle(
                color: reason == null
                    ? AppColors.textSecondary
                    : AppColors.nonVegRed,
              ),
            ),
            if (line.original.selectedOption != null)
              Text('Option: ${line.original.selectedOption}'),
            if (line.isEligible && !excluded)
              Row(
                children: [
                  const Text('Quantity'),
                  const Spacer(),
                  IconButton(
                    tooltip: 'Decrease quantity',
                    onPressed: _quantities[index] <= 1
                        ? null
                        : () => setState(() => _quantities[index]--),
                    icon: const Icon(Icons.remove_circle_outline),
                  ),
                  Text('${_quantities[index]}'),
                  IconButton(
                    tooltip: 'Increase quantity',
                    onPressed: _quantities[index] >= 99
                        ? null
                        : () => setState(() => _quantities[index]++),
                    icon: const Icon(Icons.add_circle_outline),
                  ),
                ],
              ),
          ],
        ),
      ),
    );
  }

  String _priceDescription(ReorderReviewLine line) {
    final item = line.currentItem!;
    final oldPrice = line.original.item.price;
    final changed = oldPrice != item.price;
    return changed
        ? 'Old price ₹${oldPrice.toStringAsFixed(2)} · Current price ₹${item.price.toStringAsFixed(2)}'
        : 'Current price ₹${item.price.toStringAsFixed(2)}';
  }

  String _reasonText(ReorderUnavailableReason reason) => switch (reason) {
    ReorderUnavailableReason.missingProduct =>
      'No longer in this shop catalog.',
    ReorderUnavailableReason.wrongShop =>
      'Product does not belong to the original shop.',
    ReorderUnavailableReason.soldOut => 'Currently unavailable or sold out.',
    ReorderUnavailableReason.invalidQuantity =>
      'Original quantity is outside the supported range.',
    ReorderUnavailableReason.variantChanged =>
      'The selected option is no longer offered.',
    ReorderUnavailableReason.invalidPrice => 'Current price data is invalid.',
  };

  Future<void> _addToCart() async {
    if (_submitting) return;
    setState(() => _submitting = true);
    try {
      final lines = <CartItem>[];
      for (final entry in widget.plan.lines.asMap().entries) {
        final line = entry.value;
        if (_removedLines.contains(entry.key) || !line.isEligible) continue;
        final quantity = _quantities[entry.key];
        if (quantity < 1 || quantity > 99) {
          throw StateError('Every quantity must be between 1 and 99.');
        }
        lines.add(
          CartItem(
            item: line.currentItem!,
            quantity: quantity,
            selectedOption: line.original.selectedOption,
          ),
        );
      }
      final added = ref
          .read(cartProvider.notifier)
          .addItemsAtomically(lines, widget.plan.shopName);
      if (!added) {
        throw StateError(
          'Your existing cart could not accept this shop or these quantities. It has not been changed.',
        );
      }
      if (!mounted) return;
      context.go(AppRoutes.checkout);
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Reorder was not added: $error')));
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }
}
