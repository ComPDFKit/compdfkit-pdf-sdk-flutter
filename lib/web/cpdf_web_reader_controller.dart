// Copyright © 2014-2026 PDF Technologies, Inc. All Rights Reserved.
//
// THIS SOURCE CODE AND ANY ACCOMPANYING DOCUMENTATION ARE PROTECTED BY INTERNATIONAL COPYRIGHT LAW
// AND MAY NOT BE RESOLD OR REDISTRIBUTED. USAGE IS BOUND TO THE ComPDFKit LICENSE AGREEMENT.
// UNAUTHORIZED REPRODUCTION OR DISTRIBUTION IS SUBJECT TO CIVIL AND CRIMINAL PENALTIES.
// This notice may not be removed from this file.

@JS()
library;

import 'dart:async';
import 'dart:js_interop';
import 'dart:math' as math;
import 'dart:js_interop_unsafe';
import 'dart:typed_data';
import 'dart:ui' show Color;

import 'package:flutter/foundation.dart' show VoidCallback;
import 'package:web/web.dart' as web;

import '../annotation/cpdf_annotation.dart';
import '../annotation/cpdf_annotation_state.dart';
import '../annotation/cpdf_note_annotation.dart';
import '../annotation/cpdf_freetext_annotation.dart';
import '../annotation/cpdf_square_annotation.dart';
import '../annotation/cpdf_circle_annotation.dart';
import '../annotation/cpdf_line_annotation.dart';
import '../annotation/cpdf_ink_annotation.dart';
import '../annotation/cpdf_polygon_annotation.dart';
import '../annotation/cpdf_link_annotation.dart';
import '../annotation/cpdf_markup_annotation.dart';
import '../annotation/form/cpdf_widget_registry.dart';
import '../document/cpdf_destination.dart';
import '../document/cpdf_document_session.dart';
import '../document/cpdf_outline.dart';
import '../document/action/cpdf_uri_action.dart';
import '../document/action/cpdf_goto_action.dart';
import 'internal/cpdf_web_annotation_codec.dart';
import 'cpdf_web_document_source.dart';
import 'cpdf_web_outline.dart';
import 'cpdf_web_search_result.dart';
import 'cpdf_web_viewer_configuration.dart';
import 'cpdf_web_viewer_exception.dart';
import 'cpdf_web_viewer_options.dart';
import '../platform/cpdf_reader_platform.dart';
import '../util/extension/cpdf_color_extension.dart';

export 'cpdf_web_viewer_exception.dart';

part 'cpdf_web_document_session.dart';

/// Expected ComPDFKit WebViewer runtime version.
///
/// The bridge is built against the WebViewer 3.0.0 contract
/// (`WebViewer(options, element)` returning `{ Core, UI }`). A runtime that
/// reports a different version is rejected instead of silently degrading.
const String _expectedWebViewerVersion = '3.0.0';

/// Zoom multiplier applied by [CPDFWebReaderController.zoomIn].
const double _zoomInStep = 1.25;

/// Zoom multiplier applied by [CPDFWebReaderController.zoomOut].
const double _zoomOutStep = 0.8;

@JS('WebViewer')
external JSPromise<JSObject?> _createWebViewerInstance(
  JSObject options,
  web.HTMLElement container,
);

@JS('WebViewer.version')
external JSString? get _webViewerVersion;

extension type _WebViewerInstance._(JSObject _) implements JSObject {
  @JS('Core')
  external _WebCore get core;
  @JS('UI')
  external _WebViewerUI get ui;
}

/// The `Core` namespace of a viewer instance, carrying the instance-scoped
/// `documentViewer` and `annotationManager` plus the shared `Tools` table.
extension type _WebCore._(JSObject _) implements JSObject {
  external _WebDocumentViewer get documentViewer;
  external _WebAnnotationManager get annotationManager;

  /// `Core.Tools`, the shared tool namespace.
  ///
  /// The property is read as nullable because a partial runtime (or a runtime
  /// that only exposes `Core` partially) yields `undefined`; the caller turns
  /// that into [CPDFWebViewerErrorCode.capabilityUnavailable] instead of
  /// letting an opaque `TypeError` escape.
  @JS('Tools')
  external JSObject? get toolsOrNull;
}

extension type _WebTools._(JSObject _) implements JSObject {
  /// `Core.Tools.ToolNames`: upper-case keys mapped to runtime tool names.
  @JS('ToolNames')
  external JSObject? get toolNamesOrNull;
}

/// The `Core.documentViewer` of a viewer instance (WebViewer 3.0.0 contract).
extension type _WebDocumentViewer._(JSObject _) implements JSObject {
  external JSNumber getPageCount();
  external JSNumber getCurrentPage();
  external JSAny? setCurrentPage(JSNumber pageNumber);
  external JSNumber getZoomLevel();
  external JSAny? setFitMode(String mode);
  external JSNumber getRotation();
  external JSAny? setRotation(JSNumber rotation);
  external String getSelectedText();
  external JSObject? getDocument();
  external _WebSearchStream search(
    String pattern,
    JSAny? modeOptions,
    JSObject? searchOptions,
  );
  external JSAny? setActiveSearchResult(JSObject? result);
  external JSAny? displaySearchResult(JSObject result);
  external JSAny? clearSearchResults();
  external _WebAnnotationManager getAnnotationManager();
  external JSAny? addEventListener(JSString eventName, JSFunction listener);
  external JSAny? removeEventListener(JSString eventName, JSFunction listener);
  external JSAny? removeAllEventListeners();
}

/// A `documentViewer.search()` result stream (`SearchStream`).
extension type _WebSearchStream._(JSObject _) implements JSObject {
  external JSPromise<JSArray<JSAny?>> getAll();
}

/// The `Core.annotationManager` of a viewer instance.
extension type _WebAnnotationManager._(JSObject _) implements JSObject {
  external JSAny? enableWidgetHighlighting();
  external JSAny? disableWidgetHighlighting();
  external JSBoolean isWidgetHighlightingEnabled();
  external JSAny? addEventListener(JSString eventName, JSFunction listener);
  external JSAny? removeEventListener(JSString eventName, JSFunction listener);
}

/// The `UI` namespace of a viewer instance (WebViewer 3.0.0 contract).
extension type _WebViewerUI._(JSObject _) implements JSObject {
  @JS('Fonts')
  external _WebFonts get fonts;
  external JSAny? enableElements(JSAny elements);
  external JSAny? disableElements(JSAny elements);
  external JSAny? setCustomStamps(JSArray<JSString> images);
  external JSPromise<JSAny?> loadDocument(JSAny source, JSObject? options);
  external JSPromise<JSAny?> closeDocument();
  external JSPromise<JSAny?> dispose();
  external JSPromise<JSAny?> setLanguage(String language);
  external JSAny? setToolbarGroup(String toolbarGroup);
  external JSAny? openElements(JSAny elements);
  external JSAny? closeElements(JSAny elements);
  external JSBoolean isElementOpen(String dataElement);
  external JSAny? setActiveTabInPanel(JSObject options);
  external JSAny? setToolMode(String toolName);
  external String getToolMode();
  external JSAny? setLayoutMode(String layoutMode);
  external JSAny? setScrollMode(String scrollMode);
  external JSAny? setZoomLevel(JSAny zoomLevel);
  external JSNumber getZoomLevel();
  external JSAny? enableViewOnlyMode();
  external JSAny? disableViewOnlyMode();
  external JSPromise<JSAny?> downloadPdf(JSObject? options);
  external JSAny? print();
}

/// The `UI.Fonts` namespace of a viewer instance.
extension type _WebFonts._(JSObject _) implements JSObject {
  external JSAny? setFontSizes(JSArray<JSNumber> fontSizes);
  external JSAny? setAnnotationFonts(JSArray<JSAny?> fonts);
}

/// Called when the visible zero-based page index changes.
typedef CPDFWebPageChangedCallback = void Function(int pageIndex);

/// Receives the current zoom multiplier, where `1.0` means 100%.
///
/// Used by [CPDFWebReaderController.create] and the reader's `onScaleChanged`.
/// Both toolbar and programmatic zoom changes produce this notification
/// (WebViewer `zoomUpdated` event).
/// For example: `(double scale) => debugPrint('${scale * 100}%')`.
///
/// **Since:** 3.3.0
typedef CPDFWebScaleChangedCallback = void Function(double scale);

/// Called when WebViewer reports a runtime error.
typedef CPDFWebViewerErrorCallback = void Function(Object error);

/// Controller for the browser-only ComPDFKit WebViewer.
///
/// This controller never delegates to the Android/iOS MethodChannel controller.
/// Examples use `package:compdfkit_flutter/compdfkit_web.dart` and Flutter's
/// `debugPrint`. Initialize `ComPDFKitWeb` with your application-provided license
/// before mounting the reader, and host WebViewer 3.0.0 at the configured
/// same-origin asset path. `/documents/sample.pdf` is an application-served PDF.
class CPDFWebReaderController {
  CPDFDocumentSession? _businessDocument;
  int? _businessDocumentGeneration;

  /// Business operations bound to the current document generation.
  /// Reacquire after [loadDocument]; old sessions reject further operations.
  /// **Since:** 3.3.0
  CPDFDocumentSession get document {
    _ensureActive();
    _ensureDocumentLoadReady();
    if (_businessDocumentGeneration != _documentGeneration) {
      _businessDocumentGeneration = _documentGeneration;
      _businessDocument = CPDFDocumentSession(
          _CPDFWebDocumentSessionBackend(this, _documentGeneration));
    }
    return _businessDocument!;
  }

  web.HTMLElement? _containerReference;
  _WebDocumentViewer? _docViewerReference;
  _WebViewerUI? _uiReference;
  _WebCore? _coreReference;
  final Duration _defaultLoadTimeout;
  CPDFWebViewerErrorCallback? _onError;
  final Map<String, JSFunction> _eventListeners = <String, JSFunction>{};
  final Map<CPDFWebSearchResult, JSObject> _searchResultHandles =
      <CPDFWebSearchResult, JSObject>{};
  List<CPDFWebSearchResult> _searchResults = <CPDFWebSearchResult>[];
  int? _activeSearchResultIndex;
  Future<void> _loadTail = Future<void>.value();
  bool _initialLoadInProgress = true;
  bool _documentLoadUncertain = false;
  bool _disposed = false;
  bool _readOnlyState = false;
  bool _hasUnsavedChanges = false;
  Future<void>? _closeFuture;
  int _searchGeneration = 0;
  int _textSearchGeneration = 0;
  int _pendingDocumentLoads = 0;
  int _documentGeneration = 0;
  int _runningOperations = 0;
  Completer<void>? _operationsIdle;
  final Expando<int> _textResultGenerations = Expando<int>();
  final Map<String, VoidCallback> _uiActions = {};
  final Map<String, web.HTMLElement> _panelElements = {};
  final StreamController<CPDFReaderEvent> _commonEvents =
      StreamController<CPDFReaderEvent>.broadcast();

  /// Lifecycle, page, and scale events exposed to the unified Web adapter.
  Stream<CPDFReaderEvent> get commonEvents => _commonEvents.stream;

  void _emitCommonEvent(CPDFReaderEvent event) {
    if (!_commonEvents.isClosed) {
      _commonEvents.add(event);
    }
  }

  CPDFWebReaderController._(
    web.HTMLElement container,
    _WebDocumentViewer docViewer,
    _WebViewerUI ui,
    _WebCore core,
    this._defaultLoadTimeout,
    this._onError,
  )   : _containerReference = container,
        _docViewerReference = docViewer,
        _uiReference = ui,
        _coreReference = core;

  _WebDocumentViewer get _docViewer {
    _ensureActive();
    return _docViewerReference!;
  }

  _WebViewerUI get _ui {
    _ensureActive();
    return _uiReference!;
  }

  _WebCore get _core => _coreReference!;

  /// Results from the controller's latest [search] call.
  List<CPDFWebSearchResult> get searchResults =>
      List<CPDFWebSearchResult>.unmodifiable(_searchResults);

  /// Zero-based index of the active result, or null when no results exist.
  int? get activeSearchResultIndex => _activeSearchResultIndex;

