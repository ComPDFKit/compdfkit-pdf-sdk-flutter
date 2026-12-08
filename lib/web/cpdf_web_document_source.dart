// Copyright © 2014-2026 PDF Technologies, Inc. All Rights Reserved.
//
// THIS SOURCE CODE AND ANY ACCOMPANYING DOCUMENTATION ARE PROTECTED BY INTERNATIONAL COPYRIGHT LAW
// AND MAY NOT BE RESOLD OR REDISTRIBUTED. USAGE IS BOUND TO THE ComPDFKit LICENSE AGREEMENT.
// UNAUTHORIZED REPRODUCTION OR DISTRIBUTION IS SUBJECT TO CIVIL AND CRIMINAL PENALTIES.
// This notice may not be removed from this file.

import 'dart:typed_data';

/// The kind of source used to open a PDF in WebViewer.
enum CPDFWebDocumentSourceType {
  /// A URL served by the same origin as the host page.
  url,

  /// In-memory PDF bytes handed to WebViewer through a Blob URL.
  bytes,
}

/// A browser-compatible PDF document source.
///
/// Example:
/// ```dart
/// final source = CPDFWebDocumentSource.url(
///   'https://example.com/document.pdf',
/// );
/// ```
class CPDFWebDocumentSource {
  /// Source kind.
  final CPDFWebDocumentSourceType type;

  /// URL used by [CPDFWebDocumentSource.url].
  final String? url;

  /// PDF bytes used by [CPDFWebDocumentSource.bytes].
  final Uint8List? data;

  /// File name shown by WebViewer for byte sources.
  final String fileName;

  const CPDFWebDocumentSource._({
    required this.type,
    this.url,
    this.data,
    required this.fileName,
  });

  /// Opens a PDF from an HTTP(S), application asset, or object URL.
  ///
  /// Example: `CPDFWebDocumentSource.url('/documents/sample.pdf')`.
  const CPDFWebDocumentSource.url(String url)
      : this._(type: CPDFWebDocumentSourceType.url, url: url, fileName: '');

  /// Opens a PDF from memory.
  ///
  /// Example: `CPDFWebDocumentSource.bytes(pdfBytes, fileName: 'sample.pdf')`.
  CPDFWebDocumentSource.bytes(
    Uint8List bytes, {
    String fileName = 'document.pdf',
  }) : this._(
          type: CPDFWebDocumentSourceType.bytes,
          data: Uint8List.fromList(bytes),
          fileName: fileName,
        );

  /// Validates the source before it crosses the JavaScript boundary.
  ///
  /// Example: `source.validate();`
  void validate() {
    switch (type) {
      case CPDFWebDocumentSourceType.url:
        if (url == null || url!.trim().isEmpty) {
          throw ArgumentError.value(url, 'url', 'Document URL cannot be empty');
        }
        break;
      case CPDFWebDocumentSourceType.bytes:
        if (data == null || data!.isEmpty) {
          throw ArgumentError.value(
            data,
            'bytes',
            'Document bytes cannot be empty',
          );
        }
        if (fileName.trim().isEmpty) {
          throw ArgumentError.value(
            fileName,
            'fileName',
            'File name cannot be empty',
          );
        }
        break;
    }
  }
}
