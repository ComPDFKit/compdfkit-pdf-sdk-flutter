// Copyright © 2014-2026 PDF Technologies, Inc. All Rights Reserved.
//
// THIS SOURCE CODE AND ANY ACCOMPANYING DOCUMENTATION ARE PROTECTED BY INTERNATIONAL COPYRIGHT LAW
// AND MAY NOT BE RESOLD OR REDISTRIBUTED. USAGE IS BOUND TO THE ComPDFKit LICENSE AGREEMENT.
// UNAUTHORIZED REPRODUCTION OR DISTRIBUTION IS SUBJECT TO CIVIL AND CRIMINAL PENALTIES.
// This notice may not be removed from this file.

import 'cpdf_web_viewer_options.dart';

/// WebViewer theme (`WebViewerOptions.theme`).
enum CPDFWebViewerTheme {
  /// Light chrome around the document.
  light,

  /// Dark chrome around the document.
  dark,
}

/// Configuration used only by the ComPDFKit WebViewer integration.
///
/// The fields map to the WebViewer 3.0.0 `WebViewerOptions` contract; the
/// initial document-view settings (spread, scroll, toolbar group, sidebar,
/// viewer tool, read-only override) are applied by the Flutter adapter after
/// the initial document loads because 3.0.0 has no constructor options for
/// them.
///
/// Example:
/// ```dart
/// const configuration = CPDFWebViewerConfiguration(
///   showToolbar: false,
///   theme: CPDFWebViewerTheme.dark,
///   defaultLanguage: 'zh-CN',
/// );
/// ```
class CPDFWebViewerConfiguration {
  /// Default application-hosted WebViewer directory.
  static const String defaultAssetBasePath = 'compdfkit-webviewer';

  /// Optional override for the WebViewer runtime base URL.
  ///
  /// By default, the viewer loads from `compdfkit-webviewer/` relative to the
  /// deployed Flutter Web application. Copy the official WebViewer
  /// distribution to the host application's `web/compdfkit-webviewer/`
  /// directory, or provide another same-origin URL here. The value is
  /// forwarded as WebViewer's `path`; the loader derives
  /// `uiPath = ${path}webviewer/` unless [uiPath] is set. WebViewer 3.0.0
  /// resolves to an unusable `undefined` instance when the UI is cross-origin,
  /// so cross-origin CDN URLs are not supported by this integration.
  final String? assetBaseUrl;

  /// Optional override for the viewer UI directory, forwarded as WebViewer's
  /// `uiPath`. Null lets the loader derive it from [assetBaseUrl]. Must stay
  /// same-origin with the host application.
  ///
  /// **Since:** 3.3.0
  final String? uiPath;

  /// Optional override for the Worker directory, forwarded as WebViewer's
  /// `workerPath`. Null keeps the SDK default `${uiPath}lib/`.
  ///
  /// **Since:** 3.3.0
  final String? workerPath;

  /// Optional directory containing a custom `fonts.json` manifest.
  ///
  /// Forwarded as WebViewer's `webFontURL`. The SDK fetches the manifest and
  /// its font files; each entry has a `family` alias and a `filePath` relative
  /// to this directory. Use that alias when creating free text. Font picker
  /// configuration alone does not load font files. The host must serve these
  /// resources with any required CORS permissions. Null leaves SDK defaults
  /// unchanged. Relative URLs resolve against the deployed application URL;
  /// a trailing slash is added automatically. HTTP(S) URLs only are accepted
  /// by [resolveWebFontUrl]. Changing this value on a mounted reader recreates
  /// the Viewer and reloads its document. Export unsaved changes before changing
  /// the configuration; controllers from the previous Viewer become invalid.
  ///
  /// **Since:** 3.3.0
  final String? webFontUrl;

  /// Whether the WebViewer header toolbar is visible.
  final bool showToolbar;

  /// Initial WebViewer theme.
  final CPDFWebViewerTheme theme;

  /// Maximum time allowed for each runtime, viewer, or document loading stage.
  final Duration loadTimeout;

  /// Initial interface language, forwarded as WebViewer's `defaultLanguage`
  /// (for example `'en'` or `'zh-CN'`). Setting this avoids the language
  /// flash of applying [initialLanguage] after the first document loads.
  ///
  /// **Since:** 3.3.0
  final String? defaultLanguage;

