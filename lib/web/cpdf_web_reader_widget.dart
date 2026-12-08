// Copyright © 2014-2026 PDF Technologies, Inc. All Rights Reserved.
//
// THIS SOURCE CODE AND ANY ACCOMPANYING DOCUMENTATION ARE PROTECTED BY INTERNATIONAL COPYRIGHT LAW
// AND MAY NOT BE RESOLD OR REDISTRIBUTED. USAGE IS BOUND TO THE ComPDFKit LICENSE AGREEMENT.
// UNAUTHORIZED REPRODUCTION OR DISTRIBUTION IS SUBJECT TO CIVIL AND CRIMINAL PENALTIES.
// This notice may not be removed from this file.

import 'dart:async';
import 'dart:typed_data';

import 'package:flutter/foundation.dart' show listEquals;
import 'package:flutter/material.dart';
import 'package:web/web.dart' as web;

import 'compdfkit_web.dart';
import 'cpdf_web_document_source.dart';
import 'cpdf_web_reader_controller.dart';
import 'cpdf_web_reader_backend.dart';
import 'cpdf_web_viewer_configuration.dart';
import '../platform/cpdf_reader_platform.dart';

/// Called after the WebViewer and its initial document are ready.
typedef CPDFWebReaderCreatedCallback = void Function(
    CPDFWebReaderController controller);

/// Browser-only PDF reader backed by ComPDFKit WebViewer.
///
/// The public Widget name matches the Android/iOS reader Widget. Import
/// `compdfkit_web.dart` to receive this Web implementation and its
/// [CPDFWebReaderController].
///
/// Example:
/// ```dart
/// CPDFReaderWidget(
///   document: CPDFWebDocumentSource.url('/documents/sample.pdf'),
///   onCreated: (controller) async {
///     await controller.setScale(1.25);
///   },
/// )
/// ```
class CPDFReaderWidget extends StatefulWidget {
  /// PDF document source.
  ///
  /// URL sources are compared by URL. Keep a bytes source instance in State
  /// when rebuilding the parent; a new bytes source is treated as a new PDF.
  ///
  /// Example: `CPDFWebDocumentSource.url('/documents/sample.pdf')`.
  final CPDFWebDocumentSource document;

  /// Optional license override. Defaults to [ComPDFKitWeb.initialize].
  ///
  /// Example: `license: const String.fromEnvironment('COMPDFKIT_WEB_LICENSE')`.
  final String? license;

  /// WebViewer configuration.
  ///
  /// Example: `configuration: const CPDFWebViewerConfiguration()`.
  final CPDFWebViewerConfiguration configuration;

  /// Called when the viewer and document are ready.
  ///
  /// Example: `onCreated: (controller) => controller.zoomIn()`.
  final CPDFWebReaderCreatedCallback onCreated;

  /// Called with a zero-based page index.
  ///
  /// Example: `onPageChanged: (pageIndex) => debugPrint('$pageIndex')`.
  final CPDFWebPageChangedCallback? onPageChanged;

  /// Receives scale multipliers from SDK toolbar and programmatic zoom changes.
  /// A value of `1.0` means 100%; this is not a percentage or pixel size.
  ///
  /// example:
  /// ```dart
  /// CPDFReaderWidget(
  ///   document: CPDFWebDocumentSource.url('/documents/sample.pdf'),
  ///   onCreated: (controller) {},
  ///   onScaleChanged: (scale) => debugPrint('${scale * 100}%'),
  /// )
  /// ```
  ///
  /// **Since:** 3.3.0
  final CPDFWebScaleChangedCallback? onScaleChanged;

