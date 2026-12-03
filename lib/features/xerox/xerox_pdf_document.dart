import 'dart:convert';
import 'dart:typed_data';

import 'package:file_selector/file_selector.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pdfx/pdfx.dart';

class XeroxPdfDocument {
  final String fileName;
  final String mimeType;
  final Uint8List bytes;
  final int pageCount;

  const XeroxPdfDocument({
    required this.fileName,
    required this.mimeType,
    required this.bytes,
    required this.pageCount,
  });

  int get sizeBytes => bytes.length;
  double get sizeMegabytes => sizeBytes / (1024 * 1024);
}

class XeroxPdfMetadataValidator {
  const XeroxPdfMetadataValidator._();

  static const int maxFileSizeBytes = 50 * 1024 * 1024;
  static const int maxPageCount = 1000;

  static void validate({
    required String fileName,
    required String? mimeType,
    required Uint8List bytes,
    required int pageCount,
  }) {
    final extension = fileName.split('.').last.toLowerCase();
    if (extension != 'pdf') {
      throw const FormatException('Select a PDF document.');
    }
    final normalizedMime = mimeType?.trim().toLowerCase();
    if (normalizedMime != null &&
        normalizedMime.isNotEmpty &&
        normalizedMime != 'application/pdf' &&
        normalizedMime != 'application/x-pdf') {
      throw const FormatException(
        'The selected file is not identified as a PDF.',
      );
    }
    if (bytes.isEmpty || bytes.length > maxFileSizeBytes) {
      throw const FormatException('PDF files must be smaller than 50 MB.');
    }
    if (bytes.length < 5 ||
        ascii.decode(bytes.sublist(0, 5), allowInvalid: true) != '%PDF-') {
      throw const FormatException(
        'The selected file does not contain a valid PDF header.',
      );
    }
    if (pageCount < 1 || pageCount > maxPageCount) {
      throw const FormatException(
        'PDF documents must contain between 1 and 1000 pages.',
      );
    }
  }
}

abstract interface class XeroxPdfPageCounter {
  Future<int> countPages(Uint8List bytes);
}

class PdfxPageCounter implements XeroxPdfPageCounter {
  const PdfxPageCounter();

  @override
  Future<int> countPages(Uint8List bytes) async {
    final document = await PdfDocument.openData(bytes);
    try {
      return document.pagesCount;
    } finally {
      await document.close();
    }
  }
}

typedef XeroxPdfFileChooser = Future<XFile?> Function();

class XeroxPdfDocumentPicker {
  XeroxPdfDocumentPicker({
    XeroxPdfFileChooser? chooseFile,
    XeroxPdfPageCounter? pageCounter,
  }) : _chooseFile = chooseFile ?? _choosePdfFile,
       _pageCounter = pageCounter ?? const PdfxPageCounter();

  final XeroxPdfFileChooser _chooseFile;
  final XeroxPdfPageCounter _pageCounter;

  static Future<XFile?> _choosePdfFile() => openFile(
    acceptedTypeGroups: const [
      XTypeGroup(
        label: 'PDF documents',
        extensions: ['pdf'],
        mimeTypes: ['application/pdf'],
      ),
    ],
  );

  Future<XeroxPdfDocument?> pick() async {
    final file = await _chooseFile();
    if (file == null) return null;

    final size = await file.length();
    if (size <= 0 || size > XeroxPdfMetadataValidator.maxFileSizeBytes) {
      throw const FormatException(
        'PDF files must be between 1 byte and 50 MB.',
      );
    }

    final bytes = await file.readAsBytes();
    final pageCount = await _pageCounter.countPages(bytes);
    final mimeType = file.mimeType ?? '';
    XeroxPdfMetadataValidator.validate(
      fileName: file.name,
      mimeType: mimeType,
      bytes: bytes,
      pageCount: pageCount,
    );
    return XeroxPdfDocument(
      fileName: file.name,
      mimeType: 'application/pdf',
      bytes: bytes,
      pageCount: pageCount,
    );
  }
}

final xeroxPdfDocumentPickerProvider = Provider<XeroxPdfDocumentPicker>(
  (ref) => XeroxPdfDocumentPicker(),
);
