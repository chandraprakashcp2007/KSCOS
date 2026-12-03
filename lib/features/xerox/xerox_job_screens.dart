import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../core/services/supabase_auth_service.dart';
import '../../core/services/owner_demo_service.dart';
import '../../core/theme/app_colors.dart';
import '../../core/widgets/demo_mode_banner.dart';
import '../../core/theme/app_typography.dart';
import '../../shared/providers/campus_providers.dart';
import 'xerox_job_repository.dart';

final xeroxStudentJobsProvider =
    FutureProvider.family<List<XeroxJobReceipt>, String>((ref, studentId) {
      final repository = ref.watch(xeroxJobRepositoryProvider);
      if (repository == null) {
        throw StateError(
          'Xerox job history is unavailable until the campus backend is configured.',
        );
      }
      return repository.listForStudent(studentId);
    });

final xeroxShopJobsProvider =
    FutureProvider.family<List<XeroxJobReceipt>, String>((ref, shopId) {
      final repository = ref.watch(xeroxJobRepositoryProvider);
      if (repository == null) {
        throw StateError(
          'Xerox processing is unavailable until the campus backend is configured.',
        );
      }
      return repository.listForShop(shopId);
    });

class XeroxJobHistoryScreen extends ConsumerStatefulWidget {
  const XeroxJobHistoryScreen({super.key, this.focusJobId});

  final String? focusJobId;

  @override
  ConsumerState<XeroxJobHistoryScreen> createState() =>
      _XeroxJobHistoryScreenState();
}

class _XeroxJobHistoryScreenState extends ConsumerState<XeroxJobHistoryScreen> {
  Timer? _refreshTimer;
  bool _focusHandled = false;

  @override
  void initState() {
    super.initState();
    _refreshTimer = Timer.periodic(const Duration(seconds: 20), (_) {
      final session = ref.read(authenticatedUserSessionProvider);
      if (session.userId.isNotEmpty && !session.isDemo) {
        ref.invalidate(xeroxStudentJobsProvider(session.userId));
      }
    });
  }

  @override
  void dispose() {
    _refreshTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final session = ref.watch(authenticatedUserSessionProvider);
    final jobs = session.userId.isEmpty || session.isDemo
        ? null
        : ref.watch(xeroxStudentJobsProvider(session.userId));
    if (!_focusHandled && widget.focusJobId != null && jobs?.hasValue == true) {
      _focusHandled = true;
      final focused = jobs!.requireValue
          .where((job) => job.id == widget.focusJobId)
          .firstOrNull;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted && focused != null) {
          _showJobDetails(context, ref, focused);
        }
      });
    }
    return Scaffold(
      backgroundColor: AppColors.obsidianCanvas,
      appBar: AppBar(
        title: const Text('My Xerox jobs'),
        actions: [
          IconButton(
            tooltip: 'Refresh jobs',
            onPressed: session.userId.isEmpty
                ? null
                : () =>
                      ref.invalidate(xeroxStudentJobsProvider(session.userId)),
            icon: const Icon(Icons.refresh_rounded),
          ),
        ],
      ),
      body: session.isDemo
          ? const Column(
              children: [
                DemoModeBanner(),
                Expanded(
                  child: _MessageState(
                    icon: Icons.science_outlined,
                    title: 'Live Xerox history is unavailable in demo mode',
                    message: 'Demo access does not upload documents or read live print jobs.',
                  ),
                ),
              ],
            )
          : session.userId.isEmpty
          ? const _MessageState(
              icon: Icons.lock_outline_rounded,
              title: 'Sign in to view your jobs',
              message: 'Your print jobs are linked to your student account.',
            )
          : _JobList(
              asyncJobs: jobs!,
              focusJobId: widget.focusJobId,
              showStudentFilters: widget.focusJobId == null,
              onRefresh: () async {
                ref.invalidate(xeroxStudentJobsProvider(session.userId));
                await ref.read(xeroxStudentJobsProvider(session.userId).future);
              },
              emptyTitle: widget.focusJobId == null
                  ? 'No Xerox jobs yet'
                  : 'Xerox job unavailable',
              emptyMessage: widget.focusJobId == null
                  ? 'Submitted print jobs will appear here.'
                  : 'This job is unavailable for this account.',
              onTap: (job) => _showJobDetails(context, ref, job),
            ),
    );
  }
}

