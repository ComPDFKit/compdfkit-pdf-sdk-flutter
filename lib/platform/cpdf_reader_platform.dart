// Copyright © 2014-2026 PDF Technologies, Inc. All Rights Reserved.
//
// THIS SOURCE CODE AND ANY ACCOMPANYING DOCUMENTATION ARE PROTECTED BY INTERNATIONAL COPYRIGHT LAW
// AND MAY NOT BE RESOLD OR REDISTRIBUTED. USAGE IS BOUND TO THE ComPDFKit LICENSE AGREEMENT.
// UNAUTHORIZED REPRODUCTION OR DISTRIBUTION IS SUBJECT TO CIVIL AND CRIMINAL PENALTIES.
// This notice may not be removed from this file.

import 'dart:async';

/// The runtime backend used by a unified reader.
/// Identifies the runtime used by a reader.
///
/// Example: `if (controller.platform == CPDFReaderPlatform.browserWeb) {}`.
enum CPDFReaderPlatform { android, ios, browserWeb, inAppWebView, fake }

/// Receives a platform-independent reader controller after initialization.
///
/// Example: `onCreated: (controller) => controller.nextPage()`.
/// Receives a ready unified controller from a reader widget.
///
/// Example: `onCreated: (controller) => controller.nextPage()`.
typedef CPDFUnifiedReaderCreatedCallback = void Function(
    CPDFReaderController controller);

/// Marker implemented by platform-specific controller extensions.
///
/// Example: `final extension = controller.extension<MyReaderExtension>();`.
abstract interface class CPDFReaderExtension {}

/// A document source that can be represented by every supported backend.
sealed class CPDFReaderDocumentSource {
  /// Creates an immutable document source.
  ///
  /// Example: `const CPDFReaderDocumentSource.url('/sample.pdf');`.
  const CPDFReaderDocumentSource();

  /// Creates a source backed by a URL or an application-served path.
  ///
  /// Example:
  /// ```dart
  /// const source = CPDFReaderDocumentSource.url('/documents/sample.pdf');
  /// ```
  const factory CPDFReaderDocumentSource.url(String value) =
      CPDFUrlDocumentSource;

  /// Creates a source backed by PDF bytes.
  /// Keep the same source instance across reader rebuilds. Treat its byte list
  /// as unchanged; create a new source to replace the document, even when
  /// reusing the same list. Web readers take a defensive snapshot on first use.
  ///
  /// Example:
  /// ```dart
  /// final source = CPDFReaderDocumentSource.bytes(pdfBytes);
  /// ```
  const factory CPDFReaderDocumentSource.bytes(List<int> value) =
      CPDFBytesDocumentSource;

  /// Creates a source backed by a native file path.
  ///
  /// This source is supported by Native backends only.
  /// Example: `CPDFReaderDocumentSource.file('/tmp/sample.pdf')`.
  const factory CPDFReaderDocumentSource.file(String value) =
      CPDFFileDocumentSource;
}

/// A URL document source.
final class CPDFUrlDocumentSource extends CPDFReaderDocumentSource {
  /// The URL or same-origin path.
  ///
  /// Example: `final path = source.value;`.
  final String value;

  /// Creates a URL source.
  ///
  /// Example: `const CPDFUrlDocumentSource('/sample.pdf');`.
  const CPDFUrlDocumentSource(this.value);
}

/// A byte-backed document source.
final class CPDFBytesDocumentSource extends CPDFReaderDocumentSource {
  /// The PDF bytes.
  /// Treat this list as unchanged while reusing the source in a reader.
  ///
  /// Example: `final bytes = source.value;`.
  final List<int> value;

  /// Creates a byte source.
  ///
  /// Example: `CPDFBytesDocumentSource(pdfBytes);`.
  const CPDFBytesDocumentSource(this.value);
}

/// A native file path document source.
final class CPDFFileDocumentSource extends CPDFReaderDocumentSource {
  /// The absolute or application-resolved file path.
  ///
  /// Example: `final path = source.value;`.
  final String value;