  /// Creates, initializes, and loads a document into a Web controller.
  static Future<CPDFWebReaderController> create({
    required web.HTMLElement container,
    required String license,
    required CPDFWebDocumentSource source,
    required CPDFWebViewerConfiguration configuration,
    CPDFWebPageChangedCallback? onPageChanged,
    CPDFWebScaleChangedCallback? onScaleChanged,
    VoidCallback? onTextSelected,
    VoidCallback? onDocumentLoaded,
    CPDFWebViewerErrorCallback? onError,
    Future<void>? cancellationSignal,
  }) async {
    source.validate();
    if (license.trim().isEmpty) {
      throw ArgumentError.value(
          license, 'license', 'Web license cannot be empty');
    }

    final assetBaseUrl = configuration.resolveAssetBaseUrl(Uri.base);
    CPDFWebReaderController? controller;
    web.HTMLDivElement? viewerHost;
    try {
      await _awaitOperation<void>(
        () => _CPDFWebRuntime.ensureLoaded(
          assetBaseUrl,
          configuration.loadTimeout,
        ),
        timeout: configuration.loadTimeout,
        stage: CPDFWebViewerErrorStage.runtimeLoading,
        timeoutMessage: 'Timed out while loading the WebViewer runtime after '
            '${configuration.loadTimeout.inSeconds} seconds.',
        timeoutRetryable: true,
        cancellationSignal: cancellationSignal,
      );
      final options = <String, Object?>{
        'path': assetBaseUrl,
        'licenseKey': license,
        if (configuration.uiPath != null) 'uiPath': configuration.uiPath,
        if (configuration.workerPath != null)
          'workerPath': configuration.workerPath,
        if (configuration.resolveWebFontUrl(Uri.base) != null)
          'webFontURL': configuration.resolveWebFontUrl(Uri.base),
        'showToolbarControl': configuration.showToolbar,
        'theme': configuration.theme.name,
        if (configuration.defaultLanguage != null)
          'defaultLanguage': configuration.defaultLanguage,
        'isReadOnly': configuration.isReadOnly,
        if (configuration.disabledElements != null)
          'disabledElements': configuration.disabledElements,
        'keepWorkerOnDispose': configuration.keepWorkerOnDispose,
        if (configuration.instanceId != null)
          'instanceId': configuration.instanceId,
        if (configuration.cspNonce != null) 'cspNonce': configuration.cspNonce,
        'disableObjectURLBlobs': configuration.disableObjectURLBlobs,
        if (configuration.renderWorkerCount != null)
          'renderWorkerCount': configuration.renderWorkerCount,
        if (configuration.customFontUrl != null)
          'customFontURL': configuration.customFontUrl,
      }.jsify() as JSObject;
      final activeViewerHost = _createViewerHost(container);
      viewerHost = activeViewerHost;
      final instanceObject = await _awaitOperation<JSObject?>(
        () => _createWebViewerInstance(
          options,
          activeViewerHost,
        ).toDart,
        timeout: configuration.loadTimeout,
        stage: CPDFWebViewerErrorStage.viewerInitialization,
        timeoutMessage: 'Timed out while initializing WebViewer after '
            '${configuration.loadTimeout.inSeconds} seconds.',
        timeoutRetryable: true,
        cancellationSignal: cancellationSignal,
        onLateValue: (lateInstance) {
          unawaited(_disposeLateInstance(lateInstance, activeViewerHost));
        },
      );
      if (instanceObject == null) {
        // WebViewer 3.0.0 resolves to `undefined` when the viewer UI is
        // cross-origin; no instance can be reached from the host page.
        throw const CPDFWebViewerException.details(
          code: CPDFWebViewerErrorCode.instanceUnreachable,
          stage: CPDFWebViewerErrorStage.viewerInitialization,
          message: 'The WebViewer UI is not same-origin with the host page, '
              'so no instance can be reached. Deploy the runtime on the same '
              'origin or behind a same-origin reverse proxy.',
        );
      }
      final instance = instanceObject as _WebViewerInstance;
      controller = CPDFWebReaderController._(
        activeViewerHost,
        instance.core.documentViewer,
        instance.ui,
        instance.core,
        configuration.loadTimeout,
        onError,
      );
      controller._readOnlyState = configuration.isReadOnly;
      controller._registerLifecycleListeners(
        onPageChanged: onPageChanged,
        onScaleChanged: onScaleChanged,
        onTextSelected: onTextSelected,
        onDocumentLoaded: onDocumentLoaded,
      );
      await controller.loadDocument(
        source,
        timeout: configuration.loadTimeout,
        cancellationSignal: cancellationSignal,
      );
      await controller._applyInitialConfiguration(configuration);
      controller._initialLoadInProgress = false;
      controller._emitCommonEvent(const CPDFReaderReadyEvent());
      return controller;
    } on CPDFWebViewerException {
      controller?.dispose();
      if (controller == null) {
        _removeViewerHost(viewerHost);
      }
      rethrow;
    } catch (error) {
      controller?.dispose();
      if (controller == null) {
        _removeViewerHost(viewerHost);
      }
      throw CPDFWebViewerException.details(
        code: CPDFWebViewerErrorCode.initializationFailed,
        stage: CPDFWebViewerErrorStage.viewerInitialization,
        message: 'Failed to initialize WebViewer.',
        cause: error,
      );
    }
  }

  static web.HTMLDivElement _createViewerHost(web.HTMLElement container) {
    final viewerHost = web.HTMLDivElement()
      ..className = 'compdfkit-flutter-webviewer-host';
    viewerHost.style.width = '100%';
    viewerHost.style.height = '100%';
    viewerHost.style.overflow = 'hidden';
    container.appendChild(viewerHost);
    return viewerHost;
  }

  static void _removeViewerHost(web.HTMLElement? viewerHost) {
    viewerHost?.textContent = '';
    viewerHost?.remove();
  }

  static Future<T> _awaitOperation<T>(
    Future<T> Function() operation, {
    required Duration timeout,
    required CPDFWebViewerErrorStage stage,
    required String timeoutMessage,
    bool timeoutRetryable = false,
    Future<void>? cancellationSignal,
    void Function()? onStarted,
    void Function(T value)? onLateValue,
  }) {
    final result = Completer<T>();
    var abandoned = false;
    Timer? timer;

    if (cancellationSignal != null) {
      cancellationSignal.then<void>(
        (_) {
          if (!result.isCompleted) {
            abandoned = true;
            result.completeError(CPDFWebViewerException.details(
              code: CPDFWebViewerErrorCode.operationCancelled,
              stage: stage,
              message: 'WebViewer operation was cancelled.',
            ));
          }
        },
        onError: (Object error, StackTrace stackTrace) {
          if (!result.isCompleted) {
            abandoned = true;
            result.completeError(
              CPDFWebViewerException.details(
                code: CPDFWebViewerErrorCode.operationCancelled,
                stage: stage,
                message: 'WebViewer operation cancellation failed.',
                cause: error,
              ),
              stackTrace,
            );
          }
        },
      );
    }

    timer = Timer(timeout, () {
      if (!result.isCompleted) {
        abandoned = true;
        result.completeError(CPDFWebViewerException.details(
          code: CPDFWebViewerErrorCode.operationTimedOut,
          stage: stage,
          message: timeoutMessage,
          isRetryable: timeoutRetryable,
        ));
      }
    });
    scheduleMicrotask(() {
      if (result.isCompleted) {
        return;
      }
      Future<T>.sync(() {
        onStarted?.call();
        return operation();
      }).then<void>(
        (value) {
          if (result.isCompleted) {
            if (abandoned) {
              onLateValue?.call(value);
            }
            return;
          }
          result.complete(value);
        },
        onError: (Object error, StackTrace stackTrace) {
          if (!result.isCompleted) {
            result.completeError(error, stackTrace);
          }
        },
      );
    });
    return result.future.whenComplete(() => timer?.cancel());
  }

  static Future<void> _disposeLateInstance(
    JSObject? instance,
    web.HTMLElement container,
  ) async {
    try {
      if (instance != null) {
        await _awaitMaybePromise((instance as _WebViewerInstance).ui.dispose());
      }
    } catch (_) {
      // The host may already have removed the iframe after cancellation.
    }
    _removeViewerHost(container);
  }

  /// Returns the number of pages in the current document.
  Future<int> getPageCount() => _runViewerOperation<int>(
        stage: CPDFWebViewerErrorStage.viewerOperation,
        message: 'Failed to read the WebViewer page count.',
        operation: () => _docViewer.getPageCount().toDartInt,
      );

  /// Navigates to a zero-based page index.
  Future<void> setCurrentPageIndex(int pageIndex) async {
    _ensureActive();
    final pageCount = await getPageCount();
    if (pageIndex < 0 || pageIndex >= pageCount) {
      throw RangeError.range(pageIndex, 0, pageCount - 1, 'pageIndex');
    }
    await _runViewerOperation<void>(
      stage: CPDFWebViewerErrorStage.viewerOperation,
      message: 'Failed to change the current WebViewer page.',
      operation: () async {
        await _awaitMaybePromise(
            _docViewer.setCurrentPage((pageIndex + 1).toJS));
      },
    );
  }

  /// Navigates to the previous page.
  Future<void> previousPage() => _runViewerOperation<void>(
        stage: CPDFWebViewerErrorStage.viewerOperation,
        message: 'Failed to navigate to the previous WebViewer page.',
        operation: () async {
          final current = _docViewer.getCurrentPage().toDartInt;
          final target = current > 1 ? current - 1 : 1;
          await _awaitMaybePromise(_docViewer.setCurrentPage(target.toJS));
        },
      );

  /// Navigates to the next page.
  Future<void> nextPage() => _runViewerOperation<void>(
        stage: CPDFWebViewerErrorStage.viewerOperation,
        message: 'Failed to navigate to the next WebViewer page.',
        operation: () async {
          final current = _docViewer.getCurrentPage().toDartInt;
          final pageCount = _docViewer.getPageCount().toDartInt;
          final target = current < pageCount ? current + 1 : pageCount;
          await _awaitMaybePromise(_docViewer.setCurrentPage(target.toJS));
        },
      );

  /// Sets the WebViewer zoom scale as a positive multiplier.
  ///
  /// A value of `1.0` represents 100%. Values must be finite and greater than
  /// zero. Throws [ArgumentError] for invalid input and
  /// [CPDFWebViewerException] when WebViewer rejects the operation.
  Future<void> setScale(double scale) async {
    _ensureActive();
    if (!scale.isFinite || scale <= 0) {
      throw ArgumentError.value(scale, 'scale', 'Scale must be greater than 0');
    }
    await _runViewerOperation<void>(
      stage: CPDFWebViewerErrorStage.viewerOperation,
      message: 'Failed to change the WebViewer scale.',
      operation: () async {
        await _awaitMaybePromise(_ui.setZoomLevel(scale.toJS));
      },
    );
  }

  /// Applies a page fitting mode without changing document contents.
  ///
  /// [mode] selects page, width, or 100% fitting (`Core.FitMode`); the zoom
  /// scale may change.
  ///
  /// Completes when the SDK operation returns. Throws [StateError] if disposed
  /// or a document load is pending, and [CPDFWebViewerException] for SDK errors,
  /// unavailable capabilities, or timeouts. After a timeout, rebuild the reader;
  /// the underlying operation may still be running.
  ///
  /// example:
  /// ```dart
  /// CPDFReaderWidget(
  ///   document: CPDFWebDocumentSource.url('/documents/sample.pdf'),
  ///   onCreated: (controller) async {
  ///     await controller.setFitMode(CPDFWebFitMode.width);
  ///   },
  /// )
  /// ```
  ///
  /// **Since:** 3.3.0
  Future<void> setFitMode(CPDFWebFitMode mode) => _runViewerOperation<void>(
        stage: CPDFWebViewerErrorStage.viewerOperation,
        message: 'Failed to apply the page fitting mode.',
        operation: () async {
          final value = switch (mode) {
            CPDFWebFitMode.page => 'FitPage',
            CPDFWebFitMode.width => 'FitWidth',
            CPDFWebFitMode.actualSize => 'Zoom',
          };
          await _awaitMaybePromise(_docViewer.setFitMode(value));
        },
      );

  /// Returns the current reading selection, or an empty string when none exists.
  ///
  /// This excludes Content Editor selections. A non-string SDK result produces
  /// [CPDFWebViewerErrorCode.invalidResult].
  ///
  /// Completes when the SDK operation returns. Throws [StateError] if disposed
  /// or a document load is pending, and [CPDFWebViewerException] for SDK errors,
  /// unavailable capabilities, or timeouts. After a timeout, rebuild the reader;
  /// the underlying operation may still be running.
  ///
  /// example:
  /// ```dart
  /// CPDFReaderWidget(
  ///   document: CPDFWebDocumentSource.url('/documents/sample.pdf'),
  ///   onCreated: (controller) async {
  ///     final text = await controller.getSelectedText();
  ///     debugPrint(text);
  ///   },
  /// )
  /// ```
  ///
  /// **Since:** 3.3.0
  Future<String> getSelectedText() => _runViewerOperation<String>(
        stage: CPDFWebViewerErrorStage.viewerOperation,
        message: 'Failed to read the selected text.',
        operation: () => _docViewer.getSelectedText(),
      );

  /// Returns an immutable outline tree with zero-based page destinations.
  ///
  /// An empty tree means no outlines. Malformed SDK data produces
  /// [CPDFWebViewerErrorCode.invalidResult]. Coordinates are not scroll pixels.
  /// External URLs are data only; validate their scheme and destination before
  /// opening them. See [CPDFWebOutline] for recursive traversal.
  ///
  /// Completes when the SDK operation returns. Throws [StateError] if disposed
  /// or a document load is pending, and [CPDFWebViewerException] for SDK errors,
  /// unavailable capabilities, or timeouts. After a timeout, rebuild the reader;
  /// the underlying operation may still be running.
  ///
  /// example:
  /// ```dart
  /// CPDFReaderWidget(
  ///   document: CPDFWebDocumentSource.url('/documents/sample.pdf'),
  ///   onCreated: (controller) async {
  ///     final outlines = await controller.getOutlines();
  ///     if (outlines.isNotEmpty) {
  ///       final page = outlines.first.pageIndex;
  ///       if (page != null && page < await controller.getPageCount()) {
  ///         await controller.setCurrentPageIndex(page);
  ///       }
  ///     }
  ///   },
  /// )
  /// ```
  ///
  /// **Since:** 3.3.0
  Future<List<CPDFWebOutline>> getOutlines() =>
      _runViewerOperation<List<CPDFWebOutline>>(
        stage: CPDFWebViewerErrorStage.viewerOperation,
        message: 'Failed to read the document outline.',
        operation: () async {
          final document = _requireDocument();
          final value = await _awaitMaybePromise(
              document.callMethod<JSAny?>('getBookmarks'.toJS));
          final entries =
              _readSearchArray(value, 'Invalid document outline list.');
          final result = <CPDFWebOutline>[];
          for (final entry in entries) {
            final object =
                _readSearchObject(entry, 'Invalid document outline entry.');
            try {
              result.add(CPDFWebOutline.fromJson(_outlineJson(object)));
            } catch (error) {
              throw CPDFWebViewerException.details(
                code: CPDFWebViewerErrorCode.invalidResult,
                stage: CPDFWebViewerErrorStage.viewerOperation,
                message: 'Invalid document outline data.',
                cause: error,
              );
            }
          }
          return List.unmodifiable(result);
        },
      );

  Map<String, dynamic> _outlineJson(JSObject object, [int depth = 0]) {
    if (depth > 128) {
      throw const FormatException('Invalid or excessively deep outline tree.');
    }
    String? name;
    final rawName = object.callMethod<JSAny?>('getName'.toJS);
    if (rawName != null && rawName.isA<JSString>()) {
      name = (rawName as JSString).toDart;
    }
    int? page;
    final rawPage = object.callMethod<JSAny?>('getPageNumber'.toJS);
    if (rawPage != null && rawPage.isA<JSNumber>()) {
      final value = (rawPage as JSNumber).toDartInt;
      // Page 0 means the bookmark has no in-document target.
      if (value >= 1) {
        page = value;
      }
    }
    String? url;
    final rawUrl = object.callMethod<JSAny?>('getURL'.toJS);
    if (rawUrl != null && rawUrl.isA<JSString>()) {
      url = (rawUrl as JSString).toDart;
    }
    final children = <Map<String, dynamic>>[];
    final rawChildren = object.callMethod<JSAny?>('getChildren'.toJS);
    if (rawChildren != null && rawChildren.isA<JSObject>()) {
      for (final child in _readSearchArray(
          rawChildren, 'Invalid document outline children.')) {
        if (child == null || !child.isA<JSObject>()) {
          throw const FormatException('Invalid WebViewer outline child.');
        }
        children.add(_outlineJson(child as JSObject, depth + 1));
      }
    }
    // WebViewer 3.0.0 exposes the target position through
    // `getDestinationPosition()`, which returns null when the item has no
    // in-document target or the target omits a dimension. Destination mode and
    // XYZ zoom are still not part of the contract.
    double? posX;
    double? posY;
    if (page != null) {
      try {
        final rawDestination =
            object.callMethod<JSAny?>('getDestinationPosition'.toJS);
        if (rawDestination != null && rawDestination.typeofEquals('object')) {
          final destination = rawDestination as JSObject;
          posX = _finiteNumber(destination.getProperty<JSAny?>('x'.toJS));
          posY = _finiteNumber(destination.getProperty<JSAny?>('y'.toJS));
        }
      } catch (_) {
        // Partial runtimes that omit the accessor still yield a usable tree.
      }
    }
    return {
      'title': name,
      if (page != null) 'pageNumber': page,
      if (url != null) 'url': url,
      if (posX != null) 'posX': posX,
      if (posY != null) 'posY': posY,
      'children': children,
    };
  }

