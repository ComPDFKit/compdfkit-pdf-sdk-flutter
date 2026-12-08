// Copyright © 2014-2026 PDF Technologies, Inc. All Rights Reserved.
//
// THIS SOURCE CODE AND ANY ACCOMPANYING DOCUMENTATION ARE PROTECTED BY INTERNATIONAL COPYRIGHT LAW
// AND MAY NOT BE RESOLD OR REDISTRIBUTED. USAGE IS BOUND TO THE ComPDFKit LICENSE AGREEMENT.
// UNAUTHORIZED REPRODUCTION OR DISTRIBUTION IS SUBJECT TO CIVIL AND CRIMINAL PENALTIES.
// This notice may not be removed from this file.

import 'dart:io';

import 'package:compdfkit_flutter/configuration/cpdf_configuration.dart';
import 'package:compdfkit_flutter/platform/cpdf_native_reader_backend.dart';
import 'package:compdfkit_flutter/platform/cpdf_reader_platform.dart';
import 'package:compdfkit_flutter/widgets/cpdf_reader_widget_controller.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';

import 'cpdf_reader_widget_callbacks.dart';

export 'cpdf_reader_widget_callbacks.dart';

/// PDF reader widget for viewing and interacting with documents.
///
/// This widget embeds a native PDF viewer using Flutter platform views.
///
/// - Android: [PlatformViewLink] with [AndroidViewSurface]
/// - iOS: [UiKitView]
///
/// Note: This widget only supports Android and iOS.
///
/// {@category viewer-ui}
class CPDFReaderWidget extends StatefulWidget {
  /// Local PDF file path.
  final String document;

  /// Optional document password.
  final String? password;

  /// Whether to use hybrid composition on Android.
  final bool useHybridComposition;

  /// Initial page index.
  final int pageIndex;

  /// Initial ComPDFKit SDK configuration.
  final CPDFConfiguration configuration;

  final CPDFReaderWidgetCreatedCallback onCreated;

  final CPDFPageChangedCallback? onPageChanged;

  final CPDFDocumentSaveCallback? onSaveCallback;

  final CPDFPageEditDialogBackPressCallback? onPageEditDialogBackPress;

  final CPDFFillScreenChangedCallback? onFillScreenChanged;

  final CPDFIOSClickBackPressedCallback? onIOSClickBackPressed;

  final CPDFOnTapMainDocAreaCallback? onTapMainDocAreaCallback;

  final CPDFOnCustomToolbarItemTappedCallback?
      onCustomToolbarItemTappedCallback;

  /// Called when the search view back button is tapped.
  final CPDFOnSearchBackButtonTappedCallback? onSearchBackButtonTappedCallback;

  /// Called when the add watermark dialog is dismissed.
  final CPDFOnAddWatermarkDialogDismissedCallback?
      onAddWatermarkDialogDismissedCallback;

  /// Called when the annotation style dialog is dismissed.
  final CPDFOnAnnotationStyleDialogDismissedCallback?
      onAnnotationStyleDialogDismissedCallback;

  /// Called when the form style dialog is dismissed.
  final CPDFOnFormStyleDialogDismissedCallback?
      onFormStyleDialogDismissedCallback;

  /// Called when the content editor style dialog is dismissed.
  final CPDFOnContentEditorStyleDialogDismissedCallback?
      onContentEditorStyleDialogDismissedCallback;

  final CPDFOnAnnotationCreationPreparedCallback?
      onAnnotationCreationPreparedCallback;

  final CPDFOnCustomContextMenuItemTappedCallback?
      onCustomContextMenuItemTappedCallback;

  final CPDFOnInterceptAnnotationActionCallback?
      onInterceptAnnotationActionCallback;

  final CPDFOnInterceptWidgetActionCallback? onInterceptWidgetActionCallback;

  /// Reports a failed wait for the native reader to become ready.
  /// Does not receive document-operation failures or Flutter PlatformView
  /// creation errors. The original error is retained; no success callback runs.
  /// **Since:** 3.3.0
  final ValueChanged<Object>? onError;

