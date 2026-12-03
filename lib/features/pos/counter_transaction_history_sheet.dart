import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/theme/app_colors.dart';
import '../../shared/models/counter_transaction.dart';
import '../../shared/repositories/supabase_campus_repository.dart';

class CounterTransactionHistorySheet extends ConsumerStatefulWidget {
  const CounterTransactionHistorySheet({super.key, required this.shopId});

  final String shopId;

  @override
  ConsumerState<CounterTransactionHistorySheet> createState() =>
      _CounterTransactionHistorySheetState();
}

class _CounterTransactionHistorySheetState
    extends ConsumerState<CounterTransactionHistorySheet> {
  late Future<List<CounterTransaction>> _transactionsFuture;
  final TextEditingController _searchController = TextEditingController();
  String _range = '30 days';
  int _pageIndex = 0;
  static const int _pageSize = 50;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _load() {
    _transactionsFuture = ref
        .read(supabaseCampusRepositoryProvider)
        .fetchCounterTransactionsForShop(
          widget.shopId,
          offset: _pageIndex * _pageSize,
          pageSize: _pageSize,
        );
  }

  List<CounterTransaction> _filter(List<CounterTransaction> source) {
    final query = _searchController.text.trim().toLowerCase();
    final now = DateTime.now();
    final cutoff = switch (_range) {
      'Today' => DateTime(now.year, now.month, now.day),
      '7 days' => now.subtract(const Duration(days: 7)),
      _ => now.subtract(const Duration(days: 30)),
    };
    return source
        .where((transaction) {
          if (transaction.createdAt.isBefore(cutoff)) return false;
          if (query.isEmpty) return true;
          return transaction.id.toLowerCase().contains(query) ||
              transaction.items.any(
                (item) => item.itemName.toLowerCase().contains(query),
              );
        })
        .toList(growable: false);
  }

  Future<void> _exportFilteredCsv() async {
    try {
      final data = await _transactionsFuture;
      if (!mounted) return;
      await _copyCsv(_filter(data));
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Could not export history: $error')),
      );
    }
  }

  Future<void> _copyCsv(List<CounterTransaction> transactions) async {
    final rows = <String>[
      'transaction_id,created_at,payment_method,payment_status,amount,items,qr_status',
      ...transactions.map((transaction) {
        final items = transaction.items
            .map((item) => '${item.quantity}x ${item.itemName}')
            .join('; ')
            .replaceAll('"', '""');
        final qrStatus = transaction.isRedeemed ? 'redeemed' : 'not_redeemed';
        return '${transaction.id},${transaction.createdAt.toIso8601String()},'
            '${transaction.paymentMethod},${transaction.paymentStatus},'
            '${transaction.amount.toStringAsFixed(2)},"$items",$qrStatus';
      }),
    ];
    await Clipboard.setData(ClipboardData(text: rows.join('\n')));
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Filtered cash transaction report copied as CSV.'),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: FractionallySizedBox(
        heightFactor: 0.92,
        child: Material(
          color: AppColors.obsidianCanvas,
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 18, 12, 12),
                child: Row(
                  children: [
                    const Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'COUNTER TRANSACTIONS',
                            style: TextStyle(
                              color: AppColors.goldChampagne,
                              fontWeight: FontWeight.w800,
                              letterSpacing: 1.1,
                            ),
                          ),
                          SizedBox(height: 4),
                          Text(
                            'Cash sales recorded by the campus service',
                            style: TextStyle(
                              color: AppColors.textSecondary,
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      tooltip: 'Copy filtered CSV',
                      onPressed: _exportFilteredCsv,
                      icon: const Icon(
                        Icons.file_download_outlined,
                        color: AppColors.goldChampagne,
                      ),
                    ),
                    IconButton(
                      tooltip: 'Close',
                      onPressed: () => Navigator.pop(context),
                      icon: const Icon(
                        Icons.close_rounded,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: TextField(
                  controller: _searchController,
                  onChanged: (_) => setState(() {}),
                  style: const TextStyle(color: AppColors.textPrimary),
                  decoration: InputDecoration(
                    hintText: 'Search transaction or item',
                    prefixIcon: const Icon(
                      Icons.search,
                      color: AppColors.goldChampagne,
                    ),
                    filled: true,
                    fillColor: AppColors.charcoalCard,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                      borderSide: BorderSide.none,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                children: ['Today', '7 days', '30 days'].map((range) {
                  final selected = _range == range;
                  return ChoiceChip(
                    label: Text(range),
                    selected: selected,
                    onSelected: (_) => setState(() => _range = range),
                  );
                }).toList(),
              ),
              const Padding(
                padding: EdgeInsets.fromLTRB(18, 4, 18, 8),
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    'Cash only · 50 transactions per page · online orders are not included',
                    style: TextStyle(
                      color: AppColors.textTertiary,
                      fontSize: 11,
                    ),
                  ),
                ),
              ),
              Expanded(
                child: FutureBuilder<List<CounterTransaction>>(
                  future: _transactionsFuture,
                  builder: (context, snapshot) {
                    if (snapshot.connectionState == ConnectionState.waiting) {
                      return const Center(child: CircularProgressIndicator());
                    }
                    if (snapshot.hasError) {
                      return Center(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(
                              Icons.cloud_off_rounded,
                              color: AppColors.textTertiary,
                            ),
                            const SizedBox(height: 8),
                            const Text('Transaction history is unavailable.'),
                            TextButton(
                              onPressed: () => setState(_load),
                              child: const Text('Retry'),
                            ),
                          ],
                        ),
                      );
                    }
                    final all = snapshot.data ?? const <CounterTransaction>[];
                    final filtered = _filter(all);
                    if (filtered.isEmpty && all.isEmpty && _pageIndex == 0) {
                      return const Center(
                        child: Text(
                          'No cash transactions in this range.',
                          style: TextStyle(color: AppColors.textSecondary),
                        ),
                      );
                    }
                    return ListView.separated(
                      padding: const EdgeInsets.fromLTRB(14, 4, 14, 24),
                      itemCount: filtered.length + 1,
                      separatorBuilder: (_, _) => const SizedBox(height: 8),
                      itemBuilder: (context, index) {
                        if (index == filtered.length) {
                          return Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              TextButton(
                                onPressed: _pageIndex == 0
                                    ? null
                                    : () => setState(() {
                                        _pageIndex--;
                                        _load();
                                      }),
                                child: const Text('Previous'),
                              ),
                              Text(
                                'Page ${_pageIndex + 1} of ${all.length < _pageSize ? _pageIndex + 1 : '…'}',
                              ),
                              TextButton(
                                onPressed: all.length < _pageSize
                                    ? null
                                    : () => setState(() {
                                        _pageIndex++;
                                        _load();
                                      }),
                                child: const Text('Next'),
                              ),
                            ],
                          );
                        }
                        final transaction = filtered[index];
                        final itemSummary = transaction.items
                            .map(
                              (item) => '${item.quantity} × ${item.itemName}',
                            )
                            .join('  ·  ');
                        return Card(
                          color: AppColors.charcoalCard,
                          child: ListTile(
                            leading: Icon(
                              transaction.isRedeemed
                                  ? Icons.verified_rounded
                                  : Icons.qr_code_2_rounded,
                              color: transaction.isRedeemed
                                  ? AppColors.vegGreen
                                  : AppColors.goldChampagne,
                            ),
                            title: Text(
                              '₹${transaction.amount.toStringAsFixed(2)} · ${transaction.paymentStatus.toUpperCase()}',
                              style: const TextStyle(
                                color: AppColors.textPrimary,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            subtitle: Text(
                              '${transaction.id}\n$itemSummary\n${transaction.createdAt.toLocal()} · QR ${transaction.isRedeemed ? 'redeemed' : 'not redeemed'}',
                              maxLines: 4,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                color: AppColors.textSecondary,
                                fontSize: 12,
                              ),
                            ),
                            isThreeLine: true,
                          ),
                        );
                      },
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
