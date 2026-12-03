import 'dart:typed_data';

import 'package:file_selector/file_selector.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:kscos_canteen/core/services/supabase_auth_service.dart';
import 'package:kscos_canteen/features/xerox/xerox_job_repository.dart';
import 'package:kscos_canteen/features/xerox/xerox_pdf_document.dart';
import 'package:kscos_canteen/features/xerox/xerox_wizard_screen.dart';

void main() {
  testWidgets('price is labelled as estimate and page-count limit disclosed', (
    tester,
  ) async {
    await tester.pumpWidget(
      const ProviderScope(child: MaterialApp(home: XeroxWizardScreen())),
    );
    await tester.pumpAndSettle();
    expect(find.text('No PDF selected'), findsOneWidget);
    await tester.drag(find.byType(ListView).first, const Offset(0, -900));
    await tester.pumpAndSettle();

    expect(find.text('LIVE ITEMIZED ESTIMATE'), findsOneWidget);
    expect(
      find.textContaining('PDF page count is not independently verified'),
      findsOneWidget,
    );
  });

  testWidgets('submission without a valid document does not proceed', (
    tester,
  ) async {
    await tester.pumpWidget(
      const ProviderScope(child: MaterialApp(home: XeroxWizardScreen())),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('SUBMIT PRINT JOB'));
    await tester.pumpAndSettle();

    expect(find.text('Select a document before continuing.'), findsWidgets);
    expect(find.textContaining('submitted successfully'), findsNothing);
  });

  testWidgets('student submits a PDF and follows the server job reference', (
    tester,
  ) async {
    final auth = SupabaseAuthService(
      sessionSource: _AuthenticatedStudentSource(),
    );
    await auth.restoreSession();
    final repository = _SubmissionRepository();
    final documentBytes = Uint8List.fromList(
      '%PDF-1.7 campus document'.codeUnits,
    );
    final picker = XeroxPdfDocumentPicker(
      chooseFile: () async => _TestPdfXFile(documentBytes),
      pageCounter: _OnePageCounter(),
    );
    final router = GoRouter(
      initialLocation: '/xerox-wizard',
      routes: [
        GoRoute(
          path: '/xerox-wizard',
          builder: (_, _) => const XeroxWizardScreen(),
        ),
        GoRoute(
          path: '/xerox-jobs/:jobId',
          builder: (_, state) => Scaffold(
            body: Text('Tracking job ${state.pathParameters['jobId']}'),
          ),
        ),
      ],
    );
    addTearDown(router.dispose);
    addTearDown(auth.dispose);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          supabaseAuthServiceProvider.overrideWithValue(auth),
          xeroxPdfDocumentPickerProvider.overrideWithValue(picker),
          xeroxJobRepositoryProvider.overrideWithValue(repository),
        ],
        child: MaterialApp.router(routerConfig: router),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Choose PDF'));
    await tester.pumpAndSettle();
    expect(find.textContaining('campus-work.pdf'), findsOneWidget);
    await tester.tap(find.text('SUBMIT PRINT JOB'));
    await tester.pumpAndSettle();

    expect(repository.submittedRequest?.studentId, 'student-1');
    expect(find.textContaining('server-job-87'), findsNWidgets(2));
    expect(find.text('Track submitted job'), findsOneWidget);

    await tester.tap(find.text('Track submitted job'));
    await tester.pumpAndSettle();
    expect(find.text('Tracking job server-job-87'), findsOneWidget);
  });
}

class _AuthenticatedStudentSource implements AuthSessionSource {
  @override
  bool get isConfigured => true;

  @override
  String? get currentUserId => 'student-1';

  @override
  String? get currentEmail => 'student@kiot.ac.in';

  @override
  bool get currentEmailIsVerified => true;

  @override
  String? get currentAccessToken => 'test-session-token';

  @override
  Stream<bool> get authEvents => const Stream<bool>.empty();

  @override
  Future<Map<String, dynamic>?> loadProfile(String userId) async => {
    'role': 'student',
    'full_name': 'Campus Student',
  };

  @override
  Future<void> signOut() async {}
}

class _TestPdfXFile extends XFile {
  _TestPdfXFile(this.data)
    : super.fromData(
        data,
        name: 'campus-work.pdf',
        mimeType: 'application/pdf',
      );

  final Uint8List data;

  @override
  String get name => 'campus-work.pdf';

  @override
  String? get mimeType => 'application/pdf';

  @override
  Future<int> length() async => data.length;

  @override
  Future<Uint8List> readAsBytes() async => data;
}

class _OnePageCounter implements XeroxPdfPageCounter {
  @override
  Future<int> countPages(Uint8List bytes) async => 1;
}

class _SubmissionRepository implements XeroxJobRepository {
  XeroxJobRequest? submittedRequest;

  @override
  Future<XeroxJobReceipt> submit(XeroxJobRequest request) async {
    submittedRequest = request;
    return XeroxJobReceipt(
      id: 'server-job-87',
      studentId: request.studentId,
      shopId: 'shop_xerox_centre',
      status: XeroxJobStatus.pending,
      documentPath: '${request.studentId}/server-upload.pdf',
      selectedPageCount: request.configuration.selectedPageCount,
      copies: request.configuration.copies,
      totalAmount: 18,
      createdAt: DateTime.utc(2026, 12, 2),
      fileName: request.configuration.fileName,
      pageCount: request.configuration.pageCount,
    );
  }

  @override
  Future<List<XeroxJobReceipt>> listForStudent(String studentId) async => [];

  @override
  Future<List<XeroxJobReceipt>> listForShop(String shopId) async => [];

  @override
  Future<List<XeroxJobEvent>> listEvents(String jobId) async => [];

  @override
  Future<String?> createPrivateDocumentUrl(String jobId) async => null;

  @override
  Future<XeroxJobReceipt> cancelPendingJob(String jobId) async =>
      throw UnimplementedError();

  @override
  Future<XeroxJobReceipt> advanceStatus({
    required String jobId,
    required XeroxJobStatus nextStatus,
    String? reason,
  }) async => throw UnimplementedError();
}