  /// Shows or hides UI elements using WebViewer dataElement identifiers.
  ///
  /// Throws [ArgumentError] for blank IDs. Duplicate IDs are removed; an empty
  /// list is forwarded. Unknown IDs are runtime-dependent, not tool names.
  /// Hiding controls does not change document permissions.
  ///
  /// Completes when the SDK operation returns. Throws [StateError] if disposed
  /// or a document load is pending, and [CPDFWebViewerException] for SDK errors,
  /// unavailable capabilities, or timeouts. After a timeout, rebuild the reader;
  /// the underlying operation may still be running.
  ///
  /// example:
  /// ```dart
  /// CPDFReaderWidget(
  ///   document: CPDFWebDocumentSource.url('/documents/sample.pdf'),
  ///   onCreated: (controller) async {
  ///     await controller.setElementsVisible(['leftPanel'], visible: false);
  ///   },
  /// )
  /// ```
  ///
  /// **Since:** 3.3.0
  Future<void> setElementsVisible(List<String> elements,
      {required bool visible}) async {
    if (elements.any((element) => element.trim().isEmpty)) {
      throw ArgumentError.value(
          elements, 'elements', 'Element IDs cannot be empty.');
    }
    final values =
        elements.toSet().map((element) => element.toJS).toList().toJS;
    await _runViewerOperation<void>(
      stage: CPDFWebViewerErrorStage.viewerOperation,
      message: 'Failed to change Viewer element visibility.',
      operation: () async {
        await _awaitMaybePromise(
            visible ? _ui.enableElements(values) : _ui.disableElements(values));
      },
    );
  }

  /// Shows or hides verified built-in WebViewer UI elements.
  ///
  /// Use [CPDFWebViewerElement] values instead of remembering runtime
  /// `dataElement` strings. For a customized or newer runtime element that is
  /// not represented by the enum, use [setElementsVisible].
  ///
  /// **Since:** 3.3.0
  Future<void> setViewerElementsVisible(
    Iterable<CPDFWebViewerElement> elements, {
    required bool visible,
  }) {
    final names = elements.map((element) => element.runtimeName).toList();
    return setElementsVisible(names, visible: visible);
  }

  /// Replaces the Content Editor font sizes in the WebViewer UI.
  ///
  /// [sizes] must be nonempty with finite positive values, otherwise throws
  /// [ArgumentError]. Free Text annotation panels keep their own size list.
  /// This does not change existing text or grant editing permission.
  ///
  /// Completes when the SDK operation returns. Throws [StateError] if disposed
  /// or a document load is pending, and [CPDFWebViewerException] for SDK errors,
  /// unavailable capabilities, or timeouts. After a timeout, rebuild the reader;
  /// the underlying operation may still be running.
  ///
  /// example:
  /// ```dart
  /// CPDFReaderWidget(
  ///   document: CPDFWebDocumentSource.url('/documents/sample.pdf'),
  ///   onCreated: (controller) async {
  ///     await controller.setFontSizes([10, 12, 16, 24]);
  ///   },
  /// )
  /// ```
  ///
  /// **Since:** 3.3.0
  Future<void> setFontSizes(List<double> sizes) async {
    if (sizes.isEmpty || sizes.any((size) => !size.isFinite || size <= 0)) {
      throw ArgumentError.value(
          sizes, 'sizes', 'Provide finite positive font sizes.');
    }
    final values = sizes.map((size) => size.toJS).toList().toJS;
    await _runViewerOperation<void>(
      stage: CPDFWebViewerErrorStage.viewerOperation,
      message: 'Failed to configure font sizes.',
      operation: () async {
        await _awaitMaybePromise(_ui.fonts.setFontSizes(values));
      },
    );
  }

  /// Replaces the font picker entries of the annotation, form, and content
  /// editing panels.
  ///
  /// WebViewer 3.0.0 replaces the whole list through `UI.Fonts`
  /// `setAnnotationFonts`; the list is passed in display order and built-in
  /// fonts are not retained automatically. No fonts are downloaded. Blank
  /// family/name values throw [ArgumentError] during serialization.
  /// Availability and document permissions still determine whether a font can
  /// be used.
  ///
  /// Completes when the SDK operation returns. Throws [StateError] if disposed
  /// or a document load is pending, and [CPDFWebViewerException] for SDK errors,
  /// unavailable capabilities, or timeouts. After a timeout, rebuild the reader;
  /// the underlying operation may still be running.
  ///
  /// example:
  /// ```dart
  /// CPDFReaderWidget(
  ///   document: CPDFWebDocumentSource.url('/documents/sample.pdf'),
  ///   onCreated: (controller) async {
  ///     await controller.setCustomFonts(const [
  ///       CPDFWebFont(fontFamily: 'Arial', fontName: 'Arial'),
  ///     ]);
  ///   },
  /// )
  /// ```
  ///
  /// **Since:** 3.3.0
  Future<void> setCustomFonts(List<CPDFWebFont> fonts) async {
    final values = fonts.map((font) => font.toJson().jsify()!).toList().toJS;
    await _runViewerOperation<void>(
      stage: CPDFWebViewerErrorStage.viewerOperation,
      message: 'Failed to configure custom fonts.',
      operation: () async {
        await _awaitMaybePromise(_ui.fonts.setAnnotationFonts(values));
      },
    );
  }

  /// Enables or disables form-field highlighting in the viewer.
  ///
  /// [enabled] controls the visual highlight only; it does not fill fields,
  /// change their values, or grant document permissions.
  ///
  /// Completes when the SDK operation returns. Throws [StateError] if disposed
  /// or a document load is pending, and [CPDFWebViewerException] for SDK errors,
  /// unavailable capabilities, or timeouts. After a timeout, rebuild the reader;
  /// the underlying operation may still be running.
  ///
  /// example:
  /// ```dart
  /// CPDFReaderWidget(
  ///   document: CPDFWebDocumentSource.url('/documents/sample.pdf'),
  ///   onCreated: (controller) async {
  ///     await controller.setFormHighlight(true);
  ///   },
  /// )
  /// ```
  ///
  /// **Since:** 3.3.0
  Future<void> setFormHighlight(bool enabled) => _runViewerOperation<void>(
        stage: CPDFWebViewerErrorStage.viewerOperation,
        message: 'Failed to change form highlighting.',
        operation: () async {
          final annotations = _docViewer.getAnnotationManager() as JSObject;
          _requireFunction(annotations, 'getFieldManager');
          final manager =
              annotations.callMethod<JSObject>('getFieldManager'.toJS);
          final method = enabled
              ? 'enableWidgetHighlighting'
              : 'disableWidgetHighlighting';
          _requireFunction(manager, method);
          await _awaitMaybePromise(manager.callMethod<JSAny?>(method.toJS));
        },
      );

  /// Replaces the custom stamp palette with PNG/JPEG data URLs.
  ///
  /// [images] must contain nonempty base64 PNG/JPEG data URLs; malformed data
  /// throws [ArgumentError]. Image decoding remains the runtime's responsibility.
  /// An empty list clears the palette. This does not insert annotations or
  /// grant annotation permissions.
  ///
  /// Completes when the SDK operation returns. Throws [StateError] if disposed
  /// or a document load is pending, and [CPDFWebViewerException] for SDK errors,
  /// unavailable capabilities, or timeouts. After a timeout, rebuild the reader;
  /// the underlying operation may still be running.
  ///
  /// example:
  /// ```dart
  /// CPDFReaderWidget(
  ///   document: CPDFWebDocumentSource.url('/documents/sample.pdf'),
  ///   onCreated: (controller) async {
  ///     await controller.setCustomStamps([]); // Clear the custom palette.
  ///   },
  /// )
  /// ```
  ///
  /// **Since:** 3.3.0
  Future<void> setCustomStamps(List<String> images) async {
    for (final image in images) {
      final data = Uri.tryParse(image)?.data;
      if (data == null ||
          !data.isBase64 ||
          !const ['image/png', 'image/jpeg'].contains(data.mimeType)) {
        throw ArgumentError(
            'Custom stamps require PNG or JPEG base64 data URLs.');
      }
      try {
        if (data.contentAsBytes().isEmpty) {
          throw const FormatException('Empty stamp image.');
        }
      } on FormatException {
        throw ArgumentError('Custom stamp image data is empty or malformed.');
      }
    }
    final values = images.map((image) => image.toJS).toList().toJS;
    await _runViewerOperation<void>(
      stage: CPDFWebViewerErrorStage.viewerOperation,
      message: 'Failed to configure the custom stamp palette.',
      operation: () async {
        await _awaitMaybePromise(_ui.setCustomStamps(values));
      },
    );
  }

  /// Adds or replaces a text action in a built-in header or popup.
  ///
  /// [id] and [title] must not be blank, otherwise throws [ArgumentError]. IDs
  /// are scoped to [location]; reusing one replaces its action. [onPressed]
  /// runs when clicked, not when this Future completes. Callbacks are released
  /// on removal/disposal. No JavaScript source or HTML is accepted.
  ///
  /// Completes when the SDK operation returns. Throws [StateError] if disposed
  /// or a document load is pending, and [CPDFWebViewerException] for SDK errors,
  /// unavailable capabilities, or timeouts. After a timeout, rebuild the reader;
  /// the underlying operation may still be running.
  ///
  /// example:
  /// ```dart
  /// CPDFReaderWidget(
  ///   document: CPDFWebDocumentSource.url('/documents/sample.pdf'),
  ///   onCreated: (controller) async {
  ///     await controller.setUiAction(
  ///       location: CPDFWebActionLocation.header,
  ///       id: 'help',
  ///       title: 'Help',
  ///       onPressed: () => debugPrint('Help selected'),
  ///     );
  ///   },
  /// )
  /// ```
  ///
  /// **Since:** 3.3.0
  Future<void> setUiAction(
      {required CPDFWebActionLocation location,
      required String id,
      required String title,
      required VoidCallback onPressed}) async {
    if (id.trim().isEmpty || title.trim().isEmpty) {
      throw ArgumentError('Action id and title must not be empty.');
    }
    final key = '${location.name}:$id';
    final item = {
      'type': location == CPDFWebActionLocation.header
          ? 'customButton'
          : 'actionButton',
      'name': 'customButton',
      'dataElement': 'flutter-$id',
      'title': title,
      'text': title,
      'label': title
    }.jsify() as JSObject;
    item['onClick'] = (() {
      if (!_disposed) {
        _uiActions[key]?.call();
      }
    }).toJS;
    await _updateUiAction(location, id, item);
    _ensureActive();
    _uiActions[key] = onPressed;
  }

  /// Removes an action previously registered with [setUiAction].
  ///
  /// Use the original location and unprefixed ID. An absent ID leaves other
  /// actions intact. Successful removal releases the retained Dart callback.
  ///
  /// Completes when the SDK operation returns. Throws [StateError] if disposed
  /// or a document load is pending, and [CPDFWebViewerException] for SDK errors,
  /// unavailable capabilities, or timeouts. After a timeout, rebuild the reader;
  /// the underlying operation may still be running.
  ///
  /// example:
  /// ```dart
  /// CPDFReaderWidget(
  ///   document: CPDFWebDocumentSource.url('/documents/sample.pdf'),
  ///   onCreated: (controller) async {
  ///     await controller.setUiAction(
  ///       location: CPDFWebActionLocation.header,
  ///       id: 'help',
  ///       title: 'Help',
  ///       onPressed: () => debugPrint('Help selected'),
  ///     );
  ///     await controller.removeUiAction(CPDFWebActionLocation.header, 'help');
  ///   },
  /// )
  /// ```
  ///
  /// **Since:** 3.3.0
  Future<void> removeUiAction(CPDFWebActionLocation location, String id) async {
    await _updateUiAction(location, id, null);
    _uiActions.remove('${location.name}:$id');
  }

  Future<void> _updateUiAction(
          CPDFWebActionLocation location, String id, JSObject? item) =>
      _runViewerOperation<void>(
        stage: CPDFWebViewerErrorStage.viewerOperation,
        message: 'Failed to configure the Viewer action.',
        operation: () async {
          void update(JSObject target, {String setter = 'update'}) {
            _requireFunction(target, 'getItems');
            _requireFunction(target, setter);
            final values = _readSearchArray(
                target.callMethod<JSAny?>('getItems'.toJS),
                'Invalid UI action list.');
            final items = values
                .where((value) =>
                    value != null &&
                    value.isA<JSObject>() &&
                    (value as JSObject)
                            .getProperty<JSAny?>('dataElement'.toJS)
                            ?.dartify() !=
                        'flutter-$id')
                .toList();
            if (item != null) {
              items.add(item);
            }
            target.callMethod<JSAny?>(setter.toJS, items.toJS);
          }

          if (location == CPDFWebActionLocation.header) {
            _requireFunction(_ui, 'getModularHeader');
            final header = _ui.callMethod<JSAny?>(
                'getModularHeader'.toJS, 'default-top-header'.toJS);
            if (header == null || !header.typeofEquals('object')) {
              throw const CPDFWebViewerException.details(
                code: CPDFWebViewerErrorCode.capabilityUnavailable,
                stage: CPDFWebViewerErrorStage.viewerOperation,
                message: 'The default top header is unavailable.',
              );
            }
            update(header as JSObject, setter: 'setItems');
          } else {
            final popup = _ui.getProperty<JSAny?>(location.name.toJS);
            if (popup == null || !popup.isA<JSObject>()) {
              throw const CPDFWebViewerException.details(
                  code: CPDFWebViewerErrorCode.capabilityUnavailable,
                  stage: CPDFWebViewerErrorStage.viewerOperation,
                  message: 'The requested popup is unavailable.');
            }
            update(popup as JSObject);
          }
        },
      );

