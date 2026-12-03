import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:kscos_canteen/core/services/supabase_auth_service.dart';
import 'package:kscos_canteen/features/xerox/xerox_job_repository.dart';
import 'package:kscos_canteen/features/xerox/xerox_job_screens.dart';
import 'package:kscos_canteen/shared/models/user_role.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  final createdAt = DateTime.utc(2026, 11, 30, 9, 30);
  final job = XeroxJobReceipt(
    id: 'job-xerox-001',
    studentId: 'student-1',
    shopId: 'shop_xerox_centre',
    status: XeroxJobStatus.pending,
    documentPath: 'student-1/key-hash.pdf',
    selectedPageCount: 6,
    copies: 2,
    totalAmount: 24,
    createdAt: createdAt,
    updatedAt: createdAt,
    fileName: 'lab-record.pdf',
    pageCount: 10,
    pageRangeStart: 2,
    pageRangeEnd: 7,
    paperSize: 'A4',
    colorMode: 'Black & white',
  );

  testWidgets('student history renders repository jobs and job details', (
    tester,
  ) async {
    final repository = _FakeXeroxRepository(studentJobs: [job]);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          authenticatedUserSessionProvider.overrideWithValue(_session()),
          xeroxJobRepositoryProvider.overrideWithValue(repository),
        ],
        child: const MaterialApp(home: XeroxJobHistoryScreen()),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('lab-record.pdf'), findsOneWidget);
    expect(find.text('Submitted'), findsWidgets);
    await tester.tap(find.text('lab-record.pdf'));
    await tester.pumpAndSettle();

    expect(find.text('Page range'), findsOneWidget);
    expect(find.text('2–7'), findsOneWidget);
    expect(find.text('6 of 10'), findsOneWidget);
    expect(find.text('Status history'), findsOneWidget);
    expect(find.text('Cancel job'), findsOneWidget);
  });

  testWidgets('student without jobs gets an honest empty state', (
    tester,
  ) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          authenticatedUserSessionProvider.overrideWithValue(_session()),
          xeroxJobRepositoryProvider.overrideWithValue(_FakeXeroxRepository()),
        ],
        child: const MaterialApp(home: XeroxJobHistoryScreen()),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('No Xerox jobs yet'), findsOneWidget);
  });

  testWidgets('owner queue is limited to the assigned shop and shows actions', (
    tester,
  ) async {
    final repository = _FakeXeroxRepository(shopJobs: [job]);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          authenticatedUserSessionProvider.overrideWithValue(
            _session(role: UserRole.shopOwner, shopId: 'shop_xerox_centre'),
          ),
          xeroxJobRepositoryProvider.overrideWithValue(repository),
        ],
        child: const MaterialApp(
          home: XeroxOwnerQueueScreen(shopId: 'shop_xerox_centre'),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('lab-record.pdf'), findsOneWidget);
    await tester.tap(find.text('lab-record.pdf'));
    await tester.pumpAndSettle();
    expect(find.text('Open private PDF'), findsOneWidget);
    expect(find.text('Accept job'), findsOneWidget);
  });

  testWidgets('student searches the complete history and moves between pages', (
    tester,
  ) async {
    final jobs = List.generate(
      24,
      (index) => XeroxJobReceipt(
        id: 'job-${index.toString().padLeft(3, '0')}',
        studentId: 'student-1',
        shopId: 'shop_xerox_centre',
        status: XeroxJobStatus.pending,
        documentPath: 'student-1/job-$index.pdf',
        selectedPageCount: 2,
        copies: 1,
        totalAmount: 4,
        createdAt: createdAt.add(Duration(minutes: index)),
        fileName: 'lab-record-$index.pdf',
      ),
    );
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          authenticatedUserSessionProvider.overrideWithValue(_session()),
          xeroxJobRepositoryProvider.overrideWithValue(
            _FakeXeroxRepository(studentJobs: jobs),
          ),
        ],
        child: const MaterialApp(home: XeroxJobHistoryScreen()),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Showing 1–20 of 24'), findsOneWidget);
    await tester.tap(find.byTooltip('Next page'));
    await tester.pumpAndSettle();
    expect(find.text('Showing 21–24 of 24'), findsOneWidget);

    await tester.enterText(find.byType(TextField), 'lab-record-23.pdf');
    await tester.pumpAndSettle();
    expect(find.text('Showing 1–1 of 1'), findsOneWidget);
    expect(find.text('lab-record-23.pdf'), findsNWidgets(2));
  });

  testWidgets(
    'shop status update returns through the repository and refreshes the queue',
    (tester) async {
      final repository = _FakeXeroxRepository(shopJobs: [job]);
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            authenticatedUserSessionProvider.overrideWithValue(
              _session(role: UserRole.shopOwner, shopId: 'shop_xerox_centre'),
            ),
            xeroxJobRepositoryProvider.overrideWithValue(repository),
          ],
          child: const MaterialApp(
            home: XeroxOwnerQueueScreen(shopId: 'shop_xerox_centre'),
          ),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('lab-record.pdf'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Accept job'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Confirm'));
      await tester.pumpAndSettle();

      expect(repository.statusChanges, [XeroxJobStatus.accepted]);
      expect(find.text('lab-record.pdf'), findsOneWidget);
      expect(find.text('Accepted'), findsNWidgets(2));
      expect(find.text('Submitted'), findsOneWidget);
    },
  );

  testWidgets('rejecting a Xerox job requires a reason and records it', (
    tester,
  ) async {
    final repository = _FakeXeroxRepository(shopJobs: [job]);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          authenticatedUserSessionProvider.overrideWithValue(
            _session(role: UserRole.shopOwner, shopId: 'shop_xerox_centre'),
          ),
          xeroxJobRepositoryProvider.overrideWithValue(repository),
        ],
        child: const MaterialApp(
          home: XeroxOwnerQueueScreen(shopId: 'shop_xerox_centre'),
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('lab-record.pdf'));
    await tester.pumpAndSettle();

    await tester.ensureVisible(find.text('Reject job'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Reject job'));
    await tester.pumpAndSettle();
    expect(
      tester
          .widget<FilledButton>(find.widgetWithText(FilledButton, 'Continue'))
          .onPressed,
      isNull,
    );
    expect(repository.statusChanges, isEmpty);

    await tester.enterText(
      find.descendant(
        of: find.byType(AlertDialog),
        matching: find.byType(TextField),
      ),
      'Unreadable scan',
    );
    await tester.pumpAndSettle();
    await tester.pumpAndSettle();
    expect(
      tester
          .widget<FilledButton>(find.widgetWithText(FilledButton, 'Continue'))
          .onPressed,
      isNotNull,
    );
    await tester.tap(find.text('Continue'));
    await tester.pumpAndSettle();
    expect(find.text('Reject job this job?'), findsOneWidget);
    await tester.tap(find.text('Confirm'));
    await tester.pumpAndSettle();

    expect(repository.statusChanges, [XeroxJobStatus.rejected]);
    expect(repository.statusReasons, ['Unreadable scan']);
  });

  testWidgets(
    'status history load failure is disclosed instead of shown as empty',
    (tester) async {
      final repository = _FakeXeroxRepository(
        studentJobs: [job],
        eventsError: StateError('offline'),
      );
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            authenticatedUserSessionProvider.overrideWithValue(_session()),
            xeroxJobRepositoryProvider.overrideWithValue(repository),
          ],
          child: const MaterialApp(home: XeroxJobHistoryScreen()),
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('lab-record.pdf'));
      await tester.pumpAndSettle();

      expect(
        find.textContaining('Status history is unavailable'),
        findsOneWidget,
      );
      expect(find.text('No status history is available yet.'), findsNothing);
    },
  );

  testWidgets('owner assigned to another shop cannot see Xerox jobs', (
    tester,
  ) async {
    final repository = _FakeXeroxRepository(shopJobs: [job]);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          authenticatedUserSessionProvider.overrideWithValue(
            _session(role: UserRole.shopOwner, shopId: 'shop_main_food_court'),
          ),
          xeroxJobRepositoryProvider.overrideWithValue(repository),
        ],
        child: const MaterialApp(
          home: XeroxOwnerQueueScreen(shopId: 'shop_xerox_centre'),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Authorized Xerox shop access required'), findsOneWidget);
    expect(find.text('lab-record.pdf'), findsNothing);
  });
}

