import 'dart:convert';

import 'package:crypto/crypto.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'xerox_pdf_document.dart';
import '../../shared/repositories/server_page_loader.dart';

class XeroxPrintConfiguration {
  final String fileName;
  final int pageCount;
  final int? pageRangeStart;
  final int? pageRangeEnd;
  final int copies;
  final String paperSize;
  final String gsmQuality;
  final bool isColor;
  final bool isDuplex;
  final String binding;
  final String lamination;

  const XeroxPrintConfiguration({
    required this.fileName,
    required this.pageCount,
    required this.copies,
    required this.paperSize,
    required this.gsmQuality,
    required this.isColor,
    required this.isDuplex,
    required this.binding,
    required this.lamination,
    this.pageRangeStart,
    this.pageRangeEnd,
  });

  int get selectedPageCount {
    if (pageRangeStart == null && pageRangeEnd == null) return pageCount;
    if (pageRangeStart == null ||
        pageRangeEnd == null ||
        pageRangeStart! < 1 ||
        pageRangeEnd! < pageRangeStart! ||
        pageRangeEnd! > pageCount) {
      return 0;
    }
    return pageRangeEnd! - pageRangeStart! + 1;
  }

  String? get validationError {
    if (fileName.trim().isEmpty || pageCount < 1 || pageCount > 1000) {
      return 'A validated PDF is required.';
    }
    if (copies < 1 || copies > 50) return 'Copies must be between 1 and 50.';
    if (selectedPageCount < 1) return 'The selected page range is invalid.';
    if (!const {'A4', 'A3', 'Legal'}.contains(paperSize)) {
      return 'Unsupported paper size.';
    }
    if (!const {
      '75 GSM (Standard)',
      '80 GSM (Executive)',
      '100 GSM (Thesis Bond)',
    }.contains(gsmQuality)) {
      return 'Unsupported paper quality.';
    }
    if (!const {
      'None',
      'Corner Stapled',
      'Spiral Comb Binding',
      'Hardbound Golden Embossed',
    }.contains(binding)) {
      return 'Unsupported binding option.';
    }
    if (!const {
      'None',
      'Transparent Cover',
      'Thermal Lamination',
    }.contains(lamination)) {
      return 'Unsupported lamination option.';
    }
    return null;
  }

  Map<String, Object?> toRpcParameters({
    required String studentId,
    required String documentPath,
    required String idempotencyKey,
  }) {
    final error = validationError;
    if (error != null) throw ArgumentError.value(this, 'configuration', error);
    return {
      'p_student_id': studentId,
      'p_document_path': documentPath,
      'p_file_name': fileName,
      'p_page_count': pageCount,
      'p_page_range_start': pageRangeStart,
      'p_page_range_end': pageRangeEnd,
      'p_copies': copies,
      'p_paper_size': paperSize,
      'p_gsm_quality': gsmQuality,
      'p_is_color': isColor,
      'p_is_duplex': isDuplex,
      'p_binding': binding,
      'p_lamination': lamination,
      'p_idempotency_key': idempotencyKey,
    };
  }

  String fingerprint() => sha256
      .convert(
        utf8.encode(
          jsonEncode({
            'file_name': fileName,
            'page_count': pageCount,
            'page_range_start': pageRangeStart,
            'page_range_end': pageRangeEnd,
            'copies': copies,
            'paper_size': paperSize,
            'gsm_quality': gsmQuality,
            'is_color': isColor,
            'is_duplex': isDuplex,
            'binding': binding,
            'lamination': lamination,
          }),
        ),
      )
      .toString();
}

class XeroxJobRequest {
  final String studentId;
  final String idempotencyKey;
  final XeroxPdfDocument document;
  final XeroxPrintConfiguration configuration;

  const XeroxJobRequest({
    required this.studentId,
    required this.idempotencyKey,
    required this.document,
    required this.configuration,
  });

  String? get validationError {
    if (studentId.isEmpty || idempotencyKey.trim().isEmpty) {
      return 'Sign in and retry the Xerox request.';
    }
    if (configuration.validationError != null) {
      return configuration.validationError;
    }
    if (configuration.fileName != document.fileName ||
        configuration.pageCount != document.pageCount) {
      return 'The print configuration does not match the selected PDF.';
    }
    try {
      XeroxPdfMetadataValidator.validate(
        fileName: document.fileName,
        mimeType: document.mimeType,
        bytes: document.bytes,
        pageCount: document.pageCount,
      );
    } on FormatException catch (error) {
      return error.message;
    }
    return null;
  }
}