  /// Adds or replaces a plain-text panel without interpreting HTML.
  ///
  /// [id] and [title] must not be blank, otherwise throws [ArgumentError].
  /// [text] may be empty. Reusing [id] replaces the panel; [side] defaults to
  /// right. Await registration before opening `flutter-panel-$id`.
  ///
  /// Completes when the SDK operation returns. Throws [StateError] if disposed
  /// or a document load is pending, and [CPDFWebViewerException] for SDK errors,
  /// unavailable capabilities, or timeouts. After a timeout, rebuild the reader;
  /// the underlying operation may still be running.
  ///
  /// example:
  /// ```dart
  /// CPDFReaderWidget(
  ///   document: CPDFWebDocumentSource.url('/documents/sample.pdf'),
  ///   onCreated: (controller) async {
  ///     await controller.setTextPanel(
  ///       id: 'help', title: 'Help', text: 'Select text to read it.',
  ///       side: CPDFWebPanelSide.right,
  ///     );
  ///     await controller.openElement('flutter-panel-help');
  ///   },
  /// )
  /// ```
  ///
  /// **Since:** 3.3.0
  Future<void> setTextPanel(
      {required String id,
      required String title,
      required String text,
      CPDFWebPanelSide side = CPDFWebPanelSide.right}) async {
    if (id.trim().isEmpty || title.trim().isEmpty) {
      throw ArgumentError('Panel id and title must not be empty.');
    }
    final element = web.HTMLDivElement();
    element.style.padding = '16px';
    element.style.whiteSpace = 'pre-wrap';
    element.appendChild(web.HTMLHeadingElement.h2()..textContent = title);
    element.appendChild(web.HTMLParagraphElement()..textContent = text);
    final panel = {'dataElement': 'flutter-panel-$id', 'location': side.name}
        .jsify() as JSObject;
    panel['render'] = (() => element).toJS;
    await _replacePanel(id, panel);
    _ensureActive();
    _panelElements.remove(id)?.remove();
    _panelElements[id] = element;
  }

  /// Removes a panel created by [setTextPanel].
  ///
  /// Use the original unprefixed [id]. An absent ID leaves other panels intact.
  /// Successful removal detaches the retained panel element.
  ///
  /// Completes when the SDK operation returns. Throws [StateError] if disposed
  /// or a document load is pending, and [CPDFWebViewerException] for SDK errors,
  /// unavailable capabilities, or timeouts. After a timeout, rebuild the reader;
  /// the underlying operation may still be running.
  ///
  /// example:
  /// ```dart
  /// CPDFReaderWidget(
  ///   document: CPDFWebDocumentSource.url('/documents/sample.pdf'),
  ///   onCreated: (controller) async {
  ///     await controller.setTextPanel(id: 'help', title: 'Help', text: 'Help text');
  ///     await controller.removeTextPanel('help');
  ///   },
  /// )
  /// ```
  ///
  /// **Since:** 3.3.0
  Future<void> removeTextPanel(String id) async {
    await _replacePanel(id, null);
    _panelElements.remove(id)?.remove();
  }

  Future<void> _replacePanel(String id, JSObject? panel) =>
      _runViewerOperation<void>(
        stage: CPDFWebViewerErrorStage.viewerOperation,
        message: 'Failed to configure the Viewer panel.',
        operation: () async {
          _requireFunction(_ui, 'getPanels');
          _requireFunction(_ui, 'setPanels');
          final values = _readSearchArray(
              _ui.callMethod<JSAny?>('getPanels'.toJS), 'Invalid panel list.');
          final panels = values
              .where((value) =>
                  value != null &&
                  value.isA<JSObject>() &&
                  (value as JSObject)
                          .getProperty<JSAny?>('dataElement'.toJS)
                          ?.dartify() !=
                      'flutter-panel-$id')
              .toList();
          if (panel != null) {
            panels.add(panel);
          }
          await _awaitMaybePromise(
              _ui.callMethod<JSAny?>('setPanels'.toJS, panels.toJS));
        },
      );

  /// Rotates the reading view without editing PDF page rotation metadata.
  ///
  /// [degrees] must be a multiple of 90, otherwise throws [ArgumentError].
  /// Negative and larger angles are normalized to 0, 90, 180, or 270.
  /// The angle is converted to the WebViewer 3.0.0 `PageRotation` enum
  /// (quarter turns) and applied through `Core.documentViewer.setRotation`.
  ///
  /// Completes when the SDK operation returns. Throws [StateError] if disposed
  /// or a document load is pending, and [CPDFWebViewerException] for SDK errors,
  /// unavailable capabilities, or timeouts. After a timeout, rebuild the reader;
  /// the underlying operation may still be running.
  ///
  /// example:
  /// ```dart
  /// CPDFReaderWidget(
  ///   document: CPDFWebDocumentSource.url('/documents/sample.pdf'),
  ///   onCreated: (controller) async {
  ///     await controller.setViewRotation(90);
  ///     final degrees = await controller.getViewRotation();
  ///     debugPrint('$degrees');
  ///   },
  /// )
  /// ```
  ///
  /// **Since:** 3.3.0
  Future<void> setViewRotation(int degrees) async {
    if (degrees % 90 != 0) {
      throw ArgumentError.value(
          degrees, 'degrees', 'Use multiples of 90 degrees.');
    }
    final quarterTurns = (degrees % 360) ~/ 90;
    await _runViewerOperation<void>(
      stage: CPDFWebViewerErrorStage.viewerOperation,
      message: 'Failed to rotate the reading view.',
      operation: () async {
        await _awaitMaybePromise(_docViewer.setRotation(quarterTurns.toJS));
        final actual = _docViewer.getRotation().toDartInt;
        if (actual != quarterTurns) {
          throw StateError('The runtime did not apply the requested rotation.');
        }
      },
    );
  }

  /// Returns reading-view rotation in degrees, independent of PDF metadata.
  ///
  /// Returns 0, 90, 180, or 270. Invalid SDK values produce
  /// [CPDFWebViewerErrorCode.invalidResult]. This is the reading-view rotation,
  /// not a PDF page metadata query.
  ///
  /// Completes when the SDK operation returns. Throws [StateError] if disposed
  /// or a document load is pending, and [CPDFWebViewerException] for SDK errors,
  /// unavailable capabilities, or timeouts. After a timeout, rebuild the reader;
  /// the underlying operation may still be running.
  ///
  /// example:
  /// ```dart
  /// CPDFReaderWidget(
  ///   document: CPDFWebDocumentSource.url('/documents/sample.pdf'),
  ///   onCreated: (controller) async {
  ///     final degrees = await controller.getViewRotation();
  ///     debugPrint('$degrees');
  ///   },
  /// )
  /// ```
  ///
  /// **Since:** 3.3.0
  Future<int> getViewRotation() => _runViewerOperation<int>(
        stage: CPDFWebViewerErrorStage.viewerOperation,
        message: 'Failed to read the view rotation.',
        operation: () {
          final quarterTurns = _docViewer.getRotation().toDartInt;
          if (quarterTurns < 0 || quarterTurns > 3) {
            throw const CPDFWebViewerException.details(
                code: CPDFWebViewerErrorCode.invalidResult,
                stage: CPDFWebViewerErrorStage.viewerOperation,
                message: 'Invalid reading-view rotation.');
          }
          return (quarterTurns * 90) % 360;
        },
      );

  /// Returns the current WebViewer zoom scale as a multiplier.
  ///
  /// For example, `1.0` represents 100%. Throws [CPDFWebViewerException] when
  /// WebViewer cannot provide the current scale.
  Future<double> getScale() => _runViewerOperation<double>(
        stage: CPDFWebViewerErrorStage.viewerOperation,
        message: 'Failed to read the WebViewer scale.',
        operation: () => _docViewer.getZoomLevel().toDartDouble,
      );

  /// Zooms in by 25% relative to the current zoom level.
  Future<void> zoomIn() => _runViewerOperation<void>(
        stage: CPDFWebViewerErrorStage.viewerOperation,
        message: 'Failed to zoom in WebViewer.',
        operation: () async {
          final zoom = _ui.getZoomLevel().toDartDouble;
          await _awaitMaybePromise(_ui.setZoomLevel((zoom * _zoomInStep).toJS));
        },
      );

  /// Zooms out by 20% relative to the current zoom level.
  Future<void> zoomOut() => _runViewerOperation<void>(
        stage: CPDFWebViewerErrorStage.viewerOperation,
        message: 'Failed to zoom out WebViewer.',
        operation: () async {
          final zoom = _ui.getZoomLevel().toDartDouble;
          await _awaitMaybePromise(
              _ui.setZoomLevel((zoom * _zoomOutStep).toJS));
        },
      );

  /// Returns the zero-based index of the currently visible PDF page.
  ///
  /// Throws [CPDFWebViewerException] when WebViewer cannot provide the current
  /// page. A transient non-positive WebViewer page number is reported as zero.
  Future<int> getCurrentPageIndex() => _runViewerOperation<int>(
        stage: CPDFWebViewerErrorStage.viewerOperation,
        message: 'Failed to read the current WebViewer page.',
        operation: () {
          final pageNumber = _docViewer.getCurrentPage().toDartInt;
          return pageNumber > 0 ? pageNumber - 1 : 0;
        },
      );

  /// Returns whether WebViewer reports unsaved changes to the current PDF.
  ///
  /// WebViewer 3.0.0 has no direct `isDocumentModified` equivalent, so the
  /// adapter aggregates user-driven `annotationChanged` events (imports
  /// excluded) since the last document load or accepted download request.
  /// This is an approximation: programmatic page or content edits are not counted.
  /// It does not check whether a browser download completed. Throws
  /// [CPDFWebViewerException] when the state cannot be read.
  Future<bool> hasChange() => _runViewerOperation<bool>(
        stage: CPDFWebViewerErrorStage.viewerOperation,
        message: 'Failed to read the WebViewer modification state.',
        operation: () => _hasUnsavedChanges,
      );

  /// Starts a full-document search and returns typed results.
  ///
  /// An empty [text] clears the current results. The returned list contains
  /// one item per match and can be navigated with [setActiveSearchResult],
  /// [previousSearchResult], and [nextSearchResult]. The search runs through
  /// WebViewer 3.0.0's `documentViewer.search` stream; the stream is always
  /// fully consumed before this Future completes.
  Future<List<CPDFWebSearchResult>> search(String text) async {
    _ensureActive();
    _resetSearchState();
    final generation = _searchGeneration;
    if (text.trim().isEmpty) {
      await clearSearchResults();
      return const <CPDFWebSearchResult>[];
    }
    try {
      return await _runViewerOperation<List<CPDFWebSearchResult>>(
        stage: CPDFWebViewerErrorStage.viewerOperation,
        message: 'Failed to search the WebViewer document.',
        operation: () async {
          final stream = _docViewer.search(
              text, 0.toJS, <String, Object?>{}.jsify() as JSObject);
          final payload = await _awaitMaybePromise(stream.getAll());
          if (_disposed || generation != _searchGeneration) {
            throw StateError(
                'The search was invalidated by a newer operation.');
          }
          final results = _parseSearchStreamResults(payload);
          _searchResultHandles
            ..clear()
            ..addAll(results.handles);
          _searchResults = results.values;
          _activeSearchResultIndex = results.values.isEmpty ? null : 0;
          return List<CPDFWebSearchResult>.unmodifiable(results.values);
        },
      );
    } catch (_) {
      if (generation == _searchGeneration) {
        _resetSearchState();
      }
      rethrow;
    }
  }

  /// Clears results from WebViewer's built-in search UI.
  Future<void> clearSearchResults() async {
    _ensureActive();
    _resetSearchState();
    await _runViewerOperation<void>(
      stage: CPDFWebViewerErrorStage.viewerOperation,
      message: 'Failed to clear WebViewer search results.',
      operation: () async {
        await _awaitMaybePromise(_docViewer.clearSearchResults());
      },
    );
  }

  /// Activates a result returned by the latest [search] call.
  Future<void> setActiveSearchResult(
    CPDFWebSearchResult result, {
    required int index,
  }) {
    if (index < 0 ||
        index >= _searchResults.length ||
        !identical(_searchResults[index], result)) {
      throw ArgumentError.value(
        index,
        'index',
        'Must identify this result in the latest search result list.',
      );
    }
    final handle = _searchResultHandles[result];
    if (handle == null) {
      throw ArgumentError.value(
        result,
        'result',
        'The result must come from this controller\'s latest search.',
      );
    }
    return _activateSearchResult(handle, index);
  }

  /// Activates the previous result, wrapping from first to last.
  Future<void> previousSearchResult() => _moveSearchResult(-1);

  /// Activates the next result, wrapping from last to first.
  Future<void> nextSearchResult() => _moveSearchResult(1);

  Future<void> _moveSearchResult(int direction) {
    if (_searchResults.isEmpty) {
      throw StateError('Search for text before navigating search results.');
    }
    final current = _activeSearchResultIndex ?? 0;
    final next =
        (current + direction + _searchResults.length) % _searchResults.length;
    return _activateSearchResult(
        _searchResultHandles[_searchResults[next]]!, next);
  }

  Future<void> _activateSearchResult(JSObject handle, int index) async {
    final generation = _searchGeneration;
    await _runViewerOperation<void>(
      stage: CPDFWebViewerErrorStage.viewerOperation,
      message: 'Failed to activate the WebViewer search result.',
      operation: () async {
        await _awaitMaybePromise(_docViewer.setActiveSearchResult(handle));
      },
    );
    if (!_disposed && generation == _searchGeneration) {
      _activeSearchResultIndex = index;
    }
  }

  /// Searches the document and returns typed text matches.
  ///
  /// [query] must not be empty. When [pageIndex] is provided, only that
  /// zero-based page is searched; otherwise WebViewer searches every page.
  /// This method returns data without opening or changing the built-in search
  /// panel. Match coordinates use the PDF page coordinate space.
  ///
  /// Throws [CPDFWebViewerException] when the runtime does not expose
  /// programmatic search or returns malformed result data.
  ///
  /// **Since:** 3.3.0
  Future<List<CPDFWebSearchResult>> searchText(
    String query, {
    int? pageIndex,
  }) async {
    _ensureActive();
    if (query.trim().isEmpty) {
      throw ArgumentError.value(query, 'query', 'Search query cannot be empty');
    }
    final generation = ++_textSearchGeneration;
    if (pageIndex != null) {
      final pageCount = await getPageCount();
      if (pageIndex < 0 || pageIndex >= pageCount) {
        throw RangeError.range(pageIndex, 0, pageCount - 1, 'pageIndex');
      }
    }

    try {
      return await _runViewerOperation<List<CPDFWebSearchResult>>(
        stage: CPDFWebViewerErrorStage.viewerOperation,
        message: 'Failed to search text in the WebViewer document.',
        operation: () async {
          if (generation != _textSearchGeneration) {
            throw StateError(
                'The text search was superseded before execution.');
          }
          final searchOptions = pageIndex == null
              ? <String, Object?>{}.jsify() as JSObject
              : <String, Object?>{
                  'startPage': pageIndex + 1,
                  'endPage': pageIndex + 1,
                }.jsify() as JSObject;
          final stream = _docViewer.search(query, 0.toJS, searchOptions);
          final payload = await _awaitMaybePromise(stream.getAll());
          if (_disposed || generation != _textSearchGeneration) {
            throw StateError(
                'The text search no longer belongs to this document.');
          }
          final results = _parseSearchStreamResults(payload).values;
          for (final result in results) {
            _textResultGenerations[result] = generation;
          }
          return results;
        },
      );
    } catch (_) {
      if (generation == _textSearchGeneration) {
        _textSearchGeneration++;
      }
      rethrow;
    }
  }