class XeroxOwnerQueueScreen extends ConsumerStatefulWidget {
  const XeroxOwnerQueueScreen({super.key, required this.shopId});

  final String shopId;

  @override
  ConsumerState<XeroxOwnerQueueScreen> createState() =>
      _XeroxOwnerQueueScreenState();
}

class _XeroxOwnerQueueScreenState extends ConsumerState<XeroxOwnerQueueScreen> {
  Timer? _refreshTimer;
  XeroxJobStatus? _statusFilter;
  String _searchQuery = '';

  @override
  void initState() {
    super.initState();
    _refreshTimer = Timer.periodic(const Duration(seconds: 15), (_) {
      ref.invalidate(xeroxShopJobsProvider(widget.shopId));
    });
  }

  @override
  void dispose() {
    _refreshTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final demo = ref.watch(ownerDemoSessionProvider);
    final session = ref.watch(authenticatedUserSessionProvider);
    final canUseQueue =
        demo == null &&
        session.isAuthenticated &&
        session.assignedShopId == widget.shopId;
    return Scaffold(
      backgroundColor: AppColors.obsidianCanvas,
      appBar: AppBar(
        title: const Text('Xerox processing queue'),
        actions: [
          IconButton(
            tooltip: 'Refresh queue',
            onPressed: canUseQueue
                ? () => ref.invalidate(xeroxShopJobsProvider(widget.shopId))
                : null,
            icon: const Icon(Icons.refresh_rounded),
          ),
        ],
      ),
      body: !canUseQueue
          ? const _MessageState(
              icon: Icons.store_mall_directory_outlined,
              title: 'Authorized Xerox shop access required',
              message: 'This queue is available to signed-in staff assigned to this shop.',
            )
          : Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
                  child: TextField(
                    onChanged: (value) => setState(
                      () => _searchQuery = value.trim().toLowerCase(),
                    ),
                    decoration: const InputDecoration(
                      prefixIcon: Icon(Icons.search_rounded),
                      hintText: 'Search filename or job reference',
                      border: OutlineInputBorder(),
                    ),
                  ),
                ),
                SizedBox(
                  height: 44,
                  child: ListView(
                    scrollDirection: Axis.horizontal,
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    children: [
                      _statusFilterChip('All jobs', null),
                      _statusFilterChip('Submitted', XeroxJobStatus.pending),
                      _statusFilterChip('Accepted', XeroxJobStatus.accepted),
                      _statusFilterChip('Printing', XeroxJobStatus.processing),
                      _statusFilterChip(
                        'Ready / completed',
                        XeroxJobStatus.ready,
                      ),
                      _statusFilterChip('Rejected', XeroxJobStatus.rejected),
                      _statusFilterChip('Collected', XeroxJobStatus.collected),
                      _statusFilterChip('Cancelled', XeroxJobStatus.cancelled),
                    ],
                  ),
                ),
                Expanded(
                  child: _JobList(
                    asyncJobs: ref.watch(xeroxShopJobsProvider(widget.shopId)),
                    onRefresh: () async {
                      ref.invalidate(xeroxShopJobsProvider(widget.shopId));
                      await ref.read(
                        xeroxShopJobsProvider(widget.shopId).future,
                      );
                    },
                    emptyTitle: 'Queue is clear',
                    emptyMessage:
                        'Newly submitted Xerox jobs will appear here.',
                    onTap: (job) => _showOwnerJobDetails(context, ref, job),
                    statusFilter: _statusFilter,
                    searchQuery: _searchQuery,
                  ),
                ),
              ],
            ),
    );
  }

  Widget _statusFilterChip(String label, XeroxJobStatus? status) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: 4),
    child: FilterChip(
      label: Text(label),
      selected: _statusFilter == status,
      onSelected: (_) => setState(() => _statusFilter = status),
    ),
  );
}

class _JobList extends StatefulWidget {
  const _JobList({
    required this.asyncJobs,
    required this.onRefresh,
    required this.emptyTitle,
    required this.emptyMessage,
    required this.onTap,
    this.statusFilter,
    this.searchQuery = '',
    this.focusJobId,
    this.showStudentFilters = false,
  });