enum XeroxJobStatus {
  pending,
  accepted,
  processing,
  ready,
  rejected,
  collected,
  cancelled,
}

class XeroxJobStatusPolicy {
  const XeroxJobStatusPolicy._();

  static bool canTransition(XeroxJobStatus current, XeroxJobStatus next) =>
      switch ((current, next)) {
        (XeroxJobStatus.pending, XeroxJobStatus.accepted) => true,
        (XeroxJobStatus.pending, XeroxJobStatus.rejected) => true,
        (XeroxJobStatus.pending, XeroxJobStatus.cancelled) => true,
        (XeroxJobStatus.accepted, XeroxJobStatus.processing) => true,
        (XeroxJobStatus.accepted, XeroxJobStatus.rejected) => true,
        (XeroxJobStatus.processing, XeroxJobStatus.ready) => true,
        (XeroxJobStatus.processing, XeroxJobStatus.rejected) => true,
        (XeroxJobStatus.ready, XeroxJobStatus.collected) => true,
        _ => false,
      };
}

class XeroxJobReceipt {
  final String id;
  final String studentId;
  final String shopId;
  final XeroxJobStatus status;
  final String documentPath;
  final int selectedPageCount;
  final int copies;
  final double totalAmount;
  final DateTime createdAt;
  final DateTime? updatedAt;
  final String? fileName;
  final int? pageCount;
  final int? pageRangeStart;
  final int? pageRangeEnd;
  final String? paperSize;
  final String? colorMode;

  const XeroxJobReceipt({
    required this.id,
    required this.studentId,
    required this.shopId,
    required this.status,
    required this.documentPath,
    required this.selectedPageCount,
    required this.copies,
    required this.totalAmount,
    required this.createdAt,
    this.updatedAt,
    this.fileName,
    this.pageCount,
    this.pageRangeStart,
    this.pageRangeEnd,
    this.paperSize,
    this.colorMode,
  });

  factory XeroxJobReceipt.fromRpcResponse(Object? response) {
    if (response is! Map) {
      throw const FormatException('Invalid Xerox job receipt.');
    }
    final map = Map<String, dynamic>.from(response);
    final id = map['id'];
    final studentId = map['student_id'];
    final shopId = map['shop_id'];
    final statusName = map['status'];
    final status = statusName is String
        ? XeroxJobStatus.values
              .where((value) => value.name == statusName)
              .firstOrNull
        : null;
    final path = map['document_path'];
    final pages = map['selected_page_count'];
    final copies = map['copies'];
    final amount = map['total_amount'];
    final createdAt = DateTime.tryParse(map['created_at'] as String? ?? '');
    if (id is! String ||
        studentId is! String ||
        shopId is! String ||
        status == null ||
        path is! String ||
        pages is! int ||
        copies is! int ||
        amount is! num ||
        !amount.isFinite ||
        createdAt == null) {
      throw const FormatException(
        'Xerox job response is missing required fields.',
      );
    }
    return XeroxJobReceipt(
      id: id,
      studentId: studentId,
      shopId: shopId,
      status: status,
      documentPath: path,
      selectedPageCount: pages,
      copies: copies,
      totalAmount: amount.toDouble(),
      createdAt: createdAt.toLocal(),
      updatedAt: DateTime.tryParse(map['updated_at'] as String? ?? '')
          ?.toLocal(),
      fileName: map['file_name'] as String?,
      pageCount: map['page_count'] as int?,
      pageRangeStart: map['page_range_start'] as int?,
      pageRangeEnd: map['page_range_end'] as int?,
      paperSize: map['paper_size'] as String?,
      colorMode: map['is_color'] == null
          ? null
          : (map['is_color'] == true ? 'Color' : 'Black & white'),
    );
  }
}

class XeroxJobEvent {
  final String id;
  final String jobId;
  final XeroxJobStatus? fromStatus;
  final XeroxJobStatus toStatus;
  final String? actorId;
  final String? reason;
  final DateTime createdAt;

  const XeroxJobEvent({
    required this.id,
    required this.jobId,
    required this.fromStatus,
    required this.toStatus,
    required this.actorId,
    required this.reason,
    required this.createdAt,
  });