  /// Opens the viewer in read-only mode, forwarded as WebViewer's
  /// `isReadOnly`. Annotation and form interactions are disabled; PDF
  /// permissions are unchanged. For runtime changes use
  /// `CPDFWebReaderController.setReadOnly` instead.
  ///
  /// **Since:** 3.3.0
  final bool isReadOnly;

  /// Viewer `dataElement` identifiers hidden at startup, forwarded as
  /// WebViewer's `disabledElements`. Null forwards nothing.
  ///
  /// **Since:** 3.3.0
  final List<String>? disabledElements;

  /// Whether the viewer keeps the PDF worker alive after the last instance is
  /// disposed, forwarded as WebViewer's `keepWorkerOnDispose`. Enabling this
  /// speeds up re-creation in single-page applications at the cost of keeping
  /// the worker (and its memory) alive.
  ///
  /// **Since:** 3.3.0
  final bool keepWorkerOnDispose;

  /// Persistent key prefix for this instance, forwarded as WebViewer's
  /// `instanceId`. Use distinct values when several viewers must keep
  /// separate persisted state. Null lets the loader derive the key from the
  /// host element id.
  ///
  /// **Since:** 3.3.0
  final String? instanceId;

  /// CSP nonce used by the viewer to inject inline styles under a strict
  /// Content-Security-Policy, forwarded as WebViewer's `cspNonce`.
  ///
  /// **Since:** 3.3.0
  final String? cspNonce;

  /// Creates the PDF worker from a script URL instead of `blob:`, forwarded
  /// as WebViewer's `disableObjectURLBlobs`. Required on hosts whose CSP
  /// forbids `blob:` workers.
  ///
  /// **Since:** 3.3.0
  final bool disableObjectURLBlobs;

  /// Number of rendering workers, forwarded as WebViewer's
  /// `renderWorkerCount`. Null keeps the SDK default.
  ///
  /// **Since:** 3.3.0
  final int? renderWorkerCount;

  /// Optional override for the fallback font file, forwarded as WebViewer's
  /// `customFontURL`. Null keeps the SDK default; the empty string disables
  /// the fallback font.
  ///
  /// **Since:** 3.3.0
  final String? customFontUrl;

  /// Optional page arrangement applied after the initial document loads.
  ///
  /// Use `CPDFWebReaderController.setSpreadMode` for later changes to avoid
  /// recreating the Viewer.
  ///
  /// **Since:** 3.3.0
  final CPDFWebSpreadMode? initialSpreadMode;

  /// Optional page scrolling direction applied after the document loads.
  ///
  /// **Since:** 3.3.0
  final CPDFWebScrollMode? initialScrollMode;

  /// Optional language for WebViewer's built-in user interface, applied after
  /// the initial document loads. Prefer [defaultLanguage] to avoid a visible
  /// language switch.
  ///
  /// **Since:** 3.3.0
  final CPDFWebLanguage? initialLanguage;

  /// Optional read-only override applied after the initial document loads.
  ///
  /// This controls editing interactions and does not change PDF permissions.
  /// Prefer [isReadOnly] when the reader should open read-only directly.
  ///
  /// **Since:** 3.3.0
  final bool? initialReadOnly;

  /// Optional built-in toolbar group selected after the document loads.
  ///
  /// **Since:** 3.3.0
  final CPDFWebToolbarGroup? initialToolbarGroup;

  /// Optional built-in left-sidebar tab opened after the document loads.
  ///
  /// **Since:** 3.3.0
  final CPDFWebSidebar? initialSidebar;

  /// Optional built-in interaction tool selected after the document loads.
  ///
  /// **Since:** 3.3.0
  final CPDFWebViewerTool? initialViewerTool;