  final AsyncValue<List<XeroxJobReceipt>> asyncJobs;
  final Future<void> Function() onRefresh;
  final String emptyTitle;
  final String emptyMessage;
  final ValueChanged<XeroxJobReceipt> onTap;
  final XeroxJobStatus? statusFilter;
  final String searchQuery;
  final String? focusJobId;
  final bool showStudentFilters;

  @override
  State<_JobList> createState() => _JobListState();
}

class _JobListState extends State<_JobList> {
  static const _pageSize = 20;
  int _page = 0;
  String _studentSearch = '';
  XeroxJobStatus? _studentStatus;

  @override
  void didUpdateWidget(covariant _JobList oldWidget) {
    super.didUpdateWidget(oldWidget);
    final oldJobs = oldWidget.asyncJobs.hasValue
        ? oldWidget.asyncJobs.requireValue
        : null;
    final newJobs = widget.asyncJobs.hasValue
        ? widget.asyncJobs.requireValue
        : null;
    if (oldWidget.statusFilter != widget.statusFilter ||
        oldWidget.searchQuery != widget.searchQuery ||
        oldWidget.focusJobId != widget.focusJobId ||
        !identical(oldJobs, newJobs)) {
      _page = 0;
    }
  }

  @override
  Widget build(BuildContext context) => widget.asyncJobs.when(
    loading: () => const Center(child: CircularProgressIndicator()),
    error: (error, _) => _MessageState(
      icon: Icons.cloud_off_rounded,
      title: 'Could not load Xerox jobs',
      message: error.toString(),
      action: FilledButton.icon(
        onPressed: widget.onRefresh,
        icon: const Icon(Icons.refresh_rounded),
        label: const Text('Retry'),
      ),
    ),
    data: (jobs) {
      final query = widget.showStudentFilters
          ? _studentSearch
          : widget.searchQuery;
      final status = widget.showStudentFilters
          ? _studentStatus
          : widget.statusFilter;
      final visibleJobs = jobs
          .where((job) {
            if (widget.focusJobId != null && job.id != widget.focusJobId) {
              return false;
            }
            if (status != null && job.status != status) return false;
            if (query.isEmpty) return true;
            return (job.fileName ?? '').toLowerCase().contains(query) ||
                job.id.toLowerCase().contains(query) ||
                job.shopId.toLowerCase().contains(query);
          })
          .toList(growable: false);
      final pageCount = (visibleJobs.length + _pageSize - 1) ~/ _pageSize;
      final page = pageCount == 0 ? 0 : _page.clamp(0, pageCount - 1);
      final start = page * _pageSize;
      final end = (start + _pageSize).clamp(0, visibleJobs.length);
      final pageJobs = visibleJobs.sublist(start, end);
      final hasFilters = query.isNotEmpty || status != null;
      return Column(
        children: [
          if (widget.showStudentFilters) ...[
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
              child: TextField(
                onChanged: (value) => setState(() {
                  _studentSearch = value.trim().toLowerCase();
                  _page = 0;
                }),
                decoration: const InputDecoration(
                  prefixIcon: Icon(Icons.search_rounded),
                  hintText: 'Search filename, job or shop',
                  border: OutlineInputBorder(),
                ),
              ),
            ),
            SizedBox(
              height: 42,
              child: ListView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 12),
                children: [
                  _studentStatusChip('All', null),
                  _studentStatusChip('Submitted', XeroxJobStatus.pending),
                  _studentStatusChip('Printing', XeroxJobStatus.processing),
                  _studentStatusChip('Ready', XeroxJobStatus.ready),
                  _studentStatusChip('Rejected', XeroxJobStatus.rejected),
                  _studentStatusChip('Collected', XeroxJobStatus.collected),
                ],
              ),
            ),
          ],
          Expanded(
            child: RefreshIndicator(
              onRefresh: widget.onRefresh,
              child: visibleJobs.isEmpty
                  ? ListView(
                      physics: const AlwaysScrollableScrollPhysics(),
                      children: [
                        SizedBox(
                          height: MediaQuery.sizeOf(context).height * .2,
                        ),
                        _MessageState(
                          icon: Icons.description_outlined,
                          title: hasFilters
                              ? 'No matching jobs'
                              : widget.focusJobId == null
                              ? widget.emptyTitle
                              : 'Xerox job unavailable',
                          message: hasFilters
                              ? 'Clear the search or status filter to see other jobs.'
                              : widget.focusJobId == null
                              ? widget.emptyMessage
                              : 'This job is unavailable for this account.',
                        ),
                      ],
                    )
                  : ListView.separated(
                      physics: const AlwaysScrollableScrollPhysics(),
                      padding: const EdgeInsets.all(16),
                      itemCount: pageJobs.length,
                      separatorBuilder: (_, _) => const SizedBox(height: 10),
                      itemBuilder: (context, index) => _JobCard(
                        job: pageJobs[index],
                        onTap: () => widget.onTap(pageJobs[index]),
                      ),
                    ),
            ),
          ),
          if (visibleJobs.isNotEmpty)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
              child: Row(
                children: [
                  Text(
                    'Showing ${start + 1}–$end of ${visibleJobs.length}',
                    style: const TextStyle(
                      color: AppColors.textSecondary,
                      fontSize: 12,
                    ),
                  ),
                  const Spacer(),
                  IconButton(
                    tooltip: 'Previous page',
                    onPressed: page == 0
                        ? null
                        : () => setState(() => _page = page - 1),
                    icon: const Icon(Icons.chevron_left_rounded),
                  ),
                  Text('${page + 1} / $pageCount'),
                  IconButton(
                    tooltip: 'Next page',
                    onPressed: page + 1 >= pageCount
                        ? null
                        : () => setState(() => _page = page + 1),
                    icon: const Icon(Icons.chevron_right_rounded),
                  ),
                ],
              ),
            ),
        ],
      );
    },
  );

  Widget _studentStatusChip(String label, XeroxJobStatus? status) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: 4),
    child: FilterChip(
      label: Text(label),
      selected: _studentStatus == status,
      onSelected: (_) => setState(() {
        _studentStatus = status;
        _page = 0;
      }),
    ),
  );
}

