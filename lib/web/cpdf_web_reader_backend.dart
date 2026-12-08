// Copyright © 2014-2026 PDF Technologies, Inc. All Rights Reserved.
//
// THIS SOURCE CODE AND ANY ACCOMPANYING DOCUMENTATION ARE PROTECTED BY INTERNATIONAL COPYRIGHT LAW
// AND MAY NOT BE RESOLD OR REDISTRIBUTED. USAGE IS BOUND TO THE ComPDFKit LICENSE AGREEMENT.
// UNAUTHORIZED REPRODUCTION OR DISTRIBUTION IS SUBJECT TO CIVIL AND CRIMINAL PENALTIES.
// This notice may not be removed from this file.

import 'cpdf_web_reader_controller.dart';
import '../document/cpdf_document_session.dart';
import '../platform/cpdf_reader_platform.dart';

/// Adapter from [CPDFWebReaderController] to the common reader contract.
///
/// Example:
/// ```dart
/// final common = CPDFReaderController(
///   CPDFWebReaderBackend(webController),
/// );
/// await common.nextPage();
/// ```
/// Web-only extension exposed by a unified controller.
abstract interface class CPDFWebReaderExtension implements CPDFReaderExtension {
  /// The original Web controller for advanced APIs.
  ///
  /// Example: `final webController = controller.web.webController;`.
  CPDFWebReaderController get webController;
}

/// Accessor for Browser Web-only APIs.
extension CPDFWebReaderAccess on CPDFReaderController {
  /// Returns the Web extension or throws on Native backends.
  ///
  /// Example: `final webController = controller.web.webController;`.
  CPDFWebReaderExtension get web => requireExtension<CPDFWebReaderExtension>();

  /// Returns the Web extension, or `null` on Native backends.
  ///
  /// Example: `final web = controller.webOrNull;`.
  CPDFWebReaderExtension? get webOrNull => extension<CPDFWebReaderExtension>();
}

/// Browser Web adapter implementing the common reader contract.
///
/// Example:
/// ```dart
/// final controller = CPDFReaderController(
///   CPDFWebReaderBackend(webController),
/// );
/// ```
final class CPDFWebReaderBackend
    implements
        CPDFReaderBackend,
        CPDFWebReaderExtension,
        CPDFDocumentSessionProvider {
  /// Wraps an initialized Web controller.
  ///
  /// Example: `final backend = CPDFWebReaderBackend(webController);`.
  CPDFWebReaderBackend(this._controller);

  final CPDFWebReaderController _controller;
  bool _closed = false;

  /// Business document session owned by this reader; closes with the reader.
  /// Reacquire after document replacement. Old sessions reject further work.
  /// **Since:** 3.3.0
  @override
  CPDFDocumentSession get documentSession {
    _ensureOpen();
    return _controller.document;
  }

  void _ensureOpen() {
    if (_closed) {
      throw CPDFReaderException(
        code: 'closed',
        message: 'The Web reader has already been closed.',
        stage: 'operation',
        platform: platform,
      );
    }
  }

  @override
  CPDFWebReaderController get webController => _controller;

  @override
  CPDFReaderPlatform get platform => CPDFReaderPlatform.browserWeb;

  @override
  CPDFReaderCapabilities get capabilities => const CPDFReaderCapabilities(
        exportPdf: true,
        search: true,
      );

  @override
  Future<void> get ready async {}

  @override
  Stream<CPDFReaderEvent> get events => _controller.commonEvents;

  @override
  Future<int> getPageCount() async {
    _ensureOpen();
    return _controller.getPageCount();
  }

  @override
  Future<int> getCurrentPageIndex() async {
    _ensureOpen();
    return _controller.getCurrentPageIndex();
  }

  @override
  Future<void> setCurrentPageIndex(int pageIndex) async {
    _ensureOpen();
    try {
      await _controller.setCurrentPageIndex(pageIndex);
    } on RangeError catch (error) {
      throw CPDFReaderException(
        code: 'page_out_of_range',
        message: error.toString(),
        stage: 'navigation',
        platform: platform,
        cause: error,
      );
    }
  }

  @override
  Future<void> previousPage() async {
    _ensureOpen();
    await _controller.previousPage();
  }

  @override
  Future<void> nextPage() async {
    _ensureOpen();
    await _controller.nextPage();
  }

  @override
  Future<double> getScale() async {
    _ensureOpen();
    return _controller.getScale();
  }

  @override
  Future<void> setScale(double scale) async {
    _ensureOpen();
    try {
      await _controller.setScale(scale);
    } on ArgumentError catch (error) {
      throw CPDFReaderException(
        code: 'invalid_scale',
        message: error.toString(),
        stage: 'zoom',
        platform: platform,
        cause: error,
      );
    }
  }

  @override
  Future<void> zoomIn() async {
    _ensureOpen();
    await _controller.zoomIn();
  }

  @override
  Future<void> zoomOut() async {
    _ensureOpen();
    await _controller.zoomOut();
  }

  @override
  Future<bool> hasChanges() async {
    _ensureOpen();
    return _controller.hasChange();
  }

  @override
  Future<void> close() {
    if (_closed) {
      return Future<void>.value();
    }
    _closed = true;
    return _controller.close();
  }
}