  /// Activates a typed match in WebViewer's built-in search highlights.
  ///
  /// [result] must be one of the values returned by the most recent [search]
  /// call. That call is the one that registers `SearchResult` handles with the
  /// document viewer, which is what the runtime needs in order to center the
  /// match and move the active highlight.
  ///
  /// Results produced by [searchText] cannot be activated: that path reads text
  /// through the document object and renders its own overlays, so it never
  /// creates a viewer-side handle. Load the same query with [search] first when
  /// the built-in highlight layer has to be driven.
  ///
  /// Throws [ArgumentError] when the result query is empty. Throws
  /// [CPDFWebViewerException] when [result] does not belong to the current
  /// built-in search result set.
  ///
  /// **Since:** 3.3.0
  Future<void> selectSearchResult(CPDFWebSearchResult result) async {
    _ensureActive();
    if (result.query.trim().isEmpty) {
      throw ArgumentError.value(
        result.query,
        'result',
        'Search result query cannot be empty',
      );
    }
    await _runViewerOperation<void>(
      stage: CPDFWebViewerErrorStage.viewerOperation,
      message: 'Failed to select the WebViewer search result.',
      operation: () async {
        final handle = _searchResultHandles[result];
        if (handle != null) {
          await _awaitMaybePromise(_docViewer.displaySearchResult(handle));
          return;
        }
        if (_textResultGenerations[result] == _textSearchGeneration) {
          _throwInvalidSearchResult(
            'Results from searchText cannot be activated. Call search() with '
            'the same query and pass one of its results.',
            result.query,
          );
        }
        _throwInvalidSearchResult(
          'The selected result is not present in the current built-in search.',
          <String, Object?>{
            'pageIndex': result.pageIndex,
            'pageResultIndex': result.pageResultIndex,
            'query': result.query,
          },
        );
      },
    );
  }

  /// Sets how PDF pages are arranged in the WebViewer viewport.
  ///
  /// [mode] supports single-page, double-page, and book layouts
  /// (`UI.LayoutMode`). This changes only the current Viewer state and does
  /// not modify the PDF document.
  ///
  /// **Since:** 3.3.0
  Future<void> setSpreadMode(CPDFWebSpreadMode mode) =>
      _runViewerOperation<void>(
        stage: CPDFWebViewerErrorStage.viewerOperation,
        message: 'Failed to change the WebViewer spread mode.',
        operation: () async {
          await _awaitMaybePromise(
            _ui.setLayoutMode(_spreadModeValue(mode)),
          );
        },
      );

  /// Sets the direction used to scroll between PDF pages.
  ///
  /// **Since:** 3.3.0
  Future<void> setScrollMode(CPDFWebScrollMode mode) =>
      _runViewerOperation<void>(
        stage: CPDFWebViewerErrorStage.viewerOperation,
        message: 'Failed to change the WebViewer scroll mode.',
        operation: () async {
          await _awaitMaybePromise(
            _ui.setScrollMode(_scrollModeValue(mode)),
          );
        },
      );

  /// Changes the language of WebViewer's built-in user interface.
  ///
  /// This does not translate PDF page content.
  ///
  /// **Since:** 3.3.0
  Future<void> setLanguage(CPDFWebLanguage language) =>
      _runViewerOperation<void>(
        stage: CPDFWebViewerErrorStage.viewerOperation,
        message: 'Failed to change the WebViewer language.',
        operation: () async {
          await _awaitMaybePromise(_ui.setLanguage(_languageValue(language)));
        },
      );

  /// Enables or disables WebViewer's view-only interaction mode.
  ///
  /// Read-only mode prevents editing through WebViewer UI. It does not change
  /// PDF permissions or encrypt the document.
  ///
  /// **Since:** 3.3.0
  Future<void> setReadOnly(bool readOnly) => _runViewerOperation<void>(
        stage: CPDFWebViewerErrorStage.viewerOperation,
        message: 'Failed to change the WebViewer read-only mode.',
        operation: () async {
          await _awaitMaybePromise(
              readOnly ? _ui.enableViewOnlyMode() : _ui.disableViewOnlyMode());
          _readOnlyState = readOnly;
        },
      );

  /// Sets the default and active search result highlight colors.
  Future<void> setSearchHighlightColors({
    required String searchResult,
    required String activeSearchResult,
  }) =>
      _runViewerOperation<void>(
        stage: CPDFWebViewerErrorStage.viewerOperation,
        message: 'Failed to change search highlight colors.',
        operation: () async {
          _requireFunction(_docViewer, 'setSearchHighlightColors');
          await _awaitMaybePromise(_docViewer.callMethod<JSAny?>(
              'setSearchHighlightColors'.toJS,
              <String, String>{
                'searchResult': searchResult,
                'activeSearchResult': activeSearchResult,
              }.jsify()));
        },
      );

  /// Returns whether WebViewer's view-only interaction mode is enabled.
  ///
  /// The state is tracked by the adapter because WebViewer 3.0.0 provides no
  /// equivalent read-back (`getViewOnlyWhitelist` has different semantics).
  ///
  /// **Since:** 3.3.0
  Future<bool> isReadOnly() => _runViewerOperation<bool>(
        stage: CPDFWebViewerErrorStage.viewerOperation,
        message: 'Failed to read the WebViewer read-only mode.',
        operation: () => _readOnlyState,
      );

  /// Switches WebViewer to a built-in toolbar group.
  ///
  /// **Since:** 3.3.0
  Future<void> setToolbarGroup(CPDFWebToolbarGroup group) =>
      _runViewerOperation<void>(
        stage: CPDFWebViewerErrorStage.viewerOperation,
        message: 'Failed to switch the WebViewer toolbar group.',
        operation: () async {
          await _awaitMaybePromise(
            _ui.setToolbarGroup(_toolbarGroupValue(group)),
          );
        },
      );

  /// Opens the built-in left panel and selects [sidebar].
  ///
  /// This controls WebViewer's built-in UI. It does not return thumbnail,
  /// outline, annotation, or search data to Dart.
  ///
  /// **Since:** 3.3.0
  Future<void> showSidebar(CPDFWebSidebar sidebar) => _runViewerOperation<void>(
        stage: CPDFWebViewerErrorStage.viewerOperation,
        message: 'Failed to open the WebViewer sidebar.',
        operation: () async {
          final target = _sidebarValue(sidebar);
          await _awaitMaybePromise(
              _ui.openElements(<JSString>[target.panel.toJS].toJS));
          await _awaitMaybePromise(_ui.setActiveTabInPanel(<String, Object?>{
            'tabPanel': target.panel,
            'tabName': target.tab,
          }.jsify() as JSObject));
        },
      );

  /// Closes the built-in panel containing [sidebar].
  ///
  /// **Since:** 3.3.0
  Future<void> hideSidebar(CPDFWebSidebar sidebar) => _runViewerOperation<void>(
        stage: CPDFWebViewerErrorStage.viewerOperation,
        message: 'Failed to close the WebViewer sidebar.',
        operation: () async {
          final target = _sidebarValue(sidebar);
          await _awaitMaybePromise(
              _ui.closeElements(<JSString>[target.panel.toJS].toJS));
        },
      );

  /// Returns whether the built-in panel containing [sidebar] is open.
  ///
  /// **Since:** 3.3.0
  Future<bool> isSidebarOpen(CPDFWebSidebar sidebar) =>
      _runViewerOperation<bool>(
        stage: CPDFWebViewerErrorStage.viewerOperation,
        message: 'Failed to read the WebViewer sidebar state.',
        operation: () async {
          final target = _sidebarValue(sidebar);
          final value = await _awaitMaybePromise(
            _ui.isElementOpen(target.panel),
          );
          if (value?.isA<JSBoolean>() ?? false) {
            return (value as JSBoolean).toDart;
          }
          throw CPDFWebViewerException.details(
            code: CPDFWebViewerErrorCode.invalidResult,
            stage: CPDFWebViewerErrorStage.viewerOperation,
            message: 'WebViewer returned an invalid sidebar state.',
            cause: value?.dartify(),
          );
        },
      );

  /// Returns the typed tools exposed by the current WebViewer runtime.
  ///
  /// The returned set preserves [CPDFWebViewerTool.values] order and excludes
  /// values whose runtime name is not part of `Core.Tools.ToolNames`. A listed
  /// tool can still be rejected when the current license, document
  /// permissions, or read-only state disallows it.
  ///
  /// **Since:** 3.3.0
  Future<Set<CPDFWebViewerTool>> getAvailableViewerTools() async {
    final toolNames = await _runViewerOperation<Set<String>>(
      stage: CPDFWebViewerErrorStage.viewerOperation,
      message: 'Failed to read the WebViewer tool map.',
      operation: _readRuntimeToolNames,
    );
    return Set<CPDFWebViewerTool>.unmodifiable(
      CPDFWebViewerTool.values.where(
        (tool) => toolNames.contains(_viewerToolValue(tool)),
      ),
    );
  }

  /// Activates a typed built-in WebViewer interaction tool.
  ///
  /// All accepted values are listed by [CPDFWebViewerTool]. Use
  /// [getAvailableViewerTools] to discover which values the current runtime
  /// exposes, and [clearViewerTool] to return to viewing mode. The operation can
  /// still fail when the current license or document permissions reject a tool.
  ///
  /// Use [setTool] only for runtime-specific tools that are not represented by
  /// [CPDFWebViewerTool].
  ///
  /// **Since:** 3.3.0
  Future<void> setViewerTool(CPDFWebViewerTool tool) =>
      _runViewerOperation<void>(
        stage: CPDFWebViewerErrorStage.viewerOperation,
        message: 'Failed to activate the WebViewer tool.',
        operation: () async {
          final toolName = _viewerToolValue(tool);
          final toolNames = await _readRuntimeToolNames();
          if (!toolNames.contains(toolName)) {
            throw CPDFWebViewerException.details(
              code: CPDFWebViewerErrorCode.capabilityUnavailable,
              stage: CPDFWebViewerErrorStage.viewerOperation,
              message: 'This WebViewer runtime does not expose the requested '
                  'tool.',
              cause: toolNames,
            );
          }
          await _awaitMaybePromise(_ui.setToolMode(toolName));
        },
      );

  /// Clears the active interaction tool and returns to viewing mode.
  ///
  /// This activates the `Pan` tool (`Core.Tools.ToolNames.PAN`), which drags
  /// the view without editing.
  ///
  /// **Since:** 3.3.0
  Future<void> clearViewerTool() => _runViewerOperation<void>(
        stage: CPDFWebViewerErrorStage.viewerOperation,
        message: 'Failed to return WebViewer to viewing mode.',
        operation: () async {
          await _awaitMaybePromise(_ui.setToolMode('Pan'));
        },
      );

  /// Activates a WebViewer tool by its runtime name.
  ///
  /// An empty string restores the pan (viewing) tool. Prefer
  /// [setViewerTool] for verified tools. This low-level pass-through method
  /// cannot validate whether [toolName] is stable across runtime versions.
  Future<void> setTool(String toolName) async {
    _ensureActive();
    if (toolName.isNotEmpty && toolName.trim().isEmpty) {
      throw ArgumentError.value(
          toolName, 'toolName', 'Tool name cannot contain only whitespace');
    }
    await _runViewerOperation<void>(
      stage: CPDFWebViewerErrorStage.viewerOperation,
      message: 'Failed to activate the WebViewer tool.',
      operation: () async {
        await _awaitMaybePromise(
            _ui.setToolMode(toolName.isEmpty ? 'Pan' : toolName));
      },
    );
  }

  Future<Set<String>> _readRuntimeToolNames() async {
    final toolsObject = _core.toolsOrNull;
    if (toolsObject == null) {
      throw const CPDFWebViewerException.details(
        code: CPDFWebViewerErrorCode.capabilityUnavailable,
        stage: CPDFWebViewerErrorStage.viewerOperation,
        message: 'This WebViewer runtime does not expose Core.Tools.',
      );
    }
    final toolNamesObject = _WebTools._(toolsObject).toolNamesOrNull;
    if (toolNamesObject == null) {
      throw const CPDFWebViewerException.details(
        code: CPDFWebViewerErrorCode.capabilityUnavailable,
        stage: CPDFWebViewerErrorStage.viewerOperation,
        message: 'This WebViewer runtime does not expose '
            'Core.Tools.ToolNames.',
      );
    }
    // `globalContext.callMethod('Object', 'values', map)` would evaluate to
    // `Object('values', map)`; the static method has to be looked up on the
    // constructor object first.
    final objectConstructor =
        globalContext.getProperty<JSObject>('Object'.toJS);
    final names = objectConstructor.callMethod<JSAny?>(
      'values'.toJS,
      toolNamesObject,
    );
    final values =
        _readSearchArray(names, 'WebViewer returned an invalid tool map.');
    final toolNames = <String>{};
    for (final value in values) {
      if (value == null || !value.isA<JSString>()) {
        throw CPDFWebViewerException.details(
          code: CPDFWebViewerErrorCode.invalidResult,
          stage: CPDFWebViewerErrorStage.viewerOperation,
          message: 'WebViewer returned an invalid tool map.',
          cause: names?.dartify(),
        );
      }
      toolNames.add((value as JSString).toDart);
    }
    return Set<String>.unmodifiable(toolNames);
  }