  /// Creates WebViewer 3.0.0 initialization and initial document-view
  /// settings.
  ///
  /// [assetBaseUrl] must resolve to a same-origin runtime directory in a
  /// browser. [loadTimeout] applies independently to runtime, viewer, and
  /// document loading stages and must be greater than zero. Initial settings
  /// are applied after the first document loads and may throw
  /// `CPDFWebViewerException` during reader creation when the installed runtime
  /// does not expose a requested capability.
  const CPDFWebViewerConfiguration({
    this.assetBaseUrl,
    this.uiPath,
    this.workerPath,
    this.webFontUrl,
    this.showToolbar = true,
    this.theme = CPDFWebViewerTheme.light,
    this.loadTimeout = const Duration(seconds: 45),
    this.defaultLanguage,
    this.isReadOnly = false,
    this.disabledElements,
    this.keepWorkerOnDispose = false,
    this.instanceId,
    this.cspNonce,
    this.disableObjectURLBlobs = false,
    this.renderWorkerCount,
    this.customFontUrl,
    this.initialSpreadMode,
    this.initialScrollMode,
    this.initialLanguage,
    this.initialReadOnly,
    this.initialToolbarGroup,
    this.initialSidebar,
    this.initialViewerTool,
  });

  /// Validates values before WebViewer initialization.
  ///
  /// Example: `configuration.validate();`
  void validate() {
    if (assetBaseUrl != null && assetBaseUrl!.trim().isEmpty) {
      throw ArgumentError.value(
        assetBaseUrl,
        'assetBaseUrl',
        'Asset base URL cannot be empty',
      );
    }
    if (uiPath != null && uiPath!.trim().isEmpty) {
      throw ArgumentError.value(uiPath, 'uiPath', 'UI path cannot be empty');
    }
    if (workerPath != null && workerPath!.trim().isEmpty) {
      throw ArgumentError.value(
          workerPath, 'workerPath', 'Worker path cannot be empty');
    }
    if (webFontUrl != null && webFontUrl!.trim().isEmpty) {
      throw ArgumentError.value(
          webFontUrl, 'webFontUrl', 'Font directory URL cannot be empty');
    }
    if (instanceId != null && instanceId!.trim().isEmpty) {
      throw ArgumentError.value(
          instanceId, 'instanceId', 'Instance ID cannot be empty');
    }
    if (renderWorkerCount != null && renderWorkerCount! < 1) {
      throw ArgumentError.value(renderWorkerCount, 'renderWorkerCount',
          'Render worker count must be greater than zero');
    }
    if (loadTimeout <= Duration.zero) {
      throw ArgumentError.value(
        loadTimeout,
        'loadTimeout',
        'Load timeout must be greater than zero',
      );
    }
  }

  /// Resolves the optional font directory to an absolute HTTP(S) URL.
  ///
  /// Returns null when custom font loading is not configured. Rejects URLs
  /// containing credentials, queries, or fragments so `fonts.json` and font
  /// file paths can be appended without changing their meaning.
  ///
  /// **Since:** 3.3.0
  String? resolveWebFontUrl(Uri applicationUri) {
    validate();
    if (webFontUrl == null) {
      return null;
    }
    final resolved = applicationUri.resolve(webFontUrl!.trim());
    if (!{'http', 'https'}.contains(resolved.scheme) ||
        resolved.host.isEmpty ||
        resolved.userInfo.isNotEmpty ||
        resolved.hasQuery ||
        resolved.hasFragment) {
      throw ArgumentError.value(webFontUrl, 'webFontUrl',
          'Font directory must be an HTTP(S) URL without credentials, query, or fragment');
    }
    final value = resolved.toString();
    return value.endsWith('/') ? value : '$value/';
  }

  /// Resolves and validates the runtime directory for a deployed Web app.
  ///
  /// The WebViewer UI must share the application's origin because WebViewer
  /// 3.0.0 resolves to an unusable `undefined` instance when the UI is
  /// cross-origin.
  ///
  /// Example: `configuration.resolveAssetBaseUrl(Uri.base);`
  String resolveAssetBaseUrl(Uri applicationUri) {
    validate();
    final resolved = applicationUri.resolve(
      assetBaseUrl ?? defaultAssetBasePath,
    );
    if ((applicationUri.scheme == 'http' || applicationUri.scheme == 'https') &&
        ((resolved.scheme != 'http' && resolved.scheme != 'https') ||
            resolved.origin != applicationUri.origin)) {
      throw ArgumentError.value(
        assetBaseUrl,
        'assetBaseUrl',
        'WebViewer assets must use the same origin as the Flutter Web app',
      );
    }
    return resolved.toString();
  }
}
