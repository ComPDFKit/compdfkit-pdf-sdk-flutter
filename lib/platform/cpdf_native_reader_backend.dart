// Copyright © 2014-2026 PDF Technologies, Inc. All Rights Reserved.
//
// THIS SOURCE CODE AND ANY ACCOMPANYING DOCUMENTATION ARE PROTECTED BY INTERNATIONAL COPYRIGHT LAW
// AND MAY NOT BE RESOLD OR REDISTRIBUTED. USAGE IS BOUND TO THE ComPDFKit LICENSE AGREEMENT.
// UNAUTHORIZED REPRODUCTION OR DISTRIBUTION IS SUBJECT TO CIVIL AND CRIMINAL PENALTIES.
// This notice may not be removed from this file.

import 'dart:io';

import '../document/cpdf_document.dart';
import '../document/cpdf_document_session.dart';
import '../widgets/cpdf_reader_widget_controller.dart';
import 'cpdf_native_document_session.dart';
import 'cpdf_reader_platform.dart';

/// Adapter from the existing Android/iOS controller to the common contract.
///
/// Example:
/// ```dart
/// final common = CPDFReaderController(
///   CPDFNativeReaderBackend(nativeController),
/// );
/// await common.ready;
/// ```
/// Native-only extension exposed by a unified controller.
abstract interface class CPDFNativeReaderController
    implements CPDFReaderExtension {
  /// The original Native controller for advanced APIs.
  ///
  /// Example: `final native = unified.native.nativeController;`.
  CPDFReaderWidgetController get nativeController;
}

/// Accessor for Native-only APIs.
extension CPDFNativeReaderAccess on CPDFReaderController {
  /// Returns the Native extension or throws when running on Browser Web.
  ///
  /// Example: `final native = controller.native.nativeController;`.
  CPDFNativeReaderController get native =>
      requireExtension<CPDFNativeReaderController>();

  /// Returns the Native extension, or `null` on other backends.
  ///
  /// Example: `final native = controller.nativeOrNull;`.
  CPDFNativeReaderController? get nativeOrNull =>
      extension<CPDFNativeReaderController>();
}

/// Native adapter implementing the common reader contract.
///
/// Example:
/// ```dart
/// final controller = CPDFReaderController(
///   CPDFNativeReaderBackend(nativeController),
/// );
/// ```
final class CPDFNativeReaderBackend
    implements
        CPDFReaderBackend,
        CPDFNativeReaderController,
        CPDFDocumentSessionProvider {
  /// Wraps an existing native reader controller.
  ///
  /// Example: `final backend = CPDFNativeReaderBackend(nativeController);`.
  CPDFNativeReaderBackend(this._controller) : _document = _controller.document;

  final CPDFReaderWidgetController _controller;
  final CPDFDocument _document;
  bool _closed = false;
  Future<void>? _closeFuture;

  CPDFDocumentSession? _businessSession;
  int? _businessRevision;

  /// Business document session owned by this reader; closes with the reader.
  /// Reacquire after document replacement. Old sessions reject further work.
  /// **Since:** 3.3.0
  @override
  CPDFDocumentSession get documentSession {
    if (_businessSession == null ||
        (!_closed && _businessRevision != _document.businessRevision)) {
      _businessRevision = _document.businessRevision;
      _businessSession = CPDFDocumentSession(CPDFNativeDocumentSessionBackend(
          _document,
          platform: platform,
          isCurrent: () => !_closed));
    }
    return _businessSession!;
  }

  @override
  CPDFReaderWidgetController get nativeController => _controller;

  @override
  CPDFReaderPlatform get platform =>
      Platform.isIOS ? CPDFReaderPlatform.ios : CPDFReaderPlatform.android;

  @override
  CPDFReaderCapabilities get capabilities => const CPDFReaderCapabilities();

  @override
  Future<void> get ready => _controller.ready;

  @override
  Stream<CPDFReaderEvent> get events => _controller.commonEvents;

  void _ensureOpen() {
    if (_closed) {
      throw CPDFReaderException(
        code: 'closed',
        message: 'The native reader has been closed.',
        stage: 'operation',
        platform: platform,
      );
    }
  }

  @override
  Future<int> getPageCount() async {
    _ensureOpen();
    return _document.getPageCount();
  }

  @override
  Future<int> getCurrentPageIndex() {
    _ensureOpen();
    return _controller.getCurrentPageIndex();
  }

  @override
  Future<void> setCurrentPageIndex(int pageIndex) async {
    _ensureOpen();
    final count = await getPageCount();
    if (pageIndex < 0 || pageIndex >= count) {
      throw CPDFReaderException(
        code: 'page_out_of_range',
        message: 'Page index must be between 0 and ${count - 1}.',
        stage: 'navigation',
        platform: platform,
      );
    }
    await _controller.setDisplayPageIndex(pageIndex: pageIndex);
  }

  @override
  Future<void> previousPage() async {
    final page = await getCurrentPageIndex();
    if (page > 0) {
      await setCurrentPageIndex(page - 1);
    }
  }

  @override
  Future<void> nextPage() async {
    final page = await getCurrentPageIndex();
    final count = await getPageCount();
    if (page + 1 < count) {
      await setCurrentPageIndex(page + 1);
    }
  }

  @override
  Future<double> getScale() {
    _ensureOpen();
    return _controller.getScale();
  }

  @override
  Future<void> setScale(double scale) async {
    _ensureOpen();
    if (!scale.isFinite || scale <= 0) {
      throw const CPDFReaderException(
        code: 'invalid_scale',
        message: 'Scale must be finite and greater than zero.',
        stage: 'zoom',
      );
    }
    await _controller.setScale(scale);
  }

  @override
  Future<void> zoomIn() async => setScale((await getScale()) + 0.1);

  @override
  Future<void> zoomOut() async =>
      setScale((await getScale() - 0.1).clamp(0.1, double.infinity));

  @override
  Future<bool> hasChanges() {
    _ensureOpen();
    return _document.hasChange();
  }

  /// Closes the document channel before disposing the controller. The
  /// PlatformView itself remains owned by the Widget lifecycle.
  @override
  Future<void> close() {
    final existing = _closeFuture;
    if (existing != null) {
      return existing;
    }
    _closed = true;
    return _closeFuture = () async {
      try {
        await _businessSession?.whenIdle;
        await _document.close();
      } finally {
        _controller.dispose();
      }
    }();
  }
}