  factory XeroxJobEvent.fromMap(Map<String, dynamic> map) {
    final id = map['id'];
    final jobId = map['job_id'];
    final to = XeroxJobStatus.values
        .where((value) => value.name == map['to_status'])
        .firstOrNull;
    final fromName = map['from_status'];
    final from = fromName == null
        ? null
        : XeroxJobStatus.values
              .where((value) => value.name == fromName)
              .firstOrNull;
    final created = DateTime.tryParse(map['created_at'] as String? ?? '');
    if (id is! String ||
        jobId is! String ||
        to == null ||
        created == null ||
        (fromName != null && from == null)) {
      throw const FormatException('Xerox status history record is invalid.');
    }
    return XeroxJobEvent(
      id: id,
      jobId: jobId,
      fromStatus: from,
      toStatus: to,
      actorId: map['actor_id'] as String?,
      reason: map['reason'] as String?,
      createdAt: created.toLocal(),
    );
  }
}

abstract interface class XeroxJobRepository {
  Future<XeroxJobReceipt> submit(XeroxJobRequest request);
  Future<List<XeroxJobReceipt>> listForStudent(String studentId);
  Future<List<XeroxJobReceipt>> listForShop(String shopId);
  Future<List<XeroxJobEvent>> listEvents(String jobId);
  Future<String?> createPrivateDocumentUrl(String jobId);
  Future<XeroxJobReceipt> cancelPendingJob(String jobId);
  Future<XeroxJobReceipt> advanceStatus({
    required String jobId,
    required XeroxJobStatus nextStatus,
    String? reason,
  });
}

class SupabaseXeroxJobRepository implements XeroxJobRepository {
  SupabaseXeroxJobRepository(
    this._client, {
    this.bucketName = 'xerox-documents',
  });

  final SupabaseClient _client;
  final String bucketName;

  @override
  Future<List<XeroxJobReceipt>> listForStudent(String studentId) async {
    final user = _client.auth.currentUser;
    if (user == null || user.id != studentId) {
      throw const AuthException('Sign in to view your Xerox jobs.');
    }
    return fetchAllServerPages<XeroxJobReceipt>(
      idOf: (job) => job.id,
      loadPage: (offset, pageSize) async {
        final rows = await _client
            .from('xerox_jobs')
            .select()
            .eq('student_id', user.id)
            .order('created_at', ascending: false)
            .order('id', ascending: false)
            .range(offset, offset + pageSize - 1);
        final jobs = rows
            .map((row) => XeroxJobReceipt.fromRpcResponse(row))
            .toList(growable: false);
        if (jobs.any((job) => job.studentId != user.id)) {
          throw const AuthException(
            'The service returned another student’s Xerox job.',
          );
        }
        return jobs;
      },
    );
  }

  @override
  @override
  Future<List<XeroxJobReceipt>> listForShop(String shopId) async {
    final user = _client.auth.currentUser;
    if (user == null) {
      throw const AuthException('Sign in to view the Xerox queue.');
    }
    final profile = await _client
        .from('profiles')
        .select('role, assigned_shop_id')
        .eq('id', user.id)
        .maybeSingle();
    final role = profile?['role'];
    if (profile == null ||
        !(role == 'admin' ||
            ((role == 'shop_owner' || role == 'shop_employee') &&
                profile['assigned_shop_id'] == shopId))) {
      throw const AuthException(
        'This account is not assigned to this Xerox shop.',
      );
    }
    return fetchAllServerPages<XeroxJobReceipt>(
      idOf: (job) => job.id,
      loadPage: (offset, pageSize) async {
        final rows = await _client
            .from('xerox_jobs')
            .select()
            .eq('shop_id', shopId)
            .order('created_at', ascending: true)
            .order('id', ascending: true)
            .range(offset, offset + pageSize - 1);
        final jobs = rows
            .map((row) => XeroxJobReceipt.fromRpcResponse(row))
            .toList(growable: false);
        if (jobs.any((job) => job.shopId != shopId)) {
          throw const AuthException(
            'The service returned a Xerox job for another shop.',
          );
        }
        return jobs;
      },
    );
  }

  @override
  Future<List<XeroxJobEvent>> listEvents(String jobId) async {
    final rows = await _client
        .from('xerox_job_events')
        .select()
        .eq('job_id', jobId)
        .order('created_at', ascending: true);
    return rows.map((row) => XeroxJobEvent.fromMap(row)).toList();
  }

