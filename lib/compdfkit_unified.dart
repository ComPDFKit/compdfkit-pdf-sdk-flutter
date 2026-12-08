// Copyright © 2014-2026 PDF Technologies, Inc. All Rights Reserved.
//
// THIS SOURCE CODE AND ANY ACCOMPANYING DOCUMENTATION ARE PROTECTED BY INTERNATIONAL COPYRIGHT LAW
// AND MAY NOT BE RESOLD OR REDISTRIBUTED. USAGE IS BOUND TO THE ComPDFKit LICENSE AGREEMENT.
// UNAUTHORIZED REPRODUCTION OR DISTRIBUTION IS SUBJECT TO CIVIL AND CRIMINAL PENALTIES.
// This notice may not be removed from this file.

/// Conditional unified reader entry point.
///
/// Native builds export [compdfkit_native.dart], while Browser Web builds
/// export [compdfkit_web.dart]. Both expose `CPDFReaderWidget.unified` and the
/// same platform-neutral `CPDFReaderController` contract.
///
/// Example:
/// ```dart
/// import 'package:compdfkit_flutter/compdfkit_unified.dart';
///
/// CPDFReaderWidget.unified(
///   document: const CPDFReaderDocumentSource.url('/documents/sample.pdf'),
///   onCreated: (controller) async => controller.nextPage(),
/// );
/// ```
export 'compdfkit_native.dart'
    if (dart.library.js_interop) 'compdfkit_web.dart';