  /// Called when the SDK reports a completed reading text selection.
  /// Does not promise a callback when a selection is cleared.
  /// Query `getSelectedText()` on the controller received from [onCreated];
  /// Content Editor selections are not included. The callback has no payload.
  ///
  /// example:
  /// ```dart
  /// CPDFWebReaderController? reader;
  /// final widget = CPDFReaderWidget(
  ///   document: CPDFWebDocumentSource.url('/documents/sample.pdf'),
  ///   onCreated: (controller) => reader = controller,
  ///   onTextSelected: () async {
  ///     final controller = reader;
  ///     if (controller == null) {
  ///       return;
  ///     }
  ///     try {
  ///       final text = await controller.getSelectedText();
  ///       debugPrint(text);
  ///     } catch (error) {
  ///       debugPrint('Selection is no longer available: $error');
  ///     }
  ///   },
  /// );
  /// ```
  ///
  /// **Since:** 3.3.0
  final VoidCallback? onTextSelected;

  /// Called after the document has loaded.
  ///
  /// Example: `onDocumentLoaded: () => setState(() => ready = true)`.
  final VoidCallback? onDocumentLoaded;

  /// Called when initialization or WebViewer reports an error.
  ///
  /// Example: `onError: (error) => debugPrint(error.toString())`.
  final CPDFWebViewerErrorCallback? onError;

  /// Creates a browser-only reader that mounts WebViewer 3.0.0 in a host
  /// element and hands the created [CPDFWebReaderController] to [onCreated].
  ///
  /// [license] overrides the global license configured through
  /// `ComPDFKitWeb.init`. A missing license fails during creation; it is never
  /// reported as a WebViewer license error.
  ///
  /// **Since:** 3.3.0
  const CPDFReaderWidget({
    super.key,
    required this.document,
    this.license,
    this.configuration = const CPDFWebViewerConfiguration(),
    required this.onCreated,
    this.onPageChanged,
    this.onScaleChanged,
    this.onTextSelected,
    this.onDocumentLoaded,
    this.onError,
  });

  /// Creates the compatibility unified entry point for Browser Web.
  /// Keep a bytes [document] instance in State across rebuilds. Reusing it
  /// preserves the viewer, pending initialization and document session; a new
  /// source instance explicitly replaces the PDF, even with identical bytes.
  /// [onError] receives initialization and runtime errors with their original
  /// error types, just like the platform-specific constructor.
  ///
  /// Example:
  /// ```dart
  /// CPDFReaderWidget.unified(
  ///   document: CPDFReaderDocumentSource.url('/documents/sample.pdf'),
  ///   onCreated: (controller) async => controller.setScale(1.25),
  /// )
  /// ```
  CPDFReaderWidget.unified({
    Key? key,
    required CPDFReaderDocumentSource document,
    String? license,
    CPDFWebViewerConfiguration configuration =
        const CPDFWebViewerConfiguration(),
    required CPDFUnifiedReaderCreatedCallback onCreated,
    ValueChanged<Object>? onError,
  }) : this(
          key: key,
          document: _webDocumentSource(document),
          license: license,
          configuration: configuration,
          onError: onError,
          onCreated: (controller) => onCreated(
            CPDFReaderController(CPDFWebReaderBackend(controller)),
          ),
        );

  @override
  State<CPDFReaderWidget> createState() => _CPDFReaderWidgetState();
}

// Cache the defensive Web snapshot by source identity. Weak keys avoid retaining
// documents after their application-owned source is released.
final _unifiedByteSources = Expando<CPDFWebDocumentSource>('unifiedWebBytes');

CPDFWebDocumentSource _webDocumentSource(CPDFReaderDocumentSource source) {
  return switch (source) {
    CPDFUrlDocumentSource(:final value) => CPDFWebDocumentSource.url(value),
    CPDFBytesDocumentSource(:final value) => _unifiedByteSources[source] ??=
        CPDFWebDocumentSource.bytes(Uint8List.fromList(value)),
    CPDFFileDocumentSource() => throw ArgumentError.value(
        source,
        'document',
        'Browser Web unified readers require a URL or bytes source.',
      ),
  };
}