  /// Exports the current PDF as a defensive byte copy.
  ///
  /// The bytes are produced by the loaded document's `getFileData` with
  /// annotations included. The Future completes with PDF bytes and does not
  /// write a file, start a browser download, or reset modification state.
  Future<Uint8List> exportPdf({bool saveAs = false}) async {
    return _runViewerOperation<Uint8List>(
      stage: CPDFWebViewerErrorStage.documentExport,
      message: 'Failed to export the WebViewer document.',
      operation: () async {
        final document = _requireDocument();
        final options = <String, Object?>{
          'includeAnnotations': true,
        }.jsify() as JSObject;
        final value = await _awaitMaybePromise(
            document.callMethod<JSAny?>('getFileData'.toJS, options));
        final bytes = _copyBytePayload(value);
        if (bytes != null) {
          return bytes;
        }
        throw CPDFWebViewerException.details(
          code: CPDFWebViewerErrorCode.invalidResult,
          stage: CPDFWebViewerErrorStage.documentExport,
          message: 'WebViewer returned an unsupported PDF byte '
              'representation.',
          cause: 'Unexpected export type: ${value?.dartify()?.runtimeType}',
        );
      },
    );
  }

  /// Requests WebViewer's browser download flow.
  ///
  /// Call this from a direct user interaction so the browser can allow the
  /// download. Completion means the request was handed to WebViewer; browsers
  /// do not report whether the user saved, blocked, or cancelled the file.
  Future<void> download() => _runViewerOperation<void>(
        stage: CPDFWebViewerErrorStage.documentDownload,
        message: 'Failed to download the WebViewer document.',
        operation: () async {
          await _awaitMaybePromise(_ui.downloadPdf(null));
          if (!_disposed) {
            _hasUnsavedChanges = false;
          }
        },
      );

  /// Opens a WebViewer UI element by its runtime data-element identifier.
  ///
  /// This is the raw compatibility method. For built-in controls, prefer
  /// [openViewerElement] or [openViewerPanel]. For custom panels created by
  /// [setTextPanel], pass the generated `flutter-panel-$id` string here.
  /// Empty identifiers are rejected with [ArgumentError].
  Future<void> openElement(String dataElement) {
    if (dataElement.trim().isEmpty) {
      throw ArgumentError.value(
        dataElement,
        'dataElement',
        'Viewer element identifier cannot be empty.',
      );
    }
    return _runViewerOperation<void>(
      stage: CPDFWebViewerErrorStage.viewerOperation,
      message: 'Failed to open the WebViewer UI element.',
      operation: () async {
        await _awaitMaybePromise(
            _ui.openElements(<JSString>[dataElement.toJS].toJS));
      },
    );
  }

  /// Closes a WebViewer UI element by its runtime data-element identifier.
  ///
  /// This is the raw compatibility method. For built-in controls, prefer
  /// [closeViewerElement] or [closeViewerPanel]. For custom panels created by
  /// [setTextPanel], pass the generated `flutter-panel-$id` string here.
  /// Empty identifiers are rejected with [ArgumentError].
  Future<void> closeElement(String dataElement) {
    if (dataElement.trim().isEmpty) {
      throw ArgumentError.value(
        dataElement,
        'dataElement',
        'Viewer element identifier cannot be empty.',
      );
    }
    return _runViewerOperation<void>(
      stage: CPDFWebViewerErrorStage.viewerOperation,
      message: 'Failed to close the WebViewer UI element.',
      operation: () async {
        await _awaitMaybePromise(
            _ui.closeElements(<JSString>[dataElement.toJS].toJS));
      },
    );
  }

  /// Opens a verified built-in WebViewer UI element.
  ///
  /// Use [openElement] only for custom or runtime-specific identifiers.
  ///
  /// **Since:** 3.3.0
  Future<void> openViewerElement(CPDFWebViewerElement element) =>
      openElement(element.runtimeName);

  /// Closes a verified built-in WebViewer UI element.
  ///
  /// Use [closeElement] only for custom or runtime-specific identifiers.
  ///
  /// **Since:** 3.3.0
  Future<void> closeViewerElement(CPDFWebViewerElement element) =>
      closeElement(element.runtimeName);

  /// Opens a verified built-in WebViewer panel.
  ///
  /// **Since:** 3.3.0
  Future<void> openViewerPanel(CPDFWebViewerPanel panel) =>
      openElement(panel.runtimeName);

  /// Closes a verified built-in WebViewer panel.
  ///
  /// **Since:** 3.3.0
  Future<void> closeViewerPanel(CPDFWebViewerPanel panel) =>
      closeElement(panel.runtimeName);

  /// Selects a verified tab inside a WebViewer panel.
  ///
  /// The panel must support the requested tab in the current runtime. This
  /// operation does not open the panel; call [openViewerPanel] first when
  /// necessary. Use [showSidebar] for the standard sidebar combinations.
  ///
  /// **Since:** 3.3.0
  Future<void> setViewerPanelTab(
    CPDFWebViewerPanel panel,
    CPDFWebViewerTab tab,
  ) =>
      _runViewerOperation<void>(
        stage: CPDFWebViewerErrorStage.viewerOperation,
        message: 'Failed to select the WebViewer panel tab.',
        operation: () async {
          await _awaitMaybePromise(_ui.setActiveTabInPanel(
            <String, Object?>{
              'tabPanel': panel.runtimeName,
              'tabName': tab.runtimeName,
            }.jsify() as JSObject,
          ));
        },
      );

  /// Requests the browser print flow through the viewer UI.
  ///
  /// Call this from a direct user interaction. Completion means WebViewer
  /// accepted the request; it cannot determine whether the user printed or
  /// cancelled the browser dialog.
  Future<void> printDocument() async {
    await _runViewerOperation<void>(
      stage: CPDFWebViewerErrorStage.documentPrinting,
      message: 'Failed to print the WebViewer document.',
      operation: () async {
        await _awaitMaybePromise(_ui.print());
      },
    );
  }

  /// Loads another PDF into the existing WebViewer instance.
  /// Pending SDK operations finish before replacement starts. If one times
  /// out, recreate the Viewer instead of risking a late write to the new PDF.
  ///
  /// If [cancellationSignal] completes first, the pending load stops waiting
  /// and completes with an exception. If the Web SDK call had already started,
  /// recreate the Viewer before loading another document because the runtime
  /// cannot cancel the late JavaScript operation safely.
  ///
  /// Every failure — including invalid arguments and an already-disposed
  /// controller — is reported through the returned Future, so callers can
  /// always use `await` or `expectLater`.
  Future<void> loadDocument(
    CPDFWebDocumentSource source, {
    Duration? timeout,
    Future<void>? cancellationSignal,
  }) async {
    _ensureActive();
    _ensureDocumentLoadReady();
    source.validate();
    final effectiveTimeout = timeout ?? _defaultLoadTimeout;
    if (effectiveTimeout <= Duration.zero) {
      throw ArgumentError.value(
        effectiveTimeout,
        'timeout',
        'Load timeout must be greater than zero',
      );
    }

    _resetSearchState();
    _documentGeneration++;
    final previousOperations = _operationsIdle?.future;
    _pendingDocumentLoads++;
    final operation = _loadTail.then<void>((_) async {
      try {
        if (previousOperations != null) {
          await previousOperations;
        }
        await _loadDocumentNow(
          source,
          effectiveTimeout,
          cancellationSignal,
        );
      } finally {
        _pendingDocumentLoads--;
      }
    });
    _loadTail = operation.then<void>(
      (_) {},
      onError: (Object _, StackTrace __) {},
    );
    return operation;
  }

  Future<void> _loadDocumentNow(
    CPDFWebDocumentSource source,
    Duration timeout,
    Future<void>? cancellationSignal,
  ) async {
    _ensureActive();
    _ensureDocumentLoadReady();
    final ui = _ui;
    final JSAny document;
    final Map<String, Object?> options;
    switch (source.type) {
      case CPDFWebDocumentSourceType.url:
        document = source.url!.toJS;
        options = const <String, Object?>{};
        break;
      case CPDFWebDocumentSourceType.bytes:
        document = source.data!.toJS;
        options = <String, Object?>{'filename': source.fileName};
        break;
    }
    // `Core.documentViewer.loadDocument` cannot be rolled back, so a load that
    // was abandoned mid-flight leaves the viewer in an unknown state and later
    // loads must be rejected. A cancellation that arrives before the SDK call
    // is even dispatched leaves the viewer untouched and stays retryable.
    var started = false;
    try {
      await _awaitOperation<void>(
        () async {
          await _awaitMaybePromise(
              ui.loadDocument(document, options.jsify() as JSObject));
          final viewer = _docViewer as JSObject;
          if (viewer
                  .getProperty<JSAny?>('getAnnotationsLoadedPromise'.toJS)
                  ?.typeofEquals('function') ==
              true) {
            await _awaitMaybePromise(
                viewer.callMethod<JSAny?>('getAnnotationsLoadedPromise'.toJS));
          }
        },
        timeout: timeout,
        stage: CPDFWebViewerErrorStage.documentLoading,
        timeoutMessage: 'Timed out while loading the PDF document after '
            '${timeout.inSeconds} seconds.',
        cancellationSignal: cancellationSignal,
        onStarted: () => started = true,
      );
      _hasUnsavedChanges = false;
    } on CPDFWebViewerException catch (error) {
      if (started &&
          (error.code == CPDFWebViewerErrorCode.operationCancelled ||
              error.code == CPDFWebViewerErrorCode.operationTimedOut)) {
        _documentLoadUncertain = true;
      }
      if (!_initialLoadInProgress) {
        _notifyError(error);
      }
      rethrow;
    } catch (error, stackTrace) {
      final exception = _mapRuntimeError(
        error,
        stage: CPDFWebViewerErrorStage.documentLoading,
        fallbackCode: CPDFWebViewerErrorCode.documentLoadFailed,
        fallbackMessage: 'Failed to load the PDF document.',
      ) as CPDFWebViewerException;
      if (!_initialLoadInProgress) {
        _notifyError(exception);
      }
      Error.throwWithStackTrace(exception, stackTrace);
    }
  }

  void _ensureDocumentLoadReady() {
    if (_documentLoadUncertain) {
      throw const CPDFWebViewerException.details(
        code: CPDFWebViewerErrorCode.operationFailed,
        stage: CPDFWebViewerErrorStage.documentLoading,
        message: 'A previous WebViewer operation did not finish safely. '
            'Recreate the WebViewer before continuing.',
      );
    }
  }

  void _registerLifecycleListeners({
    CPDFWebPageChangedCallback? onPageChanged,
    CPDFWebScaleChangedCallback? onScaleChanged,
    VoidCallback? onTextSelected,
    VoidCallback? onDocumentLoaded,
  }) {
    _addEvent('zoomUpdated', (JSAny? payload) {
      if (_disposed ||
          _documentLoadUncertain ||
          payload == null ||
          !payload.isA<JSNumber>()) {
        return;
      }
      final value = (payload as JSNumber).toDartDouble;
      if (value.isFinite && value > 0) {
        onScaleChanged?.call(value);
        _emitCommonEvent(CPDFReaderScaleChangedEvent(value));
      }
    });
    if (onTextSelected != null) {
      _addEvent3('textSelected', (JSAny? quads, JSAny? text, JSAny? page) {
        if (!_disposed &&
            !_documentLoadUncertain &&
            _pendingDocumentLoads == 0 &&
            text != null &&
            text.isA<JSString>() &&
            (text as JSString).toDart.isNotEmpty) {
          onTextSelected();
        }
      });
    }
    _addVoidEvent('documentLoaded', () {
      if (!_disposed && !_documentLoadUncertain) {
        _documentGeneration++;
        _hasUnsavedChanges = false;
        _resetSearchState();
        _emitCommonEvent(const CPDFReaderDocumentChangedEvent());
        onDocumentLoaded?.call();
      }
    });
    _addEvent('pageNumberUpdated', (JSAny? payload) {
      if (_disposed || _documentLoadUncertain) {
        return;
      }
      final pageNumber = _readPageNumber(payload);
      if (pageNumber != null && pageNumber > 0) {
        onPageChanged?.call(pageNumber - 1);
        _emitCommonEvent(CPDFReaderPageChangedEvent(pageNumber - 1));
      }
    });
    _trackUnsavedChanges();
  }

  /// Tracks user-driven annotation changes to approximate
  /// `hasChange()`. Imports (loaded or XFDF) do not count as user edits.
  void _trackUnsavedChanges() {
    try {
      final manager = _docViewer.getAnnotationManager();
      final listener = ((JSAny? annotations, JSAny? action, JSAny? info) {
        if (_disposed || _documentLoadUncertain) {
          return;
        }
        var imported = false;
        if (info != null && info.isA<JSObject>()) {
          final flag = (info as JSObject).getProperty<JSAny?>('imported'.toJS);
          imported = flag != null && flag.isA<JSBoolean>()
              ? (flag as JSBoolean).toDart
              : false;
        }
        if (!imported) {
          _hasUnsavedChanges = true;
        }
      }).toJS;
      _annotationListener = listener;
      manager.addEventListener('annotationChanged'.toJS, listener);
    } catch (_) {
      // The annotation manager may be unavailable in stripped runtimes; the
      // unsaved-changes approximation stays false in that case.
    }
  }

  JSFunction? _annotationListener;

  // Zero-argument SDK events must not be wrapped in a callback requiring a
  // payload: JavaScript invokes these listeners with no arguments.
  void _addVoidEvent(String eventName, VoidCallback callback) {
    final listener = callback.toJS;
    _eventListeners[eventName] = listener;
    _docViewer.addEventListener(eventName.toJS, listener);
  }

  void _addEvent(String eventName, void Function(JSAny?) callback) {
    final listener = callback.toJS;
    _eventListeners[eventName] = listener;
    _docViewer.addEventListener(eventName.toJS, listener);
  }

  void _addEvent3(
    String eventName,
    void Function(JSAny?, JSAny?, JSAny?) callback,
  ) {
    final listener = callback.toJS;
    _eventListeners[eventName] = listener;
    _docViewer.addEventListener(eventName.toJS, listener);
  }

  void _notifyError(CPDFWebViewerException exception) {
    final callback = _onError;
    if (callback == null) {
      return;
    }
    try {
      callback(exception);
    } catch (error, stackTrace) {
      final zone = Zone.current;
      zone.scheduleMicrotask(() {
        zone.handleUncaughtError(error, stackTrace);
      });
    }
  }

  int? _readPageNumber(JSAny? payload) {
    if (payload == null) {
      return null;
    }
    if (payload.typeofEquals('number')) {
      return (payload as JSNumber).toDartInt;
    }
    if (payload.typeofEquals('object')) {
      final object = payload as JSObject;
      if (object.hasProperty('pageNumber'.toJS).toDart) {
        return object.getProperty<JSNumber>('pageNumber'.toJS).toDartInt;
      }
    }
    return null;
  }