  @override
  Future<String?> createPrivateDocumentUrl(String jobId) async {
    if (jobId.trim().isEmpty) {
      throw const FormatException('A Xerox job is required.');
    }
    final user = _client.auth.currentUser;
    if (user == null) {
      throw const AuthException('Sign in to open this private document.');
    }
    final profile = await _client
        .from('profiles')
        .select('role, assigned_shop_id')
        .eq('id', user.id)
        .maybeSingle();
    final role = profile?['role'];
    final isAdmin = role == 'admin';
    if (profile == null ||
        !(isAdmin || role == 'shop_owner' || role == 'shop_employee')) {
      throw const AuthException(
        'Only authorized Xerox staff can access shop documents.',
      );
    }
    final job = await _client
        .from('xerox_jobs')
        .select('student_id, shop_id, document_path')
        .eq('id', jobId)
        .maybeSingle();
    if (job == null) return null;
    final assignedShopId = profile['assigned_shop_id'];
    if (!isAdmin &&
        (assignedShopId is! String || job['shop_id'] != assignedShopId)) {
      throw const AuthException('This Xerox job belongs to another shop.');
    }
    final path = job['document_path'];
    final studentId = job['student_id'];
    if (studentId is! String ||
        path is! String ||
        path.isEmpty ||
        !path.startsWith('$studentId/')) {
      throw const FormatException(
        'The Xerox document path does not match its student owner.',
      );
    }
    return _client.storage.from(bucketName).createSignedUrl(path, 60);
  }

  @override
  Future<XeroxJobReceipt> cancelPendingJob(String jobId) async {
    final response = await _client.rpc(
      'cancel_xerox_job',
      params: {'p_job_id': jobId},
    );
    final receipt = XeroxJobReceipt.fromRpcResponse(response);
    if (receipt.id != jobId || receipt.status != XeroxJobStatus.cancelled) {
      throw const FormatException(
        'The server did not confirm Xerox job cancellation.',
      );
    }
    return receipt;
  }

  @override
  Future<XeroxJobReceipt> advanceStatus({
    required String jobId,
    required XeroxJobStatus nextStatus,
    String? reason,
  }) async {
    if (nextStatus == XeroxJobStatus.rejected &&
        (reason == null || reason.trim().isEmpty)) {
      throw ArgumentError.value(
        reason,
        'reason',
        'A rejection reason is required.',
      );
    }
    final currentRows = await _client
        .from('xerox_jobs')
        .select('status')
        .eq('id', jobId)
        .limit(1);
    if (currentRows.isEmpty) throw StateError('Xerox job no longer exists.');
    final currentName = currentRows.first['status'];
    final currentStatus = XeroxJobStatus.values
        .where((status) => status.name == currentName)
        .firstOrNull;
    if (currentStatus == null ||
        !XeroxJobStatusPolicy.canTransition(currentStatus, nextStatus)) {
      throw StateError('This Xerox job status transition is not allowed.');
    }
    final response = await _client.rpc(
      'advance_xerox_job',
      params: {
        'p_job_id': jobId,
        'p_next_status': nextStatus.name,
        'p_reason': reason,
      },
    );
    final receipt = XeroxJobReceipt.fromRpcResponse(response);
    if (receipt.id != jobId || receipt.status != nextStatus) {
      throw const FormatException(
        'The server did not confirm the requested Xerox status.',
      );
    }
    return receipt;
  }

  @override
  Future<XeroxJobReceipt> submit(XeroxJobRequest request) async {
    final error = request.validationError;
    if (error != null) throw ArgumentError.value(request, 'request', error);
    final user = _client.auth.currentUser;
    if (user == null || user.id != request.studentId) {
      throw const AuthException('Sign in as the student submitting this job.');
    }

    final documentHash = sha256.convert(request.document.bytes).toString();
    final objectPath = '${user.id}/${request.idempotencyKey}-$documentHash.pdf';
    await _client.storage
        .from(bucketName)
        .uploadBinary(
          objectPath,
          request.document.bytes,
          fileOptions: const FileOptions(
            contentType: 'application/pdf',
            // The content hash is part of the object path, so retrying the
            // same idempotent request can safely upload identical bytes again.
            upsert: true,
          ),
        );

    final response = await _client.rpc(
      'create_xerox_job',
      params: request.configuration.toRpcParameters(
        studentId: user.id,
        documentPath: objectPath,
        idempotencyKey: request.idempotencyKey,
      ),
    );
    final receipt = XeroxJobReceipt.fromRpcResponse(response);
    if (receipt.studentId != user.id || receipt.documentPath != objectPath) {
      throw const FormatException(
        'The server returned a mismatched Xerox job.',
      );
    }
    return receipt;
  }
}

final xeroxJobRepositoryProvider = Provider<XeroxJobRepository?>((ref) {
  try {
    return SupabaseXeroxJobRepository(Supabase.instance.client);
  } catch (_) {
    return null;
  }
});