  /// Creates a native file source.
  ///
  /// Example: `const CPDFFileDocumentSource('/tmp/sample.pdf');`.
  const CPDFFileDocumentSource(this.value);
}

/// Runtime capabilities advertised by a reader backend.
final class CPDFReaderCapabilities {
  /// Creates a capability set.
  ///
  /// Example: `const capabilities = CPDFReaderCapabilities(search: true);`.
  const CPDFReaderCapabilities({
    this.pageNavigation = true,
    this.zoom = true,
    this.documentChange = true,
    this.exportPdf = false,
    this.search = false,
    this.close = true,
  });

  /// Whether page navigation is supported.
  ///
  /// Example: `if (capabilities.pageNavigation) { /* show controls */ }`.
  final bool pageNavigation;

  /// Whether zoom operations are supported.
  ///
  /// Example: `if (capabilities.zoom) { await controller.zoomIn(); }`.
  final bool zoom;

  /// Whether replacing the current document is supported.
  ///
  /// Example: `if (capabilities.documentChange) { /* allow replace */ }`.
  final bool documentChange;

  /// Whether PDF export is supported.
  ///
  /// Example: `if (capabilities.exportPdf) { /* show export */ }`.
  final bool exportPdf;

  /// Whether programmatic search is supported.
  ///
  /// Example: `if (capabilities.search) { /* show search */ }`.
  final bool search;

  /// Whether closing the reader is supported.
  ///
  /// Example: `if (capabilities.close) { await controller.close(); }`.
  final bool close;

  /// Returns whether a named capability is enabled.
  ///
  /// Example: `if (controller.capabilities.supports('search')) { ... }`.
  bool supports(String name) {
    switch (name) {
      case 'pageNavigation':
        return pageNavigation;
      case 'zoom':
        return zoom;
      case 'documentChange':
        return documentChange;
      case 'exportPdf':
        return exportPdf;
      case 'search':
        return search;
      case 'close':
        return close;
      default:
        return false;
    }
  }
}

/// A structured error raised by the common reader contract.
final class CPDFReaderException implements Exception {
  /// Creates a reader error.
  ///
  /// Example: `throw const CPDFReaderException(code: 'unsupported', message: 'Not available');`.
  const CPDFReaderException({
    required this.code,
    required this.message,
    this.platform,
    this.stage,
    this.retryable = false,
    this.cause,
  });

  /// Machine-readable error code.
  ///
  /// Example: `debugPrint(error.code);`.
  final String code;

  /// Human-readable diagnostic message.
  ///
  /// Example: `showError(error.message);`.
  final String message;

  /// Backend that raised the error.
  ///
  /// Example: `debugPrint(error.platform?.name);`.
  final CPDFReaderPlatform? platform;

  /// Lifecycle stage at which the error occurred.
  ///
  /// Example: `debugPrint(error.stage);`.
  final String? stage;

  /// Whether retrying may succeed without changing input.
  ///
  /// Example: `if (error.retryable) retry();`.
  final bool retryable;

  /// Original backend error, when available.
  ///
  /// Example: `debugPrint(error.cause?.toString());`.
  final Object? cause;

  @override
  String toString() => 'CPDFReaderException($code): $message';
}

/// Events emitted by a unified reader.
sealed class CPDFReaderEvent {
  /// Creates an immutable reader event.
  ///
  /// Example: `const CPDFReaderReadyEvent();`.
  const CPDFReaderEvent();
}

/// Indicates that the reader is ready for commands.
final class CPDFReaderReadyEvent extends CPDFReaderEvent {
  /// Creates a ready event.
  ///
  /// Example: `const CPDFReaderReadyEvent();`.
  const CPDFReaderReadyEvent();
}

/// Indicates that the visible page changed.
final class CPDFReaderPageChangedEvent extends CPDFReaderEvent {
  /// Creates a page event.
  ///
  /// Example: `const CPDFReaderPageChangedEvent(0);`.
  const CPDFReaderPageChangedEvent(this.pageIndex);