AuthenticatedUserSession _session({
  UserRole role = UserRole.student,
  String? shopId,
}) => AuthenticatedUserSession(
  userId: 'student-1',
  email: 'student@campus.test',
  fullName: 'Campus Student',
  role: role,
  assignedShopId: shopId,
  jwtToken: 'test-token',
);

class _FakeXeroxRepository implements XeroxJobRepository {
  _FakeXeroxRepository({
    List<XeroxJobReceipt> studentJobs = const [],
    List<XeroxJobReceipt> shopJobs = const [],
    this.eventsError,
  }) : studentJobs = List.of(studentJobs),
       shopJobs = List.of(shopJobs);

  final List<XeroxJobReceipt> studentJobs;
  final List<XeroxJobReceipt> shopJobs;
  final Object? eventsError;
  final List<XeroxJobStatus> statusChanges = [];
  final List<String?> statusReasons = [];

  @override
  Future<XeroxJobReceipt> submit(XeroxJobRequest request) =>
      throw UnimplementedError();

  @override
  Future<List<XeroxJobReceipt>> listForStudent(String studentId) async =>
      studentJobs.where((job) => job.studentId == studentId).toList();

  @override
  Future<List<XeroxJobReceipt>> listForShop(String shopId) async =>
      shopJobs.where((job) => job.shopId == shopId).toList();