class _JobCard extends StatelessWidget {
  const _JobCard({required this.job, required this.onTap});

  final XeroxJobReceipt job;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final shops = ProviderScope.containerOf(context).read(campusShopsProvider);
    final shop = shops.where((entry) => entry.id == job.shopId).firstOrNull;
    final name = job.fileName ?? 'Print job';
    return Card(
      color: AppColors.charcoalCard,
      child: ListTile(
        onTap: onTap,
        leading: const CircleAvatar(child: Icon(Icons.print_rounded)),
        title: Text(name, maxLines: 1, overflow: TextOverflow.ellipsis),
        subtitle: Text(
          '${shop?.name ?? 'Xerox shop'} · #${_shortId(job.id)}\n'
          '${job.selectedPageCount} pages × ${job.copies} copies · '
          '${_dateTime(job.updatedAt ?? job.createdAt)}',
        ),
        isThreeLine: true,
        trailing: Column(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Text(
              '₹${job.totalAmount.toStringAsFixed(2)}',
              style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
            ),
            _StatusChip(status: job.status),
          ],
        ),
      ),
    );
  }
}

class _StatusChip extends StatelessWidget {
  const _StatusChip({required this.status});
  final XeroxJobStatus status;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
    decoration: BoxDecoration(
      color: AppColors.goldPrimary.withValues(alpha: 0.14),
      borderRadius: BorderRadius.circular(999),
    ),
    child: Text(
      status.label,
      style: const TextStyle(fontSize: 10, height: 1.1),
      maxLines: 1,
    ),
  );
}

class _MessageState extends StatelessWidget {
  const _MessageState({
    required this.icon,
    required this.title,
    required this.message,
    this.action,
  });

  final IconData icon;
  final String title;
  final String message;
  final Widget? action;

  @override
  Widget build(BuildContext context) => Center(
    child: Padding(
      padding: const EdgeInsets.all(28),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 42, color: AppColors.goldChampagne),
          const SizedBox(height: 12),
          Text(
            title,
            style: AppTypography.titleMedium,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 6),
          Text(message, textAlign: TextAlign.center),
          if (action != null) ...[const SizedBox(height: 14), action!],
        ],
      ),
    ),
  );
}

