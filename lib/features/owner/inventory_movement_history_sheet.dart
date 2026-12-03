import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_colors.dart';
import '../../core/widgets/luxe_sheet.dart';
import '../../shared/models/shop.dart';
import '../../shared/repositories/owner_inventory_repository.dart';

class InventoryMovementHistorySheet extends ConsumerStatefulWidget {
  const InventoryMovementHistorySheet({super.key, required this.shop});

  final Shop shop;

  static Future<void> show(BuildContext context, Shop shop) =>
      LuxeSheet.show<void>(
        context: context,
        title: 'Stock Movement History · ${shop.name}',
        builder: (_) => InventoryMovementHistorySheet(shop: shop),
      );

  @override
  ConsumerState<InventoryMovementHistorySheet> createState() =>
      _InventoryMovementHistorySheetState();
}

class _InventoryMovementHistorySheetState
    extends ConsumerState<InventoryMovementHistorySheet> {
  static const _pageSize = 50;

  InventoryMovementPage? _page;
  DateTimeRange? _dateRange;
  String _search = '';
  int _pageIndex = 0;
  bool _loading = true;
  Object? _error;

  @override
  void initState() {
    super.initState();
    _loadPage();
  }

  Future<void> _loadPage() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final repository = ref.read(ownerInventoryRepositoryProvider);
      if (repository == null) {
        throw StateError('Inventory service is not configured.');
      }
      final range = _dateRange;
      final result = await repository.fetchMovementPage(
        shopId: widget.shop.id,
        offset: _pageIndex * _pageSize,
        pageSize: _pageSize,
        fromInclusive: range == null
            ? null
            : DateTime(range.start.year, range.start.month, range.start.day),
        toExclusive: range == null
            ? null
            : DateTime(
                range.end.year,
                range.end.month,
                range.end.day,
              ).add(const Duration(days: 1)),
      );
      if (!mounted) return;
      setState(() {
        _page = result;
        _loading = false;
      });
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _error = error;
        _loading = false;
      });
    }
  }

  Future<void> _chooseDateRange() async {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final selected = await showDateRangePicker(
      context: context,
      firstDate: DateTime(2020),
      lastDate: today,
      initialDateRange:
          _dateRange ??
          DateTimeRange(
            start: today.subtract(const Duration(days: 6)),
            end: today,
          ),
    );
    if (!mounted || selected == null) return;
    setState(() {
      _dateRange = selected;
      _pageIndex = 0;
    });
    await _loadPage();
  }

  List<ShopInventoryMovement> get _visibleMovements {
    final query = _search.trim().toLowerCase();
    final movements = _page?.movements ?? const <ShopInventoryMovement>[];
    if (query.isEmpty) return movements;
    return movements
        .where((movement) {
          return movement.menuItemId.toLowerCase().contains(query) ||
              (movement.menuItemName?.toLowerCase().contains(query) ?? false) ||
              movement.reason.toLowerCase().contains(query) ||
              (movement.actorId?.toLowerCase().contains(query) ?? false);
        })
        .toList(growable: false);
  }

  Future<void> _copyCurrentPageCsv() async {
    final rows = _visibleMovements;
    if (rows.isEmpty) return;
    String cell(Object? value) =>
        '"${(value ?? '').toString().replaceAll('"', '""')}"';
    final csv = <String>[
      'movement_id,shop_id,item_id,item_name,quantity_delta,resulting_quantity,reason,actor_id,created_at',
      ...rows.map(
        (movement) => [
          movement.id,
          movement.shopId,
          movement.menuItemId,
          movement.menuItemName,
          movement.quantityDelta,
          movement.resultingQuantity,
          movement.reason,
          movement.actorId,
          movement.createdAt.toUtc().toIso8601String(),
        ].map(cell).join(','),
      ),
    ].join('\n');
    await Clipboard.setData(ClipboardData(text: csv));
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('${rows.length} movement records copied as CSV.')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final range = _dateRange;
    final rangeLabel = range == null
        ? 'All dates'
        : '${range.start.year}-${range.start.month.toString().padLeft(2, '0')}-${range.start.day.toString().padLeft(2, '0')} — ${range.end.year}-${range.end.month.toString().padLeft(2, '0')}-${range.end.day.toString().padLeft(2, '0')}';
    final movements = _visibleMovements;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        TextField(
          key: const Key('inventory-movement-search'),
          decoration: const InputDecoration(
            labelText: 'Search this page',
            prefixIcon: Icon(Icons.search_rounded),
          ),
          onChanged: (value) => setState(() => _search = value),
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            OutlinedButton.icon(
              onPressed: _chooseDateRange,
              icon: const Icon(Icons.date_range_rounded),
              label: Text(rangeLabel),
            ),
            if (range != null)
              IconButton(
                tooltip: 'Clear date filter',
                onPressed: () {
                  setState(() {
                    _dateRange = null;
                    _pageIndex = 0;
                  });
                  _loadPage();
                },
                icon: const Icon(Icons.filter_alt_off_rounded),
              ),
            TextButton.icon(
              key: const Key('inventory-movement-export'),
              onPressed: movements.isEmpty ? null : _copyCurrentPageCsv,
              icon: const Icon(Icons.copy_rounded),
              label: const Text('Export page CSV'),
            ),
          ],
        ),
        const SizedBox(height: 4),
        Text(
          'Page ${_pageIndex + 1} · up to $_pageSize records. Search and CSV apply to this page.',
          style: const TextStyle(color: AppColors.textSecondary, fontSize: 11),
        ),
        const SizedBox(height: 8),
        if (_loading)
          const SizedBox(
            height: 180,
            child: Center(child: CircularProgressIndicator()),
          )
        else if (_error != null)
          SizedBox(
            height: 180,
            child: Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text('Stock history could not be loaded.'),
                  const SizedBox(height: 8),
                  OutlinedButton.icon(
                    onPressed: _loadPage,
                    icon: const Icon(Icons.refresh_rounded),
                    label: const Text('Retry'),
                  ),
                ],
              ),
            ),
          )
        else if (movements.isEmpty)
          SizedBox(
            height: 150,
            child: Center(
              child: Text(
                _page?.movements.isEmpty == true
                    ? 'No stock movements for this page and date range.'
                    : 'No movements on this page match your search.',
              ),
            ),
          )
        else
          SizedBox(
            height: 300,
            child: ListView.builder(
              itemCount: movements.length,
              itemBuilder: (context, index) {
                final movement = movements[index];
                final added = movement.quantityDelta > 0;
                return ListTile(
                  dense: true,
                  leading: Icon(
                    added
                        ? Icons.add_circle_outline
                        : Icons.remove_circle_outline,
                    color: added ? Colors.greenAccent : Colors.orangeAccent,
                  ),
                  title: Text(
                    '${movement.menuItemName ?? movement.menuItemId}: ${added ? '+' : ''}${movement.quantityDelta} · total ${movement.resultingQuantity}',
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 13,
                    ),
                  ),
                  subtitle: Text(
                    '${movement.reason} · ${movement.createdAt.toLocal().toString().split('.').first}',
                  ),
                );
              },
            ),
          ),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            TextButton.icon(
              onPressed: !_loading || _pageIndex > 0
                  ? (_pageIndex == 0
                        ? null
                        : () {
                            setState(() => _pageIndex--);
                            _loadPage();
                          })
                  : null,
              icon: const Icon(Icons.chevron_left_rounded),
              label: const Text('Previous'),
            ),
            TextButton.icon(
              onPressed: !_loading && (_page?.hasNextPage ?? false)
                  ? () {
                      setState(() => _pageIndex++);
                      _loadPage();
                    }
                  : null,
              icon: const Icon(Icons.chevron_right_rounded),
              label: const Text('Next'),
            ),
          ],
        ),
      ],
    );
  }
}