  /// The zero-based page index.
  ///
  /// Example: `debugPrint('${event.pageIndex}');`.
  final int pageIndex;
}

/// Indicates that the zoom scale changed.
final class CPDFReaderScaleChangedEvent extends CPDFReaderEvent {
  /// Creates a scale event.
  ///
  /// Example: `const CPDFReaderScaleChangedEvent(1.25);`.
  const CPDFReaderScaleChangedEvent(this.scale);

  /// The scale multiplier, where `1.0` is 100%.
  ///
  /// Example: `debugPrint('${event.scale}');`.
  final double scale;
}

/// Indicates that the document was replaced.
final class CPDFReaderDocumentChangedEvent extends CPDFReaderEvent {
  /// Creates a document event.
  ///
  /// Example: `const CPDFReaderDocumentChangedEvent();`.
  const CPDFReaderDocumentChangedEvent();
}

/// Indicates that the reader was closed.
final class CPDFReaderClosedEvent extends CPDFReaderEvent {
  /// Creates a closed event.
  ///
  /// Example: `const CPDFReaderClosedEvent();`.
  const CPDFReaderClosedEvent();
}

/// A backend event source used by [CPDFReaderController].
abstract interface class CPDFReaderBackend implements CPDFReaderExtension {
  /// The backend platform.
  ///
  /// Example: `final platform = backend.platform;`.
  CPDFReaderPlatform get platform;

  /// Runtime capabilities.
  ///
  /// Example: `if (backend.capabilities.zoom) { await backend.zoomIn(); }`.
  CPDFReaderCapabilities get capabilities;

  /// Completes once initialisation succeeds.
  ///
  /// Example: `await backend.ready;`.
  Future<void> get ready;

  /// Emits backend events until [close] completes.
  ///
  /// Example: `backend.events.listen((event) => debugPrint('$event'));`.
  Stream<CPDFReaderEvent> get events;

  /// Returns the current page count.
  ///
  /// Example: `final count = await backend.getPageCount();`.
  Future<int> getPageCount();

  /// Returns the current zero-based page index.
  ///
  /// Example: `final page = await backend.getCurrentPageIndex();`.
  Future<int> getCurrentPageIndex();

  /// Navigates to a zero-based page index.
  ///
  /// Example: `await backend.setCurrentPageIndex(0);`.
  Future<void> setCurrentPageIndex(int pageIndex);

  /// Navigates to the previous page.
  ///
  /// Example: `await backend.previousPage();`.
  Future<void> previousPage();

  /// Navigates to the next page.
  ///
  /// Example: `await backend.nextPage();`.
  Future<void> nextPage();

  /// Returns the current zoom multiplier.
  ///
  /// Example: `final scale = await backend.getScale();`.
  Future<double> getScale();

  /// Sets the zoom multiplier.
  ///
  /// Example: `await backend.setScale(1.25);`.
  Future<void> setScale(double scale);

  /// Zooms in by one backend-defined increment.
  ///
  /// Example: `await backend.zoomIn();`.
  Future<void> zoomIn();

  /// Zooms out by one backend-defined increment.
  ///
  /// Example: `await backend.zoomOut();`.
  Future<void> zoomOut();

  /// Returns whether the document has unsaved changes.
  ///
  /// Example: `final dirty = await backend.hasChanges();`.
  Future<bool> hasChanges();

  /// Closes the reader and releases backend resources.
  ///
  /// Example: `await backend.close();`.
  Future<void> close();
}

/// The stable cross-platform reader controller.
final class CPDFReaderController {
  /// Wraps a backend in the public common controller.
  ///
  /// Example: `final controller = CPDFReaderController(backend);`.
  CPDFReaderController(this._backend);

  final CPDFReaderBackend _backend;

  /// The backend platform.
  ///
  /// Example: `final platform = controller.platform;`.
  CPDFReaderPlatform get platform => _backend.platform;