Future<void> _showJobDetails(
  BuildContext context,
  WidgetRef ref,
  XeroxJobReceipt job,
) async {
  final history = await _loadEvents(ref, job.id);
  if (!context.mounted) return;
  await showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    builder: (context) => _JobDetails(
      job: job,
      events: history.events,
      eventsError: history.error,
    ),
  );
}

Future<void> _showOwnerJobDetails(
  BuildContext context,
  WidgetRef ref,
  XeroxJobReceipt job,
) async {
  final repository = ref.read(xeroxJobRepositoryProvider);
  if (repository == null) return;
  final history = await _loadEvents(ref, job.id);
  if (!context.mounted) return;
  await showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    builder: (sheetContext) => _OwnerJobDetails(
      job: job,
      events: history.events,
      eventsError: history.error,
      repository: repository,
      onChanged: () {
        ref.invalidate(xeroxShopJobsProvider(job.shopId));
        Navigator.of(sheetContext).pop();
      },
    ),
  );
}

Future<({List<XeroxJobEvent> events, String? error})> _loadEvents(
  WidgetRef ref,
  String jobId,
) async {
  final repository = ref.read(xeroxJobRepositoryProvider);
  if (repository == null) {
    return (
      events: const <XeroxJobEvent>[],
      error: 'The service is unavailable.',
    );
  }
  try {
    return (events: await repository.listEvents(jobId), error: null);
  } catch (error) {
    return (events: const <XeroxJobEvent>[], error: '$error');
  }
}

Future<String?> _askXeroxRejectionReason(BuildContext context) async {
  var reason = '';
  return showDialog<String>(
    context: context,
    builder: (dialogContext) => StatefulBuilder(
      builder: (context, setDialogState) => AlertDialog(
        title: const Text('Reason for rejecting this job'),
        content: TextField(
          maxLength: 300,
          maxLines: 3,
          onChanged: (value) => setDialogState(() => reason = value),
          decoration: const InputDecoration(
            labelText: 'Rejection reason',
            helperText: 'This reason is recorded in the job history.',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Keep job'),
          ),
          FilledButton(
            onPressed: reason.trim().isEmpty
                ? null
                : () => Navigator.pop(dialogContext, reason.trim()),
            child: const Text('Continue'),
          ),
        ],
      ),
    ),
  );
}

class _JobDetails extends ConsumerWidget {
  const _JobDetails({
    required this.job,
    required this.events,
    this.eventsError,
  });
  final XeroxJobReceipt job;
  final List<XeroxJobEvent> events;
  final String? eventsError;

  @override
  Widget build(BuildContext context, WidgetRef ref) => _DetailsScaffold(
    job: job,
    events: events,
    eventsError: eventsError,
    actions: job.status == XeroxJobStatus.pending
        ? [
            OutlinedButton.icon(
              icon: const Icon(Icons.cancel_outlined),
              label: const Text('Cancel job'),
              onPressed: () async {
                final confirm = await showDialog<bool>(
                  context: context,
                  builder: (dialogContext) => AlertDialog(
                    title: const Text('Cancel this print job?'),
                    content: const Text(
                      'A job can only be cancelled before the shop accepts it.',
                    ),
                    actions: [
                      TextButton(
                        onPressed: () => Navigator.pop(dialogContext, false),
                        child: const Text('Keep job'),
                      ),
                      FilledButton(
                        onPressed: () => Navigator.pop(dialogContext, true),
                        child: const Text('Cancel job'),
                      ),
                    ],
                  ),
                );
                if (confirm != true || !context.mounted) return;
                final repository = ref.read(xeroxJobRepositoryProvider);
                if (repository == null) return;
                try {
                  final result = await repository.cancelPendingJob(job.id);
                  if (result.status != XeroxJobStatus.cancelled) {
                    throw const FormatException(
                      'Cancellation was not confirmed by the server.',
                    );
                  }
                  ref.invalidate(xeroxStudentJobsProvider(job.studentId));
                  if (context.mounted) Navigator.of(context).pop();
                } catch (error) {
                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text('Cancellation was not confirmed: $error'),
                      ),
                    );
                  }
                }
              },
            ),
          ]
        : const [],
  );
}