  Future<void> _applyInitialConfiguration(
    CPDFWebViewerConfiguration configuration,
  ) async {
    final language = configuration.initialLanguage;
    if (language != null) {
      await setLanguage(language);
    }
    final spreadMode = configuration.initialSpreadMode;
    if (spreadMode != null) {
      await setSpreadMode(spreadMode);
    }
    final scrollMode = configuration.initialScrollMode;
    if (scrollMode != null) {
      await setScrollMode(scrollMode);
    }
    final toolbarGroup = configuration.initialToolbarGroup;
    if (toolbarGroup != null) {
      await setToolbarGroup(toolbarGroup);
    }
    final viewerTool = configuration.initialViewerTool;
    if (viewerTool != null) {
      await setViewerTool(viewerTool);
    }
    final readOnly = configuration.initialReadOnly;
    if (readOnly != null) {
      await setReadOnly(readOnly);
    }
    final sidebar = configuration.initialSidebar;
    if (sidebar != null) {
      await showSidebar(sidebar);
    }
  }

  String _spreadModeValue(CPDFWebSpreadMode mode) => switch (mode) {
        CPDFWebSpreadMode.singlePage => 'Single',
        CPDFWebSpreadMode.doublePage => 'Facing',
        CPDFWebSpreadMode.book => 'CoverFacing',
      };

  String _scrollModeValue(CPDFWebScrollMode mode) => switch (mode) {
        CPDFWebScrollMode.vertical => 'Vertical',
        CPDFWebScrollMode.horizontal => 'Horizontal',
      };

  String _languageValue(CPDFWebLanguage language) => switch (language) {
        CPDFWebLanguage.en => 'en',
        CPDFWebLanguage.zhCN => 'zh-CN',
        CPDFWebLanguage.zhTW => 'zh-TW',
        CPDFWebLanguage.th => 'th',
        CPDFWebLanguage.fr => 'fr',
        CPDFWebLanguage.ja => 'ja',
      };

  String _toolbarGroupValue(CPDFWebToolbarGroup group) => switch (group) {
        CPDFWebToolbarGroup.view => 'toolbarGroup-View',
        CPDFWebToolbarGroup.annotations => 'toolbarGroup-Annotate',
        CPDFWebToolbarGroup.forms => 'toolbarGroup-Forms',
        CPDFWebToolbarGroup.signatures => 'toolbarGroup-FillAndSign',
        CPDFWebToolbarGroup.measure => 'toolbarGroup-Measure',
        CPDFWebToolbarGroup.editText => 'toolbarGroup-EditText',
        CPDFWebToolbarGroup.redact => 'toolbarGroup-Redact',
        CPDFWebToolbarGroup.security => 'toolbarGroup-Security',
        CPDFWebToolbarGroup.compare => 'toolbarGroup-Compare',
        CPDFWebToolbarGroup.document => 'toolbarGroup-Document',
        CPDFWebToolbarGroup.separation => 'toolbarGroup-Separation',
      };

  ({String panel, String tab}) _sidebarValue(CPDFWebSidebar sidebar) =>
      switch (sidebar) {
        CPDFWebSidebar.thumbnails => (
            panel: 'tabPanel',
            tab: 'thumbnailsPanel'
          ),
        CPDFWebSidebar.outline => (panel: 'tabPanel', tab: 'outlinesPanel'),
        CPDFWebSidebar.annotations => (panel: 'tabPanel', tab: 'notesPanel'),
        CPDFWebSidebar.search => (panel: 'tabPanel', tab: 'searchPanel'),
      };

  String _viewerToolValue(CPDFWebViewerTool tool) => switch (tool) {
        CPDFWebViewerTool.textSelection => 'TextSelect',
        CPDFWebViewerTool.highlight => 'AnnotationCreateTextHighlight',
        CPDFWebViewerTool.underline => 'AnnotationCreateTextUnderline',
        CPDFWebViewerTool.squiggly => 'AnnotationCreateTextSquiggly',
        CPDFWebViewerTool.strikeout => 'AnnotationCreateTextStrikeout',
        CPDFWebViewerTool.ink => 'AnnotationCreateFreeHand',
        CPDFWebViewerTool.ellipse => 'AnnotationCreateEllipse',
        CPDFWebViewerTool.arc => 'AnnotationCreateArc',
        CPDFWebViewerTool.rectangle => 'AnnotationCreateRectangle',
        CPDFWebViewerTool.polygon => 'AnnotationCreatePolygon',
        CPDFWebViewerTool.cloud => 'AnnotationCreatePolygonCloud',
        CPDFWebViewerTool.polyline => 'AnnotationCreatePolyline',
        CPDFWebViewerTool.arrow => 'AnnotationCreateArrow',
        CPDFWebViewerTool.line => 'AnnotationCreateLine',
        CPDFWebViewerTool.freeText => 'AnnotationCreateFreeText',
        CPDFWebViewerTool.callout => 'AnnotationCreateCallout',
        CPDFWebViewerTool.image => 'AnnotationCreateStamp',
        CPDFWebViewerTool.link => 'AnnotationCreateLink',
        CPDFWebViewerTool.lineMeasurement =>
          'AnnotationCreateDistanceMeasurement',
        CPDFWebViewerTool.polylineMeasurement =>
          'AnnotationCreatePerimeterMeasurement',
        CPDFWebViewerTool.curveMeasurement =>
          'AnnotationCreateCurveMeasurement',
        CPDFWebViewerTool.arcMeasurement => 'AnnotationCreateArcMeasurement',
        CPDFWebViewerTool.ellipseMeasurement =>
          'AnnotationCreateEllipseMeasurement',
        CPDFWebViewerTool.rectangleMeasurement =>
          'AnnotationCreateRectangularAreaMeasurement',
        CPDFWebViewerTool.polygonMeasurement =>
          'AnnotationCreateAreaMeasurement',
        CPDFWebViewerTool.eraser => 'AnnotationEraserTool',
        CPDFWebViewerTool.textField => 'TextFormFieldCreateTool',
        CPDFWebViewerTool.checkbox => 'CheckBoxFormFieldCreateTool',
        CPDFWebViewerTool.radioButton => 'RadioButtonFormFieldCreateTool',
        CPDFWebViewerTool.listBox => 'ListBoxFormFieldCreateTool',
        CPDFWebViewerTool.comboBox => 'ComboBoxFormFieldCreateTool',
        CPDFWebViewerTool.pushButton => 'PushButtonFormFieldCreateTool',
        CPDFWebViewerTool.signatureField => 'SignatureFormFieldCreateTool',
        CPDFWebViewerTool.digitalSignature => 'addDigitalSign',
        CPDFWebViewerTool.electronicSignature => 'AnnotationCreateSignature',
      };

  JSObject _requireDocument() {
    final document = _docViewer.getDocument();
    if (document == null) {
      throw const CPDFWebViewerException.details(
        code: CPDFWebViewerErrorCode.capabilityUnavailable,
        stage: CPDFWebViewerErrorStage.viewerOperation,
        message: 'No document is loaded in the WebViewer.',
      );
    }
    return document;
  }

  ({
    List<CPDFWebSearchResult> values,
    Map<CPDFWebSearchResult, JSObject> handles,
  }) _parseSearchStreamResults(JSAny? value) {
    if (value == null) {
      return (
        values: <CPDFWebSearchResult>[],
        handles: <CPDFWebSearchResult, JSObject>{},
      );
    }
    final rawResults = _readSearchArray(
      value,
      'WebViewer returned a non-list search result.',
    );
    final results = <CPDFWebSearchResult>[];
    final handles = <CPDFWebSearchResult, JSObject>{};
    final pageResultCounts = <int, int>{};
    for (final rawResult in rawResults) {
      final object = _readSearchObject(
        rawResult,
        'WebViewer returned an invalid search result item.',
      );
      final pageNumber = _readSearchInteger(object, 'pageNum');
      if (pageNumber < 1) {
        _throwInvalidSearchResult(
          'WebViewer returned an invalid search result page number.',
          rawResult?.dartify(),
        );
      }
      final content = object.hasProperty('ambientStr'.toJS).toDart
          ? _readSearchString(object, 'ambientStr')
          : null;
      final query = object.hasProperty('resultStr'.toJS).toDart
          ? _readSearchString(object, 'resultStr')
          : null;
      final pageResultIndex = pageResultCounts.update(
        pageNumber,
        (count) => count + 1,
        ifAbsent: () => 0,
      );
      final result = CPDFWebSearchResult(
        pageIndex: pageNumber - 1,
        quads: _readSearchArray(
          object.getProperty<JSAny?>('quads'.toJS),
          'WebViewer returned invalid search result fields.',
        ).map<CPDFWebTextQuad>(_parseSearchQuad).toList(),
        content: content ?? '',
        pageResultIndex: pageResultIndex,
        query: query ?? '',
      );
      results.add(result);
      handles[result] = object;
    }
    return (values: results, handles: handles);
  }

  void _resetSearchState() {
    _searchGeneration++;
    _textSearchGeneration++;
    _searchResultHandles.clear();
    _searchResults = <CPDFWebSearchResult>[];
    _activeSearchResultIndex = null;
  }

  CPDFWebTextQuad _parseSearchQuad(JSAny? value) {
    final object = _readSearchObject(
      value,
      'WebViewer returned an invalid search result quadrilateral.',
    );
    // The Flutter model exposes the enclosing rectangle of the SDK Quad.
    final xs = [for (var i = 1; i <= 4; i++) _readSearchDouble(object, 'x$i')];
    final ys = [for (var i = 1; i <= 4; i++) _readSearchDouble(object, 'y$i')];
    return CPDFWebTextQuad(
      left: xs.reduce(math.min),
      top: ys.reduce(math.min),
      right: xs.reduce(math.max),
      bottom: ys.reduce(math.max),
    );
  }

  /// Copies a WebViewer byte payload into a Dart-owned [Uint8List].
  ///
  /// `Document.getFileData()` resolves with binary data created inside the
  /// viewer's own JavaScript realm. Such a value is invisible to
  /// `isA<JSArrayBuffer>()` in the host realm, and `dartify()` degrades it to an
  /// opaque `LegacyJavaScriptObject`, so neither type test nor deep conversion
  /// can read it directly.
  ///
  /// Two representations are supported:
  /// * binary (`ArrayBuffer` or a typed-array view, recognised by a numeric
  ///   `byteLength`) is re-wrapped with a host-realm `Uint8Array`, which copies
  ///   the bytes inside JavaScript and exposes a readable `buffer`;
  /// * array-like (`Array` of byte values) is validated element by element, so
  ///   an out-of-range or non-numeric entry is rejected instead of being
  ///   silently truncated by typed-array coercion.
  ///
  /// Returns `null` when [value] carries no valid byte payload, so the caller
  /// can report the mismatch with its own stage and message.
  Uint8List? _copyBytePayload(JSAny? value) {
    if (value == null || !value.typeofEquals('object')) {
      return null;
    }
    final object = value as JSObject;
    final byteLength = object.getProperty<JSAny?>('byteLength'.toJS);
    if (byteLength != null && byteLength.typeofEquals('number')) {
      final copied = _copyArrayBufferView(value);
      if (copied != null) {
        return copied;
      }
    }
    return _copyByteList(object);
  }

  /// Copies an `ArrayBuffer` or typed-array view through a host-realm view.
  Uint8List? _copyArrayBufferView(JSAny value) {
    try {
      final uint8ArrayConstructor =
          globalContext.getProperty<JSFunction?>('Uint8Array'.toJS);
      final view = uint8ArrayConstructor?.callAsConstructor<JSObject>(value);
      // Constructing a view over an iframe ArrayBuffer retains that foreign
      // buffer. slice() allocates an owned buffer in the host realm.
      final owned = view?.callMethod<JSObject>('slice'.toJS);
      final buffer = owned?.getProperty<JSAny?>('buffer'.toJS);
      if (buffer != null && buffer.isA<JSArrayBuffer>()) {
        return Uint8List.fromList(
            Uint8List.view((buffer as JSArrayBuffer).toDart));
      }
    } catch (_) {
      // Not constructible as a typed array; the caller falls back to the
      // element-wise form.
    }
    return null;
  }

  /// Copies an array-like of byte values, rejecting invalid entries.
  Uint8List? _copyByteList(JSObject object) {
    final lengthValue = object.getProperty<JSAny?>('length'.toJS);
    final length = _integralValue(lengthValue, max: 1 << 30);
    if (length == null) {
      return null;
    }
    final bytes = Uint8List(length);
    for (var index = 0; index < length; index++) {
      final element = object.getProperty<JSAny?>(index.toString().toJS);
      final byte = _integralValue(element, max: 255);
      if (byte == null) {
        return null;
      }
      bytes[index] = byte;
    }
    return bytes;
  }

  /// Reads a finite JavaScript number, or `null` when [value] is not one.
  static double? _finiteNumber(JSAny? value) {
    if (value == null || !value.typeofEquals('number')) {
      return null;
    }
    final number = (value as JSNumber).toDartDouble;
    return number.isFinite ? number : null;
  }

  /// Reads a non-negative integral JavaScript number, or `null` when [value] is
  /// not one.
  static int? _integralValue(JSAny? value, {required int max}) {
    if (value == null || !value.typeofEquals('number')) {
      return null;
    }
    final number = (value as JSNumber).toDartDouble;
    if (!number.isFinite ||
        number < 0 ||
        number > max ||
        number != number.truncateToDouble()) {
      return null;
    }
    return number.toInt();
  }

  List<JSAny?> _readSearchArray(JSAny? value, String message) {
    if (value == null || !value.typeofEquals('object')) {
      _throwInvalidSearchResult(message, value?.dartify());
    }
    final object = value as JSObject;
    final lengthValue = object.getProperty<JSAny?>('length'.toJS);
    if (lengthValue == null || !lengthValue.typeofEquals('number')) {
      _throwInvalidSearchResult(message, value.dartify());
    }
    final lengthNumber = (lengthValue as JSNumber).toDartDouble;
    if (!lengthNumber.isFinite ||
        lengthNumber < 0 ||
        lengthNumber != lengthNumber.truncateToDouble()) {
      _throwInvalidSearchResult(message, value.dartify());
    }
    return List<JSAny?>.generate(
      lengthNumber.toInt(),
      (index) => object.getProperty<JSAny?>(index.toString().toJS),
      growable: false,
    );
  }

  JSObject _readSearchObject(JSAny? value, String message) {
    if (value == null || !value.typeofEquals('object')) {
      _throwInvalidSearchResult(message, value?.dartify());
    }
    return value as JSObject;
  }