  /// Runtime capabilities.
  ///
  /// Example: `final canSearch = controller.capabilities.search;`.
  CPDFReaderCapabilities get capabilities => _backend.capabilities;

  /// Completes once the reader is ready.
  ///
  /// Example: `await controller.ready;`.
  Future<void> get ready => _backend.ready;

  /// Reader lifecycle and document events.
  ///
  /// Example: `controller.events.listen((event) => debugPrint('$event'));`.
  Stream<CPDFReaderEvent> get events => Stream.multi((multi) {
        var closed = false;
        var readySeen = false;
        late final StreamSubscription<CPDFReaderEvent> subscription;
        subscription = _backend.events.listen(
          (event) {
            if (event is CPDFReaderReadyEvent) {
              if (readySeen) {
                return;
              }
              readySeen = true;
            }
            multi.add(event);
          },
          onError: multi.addError,
          onDone: () {
            closed = true;
            multi.close();
          },
        );
        _backend.ready.then<void>((_) {
          if (!closed && !readySeen) {
            readySeen = true;
            multi.add(const CPDFReaderReadyEvent());
          }
        });
        multi.onCancel = () {
          closed = true;
          return subscription.cancel();
        };
      }, isBroadcast: true);

  /// Returns the number of pages.
  ///
  /// Example: `final count = await controller.getPageCount();`.
  Future<int> getPageCount() => _backend.getPageCount();

  /// Returns the current zero-based page index.
  ///
  /// Example: `final page = await controller.getCurrentPageIndex();`.
  Future<int> getCurrentPageIndex() => _backend.getCurrentPageIndex();

  /// Navigates to a zero-based page index.
  ///
  /// Example: `await controller.setCurrentPageIndex(2);`.
  Future<void> setCurrentPageIndex(int pageIndex) =>
      _backend.setCurrentPageIndex(pageIndex);

  /// Navigates to the previous page.
  ///
  /// Example: `await controller.previousPage();`.
  Future<void> previousPage() => _backend.previousPage();

  /// Navigates to the next page.
  ///
  /// Example: `await controller.nextPage();`.
  Future<void> nextPage() => _backend.nextPage();

  /// Returns the current zoom multiplier.
  ///
  /// Example: `final scale = await controller.getScale();`.
  Future<double> getScale() => _backend.getScale();

  /// Sets the zoom multiplier, where `1.0` is 100%.
  ///
  /// Example: `await controller.setScale(1.25);`.
  Future<void> setScale(double scale) => _backend.setScale(scale);

  /// Zooms in by one increment.
  ///
  /// Example: `await controller.zoomIn();`.
  Future<void> zoomIn() => _backend.zoomIn();

  /// Zooms out by one increment.
  ///
  /// Example: `await controller.zoomOut();`.
  Future<void> zoomOut() => _backend.zoomOut();

  /// Returns whether the document has unsaved changes.
  ///
  /// Example: `final dirty = await controller.hasChanges();`.
  Future<bool> hasChanges() => _backend.hasChanges();

  /// Closes the reader. Calling this more than once is safe.
  ///
  /// Example: `await controller.close();`.
  Future<void> close() => _backend.close();

  /// Returns a platform extension when it is available.
  ///
  /// Example: `final native = controller.extension<MyNativeExtension>();`.
  T? extension<T extends CPDFReaderExtension>() {
    final backend = _backend;
    return backend is T ? backend as T : null;
  }

  /// Returns a platform extension or throws a structured state error.
  ///
  /// Example: `final web = controller.requireExtension<MyWebExtension>();`.
  T requireExtension<T extends CPDFReaderExtension>() {
    final value = extension<T>();
    if (value != null) {
      return value;
    }
    throw CPDFReaderException(
      code: 'unsupported_extension',
      message: 'The ${platform.name} backend does not provide ${T.toString()}.',
      platform: platform,
      stage: 'extension',
    );
  }
}