  /// Typed variant of [onInterceptAnnotationActionCallback].
  ///
  /// Both callbacks may be set; the untyped one runs first.
  ///
  /// Since 3.3.0.
  final CPDFOnTypedInterceptAnnotationActionCallback?
      onTypedInterceptAnnotationActionCallback;

  /// Typed variant of [onInterceptWidgetActionCallback].
  ///
  /// Both callbacks may be set; the untyped one runs first.
  ///
  /// Since 3.3.0.
  final CPDFOnTypedInterceptWidgetActionCallback?
      onTypedInterceptWidgetActionCallback;

  /// init callback
  const CPDFReaderWidget(
      {Key? key,
      required this.document,
      this.password = '',
      required this.configuration,
      this.pageIndex = 0,
      required this.onCreated,
      this.useHybridComposition = false,
      this.onPageChanged,
      this.onSaveCallback,
      this.onPageEditDialogBackPress,
      this.onFillScreenChanged,
      this.onIOSClickBackPressed,
      this.onTapMainDocAreaCallback,
      this.onCustomToolbarItemTappedCallback,
      this.onSearchBackButtonTappedCallback,
      this.onAddWatermarkDialogDismissedCallback,
      this.onAnnotationStyleDialogDismissedCallback,
      this.onFormStyleDialogDismissedCallback,
      this.onContentEditorStyleDialogDismissedCallback,
      this.onAnnotationCreationPreparedCallback,
      this.onCustomContextMenuItemTappedCallback,
      this.onInterceptAnnotationActionCallback,
      this.onInterceptWidgetActionCallback,
      this.onError,
      this.onTypedInterceptAnnotationActionCallback,
      this.onTypedInterceptWidgetActionCallback})
      : super(key: key);

  /// Creates the compatibility unified entry point for Native platforms.
  ///
  /// The common document, onCreated and onError parameters are also available
  /// from `compdfkit_web.dart`; the selected library supplies the backend.
  /// Platform-specific configuration types and supported sources still differ.
  /// [onError] reports native reader readiness failures; Web also reports its
  /// initialization and runtime errors. Operation futures retain their errors.
  ///
  /// Example:
  /// ```dart
  /// CPDFReaderWidget.unified(
  ///   document: CPDFReaderDocumentSource.file('/tmp/sample.pdf'),
  ///   configuration: CPDFConfiguration(),
  ///   onCreated: (controller) async {
  ///     await controller.nextPage();
  ///   },
  /// )
  /// ```
  CPDFReaderWidget.unified({
    Key? key,
    required CPDFReaderDocumentSource document,
    String? password,
    CPDFConfiguration? configuration,
    int pageIndex = 0,
    required CPDFUnifiedReaderCreatedCallback onCreated,
    bool useHybridComposition = false,
    ValueChanged<Object>? onError,
  }) : this(
          key: key,
          document: _nativeDocumentPath(document),
          password: password,
          configuration: configuration ?? CPDFConfiguration(),
          pageIndex: pageIndex,
          useHybridComposition: useHybridComposition,
          onError: onError,
          onCreated: (controller) => onCreated(
            CPDFReaderController(CPDFNativeReaderBackend(controller)),
          ),
        );

  @override
  State<CPDFReaderWidget> createState() => _CPDFReaderWidgetState();
}

String _nativeDocumentPath(CPDFReaderDocumentSource source) {
  if (source case CPDFFileDocumentSource(:final value)) {
    return value;
  }
  throw ArgumentError.value(
    source,
    'document',
    'Native unified readers require a file document source.',
  );
}

class _CPDFReaderWidgetState extends State<CPDFReaderWidget> {
  CPDFReaderWidgetController? _controller;