  int _readSearchInteger(JSObject value, String key) {
    final rawNumber = value.getProperty<JSAny?>(key.toJS);
    if (rawNumber == null || !rawNumber.typeofEquals('number')) {
      _throwInvalidSearchResult(
        'WebViewer returned an invalid search result integer.',
        value.dartify(),
      );
    }
    final number = (rawNumber as JSNumber).toDartDouble;
    if (!number.isFinite || number != number.truncateToDouble()) {
      _throwInvalidSearchResult(
        'WebViewer returned an invalid search result integer.',
        value.dartify(),
      );
    }
    return number.toInt();
  }

  double _readSearchDouble(JSObject value, String key) {
    final rawNumber = value.getProperty<JSAny?>(key.toJS);
    if (rawNumber == null || !rawNumber.typeofEquals('number')) {
      _throwInvalidSearchResult(
        'WebViewer returned an invalid search result coordinate.',
        value.dartify(),
      );
    }
    final number = (rawNumber as JSNumber).toDartDouble;
    if (!number.isFinite) {
      _throwInvalidSearchResult(
        'WebViewer returned an invalid search result coordinate.',
        value.dartify(),
      );
    }
    return number;
  }

  String _readSearchString(JSObject value, String key) {
    final text = value.getProperty<JSAny?>(key.toJS);
    if (text == null || !text.typeofEquals('string')) {
      _throwInvalidSearchResult(
        'WebViewer returned an invalid search result string.',
        value.dartify(),
      );
    }
    return (text as JSString).toDart;
  }

  Never _throwInvalidSearchResult(String message, Object? cause) {
    throw CPDFWebViewerException.details(
      code: CPDFWebViewerErrorCode.invalidResult,
      stage: CPDFWebViewerErrorStage.viewerOperation,
      message: message,
      cause: cause,
    );
  }

  void _requireFunction(JSObject target, String name) {
    final value = target.getProperty<JSAny?>(name.toJS);
    if (value == null || !value.typeofEquals('function')) {
      throw CPDFWebViewerException.details(
        code: CPDFWebViewerErrorCode.capabilityUnavailable,
        stage: CPDFWebViewerErrorStage.viewerOperation,
        message: 'This WebViewer runtime does not expose $name.',
      );
    }
  }

  Future<T> _runViewerOperation<T>({
    required CPDFWebViewerErrorStage stage,
    required String message,
    required FutureOr<T> Function() operation,
  }) async {
    _ensureActive();
    _ensureDocumentLoadReady();
    if (_pendingDocumentLoads > 0) {
      throw StateError(
          'Wait for document loading before operating on the viewer.');
    }
    final generation = _documentGeneration;
    if (_runningOperations++ == 0) {
      _operationsIdle = Completer<void>();
    }
    try {
      final result = await Future<T>.sync(operation).timeout(
        _defaultLoadTimeout,
        onTimeout: () {
          _documentLoadUncertain = true;
          throw CPDFWebViewerException.details(
            code: CPDFWebViewerErrorCode.operationTimedOut,
            stage: stage,
            message: 'WebViewer operation timed out after '
                '${_defaultLoadTimeout.inSeconds} seconds.',
          );
        },
      );
      if (_disposed || generation != _documentGeneration) {
        throw CPDFWebViewerException.details(
          code: CPDFWebViewerErrorCode.operationCancelled,
          stage: stage,
          message: 'The operation belongs to a replaced or disposed document.',
        );
      }
      return result;
    } on CPDFWebViewerException {
      rethrow;
    } catch (error) {
      throw _mapRuntimeError(
        error,
        stage: stage,
        fallbackCode: CPDFWebViewerErrorCode.operationFailed,
        fallbackMessage: message,
      );
    } finally {
      if (--_runningOperations == 0) {
        _operationsIdle?.complete();
        _operationsIdle = null;
      }
    }
  }

  void _ensureActive() {
    if (_disposed ||
        _containerReference == null ||
        _docViewerReference == null ||
        _uiReference == null) {
      throw StateError('CPDFWebReaderController has been disposed.');
    }
  }

  /// Starts releasing event listeners, DOM references, and the current document.
  ///
  /// This compatibility method is intentionally synchronous. Call [close]
  /// when the caller must await the WebViewer release before removing its
  /// host element.
  ///
  /// Example:
  /// ```dart
  /// controller.dispose();
  /// ```
  void dispose() {
    unawaited(close());
  }

  /// Releases the WebViewer instance and host in a deterministic order.
  ///
  /// The operation is idempotent: repeated calls await the same future. The
  /// WebViewer 3.0.0 `UI.dispose()` contract is awaited so the loader can
  /// detach the iframe, unbind its listeners, and release its registry entry;
  /// with the default `keepWorkerOnDispose = false` the last disposed
  /// instance also resets the shared worker.
  ///
  /// Example:
  /// ```dart
  /// await controller.close();
  /// ```
  Future<void> close() {
    final existing = _closeFuture;
    if (existing != null) {
      return existing;
    }

    final container = _containerReference;
    final docViewer = _docViewerReference;
    final ui = _uiReference;
    _disposed = true;
    _uiActions.clear();
    for (final element in _panelElements.values) {
      element.remove();
    }
    _panelElements.clear();
    if (docViewer != null) {
      for (final entry in _eventListeners.entries) {
        try {
          docViewer.removeEventListener(entry.key.toJS, entry.value);
        } catch (_) {
          // The iframe may already have been removed by the host application.
        }
      }
      docViewer.removeAllEventListeners();
      final annotationListener = _annotationListener;
      if (annotationListener != null) {
        try {
          docViewer.getAnnotationManager().removeEventListener(
              'annotationChanged'.toJS, annotationListener);
        } catch (_) {
          // The iframe may already have been removed by the host application.
        }
        _annotationListener = null;
      }
    }
    _eventListeners.clear();
    _resetSearchState();
    _onError = null;
    _containerReference = null;
    _emitCommonEvent(const CPDFReaderClosedEvent());
    unawaited(_commonEvents.close());
    _docViewerReference = null;
    _uiReference = null;
    _coreReference = null;

    final future = _finishClose(container, ui);
    _closeFuture = future;
    return future;
  }

  Future<void> _finishClose(
    web.HTMLElement? container,
    _WebViewerUI? ui,
  ) async {
    await _businessDocument?.whenIdle;
    if (ui != null) {
      try {
        await _awaitMaybePromise(ui.dispose());
      } catch (_) {
        // The iframe may already have been removed by the host application.
      }
    }
    _removeViewerHost(container);
  }

  static Future<JSAny?> _awaitMaybePromise(JSAny? value) async {
    if (value == null) {
      return null;
    }
    if ((value.typeofEquals('object') || value.typeofEquals('function')) &&
        (value as JSObject).hasProperty('then'.toJS).toDart) {
      return await (value as JSPromise<JSAny?>).toDart;
    }
    return value;
  }

  /// Maps a thrown SDK error to the stable Dart error contract.
  ///
  /// `WebViewerError` and `ComPDFKitError` carry a machine-readable `code`
  /// string in WebViewer 3.0.0; both are mapped onto
  /// [CPDFWebViewerErrorCode] and preserved in `webSdkCode`. Anything else
  /// falls back to [fallbackCode].
  static Object _mapRuntimeError(
    Object error, {
    required CPDFWebViewerErrorStage stage,
    required CPDFWebViewerErrorCode fallbackCode,
    required String fallbackMessage,
  }) {
    if (error is CPDFWebViewerException) {
      return error;
    }
    String? sdkCode;
    Object? cause = error;
    if (error.isA<JSObject>()) {
      final sdkError = error as JSObject;
      final rawCode = sdkError.getProperty<JSAny?>('code'.toJS);
      if (rawCode != null && rawCode.isA<JSString>()) {
        sdkCode = (rawCode as JSString).toDart;
      }
      final message = sdkError.getProperty<JSAny?>('message'.toJS);
      if (message != null && message.isA<JSString>()) {
        cause = (message as JSString).toDart;
      }
    }
    final mapped = switch (sdkCode) {
      'INVALID_OPTIONS' => CPDFWebViewerErrorCode.invalidOptions,
      'ALREADY_MOUNTED' => CPDFWebViewerErrorCode.alreadyMounted,
      'UNSUPPORTED_BROWSER' => CPDFWebViewerErrorCode.unsupportedBrowser,
      'UI_LOAD_FAILED' => CPDFWebViewerErrorCode.uiLoadFailed,
      'VERSION_MISMATCH' => CPDFWebViewerErrorCode.versionMismatch,
      'INIT_FAILED' => CPDFWebViewerErrorCode.initializationFailed,
      'DESTROYED' ||
      'ALREADY_DESTROYED' ||
      'NOT_INITIALIZED' =>
        CPDFWebViewerErrorCode.destroyed,
      'INVALID_LICENSE' => CPDFWebViewerErrorCode.licenseFailed,
      'PASSWORD_REQUIRED' => CPDFWebViewerErrorCode.passwordRequired,
      'LOAD_FAILED' ||
      'INVALID_SOURCE' ||
      'UNSUPPORTED_FORMAT' =>
        CPDFWebViewerErrorCode.documentLoadFailed,
      'WASM_OOM' || 'WORKER_CRASHED' => CPDFWebViewerErrorCode.runtimeExhausted,
      'PERMISSION_DENIED' => CPDFWebViewerErrorCode.permissionDenied,
      'TIMEOUT' => CPDFWebViewerErrorCode.operationTimedOut,
      'CANCELLED' => CPDFWebViewerErrorCode.operationCancelled,
      null => fallbackCode,
      _ => fallbackCode,
    };
    return CPDFWebViewerException.details(
      code: mapped,
      stage: stage,
      message: fallbackMessage,
      cause: cause,
      webSdkCode: sdkCode,
    );
  }
}

class _CPDFWebRuntime {
  static const String _scriptSelector =
      'script[data-compdfkit-webviewer-runtime="true"]';
  static Future<void>? _loadFuture;

  static bool get _runtimePropertyExists =>
      globalContext.hasProperty('WebViewer'.toJS).toDart;

  static bool get _runtimeAvailable {
    if (!_runtimePropertyExists) {
      return false;
    }
    final runtime = globalContext.getProperty<JSAny?>('WebViewer'.toJS);
    if (runtime == null || !runtime.typeofEquals('function')) {
      return false;
    }
    final version = _webViewerVersion;
    return version != null && version.toDart == _expectedWebViewerVersion;
  }

  static Future<void> ensureLoaded(
    String assetBaseUrl,
    Duration timeout,
  ) async {
    if (_runtimePropertyExists) {
      if (_runtimeAvailable) {
        return;
      }
      final version = _webViewerVersion?.toDart;
      final runtime = globalContext.getProperty<JSAny?>('WebViewer'.toJS);
      if (runtime != null &&
          runtime.typeofEquals('function') &&
          version != null &&
          version != _expectedWebViewerVersion) {
        throw CPDFWebViewerException.details(
          code: CPDFWebViewerErrorCode.versionMismatch,
          stage: CPDFWebViewerErrorStage.runtimeLoading,
          message: 'The deployed WebViewer runtime reports version $version, '
              'but this integration requires $_expectedWebViewerVersion. '
              'Replace the whole runtime directory with a matching '
              'distribution.',
        );
      }
      throw const CPDFWebViewerException.details(
        code: CPDFWebViewerErrorCode.runtimeUnavailable,
        stage: CPDFWebViewerErrorStage.runtimeLoading,
        message: 'WebViewer exists but does not expose a callable '
            'WebViewer function with a version marker.',
      );
    }
    final loadFuture = _loadFuture ??= _load(assetBaseUrl);
    try {
      await loadFuture.timeout(
        timeout,
        onTimeout: () {
          web.document.querySelector(_scriptSelector)?.remove();
          throw CPDFWebViewerException.details(
            code: CPDFWebViewerErrorCode.operationTimedOut,
            stage: CPDFWebViewerErrorStage.runtimeLoading,
            message: 'Timed out while loading the WebViewer runtime after '
                '${timeout.inSeconds} seconds.',
            isRetryable: true,
          );
        },
      );
    } catch (_) {
      if (identical(_loadFuture, loadFuture)) {
        _loadFuture = null;
      }
      rethrow;
    }
  }

  static Future<void> _load(String assetBaseUrl) {
    final completer = Completer<void>();
    final scriptUrl = Uri.parse(
      assetBaseUrl.endsWith('/') ? assetBaseUrl : '$assetBaseUrl/',
    ).resolve('webviewer.global.js').toString();
    final existing = web.document.querySelector(_scriptSelector);
    if (existing != null) {
      completer.completeError(const CPDFWebViewerException.details(
        code: CPDFWebViewerErrorCode.runtimeUnavailable,
        stage: CPDFWebViewerErrorStage.runtimeLoading,
        message: 'WebViewer script exists but WebViewer is '
            'unavailable.',
      ));
      return completer.future;
    }

    final script = web.document.createElement('script') as web.HTMLScriptElement
      ..src = scriptUrl
      ..async = true;
    script.dataset['compdfkitWebviewerRuntime'] = 'true';
    script.addEventListener(
      'load',
      ((web.Event _) {
        if (_runtimeAvailable) {
          completer.complete();
        } else {
          script.remove();
          final version = _webViewerVersion?.toDart;
          if (version != null && version != _expectedWebViewerVersion) {
            completer.completeError(CPDFWebViewerException.details(
              code: CPDFWebViewerErrorCode.versionMismatch,
              stage: CPDFWebViewerErrorStage.runtimeLoading,
              message: 'The deployed WebViewer runtime reports version '
                  '$version, but this integration requires '
                  '$_expectedWebViewerVersion.',
            ));
          } else {
            completer.completeError(const CPDFWebViewerException.details(
              code: CPDFWebViewerErrorCode.runtimeUnavailable,
              stage: CPDFWebViewerErrorStage.runtimeLoading,
              message: 'WebViewer runtime loaded but the callable WebViewer '
                  'function is unavailable.',
            ));
          }
        }
      }).toJS,
    );
    script.addEventListener(
      'error',
      ((web.Event error) {
        script.remove();
        completer.completeError(CPDFWebViewerException.details(
          code: CPDFWebViewerErrorCode.runtimeLoadFailed,
          stage: CPDFWebViewerErrorStage.runtimeLoading,
          message: 'Failed to load WebViewer runtime from $scriptUrl.',
          cause: error,
          isRetryable: true,
        ));
      }).toJS,
    );
    final head = web.document.head;
    if (head == null) {
      completer.completeError(const CPDFWebViewerException.details(
        code: CPDFWebViewerErrorCode.unsupportedBrowser,
        stage: CPDFWebViewerErrorStage.runtimeLoading,
        message: 'The current document does not provide an HTML head element '
            'for loading WebViewer.',
      ));
      return completer.future;
    }
    head.appendChild(script);
    return completer.future;
  }
}
