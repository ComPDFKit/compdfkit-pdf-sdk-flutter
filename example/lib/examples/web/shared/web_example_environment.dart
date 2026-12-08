// Copyright © 2014-2026 PDF Technologies, Inc. All Rights Reserved.
//
// THIS SOURCE CODE AND ANY ACCOMPANYING DOCUMENTATION ARE PROTECTED BY INTERNATIONAL COPYRIGHT LAW
// AND MAY NOT BE RESOLD OR REDISTRIBUTED. USAGE IS BOUND TO THE ComPDFKit LICENSE AGREEMENT.
// UNAUTHORIZED REPRODUCTION OR DISTRIBUTION IS SUBJECT TO CIVIL AND CRIMINAL PENALTIES.
// This notice may not be removed from this file.

import 'package:compdfkit_flutter/compdfkit_web.dart';
import 'package:flutter/services.dart';

import '../../../constants/asset_paths.dart';
import '../web_example_runtime.dart';

/// Provides the local runtime settings and bundled PDF used by Web examples.
class WebExampleEnvironment {
  WebExampleEnvironment._();

  /// Web license supplied through `--dart-define` or the demo fallback value.
  static const String license = compdfkitWebExampleLicense;

  /// Optional same-origin directory containing the WebViewer runtime.
  static const String assetBaseUrl = String.fromEnvironment(
    'COMPDFKIT_WEB_ASSET_BASE_URL',
  );

  /// Initializes the Web SDK before a reader Widget is created.
  static Future<void> initialize() async {
    await ComPDFKitWeb.initialize(license);
  }

  /// Returns the application URL for the bundled sample PDF.
  static String get sampleDocumentUrl =>
      Uri.base.resolve('assets/${AppAssets.pdfDocument}').toString();

  /// Asset path for the PDF used by the in-memory bytes-source example.
  static const String bytesSampleDocumentAsset = AppAssets.annotTestPdf;

  /// File name reported to WebViewer for the in-memory sample document.
  static const String bytesSampleDocumentFileName = 'annot_test.pdf';

  /// Same-origin form fixture for UI highlighting and read-only examples.
  ///
  /// Keep this separate from [bytesSampleDocumentAsset]. The annotation PDF
  /// intentionally has no AcroForm widgets, while the Web form examples need
  /// the deterministic four-field fixture used by the integration checks.
  static const String formSampleDocumentAsset = 'assets/m2_form_sample.pdf';

  static String get formSampleDocumentUrl =>
      Uri.base.resolve('assets/$formSampleDocumentAsset').toString();

  /// Loads the bytes-source sample PDF into memory.
  ///
  /// This document intentionally differs from [sampleDocumentUrl] so the
  /// source change is immediately visible in the example viewer.
  static Future<Uint8List> loadSampleDocumentBytes() async {
    final data = await rootBundle.load(bytesSampleDocumentAsset);
    return data.buffer.asUint8List(data.offsetInBytes, data.lengthInBytes);
  }

  /// Creates the common WebViewer configuration used by simple examples.
  static CPDFWebViewerConfiguration configuration({
    String? webFontUrl,
    CPDFWebSpreadMode? initialSpreadMode,
    CPDFWebScrollMode? initialScrollMode,
    CPDFWebLanguage? initialLanguage,
    bool? initialReadOnly,
    CPDFWebToolbarGroup? initialToolbarGroup,
    CPDFWebSidebar? initialSidebar,
    CPDFWebViewerTool? initialViewerTool,
  }) {
    return CPDFWebViewerConfiguration(
      assetBaseUrl: assetBaseUrl.isEmpty ? 'compdfkit-webviewer' : assetBaseUrl,
      webFontUrl: webFontUrl,
      initialSpreadMode: initialSpreadMode,
      initialScrollMode: initialScrollMode,
      initialLanguage: initialLanguage,
      initialReadOnly: initialReadOnly,
      initialToolbarGroup: initialToolbarGroup,
      initialSidebar: initialSidebar,
      initialViewerTool: initialViewerTool,
    );
  }
}