/// Backwards-compatible name for the Web reader Widget.
@Deprecated(
  'Use CPDFReaderWidget from package:compdfkit_flutter/compdfkit_web.dart.',
)
class CPDFWebReaderWidget extends CPDFReaderWidget {
  /// Creates the deprecated alias; every argument is forwarded to
  /// [CPDFReaderWidget].
  ///
  /// **Since:** 3.3.0
  const CPDFWebReaderWidget({
    super.key,
    required super.document,
    super.license,
    super.configuration,
    required super.onCreated,
    super.onPageChanged,
    super.onScaleChanged,
    super.onTextSelected,
    super.onDocumentLoaded,
    super.onError,
  });
}

class _CPDFReaderWidgetState extends State<CPDFReaderWidget> {
  static int _nextContainerId = 0;

  web.HTMLDivElement? _container;
  CPDFWebReaderController? _controller;
  Completer<void>? _initializationCancellation;
  Object? _error;
  bool _initializing = false;
  int _generation = 0;
  int _elementGeneration = 0;

  @override
  void didUpdateWidget(CPDFReaderWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!_sameDocument(oldWidget.document, widget.document) ||
        oldWidget.license != widget.license ||
        !_sameConfiguration(
          oldWidget.configuration,
          widget.configuration,
        )) {
      _restartViewer();
    }
  }

  void _onElementCreated(Object element, int elementGeneration) {
    final container = element as web.HTMLDivElement;
    if (!mounted || elementGeneration != _elementGeneration) {
      container.remove();
      return;
    }
    final id = _nextContainerId++;
    container.id = 'compdfkit-flutter-webviewer-$id';
    container.style.width = '100%';
    container.style.height = '100%';
    container.style.overflow = 'hidden';
    _container = container;
    unawaited(_initialize(container));
  }

  Future<void> _initialize(web.HTMLDivElement container) async {
    if (_initializing ||
        _controller != null ||
        !identical(container, _container)) {
      return;
    }
    final generation = ++_generation;
    final cancellation = Completer<void>();
    _initializationCancellation = cancellation;
    _initializing = true;
    try {
      final license = _resolveLicense();
      final controller = await CPDFWebReaderController.create(
        container: container,
        license: license,
        source: widget.document,
        configuration: widget.configuration,
        onScaleChanged: (scale) {
          if (mounted && generation == _generation) {
            widget.onScaleChanged?.call(scale);
          }
        },
        onTextSelected: () {
          if (mounted && generation == _generation) {
            widget.onTextSelected?.call();
          }
        },
        cancellationSignal: cancellation.future,
        onPageChanged: (int pageIndex) {
          if (mounted && generation == _generation) {
            widget.onPageChanged?.call(pageIndex);
          }
        },
        onDocumentLoaded: () {
          if (mounted && generation == _generation) {
            widget.onDocumentLoaded?.call();
          }
        },
        onError: (Object error) {
          if (mounted && generation == _generation) {
            widget.onError?.call(error);
          }
        },
      );
      if (!mounted || generation != _generation) {
        controller.dispose();
        return;
      }
      _controller = controller;
      setState(() {});
      widget.onCreated(controller);
    } catch (error) {
      if (!mounted || generation != _generation) {
        return;
      }
      setState(() {
        _error = error;
      });
      widget.onError?.call(error);
    } finally {
      if (generation == _generation) {
        _initializing = false;
      }
      if (identical(_initializationCancellation, cancellation)) {
        _initializationCancellation = null;
      }
    }
  }

  String _resolveLicense() {
    final license = widget.license;
    if (license != null) {
      return license;
    }
    try {
      return ComPDFKitWeb.requireLicense();
    } on StateError {
      // A locally missing license is a configuration error, not an SDK
      // license rejection; `licenseFailed` is reserved for the SDK's
      // INVALID_LICENSE code.
      throw ArgumentError.value(
        license,
        'license',
        'A Web license is required before creating WebViewer. Initialize '
            'ComPDFKitWeb first or pass license explicitly.',
      );
    }
  }

  bool _sameDocument(
    CPDFWebDocumentSource left,
    CPDFWebDocumentSource right,
  ) {
    if (identical(left, right)) {
      return true;
    }
    if (left.type != right.type || left.fileName != right.fileName) {
      return false;
    }
    return switch (left.type) {
      CPDFWebDocumentSourceType.url => left.url == right.url,
      CPDFWebDocumentSourceType.bytes => identical(left.data, right.data),
    };
  }

  bool _sameConfiguration(
    CPDFWebViewerConfiguration left,
    CPDFWebViewerConfiguration right,
  ) {
    return left.assetBaseUrl == right.assetBaseUrl &&
        left.uiPath == right.uiPath &&
        left.workerPath == right.workerPath &&
        left.webFontUrl == right.webFontUrl &&
        left.showToolbar == right.showToolbar &&
        left.theme == right.theme &&
        left.loadTimeout == right.loadTimeout &&
        left.defaultLanguage == right.defaultLanguage &&
        left.isReadOnly == right.isReadOnly &&
        listEquals(left.disabledElements, right.disabledElements) &&
        left.keepWorkerOnDispose == right.keepWorkerOnDispose &&
        left.instanceId == right.instanceId &&
        left.cspNonce == right.cspNonce &&
        left.disableObjectURLBlobs == right.disableObjectURLBlobs &&
        left.renderWorkerCount == right.renderWorkerCount &&
        left.customFontUrl == right.customFontUrl &&
        left.initialSpreadMode == right.initialSpreadMode &&
        left.initialScrollMode == right.initialScrollMode &&
        left.initialLanguage == right.initialLanguage &&
        left.initialReadOnly == right.initialReadOnly &&
        left.initialToolbarGroup == right.initialToolbarGroup &&
        left.initialSidebar == right.initialSidebar &&
        left.initialViewerTool == right.initialViewerTool;
  }

  String _formatError(Object error) {
    if (error is CPDFWebViewerException) {
      return 'Unable to open ComPDFKit WebViewer.\n'
          'Code: ${error.code.name}\n'
          'Stage: ${error.stage.name}\n'
          '${error.message}';
    }
    return 'Unable to open ComPDFKit WebViewer.\n$error';
  }

  void _cancelInitialization() {
    final cancellation = _initializationCancellation;
    if (cancellation != null && !cancellation.isCompleted) {
      cancellation.complete();
    }
    _initializationCancellation = null;
  }

  void _restartViewer() {
    _disposeViewer();
    _error = null;
    _elementGeneration++;
  }

  void _disposeViewer() {
    _generation++;
    _cancelInitialization();
    _initializing = false;
    final controller = _controller;
    _controller = null;
    final container = _container;
    _container = null;
    final closeFuture = controller?.close();
    if (closeFuture == null) {
      _removeContainer(container);
    } else {
      unawaited(closeFuture.whenComplete(() => _removeContainer(container)));
    }
  }

  void _removeContainer(web.HTMLDivElement? container) {
    container?.textContent = '';
    container?.remove();
  }

  @override
  Widget build(BuildContext context) {
    final error = _error;
    final elementGeneration = _elementGeneration;
    return Stack(
      fit: StackFit.expand,
      children: <Widget>[
        HtmlElementView.fromTagName(
          key: ValueKey<int>(_elementGeneration),
          tagName: 'div',
          onElementCreated: (element) {
            _onElementCreated(element, elementGeneration);
          },
        ),
        if (_controller == null && error == null)
          const ColoredBox(
            color: Colors.white,
            child: Center(child: CircularProgressIndicator()),
          ),
        if (error != null)
          ColoredBox(
            color: Theme.of(context).colorScheme.surface,
            child: Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: SelectableText(
                  _formatError(error),
                  textAlign: TextAlign.center,
                ),
              ),
            ),
          ),
      ],
    );
  }

  @override
  void dispose() {
    _disposeViewer();
    super.dispose();
  }
}