  @override
  Widget build(BuildContext context) {
    const String viewType = 'com.compdfkit.flutter.ui.pdfviewer';
    final Map<String, dynamic> creationParams = <String, dynamic>{
      'document': widget.document,
      'password': widget.password ?? '',
      'configuration': widget.configuration.toJson(),
      'pageIndex': widget.pageIndex
    };

    if (Platform.isAndroid) {
      return PlatformViewLink(
          surfaceFactory:
              (BuildContext context, PlatformViewController controller) {
            return AndroidViewSurface(
                controller: controller as AndroidViewController,
                hitTestBehavior: PlatformViewHitTestBehavior.opaque,
                gestureRecognizers: const <Factory<
                    OneSequenceGestureRecognizer>>{});
          },
          onCreatePlatformView: (PlatformViewCreationParams params) {
            final creation = widget.useHybridComposition
                ? PlatformViewsService.initExpensiveAndroidView(
                    id: params.id,
                    viewType: viewType,
                    creationParams: creationParams,
                    creationParamsCodec: const StandardMessageCodec(),
                    layoutDirection: TextDirection.ltr,
                    onFocus: () {
                      params.onFocusChanged(true);
                    },
                  )
                : PlatformViewsService.initSurfaceAndroidView(
                    id: params.id,
                    viewType: viewType,
                    creationParams: creationParams,
                    creationParamsCodec: const StandardMessageCodec(),
                    layoutDirection: TextDirection.ltr,
                    onFocus: () {
                      params.onFocusChanged(true);
                    },
                  );
            return creation
              ..addOnPlatformViewCreatedListener(params.onPlatformViewCreated)
              ..addOnPlatformViewCreatedListener(_onPlatformViewCreated)
              ..create();
          },
          viewType: viewType);
    } else if (Platform.isIOS) {
      return UiKitView(
        viewType: viewType,
        layoutDirection: TextDirection.ltr,
        hitTestBehavior: PlatformViewHitTestBehavior.opaque,
        creationParams: creationParams,
        creationParamsCodec: const StandardMessageCodec(),
        onPlatformViewCreated: (id) {
          _onPlatformViewCreated(id);
        },
      );
    } else {
      return const Center(child: Text('only support android and ios'));
    }
  }

  Future<void> _onPlatformViewCreated(int id) async {
    debugPrint('ComPDFKit-Flutter: CPDFReaderWidget created');
    final controller = CPDFReaderWidgetController(id,
        onPageChanged: widget.onPageChanged,
        saveCallback: widget.onSaveCallback,
        onPageEditBackPress: widget.onPageEditDialogBackPress,
        onFillScreenChanged: widget.onFillScreenChanged,
        onIOSClickBackPressed: widget.onIOSClickBackPressed,
        onTapMainDocArea: widget.onTapMainDocAreaCallback,
        onCustomToolbarItemTapped: widget.onCustomToolbarItemTappedCallback,
        onSearchBackButtonTapped: widget.onSearchBackButtonTappedCallback,
        onAddWatermarkDialogDismissed:
            widget.onAddWatermarkDialogDismissedCallback,
        onAnnotationStyleDialogDismissed:
            widget.onAnnotationStyleDialogDismissedCallback,
        onFormStyleDialogDismissed: widget.onFormStyleDialogDismissedCallback,
        onContentEditorStyleDialogDismissed:
            widget.onContentEditorStyleDialogDismissedCallback,
        onAnnotationCreationPrepared:
            widget.onAnnotationCreationPreparedCallback,
        onCustomContextMenuItemTapped:
            widget.onCustomContextMenuItemTappedCallback,
        onInterceptAnnotationActionCallback:
            widget.onInterceptAnnotationActionCallback,
        onInterceptWidgetActionCallback: widget.onInterceptWidgetActionCallback,
        onTypedInterceptAnnotationActionCallback:
            widget.onTypedInterceptAnnotationActionCallback,
        onTypedInterceptWidgetActionCallback:
            widget.onTypedInterceptWidgetActionCallback);

    _controller = controller;
    try {
      await controller.ready;
    } catch (e) {
      debugPrint('ComPDFKit-Flutter: CPDFReaderWidget ready error: $e');
      if (mounted && _controller == controller) {
        widget.onError?.call(e);
      }
      return;
    }

    if (!mounted || _controller != controller) {
      return;
    }
    widget.onCreated(controller);
  }

  @override
  void dispose() {
    _controller?.dispose();
    super.dispose();
  }
}