/// An in-memory backend used by contract tests and application previews.
final class CPDFFakeReaderBackend implements CPDFReaderBackend {
  /// Creates a fake reader with deterministic state.
  ///
  /// Example: `final backend = CPDFFakeReaderBackend(pageCount: 5);`.
  CPDFFakeReaderBackend({this.pageCount = 3, this.initialScale = 1.0})
      : _scale = initialScale {
    if (pageCount <= 0) {
      throw ArgumentError.value(
          pageCount, 'pageCount', 'Must be greater than 0.');
    }
    if (!initialScale.isFinite || initialScale <= 0) {
      throw ArgumentError.value(
        initialScale,
        'initialScale',
        'Must be finite and greater than 0.',
      );
    }
    _readyCompleter.complete();
    _eventsController.add(const CPDFReaderReadyEvent());
  }

  /// Number of pages exposed by the fake document.
  ///
  /// Example: `expect(backend.pageCount, 5);`.
  final int pageCount;

  /// Initial zoom multiplier.
  ///
  /// Example: `final backend = CPDFFakeReaderBackend(initialScale: 1.5);`.
  final double initialScale;

  final Completer<void> _readyCompleter = Completer<void>();
  final StreamController<CPDFReaderEvent> _eventsController =
      StreamController<CPDFReaderEvent>.broadcast();
  int _pageIndex = 0;
  late double _scale;
  bool _dirty = false;
  bool _closed = false;

  @override
  CPDFReaderPlatform get platform => CPDFReaderPlatform.fake;

  @override
  CPDFReaderCapabilities get capabilities => const CPDFReaderCapabilities();

  @override
  Future<void> get ready => _readyCompleter.future;

  @override
  Stream<CPDFReaderEvent> get events => _eventsController.stream;

  void _ensureOpen() {
    if (_closed) {
      throw const CPDFReaderException(
        code: 'closed',
        message: 'The reader has already been closed.',
        stage: 'operation',
      );
    }
  }

  @override
  Future<int> getPageCount() async {
    _ensureOpen();
    return pageCount;
  }

  @override
  Future<int> getCurrentPageIndex() async {
    _ensureOpen();
    return _pageIndex;
  }

  @override
  Future<void> setCurrentPageIndex(int pageIndex) async {
    _ensureOpen();
    if (pageIndex < 0 || pageIndex >= pageCount) {
      throw CPDFReaderException(
        code: 'page_out_of_range',
        message: 'Page index must be between 0 and ${pageCount - 1}.',
        stage: 'navigation',
      );
    }
    _pageIndex = pageIndex;
    _eventsController.add(CPDFReaderPageChangedEvent(pageIndex));
  }

  @override
  Future<void> previousPage() async {
    _ensureOpen();
    if (_pageIndex > 0) {
      await setCurrentPageIndex(_pageIndex - 1);
    }
  }

  @override
  Future<void> nextPage() async {
    _ensureOpen();
    if (_pageIndex + 1 < pageCount) {
      await setCurrentPageIndex(_pageIndex + 1);
    }
  }

  @override
  Future<double> getScale() async {
    _ensureOpen();
    return _scale;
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
    _scale = scale;
    _eventsController.add(CPDFReaderScaleChangedEvent(scale));
  }

  @override
  Future<void> zoomIn() => setScale(_scale + 0.1);

  @override
  Future<void> zoomOut() =>
      setScale((_scale - 0.1).clamp(0.1, double.infinity));

  @override
  Future<bool> hasChanges() async {
    _ensureOpen();
    return _dirty;
  }

  /// Marks the fake document as modified for tests.
  ///
  /// Example: `backend.markChanged();`.
  void markChanged() {
    _ensureOpen();
    _dirty = true;
  }

  @override
  Future<void> close() async {
    if (_closed) {
      return;
    }
    _closed = true;
    _eventsController.add(const CPDFReaderClosedEvent());
    await _eventsController.close();
  }
}