class _OwnerJobDetails extends StatefulWidget {
  const _OwnerJobDetails({
    required this.job,
    required this.events,
    this.eventsError,
    required this.repository,
    required this.onChanged,
  });

  final XeroxJobReceipt job;
  final List<XeroxJobEvent> events;
  final String? eventsError;
  final XeroxJobRepository repository;
  final VoidCallback onChanged;

  @override
  State<_OwnerJobDetails> createState() => _OwnerJobDetailsState();
}

class _OwnerJobDetailsState extends State<_OwnerJobDetails> {
  bool _busy = false;
  bool _openingDocument = false;
  String? _actionError;

  Future<void> _openDocument() async {
    if (_openingDocument || _busy) return;
    setState(() {
      _openingDocument = true;
      _actionError = null;
    });
    try {
      final url = await widget.repository.createPrivateDocumentUrl(
        widget.job.id,
      );
      if (url == null) {
        throw StateError(
          'The private document is unavailable to this account.',
        );
      }
      final uri = Uri.tryParse(url);
      if (uri == null || uri.scheme != 'https') {
        throw const FormatException(
          'The document service returned an unsafe link.',
        );
      }
      final opened = await launchUrl(uri, mode: LaunchMode.externalApplication);
      if (!opened) throw StateError('No app could open the private document.');
    } catch (error) {
      if (mounted) {
        setState(() => _actionError = 'Document access failed: $error');
      }
    } finally {
      if (mounted) setState(() => _openingDocument = false);
    }
  }

