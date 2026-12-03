import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:qr_flutter/qr_flutter.dart';

import '../../core/theme/app_colors.dart';
import '../../shared/models/counter_transaction.dart';
import '../../shared/models/student_counter_claim_token.dart';
import '../../shared/repositories/supabase_campus_repository.dart';

class StudentCounterCenterSheet extends ConsumerStatefulWidget {
  const StudentCounterCenterSheet({super.key});

  @override
  ConsumerState<StudentCounterCenterSheet> createState() =>
      _StudentCounterCenterSheetState();
}

class _StudentCounterCenterSheetState
    extends ConsumerState<StudentCounterCenterSheet> {
  static const int _pageSize = 30;
  late Future<CounterTransactionPage> _history;
  int _page = 0;
  String _query = '';
  String _range = 'All';
  StudentCounterClaimToken? _identityToken;
  bool _issuing = false;
  Object? _issueError;
  Timer? _tokenExpiryTimer;

  @override
  void dispose() {
    _tokenExpiryTimer?.cancel();
    super.dispose();
  }

  @override
  void initState() {
    super.initState();
    _history = _load();
  }

  Future<CounterTransactionPage> _load() => ref
      .read(supabaseCampusRepositoryProvider)
      .fetchCounterTransactionPageForStudent(
        offset: _page * _pageSize,
        pageSize: _pageSize,
      );

  Future<void> _refresh() {
    final next = _load();
    setState(() => _history = next);
    return next;
  }

  Future<void> _issueIdentityToken() async {
    setState(() {
      _issuing = true;
      _issueError = null;
      _identityToken = null;
    });
    try {
      final token = await ref
          .read(supabaseCampusRepositoryProvider)
          .createStudentCounterClaimToken();
      if (!mounted) return;
      if (!token.isValidAt(DateTime.now())) {
        throw const FormatException('The identity QR has already expired.');
      }
      setState(() {
        _identityToken = token;
        _issuing = false;
      });
      _tokenExpiryTimer?.cancel();
      _tokenExpiryTimer = Timer(token.expiresAt.difference(DateTime.now()), () {
        if (!mounted) return;
        setState(() {
          _identityToken = null;
          _issueError = 'expired';
        });
      });
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _issueError = error;
        _issuing = false;
      });
    }
  }

  List<CounterTransaction> _filter(List<CounterTransaction> entries) {
    final normalized = _query.trim().toLowerCase();
    final now = DateTime.now();
    final cutoff = switch (_range) {
      'Today' => DateTime(now.year, now.month, now.day),
      '7 days' => now.subtract(const Duration(days: 7)),
      '30 days' => now.subtract(const Duration(days: 30)),
      _ => null,
    };
    return entries
        .where((entry) {
          if (cutoff != null && entry.createdAt.isBefore(cutoff)) return false;
          if (normalized.isEmpty) return true;
          return entry.id.toLowerCase().contains(normalized) ||
              entry.shopId.toLowerCase().contains(normalized) ||
              entry.items.any(
                (line) => line.itemName.toLowerCase().contains(normalized),
              );
        })
        .toList(growable: false);
  }

  Widget _buildHistory(AsyncSnapshot<CounterTransactionPage> snapshot) {
    if (snapshot.connectionState != ConnectionState.done) {
      return const Center(child: CircularProgressIndicator());
    }
    if (snapshot.hasError) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('Purchase history is unavailable.'),
            TextButton(onPressed: _refresh, child: const Text('Retry')),
          ],
        ),
      );
    }

    final result = snapshot.data;
    final page = result?.transactions ?? const <CounterTransaction>[];
    final entries = _filter(page);
    Widget content;
    if (page.isEmpty && _page == 0) {
      content = const Center(
        child: Text(
          'No linked counter purchases yet.',
          style: TextStyle(color: AppColors.textSecondary),
        ),
      );
    } else if (entries.isEmpty) {
      content = Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              page.isEmpty
                  ? 'No receipts on this page.'
                  : 'No receipts on this page match the current filters.',
            ),
            TextButton(
              onPressed: () => setState(() {
                _query = '';
                _range = 'All';
                _page = 0;
                _history = _load();
              }),
              child: const Text('Clear filters'),
            ),
          ],
        ),
      );
    } else {
      content = ListView.builder(
        padding: const EdgeInsets.fromLTRB(14, 0, 14, 12),
        itemCount: entries.length,
        itemBuilder: (context, index) {
          final entry = entries[index];
          return Card(
            color: AppColors.charcoalCard,
            child: ExpansionTile(
              title: Text(
                '₹${entry.amount.toStringAsFixed(2)} · ${entry.paymentStatus.toUpperCase()}',
              ),
              subtitle: Text(
                '${entry.shopId} · Ref ${entry.id} · ${entry.createdAt.toLocal()} · QR ${entry.isRedeemed ? 'used' : 'not used'}',
              ),
              children: [
                for (final line in entry.items)
                  ListTile(
                    dense: true,
                    title: Text(line.itemName),
                    trailing: Text(
                      '${line.quantity} × ₹${line.unitPrice.toStringAsFixed(2)}',
                    ),
                  ),
                ListTile(
                  dense: true,
                  title: const Text('Transaction reference'),
                  subtitle: SelectableText(entry.id),
                ),
              ],
            ),
          );
        },
      );
    }

    return Column(
      children: [
        Expanded(child: content),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            TextButton(
              onPressed: _page == 0
                  ? null
                  : () => setState(() {
                      _page--;
                      _history = _load();
                    }),
              child: const Text('Previous'),
            ),
            Text('Page ${_page + 1}'),
            TextButton(
              onPressed: result?.hasNextPage != true
                  ? null
                  : () => setState(() {
                      _page++;
                      _history = _load();
                    }),
              child: const Text('Next'),
            ),
          ],
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final token = _identityToken;
    final tokenActive = token != null && token.isValidAt(DateTime.now());
    return SafeArea(
      child: FractionallySizedBox(
        heightFactor: 0.94,
        child: Material(
          color: AppColors.obsidianCanvas,
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(18, 16, 8, 8),
                child: Row(
                  children: [
                    const Expanded(
                      child: Text(
                        'MY COUNTER PURCHASES',
                        style: TextStyle(
                          color: AppColors.goldChampagne,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 1,
                        ),
                      ),
                    ),
                    IconButton(
                      tooltip: 'Refresh purchases',
                      onPressed: _refresh,
                      icon: const Icon(Icons.refresh_rounded),
                    ),
                    IconButton(
                      tooltip: 'Close',
                      onPressed: () => Navigator.pop(context),
                      icon: const Icon(Icons.close_rounded),
                    ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 2,
                ),
                child: Card(
                  color: AppColors.charcoalCard,
                  child: Padding(
                    padding: const EdgeInsets.all(8),
                    child: Column(
                      children: [
                        const Text(
                          'At the counter, show a short-lived identity QR before staff records your sale. The sale is linked only if the server accepts the QR.',
                          style: TextStyle(
                            color: AppColors.textSecondary,
                            fontSize: 12,
                          ),
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 8),
                        FilledButton.icon(
                          onPressed: _issuing ? null : _issueIdentityToken,
                          icon: _issuing
                              ? const SizedBox(
                                  width: 16,
                                  height: 16,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                  ),
                                )
                              : const Icon(Icons.qr_code_2_rounded),
                          label: Text(
                            _issuing
                                ? 'Creating secure QR…'
                                : 'Create 2-minute identity QR',
                          ),
                        ),
                        if (_issueError != null)
                          Text(
                            _issueError == 'expired'
                                ? 'Identity QR expired. Create a new one before showing it at the counter.'
                                : 'Could not create QR. Check your connection and retry.',
                            style: TextStyle(
                              color: Theme.of(context).colorScheme.error,
                              fontSize: 12,
                            ),
                            textAlign: TextAlign.center,
                          ),
                        if (tokenActive) ...[
                          const SizedBox(height: 6),
                          QrImageView(
                            data: token.token,
                            version: QrVersions.auto,
                            size: 136,
                            backgroundColor: Colors.white,
                          ),
                          Text(
                            'Expires ${token.expiresAt.toLocal()}',
                            style: const TextStyle(
                              color: AppColors.textSecondary,
                              fontSize: 11,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
                child: Column(
                  children: [
                    TextField(
                      key: const Key('student-counter-search'),
                      onChanged: (value) => setState(() => _query = value),
                      decoration: const InputDecoration(
                        hintText: 'Search this page by transaction or item',
                        prefixIcon: Icon(Icons.search_rounded),
                        isDense: true,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 6,
                      children: ['All', 'Today', '7 days', '30 days'].map((
                        value,
                      ) {
                        return ChoiceChip(
                          label: Text(value),
                          selected: value == _range,
                          onSelected: (_) {
                            if (_range == value) return;
                            setState(() {
                              _range = value;
                              _page = 0;
                              _history = _load();
                            });
                          },
                        );
                      }).toList(),
                    ),
                    const Align(
                      alignment: Alignment.centerLeft,
                      child: Text(
                        'Only linked receipts are shown. Search and date filters apply to this page.',
                        style: TextStyle(
                          color: AppColors.textTertiary,
                          fontSize: 11,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: FutureBuilder<CounterTransactionPage>(
                  future: _history,
                  builder: (context, snapshot) => _buildHistory(snapshot),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
