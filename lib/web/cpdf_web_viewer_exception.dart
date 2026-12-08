// Copyright © 2014-2026 PDF Technologies, Inc. All Rights Reserved.
//
// THIS SOURCE CODE AND ANY ACCOMPANYING DOCUMENTATION ARE PROTECTED BY INTERNATIONAL COPYRIGHT LAW
// AND MAY NOT BE RESOLD OR REDISTRIBUTED. USAGE IS BOUND TO THE ComPDFKit LICENSE AGREEMENT.
// UNAUTHORIZED REPRODUCTION OR DISTRIBUTION IS SUBJECT TO CIVIL AND CRIMINAL PENALTIES.
// This notice may not be removed from this file.

/// Stable error categories reported by the Flutter WebViewer bridge.
///
/// The categories map 1:1 to the machine-readable codes of the ComPDFKit
/// WebViewer 3.0.0 contract (`WebViewerError.code` with the
/// `WebViewerErrorCode` set and `ComPDFKitError.code` with the `ErrorCode`
/// set). Values that describe Flutter-side failures keep their integration
/// meaning and have no SDK counterpart.
///
/// **Since:** 3.3.0
enum CPDFWebViewerErrorCode {
  /// The failure could not be classified more precisely.
  unknown,

  /// The initialization options were rejected (`INVALID_OPTIONS`), for
  /// example an unsupported `mount` value or malformed paths.
  ///
  /// **Since:** 3.3.0
  invalidOptions,

  /// The same host element already hosts a mounted viewer
  /// (`ALREADY_MOUNTED`). Dispose the previous instance before reusing the
  /// element.
  ///
  /// **Since:** 3.3.0
  alreadyMounted,

  /// The browser cannot host the runtime (`UNSUPPORTED_BROWSER`).
  ///
  /// **Since:** 3.3.0
  unsupportedBrowser,

  /// The viewer UI assets failed to load or initialize
  /// (`UI_LOAD_FAILED`).
  ///
  /// **Since:** 3.3.0
  uiLoadFailed,

  /// The loader and the viewer UI assets report different versions
  /// (`VERSION_MISMATCH`). Replace the whole runtime directory; never mix
  /// files from different distributions.
  ///
  /// **Since:** 3.3.0
  versionMismatch,

  /// The viewer reported a destroyed or not-initialized runtime
  /// (`DESTROYED`, `ALREADY_DESTROYED`, `NOT_INITIALIZED`).
  ///
  /// **Since:** 3.3.0
  destroyed,

  /// The viewer UI is cross-origin, so `WebViewer()` resolved to
  /// `undefined` and no instance is reachable from the host page. Deploy the
  /// runtime on the same origin or behind a same-origin reverse proxy.
  ///
  /// **Since:** 3.3.0
  instanceUnreachable,

  /// The WebViewer runtime script could not be loaded.
  ///
  /// **Since:** 3.3.0
  runtimeLoadFailed,

  /// The runtime script loaded but did not expose the expected public API.
  ///
  /// **Since:** 3.3.0
  runtimeUnavailable,

  /// The SDK rejected the license (`INVALID_LICENSE`).
  ///
  /// The code is only produced by the SDK license check. A locally missing or
  /// empty license string is rejected with [ArgumentError] before viewer
  /// creation.
  ///
  /// **Since:** 3.3.0
  licenseFailed,

  /// The document requires a password (`PASSWORD_REQUIRED`).
  ///
  /// **Since:** 3.3.0
  passwordRequired,

  /// Creating the WebViewer instance failed (`INIT_FAILED` or an
  /// unclassified loader failure).
  ///
  /// **Since:** 3.3.0
  initializationFailed,

  /// Loading a PDF document failed (`LOAD_FAILED`, `INVALID_SOURCE`, or
  /// `UNSUPPORTED_FORMAT`).
  ///
  /// **Since:** 3.3.0
  documentLoadFailed,

  /// The WASM runtime ran out of memory or the worker crashed
  /// (`WASM_OOM`, `WORKER_CRASHED`). Recreate the reader; retrying the same
  /// operation on the same instance is not supported.
  ///
  /// **Since:** 3.3.0
  runtimeExhausted,

  /// The SDK denied the operation (`PERMISSION_DENIED`), for example writing
  /// to a document opened with a user password.
  ///
  /// **Since:** 3.3.0
  permissionDenied,

  /// A WebViewer controller operation failed for another reason.
  ///
  /// **Since:** 3.3.0
  operationFailed,

  /// A WebViewer operation exceeded the configured timeout (`TIMEOUT` or the
  /// Flutter-side watchdog).
  ///
  /// **Since:** 3.3.0
  operationTimedOut,

  /// The host application stopped waiting for an operation (`CANCELLED`).
  ///
  /// **Since:** 3.3.0
  operationCancelled,

  /// The current WebViewer runtime does not expose the requested capability.
  ///
  /// **Since:** 3.3.0
  capabilityUnavailable,

  /// WebViewer returned data in an unsupported representation.
  ///
  /// **Since:** 3.3.0
  invalidResult,
}

/// The integration stage in which a WebViewer failure occurred.
///
/// **Since:** 3.3.0
enum CPDFWebViewerErrorStage {
  /// The failure stage is unknown.
  unknown,

  /// WebViewer script and runtime loading.
  runtimeLoading,

  /// Viewer instance creation.
  viewerInitialization,

  /// PDF document loading or replacement.
  documentLoading,

  /// Page, zoom, search, tool, UI, or other controller operations.
  viewerOperation,

  /// PDF byte export.
  documentExport,

  /// Browser download flow.
  documentDownload,

  /// Browser print flow.
  documentPrinting,
}

/// Error raised by the ComPDFKit WebViewer bridge.
///
/// **Since:** 3.3.0
class CPDFWebViewerException implements Exception {
  /// Stable error category.
  final CPDFWebViewerErrorCode code;

  /// Integration stage in which the failure occurred.
  final CPDFWebViewerErrorStage stage;

  /// Human-readable error message.
  final String message;

  /// Original JavaScript or Dart error, when available.
  final Object? cause;

  /// Whether retrying the operation may succeed without changing input.
  final bool isRetryable;

  /// Original machine-readable Web SDK error code, when officially defined.
  ///
  /// WebViewer 3.0.0 provides two stable code sets: `WebViewerError.code`
  /// (loader failures) and `ComPDFKitError.code` (runtime failures). The
  /// bridge copies the raw SDK string here, for example `'INVALID_LICENSE'`
  /// or `'PASSWORD_REQUIRED'`; Flutter-side classifications leave `null`.
  ///
  /// **Since:** 3.3.0
  final String? webSdkCode;

  /// Creates an unclassified exception.
  ///
  /// This constructor is retained for source compatibility. New bridge code
  /// should use [CPDFWebViewerException.details].
  const CPDFWebViewerException(this.message, [this.cause])
      : code = CPDFWebViewerErrorCode.unknown,
        stage = CPDFWebViewerErrorStage.unknown,
        isRetryable = false,
        webSdkCode = null;

  /// Creates an exception with stable machine-readable details.
  const CPDFWebViewerException.details({
    required this.code,
    required this.stage,
    required this.message,
    this.cause,
    this.isRetryable = false,
    this.webSdkCode,
  });

  @override
  String toString() => 'CPDFWebViewerException: $message';
}