  Future<void> _advance(XeroxJobStatus status) async {
    if (_busy || _openingDocument) return;
    final reason = status == XeroxJobStatus.rejected
        ? await _askXeroxRejectionReason(context)
        : null;
    if (status == XeroxJobStatus.rejected && reason == null) return;
    if (!mounted) return;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text('${status.actionLabel} this job?'),
        content: Text(
          'This updates the job on the server for shop ${widget.job.shopId}.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Keep current status'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Confirm'),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted || _busy) return;

    setState(() {
      _busy = true;
      _actionError = null;
    });
    try {
      final receipt = await widget.repository.advanceStatus(
        jobId: widget.job.id,
        nextStatus: status,
        reason: reason,
      );
      if (receipt.id != widget.job.id || receipt.status != status) {
        throw const FormatException(
          'The server did not confirm the requested job transition.',
        );
      }
      widget.onChanged();
    } catch (error) {
      if (mounted) {
        setState(
          () => _actionError =
              'The job update was not confirmed. Refresh the queue and review its current state before retrying. $error',
        );
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final options = switch (widget.job.status) {
      XeroxJobStatus.pending => [
        XeroxJobStatus.accepted,
        XeroxJobStatus.rejected,
      ],
      XeroxJobStatus.accepted => [
        XeroxJobStatus.processing,
        XeroxJobStatus.rejected,
      ],
      XeroxJobStatus.processing => [
        XeroxJobStatus.ready,
        XeroxJobStatus.rejected,
      ],
      XeroxJobStatus.ready => [XeroxJobStatus.collected],
      _ => const <XeroxJobStatus>[],
    };
    return _DetailsScaffold(
      job: widget.job,
      events: widget.events,
      eventsError: widget.eventsError,
      actions: [
        OutlinedButton.icon(
          onPressed: _busy || _openingDocument ? null : _openDocument,
          icon: _openingDocument
              ? const SizedBox.square(
                  dimension: 16,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : const Icon(Icons.lock_outline_rounded),
          label: Text(_openingDocument ? 'Opening…' : 'Open private PDF'),
        ),
        for (final status in options)
          FilledButton(
            onPressed: _busy || _openingDocument
                ? null
                : () => _advance(status),
            child: Text(_busy ? 'Updating…' : status.actionLabel),
          ),
        if (_actionError != null)
          SizedBox(
            width: double.infinity,
            child: Text(
              _actionError!,
              style: const TextStyle(color: AppColors.nonVegRed),
            ),
          ),
      ],
    );
  }
}

class _DetailsScaffold extends StatelessWidget {
  const _DetailsScaffold({
    required this.job,
    required this.events,
    required this.actions,
    this.eventsError,
  });

  final XeroxJobReceipt job;
  final List<XeroxJobEvent> events;
  final List<Widget> actions;
  final String? eventsError;

  @override
  Widget build(BuildContext context) {
    final shops = ProviderScope.containerOf(context).read(campusShopsProvider);
    final shop = shops.where((entry) => entry.id == job.shopId).firstOrNull;
    return SafeArea(
      child: Padding(
        padding: EdgeInsets.only(
          left: 20,
          right: 20,
          top: 18,
          bottom: MediaQuery.viewInsetsOf(context).bottom + 20,
        ),
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                job.fileName ?? 'Xerox job',
                style: AppTypography.titleLarge,
              ),
              const SizedBox(height: 6),
              Text('Job #${_shortId(job.id)} · ${shop?.name ?? job.shopId}'),
              const SizedBox(height: 14),
              _detail('Status', job.status.label),
              _detail('Submitted', _dateTime(job.createdAt)),
              _detail(
                'Last updated',
                _dateTime(job.updatedAt ?? job.createdAt),
              ),
              _detail(
                'Pages',
                '${job.selectedPageCount} of ${job.pageCount ?? job.selectedPageCount}',
              ),
              _detail('Copies', '${job.copies}'),
              if (job.pageRangeStart != null)
                _detail(
                  'Page range',
                  '${job.pageRangeStart}–${job.pageRangeEnd}',
                ),
              if (job.paperSize != null) _detail('Paper', job.paperSize!),
              if (job.colorMode != null) _detail('Print', job.colorMode!),
              _detail('Total', '₹${job.totalAmount.toStringAsFixed(2)}'),
              const SizedBox(height: 10),
              Text('Status history', style: AppTypography.titleMedium),
              const SizedBox(height: 6),
              if (eventsError != null)
                Text(
                  'Status history is unavailable. Close and reopen this job to retry. ($eventsError)',
                  style: const TextStyle(color: AppColors.textSecondary),
                )
              else if (events.isEmpty)
                const Text('No status history is available yet.')
              else
                for (final event in events)
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: const Icon(Icons.circle, size: 10),
                    title: Text(event.toStatus.label),
                    subtitle: Text(
                      '${_dateTime(event.createdAt)}'
                      '${event.reason == null ? '' : ' · ${event.reason}'}',
                    ),
                  ),
              if (actions.isNotEmpty) ...[
                const SizedBox(height: 12),
                Wrap(spacing: 8, runSpacing: 8, children: actions),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _detail(String label, String value) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 5),
    child: Row(
      children: [
        SizedBox(width: 112, child: Text(label)),
        Expanded(child: Text(value, textAlign: TextAlign.end)),
      ],
    ),
  );
}

extension XeroxJobStatusPresentation on XeroxJobStatus {
  String get label => switch (this) {
    XeroxJobStatus.pending => 'Submitted',
    XeroxJobStatus.accepted => 'Accepted',
    XeroxJobStatus.processing => 'Printing',
    XeroxJobStatus.ready => 'Ready for collection',
    XeroxJobStatus.rejected => 'Rejected',
    XeroxJobStatus.collected => 'Collected',
    XeroxJobStatus.cancelled => 'Cancelled',
  };

  String get actionLabel => switch (this) {
    XeroxJobStatus.accepted => 'Accept job',
    XeroxJobStatus.processing => 'Start printing',
    XeroxJobStatus.ready => 'Mark ready for collection',
    XeroxJobStatus.rejected => 'Reject job',
    XeroxJobStatus.collected => 'Confirm collection',
    XeroxJobStatus.cancelled => 'Cancel job',
    XeroxJobStatus.pending => 'Submit job',
  };
}

String _shortId(String id) =>
    id.length < 8 ? id : id.substring(0, 8).toUpperCase();

String _dateTime(DateTime value) {
  final local = value.toLocal();
  final date =
      '${local.day.toString().padLeft(2, '0')}/'
      '${local.month.toString().padLeft(2, '0')}/${local.year}';
  final time =
      '${local.hour.toString().padLeft(2, '0')}:'
      '${local.minute.toString().padLeft(2, '0')}';
  return '$date · $time';
}