  @override
  Future<List<XeroxJobEvent>> listEvents(String jobId) async {
    if (eventsError != null) throw eventsError!;
    return [
      XeroxJobEvent(
        id: 'event-1',
        jobId: jobId,
        fromStatus: null,
        toStatus: XeroxJobStatus.pending,
        actorId: 'student-1',
        reason: null,
        createdAt: DateTime.utc(2026, 11, 30, 9, 30),
      ),
    ];
  }

  @override
  Future<String?> createPrivateDocumentUrl(String jobId) async =>
      'https://signed.example.test/private.pdf';

  @override
  Future<XeroxJobReceipt> cancelPendingJob(String jobId) async =>
      _withStatus(studentJobs.single, XeroxJobStatus.cancelled);

  @override
  Future<XeroxJobReceipt> advanceStatus({
    required String jobId,
    required XeroxJobStatus nextStatus,
    String? reason,
  }) async {
    statusChanges.add(nextStatus);
    statusReasons.add(reason);
    final index = shopJobs.indexWhere((entry) => entry.id == jobId);
    if (index < 0) throw StateError('Job not found');
    final updated = _withStatus(shopJobs[index], nextStatus);
    shopJobs[index] = updated;
    final studentIndex = studentJobs.indexWhere((entry) => entry.id == jobId);
    if (studentIndex >= 0) studentJobs[studentIndex] = updated;
    return updated;
  }
}

XeroxJobReceipt _withStatus(XeroxJobReceipt source, XeroxJobStatus status) =>
    XeroxJobReceipt(
      id: source.id,
      studentId: source.studentId,
      shopId: source.shopId,
      status: status,
      documentPath: source.documentPath,
      selectedPageCount: source.selectedPageCount,
      copies: source.copies,
      totalAmount: source.totalAmount,
      createdAt: source.createdAt,
      updatedAt: DateTime.now(),
      fileName: source.fileName,
      pageCount: source.pageCount,
      pageRangeStart: source.pageRangeStart,
      pageRangeEnd: source.pageRangeEnd,
      paperSize: source.paperSize,
      colorMode: source.colorMode,
    );
