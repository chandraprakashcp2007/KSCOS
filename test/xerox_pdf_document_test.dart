import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:kscos_canteen/features/xerox/xerox_pdf_document.dart';

void main() {
  group('XeroxPdfMetadataValidator', () {
    const pdfHeader = '%PDF-1.7';
    Uint8List bytesFor(String value) => Uint8List.fromList(value.codeUnits);

    test('accepts PDF metadata with a valid signature and page count', () {
      expect(
        () => XeroxPdfMetadataValidator.validate(
          fileName: 'assignment.PDF',
          mimeType: 'application/pdf',
          bytes: bytesFor(pdfHeader),
          pageCount: 3,
        ),
        returnsNormally,
      );
    });

    test('rejects non-PDF extensions and MIME types', () {
      expect(
        () => XeroxPdfMetadataValidator.validate(
          fileName: 'assignment.docx',
          mimeType: 'application/pdf',
          bytes: bytesFor(pdfHeader),
          pageCount: 1,
        ),
        throwsFormatException,
      );
      expect(
        () => XeroxPdfMetadataValidator.validate(
          fileName: 'assignment.pdf',
          mimeType: 'image/png',
          bytes: bytesFor(pdfHeader),
          pageCount: 1,
        ),
        throwsFormatException,
      );
    });

    test('rejects invalid signature and page counts', () {
      expect(
        () => XeroxPdfMetadataValidator.validate(
          fileName: 'renamed.pdf',
          mimeType: null,
          bytes: bytesFor('not a PDF'),
          pageCount: 1,
        ),
        throwsFormatException,
      );
      expect(
        () => XeroxPdfMetadataValidator.validate(
          fileName: 'empty.pdf',
          mimeType: 'application/pdf',
          bytes: bytesFor(pdfHeader),
          pageCount: 0,
        ),
        throwsFormatException,
      );
      expect(
        () => XeroxPdfMetadataValidator.validate(
          fileName: 'large.pdf',
          mimeType: 'application/pdf',
          bytes: bytesFor(pdfHeader),
          pageCount: 1001,
        ),
        throwsFormatException,
      );
    });

    test('rejects documents over the configured size limit', () {
      expect(
        () => XeroxPdfMetadataValidator.validate(
          fileName: 'large.pdf',
          mimeType: 'application/pdf',
          bytes: Uint8List(XeroxPdfMetadataValidator.maxFileSizeBytes + 1),
          pageCount: 1,
        ),
        throwsFormatException,
      );
    });
  });
}
