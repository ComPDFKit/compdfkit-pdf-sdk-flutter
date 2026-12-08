// Copyright © 2014-2026 PDF Technologies, Inc. All Rights Reserved.
//
// THIS SOURCE CODE AND ANY ACCOMPANYING DOCUMENTATION ARE PROTECTED BY INTERNATIONAL COPYRIGHT LAW
// AND MAY NOT BE RESOLD OR REDISTRIBUTED. USAGE IS BOUND TO THE ComPDFKit LICENSE AGREEMENT.
// UNAUTHORIZED REPRODUCTION OR DISTRIBUTION IS SUBJECT TO CIVIL AND CRIMINAL PENALTIES.
// This notice may not be removed from this file.

import 'package:compdfkit_flutter/compdfkit_web.dart';

/// Converts WebViewer errors into a concise message suitable for demo UI.
String formatWebExampleError(Object error) {
  if (error is CPDFWebViewerException) {
    final cause = error.cause;
    final details = cause == null ? '' : ' Cause: $cause';
    return '[${error.code.name}/${error.stage.name}] '
        '${error.message}$details Retryable: ${error.isRetryable}. '
        'SDK code: ${error.webSdkCode ?? 'Not provided'}.';
  }
  return error.toString();
}
