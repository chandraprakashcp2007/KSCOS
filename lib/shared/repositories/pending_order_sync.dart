import 'dart:async';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'pending_order_queue.dart';
import 'supabase_campus_repository.dart';

/// Foreground retry supervisor. Connectivity is only a retry hint; every
/// operation remains pending until the server returns a validated receipt.
class PendingOrderSyncSupervisor {
  PendingOrderSyncSupervisor({
    required this.queue,
    required this.campusRepository,
    Connectivity? connectivity,
  }) : _connectivity = connectivity ?? Connectivity();

  final PendingOrderQueue queue;
  final SupabaseCampusRepository campusRepository;
  final Connectivity _connectivity;
  StreamSubscription<List<ConnectivityResult>>? _connectivitySubscription;
  StreamSubscription<AuthState>? _authSubscription;
  bool _disposed = false;
  bool _syncing = false;

  void start() {
    SupabaseClient client;
    try {
      client = Supabase.instance.client;
    } catch (_) {
      return;
    }
    _connectivitySubscription = _connectivity.onConnectivityChanged.listen(
      _onConnectivityChanged,
    );
    _authSubscription = client.auth.onAuthStateChange.listen((event) {
      if (event.session != null) _syncForCurrentUser();
    });
    if (client.auth.currentUser != null) _syncForCurrentUser();
    unawaited(_checkInitialConnectivity());
  }

  Future<void> _checkInitialConnectivity() async {
    try {
      final results = await _connectivity.checkConnectivity();
      await _onConnectivityChanged(results);
    } catch (_) {
      // A later connectivity event or checkout retry will try again.
    }
  }

  Future<void> _onConnectivityChanged(List<ConnectivityResult> results) async {
    if (_disposed || results.contains(ConnectivityResult.none)) return;
    await _syncForCurrentUser();
  }

  Future<void> _syncForCurrentUser() async {
    if (_disposed || _syncing || !campusRepository.isSupabaseInitialized) {
      return;
    }
    final client = Supabase.instance.client;
    final studentId = client.auth.currentUser?.id;
    if (studentId == null || studentId.isEmpty) return;
    _syncing = true;
    try {
      await queue.syncDue(
        studentId: studentId,
        submit: (operation) => campusRepository.submitOrderRequest(
          request: operation.buildRequest(),
          shopName: operation.shopName,
          studentName: operation.studentName,
        ),
      );
    } catch (_) {
      // Queue records and backoff remain intact for the next connection event.
    } finally {
      _syncing = false;
    }
  }

  Future<void> dispose() async {
    _disposed = true;
    await _connectivitySubscription?.cancel();
    await _authSubscription?.cancel();
  }
}

final pendingOrderSyncSupervisorProvider = Provider<void>((ref) {
  final supervisor = PendingOrderSyncSupervisor(
    queue: ref.watch(pendingOrderQueueProvider),
    campusRepository: ref.watch(supabaseCampusRepositoryProvider),
  );
  supervisor.start();
  ref.onDispose(() {
    unawaited(supervisor.dispose());
  });
});
