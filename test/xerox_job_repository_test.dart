import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:kscos_canteen/features/xerox/xerox_job_repository.dart';
import 'package:kscos_canteen/features/xerox/xerox_pdf_document.dart';

void main() {
  const bytes = '%PDF-1.7 test document';
  final document = XeroxPdfDocument(
    fileName: 'assignment.pdf',
    mimeType: 'application/pdf',
    bytes: Uint8List.fromList(bytes.codeUnits),
    pageCount: 12,
  );

  XeroxPrintConfiguration configuration({
    int? start,
    int? end,
    int copies = 2,
  }) => XeroxPrintConfiguration(
    fileName: document.fileName,
    pageCount: document.pageCount,
    pageRangeStart: start,
    pageRangeEnd: end,
    copies: copies,
    paperSize: 'A4',
    gsmQuality: '75 GSM (Standard)',
    isColor: false,
    isDuplex: false,
    binding: 'None',
    lamination: 'None',
  );

  test(
    'request accepts only a matching, validated PDF and page configuration',
    () {
      final valid = XeroxJobRequest(
        studentId: 'student-1',
        idempotencyKey: 'retry-1',
        document: document,
        configuration: configuration(start: 3, end: 5),
      );
      expect(valid.validationError, isNull);
      expect(valid.configuration.selectedPageCount, 3);

      final mismatched = XeroxJobRequest(
        studentId: 'student-1',
        idempotencyKey: 'retry-1',
        document: document,
        configuration: configuration().copyWith(fileName: 'other.pdf'),
      );
      expect(mismatched.validationError, contains('does not match'));

      final badRange = XeroxJobRequest(
        studentId: 'student-1',
        idempotencyKey: 'retry-2',
        document: document,
        configuration: configuration(start: 10, end: 13),
      );
      expect(badRange.validationError, contains('page range'));
    },
  );

  test('request rejects missing identity and malformed PDF bytes', () {
    expect(
      XeroxJobRequest(
        studentId: '',
        idempotencyKey: 'key',
        document: document,
        configuration: configuration(),
      ).validationError,
      contains('Sign in'),
    );
    final malformed = XeroxPdfDocument(
      fileName: 'assignment.pdf',
      mimeType: 'application/pdf',
      bytes: Uint8List.fromList('not pdf'.codeUnits),
      pageCount: 1,
    );
    expect(
      XeroxJobRequest(
        studentId: 'student-1',
        idempotencyKey: 'key',
        document: malformed,
        configuration: XeroxPrintConfiguration(
          fileName: malformed.fileName,
          pageCount: malformed.pageCount,
          copies: 1,
          paperSize: 'A4',
          gsmQuality: '75 GSM (Standard)',
          isColor: false,
          isDuplex: false,
          binding: 'None',
          lamination: 'None',
        ),
      ).validationError,
      contains('header'),
    );
  });

  test('RPC request contains configuration but no client price', () {
    final parameters = configuration(start: 2, end: 4).toRpcParameters(
      studentId: 'student-1',
      documentPath: 'student-1/key-hash.pdf',
      idempotencyKey: 'key',
    );
    expect(parameters['p_page_range_start'], 2);
    expect(parameters['p_page_range_end'], 4);
    expect(parameters.containsKey('p_total_amount'), isFalse);
    expect(parameters.containsKey('p_price'), isFalse);
  });

  test(
    'configuration fingerprint is stable and changes with pricing options',
    () {
      final first = configuration(start: 2, end: 4);
      expect(first.fingerprint(), first.fingerprint());
      expect(
        first.fingerprint(),
        isNot(configuration(start: 2, end: 4, copies: 3).fingerprint()),
      );
    },
  );

  test('Xerox status policy requires acceptance before printing', () {
    expect(
      XeroxJobStatusPolicy.canTransition(
        XeroxJobStatus.pending,
        XeroxJobStatus.accepted,
      ),
      isTrue,
    );
    expect(
      XeroxJobStatusPolicy.canTransition(
        XeroxJobStatus.pending,
        XeroxJobStatus.processing,
      ),
      isFalse,
    );
    expect(
      XeroxJobStatusPolicy.canTransition(
        XeroxJobStatus.accepted,
        XeroxJobStatus.processing,
      ),
      isTrue,
    );
    expect(
      XeroxJobStatusPolicy.canTransition(
        XeroxJobStatus.accepted,
        XeroxJobStatus.rejected,
      ),
      isTrue,
    );
    expect(
      XeroxJobStatusPolicy.canTransition(
        XeroxJobStatus.processing,
        XeroxJobStatus.ready,
      ),
      isTrue,
    );
    expect(
      XeroxJobStatusPolicy.canTransition(
        XeroxJobStatus.ready,
        XeroxJobStatus.collected,
      ),
      isTrue,
    );
    expect(
      XeroxJobStatusPolicy.canTransition(
        XeroxJobStatus.pending,
        XeroxJobStatus.collected,
      ),
      isFalse,
    );
    expect(
      XeroxJobStatusPolicy.canTransition(
        XeroxJobStatus.collected,
        XeroxJobStatus.pending,
      ),
      isFalse,
    );
  });

  test('job receipt parser rejects incomplete or invalid server responses', () {
    final receipt = XeroxJobReceipt.fromRpcResponse({
      'id': 'job-1',
      'student_id': 'student-1',
      'shop_id': 'shop_xerox_centre',
      'status': 'pending',
      'document_path': 'student-1/key-hash.pdf',
      'selected_page_count': 3,
      'copies': 2,
      'total_amount': 12.0,
      'created_at': '2026-12-02T10:00:00Z',
    });
    expect(receipt.id, 'job-1');
    expect(receipt.totalAmount, 12);
    expect(receipt.selectedPageCount, 3);
    expect(receipt.status, XeroxJobStatus.pending);
    expect(
      () => XeroxJobReceipt.fromRpcResponse({'id': 'unverified'}),
      throwsFormatException,
    );
  });

  test('job event parser preserves actor, reason, and timestamps', () {
    final event = XeroxJobEvent.fromMap({
      'id': 'event-1',
      'job_id': 'job-1',
      'from_status': 'pending',
      'to_status': 'accepted',
      'actor_id': 'owner-1',
      'reason': null,
      'created_at': '2026-12-02T10:05:00Z',
    });
    expect(event.fromStatus, XeroxJobStatus.pending);
    expect(event.toStatus, XeroxJobStatus.accepted);
    expect(event.actorId, 'owner-1');
    expect(event.createdAt.isUtc, isFalse);
    expect(
      () => XeroxJobEvent.fromMap({
        'id': 'event-2',
        'job_id': 'job-1',
        'from_status': 'unknown',
        'to_status': 'accepted',
        'created_at': '2026-12-02T10:05:00Z',
      }),
      throwsFormatException,
    );
  });
}

extension on XeroxPrintConfiguration {
  XeroxPrintConfiguration copyWith({String? fileName}) =>
      XeroxPrintConfiguration(
        fileName: fileName ?? this.fileName,
        pageCount: pageCount,
        pageRangeStart: pageRangeStart,
        pageRangeEnd: pageRangeEnd,
        copies: copies,
        paperSize: paperSize,
        gsmQuality: gsmQuality,
        isColor: isColor,
        isDuplex: isDuplex,
        binding: binding,
        lamination: lamination,
      );
}
