// Copyright © 2014-2026 PDF Technologies, Inc. All Rights Reserved.
//
// THIS SOURCE CODE AND ANY ACCOMPANYING DOCUMENTATION ARE PROTECTED BY INTERNATIONAL COPYRIGHT LAW
// AND MAY NOT BE RESOLD OR REDISTRIBUTED. USAGE IS BOUND TO THE ComPDFKit LICENSE AGREEMENT.
// UNAUTHORIZED REPRODUCTION OR DISTRIBUTION IS SUBJECT TO CIVIL AND CRIMINAL PENALTIES.
// This notice may not be removed from this file.

import 'dart:async';

import 'package:compdfkit_flutter/compdfkit_web.dart';
import 'package:flutter/foundation.dart';

import 'documents/web_document_catalog.dart';
import 'documents/web_document_info.dart';
import 'web_viewer_api.dart';
import 'web_viewer_tool_metadata.dart';

enum WebViewerPhase { initializing, ready, error, disposed }

enum WebOperationPhase { idle, running, success, error }

enum WebProgrammaticSearchScope { document, currentPage }

class _DocumentReplacementCancelled implements Exception {}

class WebOperationFeedback {
  const WebOperationFeedback({
    required this.phase,
    required this.title,
    required this.message,
  });

  const WebOperationFeedback.idle(String message)
      : this(
          phase: WebOperationPhase.idle,
          title: 'Viewer status',
          message: message,
        );

  final WebOperationPhase phase;
  final String title;
  final String message;
}

class WebLifecycleEvent {
  const WebLifecycleEvent({
    required this.name,
    required this.details,
    required this.occurredAt,
  });

  final String name;
  final String details;
  final DateTime occurredAt;
}

/// Owns the WebViewer session and exposes typed operations to scenario widgets.
class WebViewerSessionController extends ChangeNotifier {
  WebViewerSessionController({
    required this.sampleDocumentUrl,
    required String assetBaseUrl,
    CPDFWebSpreadMode? initialSpreadMode,
    CPDFWebScrollMode? initialScrollMode,
  })  : _assetBaseUrl = assetBaseUrl,
        _spreadMode = initialSpreadMode ?? CPDFWebSpreadMode.singlePage,
        _scrollMode = initialScrollMode ?? CPDFWebScrollMode.vertical,
        _currentDocument = WebDocumentInfo(
          displayName: webDocumentPresets.first.title,
          sourceKind: WebDocumentSourceKind.url,
          url: sampleDocumentUrl,
        );

  final String sampleDocumentUrl;
  String? widgetLicense;

  Future<bool> runDemoOperation(
          String title, Future<String> Function(WebViewerApi api) action) =>
      _execute<String>(title, action, (message) => message);

  Future<void> applyWidgetLicense(
      String? license, Future<bool> Function() confirm) async {
    if (license != null && license.trim().isEmpty) {
      _setValidationError('Configure COMPDFKIT_WEB_WIDGET_LICENSE first.');
      return;
    }
    if (!canChangeLicenseSource) {
      return;
    }
    // A failed Viewer has no usable API for hasChange. Recover by replacing
    // its creation parameters; a live Viewer still requires the usual check.
    if (_viewerPhase == WebViewerPhase.error && _api == null) {
      widgetLicense = license;
      _recreate('Applying the selected license source...');
      return;
    }
    final succeeded = await _execute<void>(
        'Change license source',
        (api) => _confirmReplacement(api, confirm),
        (_) => 'Ready to recreate.');
    if (succeeded) {
      widgetLicense = license;
      _recreate('Applying the selected license source...');
    }
  }

  Future<void> refreshSearchState() async {
    List<CPDFWebSearchResult> results = [];
    int? index;
    final succeeded = await _execute<void>('Read controller search state',
        (api) async {
      results = api.searchResults;
      index = api.activeSearchResultIndex;
    },
        (_) =>
            'Controller snapshot refreshed. Built-in UI selection is not synchronized.');
    if (succeeded) {
      _searchResults = List.of(results);
      _activeSearchResultIndex = index;
      notifyListeners();
    }
  }

  WebViewerApi? _api;
  WebViewerPhase _viewerPhase = WebViewerPhase.initializing;
  WebOperationFeedback _feedback = const WebOperationFeedback.idle(
    'Initializing WebViewer...',
  );
  final List<WebLifecycleEvent> _events = <WebLifecycleEvent>[];
  int _viewerGeneration = 0;
  int _pageIndex = 0;
  int? _pageCount;
  double? _scale;
  int _documentLoadedCount = 0;
  CPDFWebViewerTool? _activeViewerTool;
  String? _activeRuntimeToolName;
  Set<CPDFWebViewerTool> _availableViewerTools = <CPDFWebViewerTool>{};
  bool _viewerToolsLoaded = false;
  bool _leftPanelOpen = false;
  bool _headerVisible = true;
  final Set<CPDFWebActionLocation> _customActionLocations =
      <CPDFWebActionLocation>{};
  bool _customPanelAdded = false;
  bool _customPanelOpen = false;
  CPDFWebPanelSide _customPanelSide = CPDFWebPanelSide.right;
  bool _customStampsConfigured = false;
  bool _customFontsConfigured = false;
  bool? _formHighlightEnabled;
  CPDFWebViewerPanel _activePanel = CPDFWebViewerPanel.leftPanel;
  CPDFWebViewerTab _activePanelTab = CPDFWebViewerTab.thumbnails;
  bool _showToolbar = true;
  CPDFWebViewerTheme _theme = CPDFWebViewerTheme.light;
  CPDFWebLanguage? _initialLanguage;
  bool? _initialReadOnly;
  CPDFWebToolbarGroup? _initialToolbarGroup;
  CPDFWebSidebar? _initialSidebar;
  CPDFWebViewerTool? _initialViewerTool;
  int _timeoutSeconds = 45;
  String _assetBaseUrl;

  /// WebViewer 3.0.0 keeps the PDF worker alive across `UI.dispose()`, so the
  /// next instance skips the worker start-up cost.
  bool _keepWorkerOnDispose = false;
  WebDocumentInfo _currentDocument;
  List<CPDFWebSearchResult> _searchResults = <CPDFWebSearchResult>[];
  int? _activeSearchResultIndex;
  bool _documentReady = false;
  String _searchQuery = '';
  bool _searchPerformed = false;
  bool _searchCleared = false;
  CPDFWebFitMode _fitMode = CPDFWebFitMode.page;
  CPDFWebSpreadMode _spreadMode;
  CPDFWebScrollMode _scrollMode;
  int _viewRotation = 0;
  List<CPDFWebOutline> _outlines = <CPDFWebOutline>[];
  bool _outlineLoaded = false;
  String _selectedText = '';
  bool _selectionRead = false;
  List<CPDFWebSearchResult> _programmaticSearchResults =
      <CPDFWebSearchResult>[];
  List<CPDFWebSearchResult> _programmaticViewerResults =
      <CPDFWebSearchResult>[];
  int? _selectedProgrammaticResultIndex;
  String _programmaticSearchQuery = '';
  WebProgrammaticSearchScope _programmaticSearchScope =
      WebProgrammaticSearchScope.document;
  bool _programmaticSearchPerformed = false;
  bool _programmaticSearchCleared = false;

  WebViewerPhase get viewerPhase => _viewerPhase;
  WebOperationFeedback get feedback => _feedback;
  List<WebLifecycleEvent> get events => List.unmodifiable(_events);
  int get viewerGeneration => _viewerGeneration;
  int get pageIndex => _pageIndex;
  int? get pageCount => _pageCount;
  double? get scale => _scale;
  int get documentLoadedCount => _documentLoadedCount;
  CPDFWebViewerTool? get activeViewerTool => _activeViewerTool;
  String? get activeRuntimeToolName => _activeRuntimeToolName;
  Set<CPDFWebViewerTool> get availableViewerTools =>
      Set<CPDFWebViewerTool>.unmodifiable(_availableViewerTools);
  bool get viewerToolsLoaded => _viewerToolsLoaded;
  bool get leftPanelOpen => _leftPanelOpen;
  bool get headerVisible => _headerVisible;
  Set<CPDFWebActionLocation> get customActionLocations =>
      Set<CPDFWebActionLocation>.unmodifiable(_customActionLocations);
  bool get customPanelAdded => _customPanelAdded;
  bool get customPanelOpen => _customPanelOpen;
  CPDFWebPanelSide get customPanelSide => _customPanelSide;
  bool get customStampsConfigured => _customStampsConfigured;
  bool get customFontsConfigured => _customFontsConfigured;
  bool? get formHighlightEnabled => _formHighlightEnabled;
  CPDFWebViewerPanel get activePanel => _activePanel;
  CPDFWebViewerTab get activePanelTab => _activePanelTab;
  bool get showToolbar => _showToolbar;
  CPDFWebViewerTheme get theme => _theme;
  CPDFWebLanguage? get initialLanguage => _initialLanguage;
  bool? get initialReadOnly => _initialReadOnly;
  CPDFWebToolbarGroup? get initialToolbarGroup => _initialToolbarGroup;
  CPDFWebSidebar? get initialSidebar => _initialSidebar;
  CPDFWebViewerTool? get initialViewerTool => _initialViewerTool;
  int get timeoutSeconds => _timeoutSeconds;
  String get assetBaseUrl => _assetBaseUrl;

  /// Whether the runtime keeps the PDF worker alive when the Viewer is disposed.
  bool get keepWorkerOnDispose => _keepWorkerOnDispose;
  WebDocumentInfo get currentDocument => _currentDocument;
  List<CPDFWebSearchResult> get searchResults =>
      List.unmodifiable(_searchResults);
  int? get activeSearchResultIndex => _activeSearchResultIndex;
  bool get documentReady => _documentReady;
  String get searchQuery => _searchQuery;
  bool get searchPerformed => _searchPerformed;
  bool get searchCleared => _searchCleared;
  CPDFWebFitMode get fitMode => _fitMode;
  CPDFWebSpreadMode get spreadMode => _spreadMode;
  CPDFWebScrollMode get scrollMode => _scrollMode;
  int get viewRotation => _viewRotation;
  List<CPDFWebOutline> get outlines => List.unmodifiable(_outlines);
  bool get outlineLoaded => _outlineLoaded;
  String get selectedText => _selectedText;
  bool get selectionRead => _selectionRead;
  List<CPDFWebSearchResult> get programmaticSearchResults =>
      List.unmodifiable(_programmaticSearchResults);
  int? get selectedProgrammaticResultIndex => _selectedProgrammaticResultIndex;
  String get programmaticSearchQuery => _programmaticSearchQuery;
  WebProgrammaticSearchScope get programmaticSearchScope =>
      _programmaticSearchScope;
  bool get programmaticSearchPerformed => _programmaticSearchPerformed;
  bool get programmaticSearchCleared => _programmaticSearchCleared;
  bool get isBusy => _feedback.phase == WebOperationPhase.running;
  bool get canRun =>
      _viewerPhase == WebViewerPhase.ready && _documentReady && !isBusy;
  bool get canChangeLicenseSource =>
      canRun ||
      (_viewerPhase == WebViewerPhase.error && _api == null && !isBusy);

  CPDFWebDocumentSource get initialDocument =>
      CPDFWebDocumentSource.url(sampleDocumentUrl);

  CPDFWebViewerConfiguration get configuration => CPDFWebViewerConfiguration(
        assetBaseUrl:
            _assetBaseUrl.trim().isEmpty ? null : _assetBaseUrl.trim(),
        showToolbar: _showToolbar,
        theme: _theme,
        loadTimeout: Duration(seconds: _timeoutSeconds),
        initialSpreadMode: _spreadMode,
        initialScrollMode: _scrollMode,
        initialLanguage: _initialLanguage,
        initialReadOnly: _initialReadOnly,
        initialToolbarGroup: _initialToolbarGroup,
        initialSidebar: _initialSidebar,
        initialViewerTool: _initialViewerTool,
        keepWorkerOnDispose: _keepWorkerOnDispose,
      );

  void attach(CPDFWebReaderController controller) {
    attachApi(CPDFWebViewerApi(controller), documentLoaded: false);
  }

  @visibleForTesting
  void attachApi(WebViewerApi api, {bool documentLoaded = true}) {
    final isDocumentReady = documentLoaded || _documentReady;
    _api = api;
    _viewerPhase = WebViewerPhase.ready;
    _documentReady = isDocumentReady;
    _feedback = WebOperationFeedback.idle(
      isDocumentReady ? 'WebViewer is ready.' : 'Loading the PDF document...',
    );
    _recordEvent('onCreated', 'Controller is ready.');
    notifyListeners();
    unawaited(refreshSnapshot(showFeedback: false));
    unawaited(refreshAvailableViewerTools(showFeedback: false));
  }

  void onPageChanged(int pageIndex) {
    _pageIndex = pageIndex;
    _recordEvent('onPageChanged', 'Page ${pageIndex + 1}');
    notifyListeners();
  }

  void onDocumentLoaded() {
    final operationInProgress = isBusy;
    _clearDocumentState();
    _documentReady = true;
    _documentLoadedCount++;
    if (!operationInProgress) {
      _feedback = const WebOperationFeedback.idle('WebViewer is ready.');
    }
    _recordEvent(
      'onDocumentLoaded',
      'Document loaded $_documentLoadedCount time(s).',
    );
    notifyListeners();
    if (_api != null && !operationInProgress) {
      unawaited(refreshSnapshot(showFeedback: false));
      unawaited(_refreshViewRotation());
      unawaited(refreshAvailableViewerTools(showFeedback: false));
    }
  }

  void onViewerError(Object error) {
    final recoverable = _api != null &&
        error is CPDFWebViewerException &&
        (error.code == CPDFWebViewerErrorCode.documentLoadFailed ||
            error.code == CPDFWebViewerErrorCode.capabilityUnavailable ||
            error.code == CPDFWebViewerErrorCode.invalidResult);
    if (!recoverable) {
      _api = null;
      _viewerPhase = WebViewerPhase.error;
    }
    _feedback = WebOperationFeedback(
      phase: WebOperationPhase.error,
      title: 'Viewer error',
      message:
          '${_formatError(error)} ${recoverable ? 'Check the document or operation and try again.' : 'Recreate the Viewer to continue.'}',
    );
    _recordEvent('onError', _formatError(error));
    notifyListeners();
  }

  void onScaleChanged(double scale) {
    _scale = scale;
    notifyListeners();
  }

  void onTextSelected() {
    if (canRun) {
      unawaited(readSelectedText());
    }
  }

  Future<void> _refreshViewRotation() async {
    final api = _api;
    if (api == null || !_documentReady) {
      return;
    }
    try {
      final rotation = await api.getViewRotation();
      if (identical(api, _api)) {
        _viewRotation = rotation;
        notifyListeners();
      }
    } catch (_) {
      // Rotation is supplementary state; operation errors remain user-driven.
    }
  }

  Future<bool> loadUrl(
    String url, {
    String? displayName,
    Future<bool> Function()? confirmDiscard,
  }) async {
    final normalizedUrl = url.trim();
    final succeeded = await _execute<void>(
      'Load document',
      (api) async {
        await _confirmReplacement(api, confirmDiscard);
        _clearDocumentState();
        return api.loadDocument(CPDFWebDocumentSource.url(normalizedUrl));
      },
      (_) => 'Loaded the document from its URL source.',
      refreshAfter: true,
    );
    if (succeeded) {
      _currentDocument = WebDocumentInfo(
        displayName: displayName ?? _fileNameFromUrl(normalizedUrl),
        sourceKind: WebDocumentSourceKind.url,
        url: normalizedUrl,
      );
      notifyListeners();
    }
    return succeeded;
  }

  Future<bool> loadBytes(
    Uint8List bytes, {
    String fileName = 'sample.pdf',
    String? displayName,
    Future<bool> Function()? confirmDiscard,
  }) async {
    final succeeded = await _execute<void>(
      'Load document bytes',
      (api) async {
        await _confirmReplacement(api, confirmDiscard);
        _clearDocumentState();
        return api.loadDocument(
          CPDFWebDocumentSource.bytes(bytes, fileName: fileName),
        );
      },
      (_) => 'Loaded $fileName (${_formatBytes(bytes.length)}).',
      refreshAfter: true,
    );
    if (succeeded) {
      _currentDocument = WebDocumentInfo(
        displayName: displayName ?? fileName,
        sourceKind: WebDocumentSourceKind.bytes,
        byteCount: bytes.length,
      );
      notifyListeners();
    }
    return succeeded;
  }

  Future<void> previousPage() => _execute<void>(
        'Previous page',
        (api) => api.previousPage(),
        (_) => 'Moved to the previous page.',
        refreshAfter: true,
      );

  Future<void> _confirmReplacement(
    WebViewerApi api,
    Future<bool> Function()? confirm,
  ) async {
    if (await api.hasChange()) {
      if (confirm == null || !await confirm()) {
        throw _DocumentReplacementCancelled();
      }
    }
    if (!identical(api, _api)) {
      throw _DocumentReplacementCancelled();
    }
  }

  Future<void> nextPage() => _execute<void>(
        'Next page',
        (api) => api.nextPage(),
        (_) => 'Moved to the next page.',
        refreshAfter: true,
      );

  Future<void> goToPage(int oneBasedPage) async {
    if (oneBasedPage < 1) {
      _setValidationError('Page must be 1 or greater.');
      return;
    }
    await _execute<void>(
      'Go to page',
      (api) => api.setCurrentPageIndex(oneBasedPage - 1),
      (_) => 'Moved to page $oneBasedPage.',
      refreshAfter: true,
    );
  }

  Future<void> zoomIn() => _execute<void>(
        'Zoom in',
        (api) => api.zoomIn(),
        (_) => 'Zoomed in.',
        refreshAfter: true,
      );

  Future<void> zoomOut() => _execute<void>(
        'Zoom out',
        (api) => api.zoomOut(),
        (_) => 'Zoomed out.',
        refreshAfter: true,
      );

  Future<void> setScale(double scale) => _execute<void>(
        'Set zoom',
        (api) => api.setScale(scale),
        (_) => 'Zoom set to ${(scale * 100).round()}%.',
        refreshAfter: true,
      );

  Future<void> setFitMode(CPDFWebFitMode mode) async {
    final succeeded = await _execute<void>(
      'Set page fit',
      (api) => api.setFitMode(mode),
      (_) => 'Page fit set to ${_fitModeLabel(mode)}.',
    );
    if (succeeded) {
      _fitMode = mode;
      notifyListeners();
    }
  }

  Future<void> setSpreadMode(CPDFWebSpreadMode mode) async {
    final succeeded = await _execute<void>(
      'Set page spread',
      (api) => api.setSpreadMode(mode),
      (_) => 'Page spread set to ${_spreadModeLabel(mode)}.',
    );
    if (succeeded) {
      _spreadMode = mode;
      notifyListeners();
    }
  }

  Future<void> setScrollMode(CPDFWebScrollMode mode) async {
    final succeeded = await _execute<void>(
      'Set scrolling',
      (api) => api.setScrollMode(mode),
      (_) => 'Scrolling set to ${_scrollModeLabel(mode)}.',
    );
    if (succeeded) {
      _scrollMode = mode;
      notifyListeners();
    }
  }

  Future<void> rotateView(int delta) async {
    var rotation = _viewRotation;
    final succeeded = await _execute<int>('Rotate view', (api) async {
      final current = await api.getViewRotation();
      await api.setViewRotation(current + delta);
      rotation = await api.getViewRotation();
      return rotation;
    }, (value) => 'View rotation set to $value degrees.');
    if (succeeded) {
      _viewRotation = rotation;
      notifyListeners();
    }
  }

  Future<void> loadOutlines() async {
    var outlines = <CPDFWebOutline>[];
    final succeeded = await _execute<List<CPDFWebOutline>>(
      'Read document outline',
      (api) async => outlines = await api.getOutlines(),
      (value) => value.isEmpty
          ? 'This document has no outline.'
          : 'Loaded ${value.length} top-level outline item(s).',
    );
    if (succeeded) {
      _outlines = outlines;
      _outlineLoaded = true;
      notifyListeners();
    }
  }

  Future<void> openOutline(CPDFWebOutline outline) async {
    final pageIndex = outline.pageIndex;
    if (pageIndex == null) {
      _setValidationError('This outline item has no PDF page destination.');
      return;
    }
    await _execute<void>(
      'Open outline item',
      (api) => api.setCurrentPageIndex(pageIndex),
      (_) => 'Opened ${outline.title} on page ${pageIndex + 1}.',
      refreshAfter: true,
    );
  }

  Future<void> readSelectedText() async {
    var text = '';
    final succeeded = await _execute<String>(
      'Read selected text',
      (api) async => text = await api.getSelectedText(),
      (value) => value.isEmpty
          ? 'No text is currently selected.'
          : 'Read ${value.length} selected character(s).',
    );
    if (succeeded) {
      _selectedText = text;
      _selectionRead = true;
      notifyListeners();
    }
  }

  Future<void> search(String text) async {
    if (text.trim().isEmpty) {
      _setValidationError('Enter text to search.');
      return;
    }
    List<CPDFWebSearchResult> results = <CPDFWebSearchResult>[];
    final succeeded = await _execute<List<CPDFWebSearchResult>>(
      'Search document',
      (api) async {
        await api.setSearchHighlightColors(
          searchResult: '#FFD54F',
          activeSearchResult: '#FF6D00',
        );
        results = await api.search(text.trim());
        return results;
      },
      (value) => value.isEmpty
          ? 'No matches for “${text.trim()}”.'
          : 'Found ${value.length} match(es) for “${text.trim()}”.',
    );
    if (succeeded) {
      _searchResults = results;
      _activeSearchResultIndex = results.isEmpty ? null : 0;
      _searchQuery = text.trim();
      _searchPerformed = true;
      _searchCleared = false;
      notifyListeners();
      await refreshSearchState();
    } else {
      _searchResults = <CPDFWebSearchResult>[];
      _activeSearchResultIndex = null;
      notifyListeners();
    }
  }

  Future<void> clearSearch() async {
    final succeeded = await _execute<void>(
      'Clear search',
      (api) => api.clearSearchResults(),
      (_) => 'Search results cleared.',
    );
    if (succeeded) {
      _searchResults = <CPDFWebSearchResult>[];
      _activeSearchResultIndex = null;
      _searchQuery = '';
      _searchPerformed = false;
      _searchCleared = true;
      notifyListeners();
      await refreshSearchState();
    }
  }

  Future<void> runProgrammaticSearch(
    String query,
    WebProgrammaticSearchScope scope,
  ) async {
    final normalizedQuery = query.trim();
    if (normalizedQuery.isEmpty) {
      _setValidationError('Enter text to search.');
      return;
    }
    final submittedPageIndex = _pageIndex;
    var results = <CPDFWebSearchResult>[];
    var viewerResults = <CPDFWebSearchResult>[];
    final succeeded = await _execute<List<CPDFWebSearchResult>>(
      'Search result data',
      (api) async {
        await api.setSearchHighlightColors(
          searchResult: '#FFD54F',
          activeSearchResult: '#FF6D00',
        );
        // Keep the viewer-owned results separately. WebViewer only accepts
        // results returned by search() for displaySearchResult; searchText()
        // returns data-only matches without viewer handles.
        viewerResults = await api.search(normalizedQuery);
        results = await api.searchText(
          normalizedQuery,
          pageIndex: scope == WebProgrammaticSearchScope.currentPage
              ? submittedPageIndex
              : null,
        );
        if (results.isNotEmpty) {
          final typedResult = results.first;
          final viewerResult = viewerResults.firstWhere(
            (candidate) =>
                candidate.pageIndex == typedResult.pageIndex &&
                candidate.pageResultIndex == typedResult.pageResultIndex,
          );
          await api.selectSearchResult(viewerResult);
        }
        return results;
      },
      (value) => value.isEmpty
          ? 'No typed matches for “$normalizedQuery”.'
          : 'Loaded ${value.length} typed match(es) for “$normalizedQuery”.',
    );
    _programmaticSearchResults = succeeded ? results : <CPDFWebSearchResult>[];
    _programmaticViewerResults =
        succeeded ? viewerResults : <CPDFWebSearchResult>[];
    _selectedProgrammaticResultIndex =
        succeeded && results.isNotEmpty ? 0 : null;
    _programmaticSearchQuery = normalizedQuery;
    _programmaticSearchScope = scope;
    _programmaticSearchPerformed = true;
    _programmaticSearchCleared = false;
    notifyListeners();
  }

  Future<void> selectProgrammaticResult(int index) async {
    if (index < 0 || index >= _programmaticSearchResults.length) {
      _setValidationError('Select a result from the latest search.');
      return;
    }
    final result = _programmaticSearchResults[index];
    final succeeded = await _execute<void>(
      'Select typed result',
      (api) async {
        final matches = _programmaticViewerResults.where(
          (candidate) =>
              candidate.pageIndex == result.pageIndex &&
              candidate.pageResultIndex == result.pageResultIndex,
        );
        if (matches.length != 1) {
          throw StateError(
              'The matching Viewer result is unavailable. Search again.');
        }
        await api.selectSearchResult(matches.single);
      },
      (_) => 'Selected match ${index + 1} on page ${result.pageIndex + 1}.',
    );
    if (succeeded) {
      _selectedProgrammaticResultIndex = index;
      notifyListeners();
    }
  }

  Future<void> clearProgrammaticSearch() async {
    final succeeded = await _execute<void>(
      'Clear typed results',
      (api) => api.clearSearchResults(),
      (_) => 'Programmatic search results cleared.',
    );
    if (succeeded) {
      _programmaticSearchResults = <CPDFWebSearchResult>[];
      _programmaticViewerResults = <CPDFWebSearchResult>[];
      _selectedProgrammaticResultIndex = null;
      _programmaticSearchQuery = '';
      _programmaticSearchPerformed = false;
      _programmaticSearchCleared = true;
      notifyListeners();
    }
  }

  Future<void> previousSearchResult() => _moveSearchResult(-1);

  Future<void> nextSearchResult() => _moveSearchResult(1);

  Future<void> _moveSearchResult(int direction) async {
    if (_searchResults.isEmpty) {
      _setValidationError('Search for text before navigating results.');
      return;
    }
    final current = _activeSearchResultIndex ?? 0;
    final next =
        (current + direction + _searchResults.length) % _searchResults.length;
    final succeeded = await _execute<void>(
      direction < 0 ? 'Previous search result' : 'Next search result',
      (api) =>
          direction < 0 ? api.previousSearchResult() : api.nextSearchResult(),
      (_) => 'Showing result ${next + 1} of ${_searchResults.length}.',
    );
    if (succeeded) {
      _activeSearchResultIndex = next;
      notifyListeners();
      await refreshSearchState();
    }
  }

  Future<void> selectViewerTool(CPDFWebViewerTool tool) async {
    final previousTool = _activeViewerTool;
    final previousRuntimeName = _activeRuntimeToolName;
    final succeeded = await _execute<void>(
      'Select typed tool',
      (api) => api.setViewerTool(tool),
      (_) => '${tool.label} selected.',
    );
    if (succeeded) {
      _activeViewerTool = tool;
      _activeRuntimeToolName = null;
    } else {
      _activeViewerTool = previousTool;
      _activeRuntimeToolName = previousRuntimeName;
    }
    notifyListeners();
  }

  Future<void> clearViewerTool() async {
    final previousTool = _activeViewerTool;
    final previousRuntimeName = _activeRuntimeToolName;
    final succeeded = await _execute<void>(
      'Return to viewing mode',
      (api) => api.clearViewerTool(),
      (_) => 'Viewing mode selected.',
    );
    if (succeeded) {
      _activeViewerTool = null;
      _activeRuntimeToolName = null;
    } else {
      _activeViewerTool = previousTool;
      _activeRuntimeToolName = previousRuntimeName;
    }
    notifyListeners();
  }

  Future<void> selectRuntimeTool(String toolName) async {
    final normalizedName = toolName.trim();
    if (normalizedName.isEmpty) {
      _setValidationError('Enter a WebViewer runtime tool name.');
      return;
    }
    final previousTool = _activeViewerTool;
    final previousRuntimeName = _activeRuntimeToolName;
    final succeeded = await _execute<void>(
      'Select runtime tool',
      (api) => api.setTool(normalizedName),
      (_) => 'Runtime tool “$normalizedName” selected.',
    );
    if (succeeded) {
      _activeViewerTool = null;
      _activeRuntimeToolName = normalizedName;
    } else {
      _activeViewerTool = previousTool;
      _activeRuntimeToolName = previousRuntimeName;
    }
    notifyListeners();
  }

  Future<void> refreshAvailableViewerTools({bool showFeedback = true}) async {
    final api = _api;
    if (api == null || _viewerPhase != WebViewerPhase.ready) {
      return;
    }
    try {
      final tools = await api.getAvailableViewerTools();
      if (!identical(api, _api)) {
        return;
      }
      _availableViewerTools = tools;
      _viewerToolsLoaded = true;
      if (showFeedback) {
        _feedback = WebOperationFeedback(
          phase: WebOperationPhase.success,
          title: 'Viewer tools',
          message: '${tools.length} typed tool(s) are available.',
        );
      }
      notifyListeners();
    } catch (error) {
      if (identical(api, _api)) {
        _availableViewerTools = <CPDFWebViewerTool>{};
        _viewerToolsLoaded = true;
        if (showFeedback) {
          _setOperationError('Read Viewer tools', error);
        } else {
          notifyListeners();
        }
      }
    }
  }

  Future<void> setLeftPanelOpen(bool open) async {
    final previous = _leftPanelOpen;
    final succeeded = await _execute<void>(
      open ? 'Open panel' : 'Close panel',
      (api) => open
          ? api.openViewerPanel(_activePanel)
          : api.closeViewerPanel(_activePanel),
      (_) =>
          'Panel command completed: ${_activePanel.name} ${open ? 'opened' : 'closed'}.',
    );
    _leftPanelOpen = succeeded ? open : previous;
    notifyListeners();
  }

  Future<void> setPanel(CPDFWebViewerPanel panel) async {
    final previousPanel = _activePanel;
    final succeeded = await _execute<void>(
      'Select panel',
      (api) async {
        if (panel.runtimeName == 'rightPanel') {
          throw ArgumentError('WebViewer 3.0.0 has no rightPanel.');
        }
      },
      (_) => 'Panel ${panel.name} selected.',
    );
    if (succeeded) {
      _activePanel = panel;
    } else {
      _activePanel = previousPanel;
    }
    notifyListeners();
  }

  Future<void> setPanelTab(CPDFWebViewerTab tab) async {
    final succeeded = await _execute<void>(
      'Select panel tab',
      (api) => api.setViewerPanelTab(_activePanel, tab),
      (_) => 'Panel tab ${tab.name} selected.',
    );
    if (succeeded) {
      _activePanelTab = tab;
    }
    notifyListeners();
  }

  Future<void> setHeaderVisible(bool visible) async {
    final succeeded = await _execute<void>(
      visible ? 'Show header' : 'Hide header',
      (api) => api.setViewerElementsVisible(
        const [CPDFWebViewerElement.header],
        visible: visible,
      ),
      (_) => 'Viewer header ${visible ? 'shown' : 'hidden'}.',
    );
    if (succeeded) {
      _headerVisible = visible;
      notifyListeners();
    }
  }

  Future<void> addCustomAction(CPDFWebActionLocation location) async {
    final succeeded = await _execute<void>(
      'Add custom action',
      (api) => api.setUiAction(
        location: location,
        id: 'demo-action',
        title: 'Demo action',
        onPressed: () => reportLocalStatus(
          'Custom action selected',
          'Received the ${_actionLocationLabel(location)} callback.',
        ),
      ),
      (_) => '${_actionLocationLabel(location)} action added.',
    );
    if (succeeded) {
      _customActionLocations.add(location);
      notifyListeners();
    }
  }

  Future<void> removeCustomAction(CPDFWebActionLocation location) async {
    final succeeded = await _execute<void>(
      'Remove custom action',
      (api) => api.removeUiAction(location, 'demo-action'),
      (_) => '${_actionLocationLabel(location)} action removed.',
    );
    if (succeeded) {
      _customActionLocations.remove(location);
      notifyListeners();
    }
  }

  Future<void> setCustomHelpPanel(CPDFWebPanelSide side) async {
    final wasRegistered = _customPanelAdded;
    final succeeded = await _execute<void>(
      _customPanelAdded ? 'Update custom panel' : 'Add custom panel',
      (api) async {
        var registered = false;
        try {
          await api.setTextPanel(
            id: 'help',
            title: 'Reading help',
            text:
                'Select text to inspect it. Use the page controls to navigate '
                'the document.',
            side: side,
          );
          registered = true;
          await api.openElement('flutter-panel-help');
        } catch (_) {
          if (registered && !wasRegistered) {
            await api.removeTextPanel('help');
          }
          rethrow;
        }
      },
      (_) => 'Help panel opened on the ${side.name}.',
    );
    if (succeeded) {
      _customPanelAdded = true;
      _customPanelOpen = true;
      _customPanelSide = side;
      notifyListeners();
    }
  }

  Future<void> setCustomHelpPanelOpen(bool open) async {
    if (!_customPanelAdded) {
      _setValidationError('Add the help panel before opening it.');
      return;
    }
    final succeeded = await _execute<void>(
      open ? 'Open custom panel' : 'Close custom panel',
      (api) => open
          ? api.openElement('flutter-panel-help')
          : api.closeElement('flutter-panel-help'),
      (_) => 'Help panel ${open ? 'opened' : 'closed'}.',
    );
    if (succeeded) {
      _customPanelOpen = open;
      notifyListeners();
    }
  }

  Future<void> removeCustomHelpPanel() async {
    final succeeded = await _execute<void>(
      'Remove custom panel',
      (api) async {
        if (_customPanelOpen) {
          await api.closeElement('flutter-panel-help');
        }
        await api.removeTextPanel('help');
      },
      (_) => 'Help panel removed.',
    );
    if (succeeded) {
      _customPanelAdded = false;
      _customPanelOpen = false;
      notifyListeners();
    }
  }

  Future<void> configureCustomStamps(List<String> images) async {
    final succeeded = await _execute<void>(
      images.isEmpty ? 'Clear custom stamps' : 'Configure custom stamps',
      (api) async {
        await api.setCustomStamps(images);
        if (images.isNotEmpty) {
          try {
            await api.openViewerPanel(CPDFWebViewerPanel.stampPanel);
          } catch (_) {
            await api.setCustomStamps(const <String>[]);
            rethrow;
          }
        }
      },
      (_) => images.isEmpty
          ? 'Custom stamp palette cleared.'
          : 'Approved stamp configured and the stamp panel opened.',
    );
    if (succeeded) {
      _customStampsConfigured = images.isNotEmpty;
      notifyListeners();
    }
  }

  Future<void> configureCustomFonts() async {
    final succeeded = await _execute<void>(
      'Configure editor fonts',
      (api) async {
        await api.setCustomFonts(const <CPDFWebFont>[
          CPDFWebFont(
            fontFamily: 'Courier New',
            fontName: 'Courier New (demo)',
          ),
        ]);
        await api.setFontSizes(const <double>[10, 12, 14, 18, 24]);
      },
      (_) => 'Font picker entries configured for Content Editor. '
          'Free Text keeps the SDK size list.',
    );
    if (succeeded) {
      _customFontsConfigured = true;
      notifyListeners();
    }
  }

  Future<void> setFormHighlightEnabled(bool enabled) async {
    final succeeded = await _execute<void>(
      'Set form highlighting',
      (api) => api.setFormHighlight(enabled),
      (_) => 'Form field highlighting ${enabled ? 'enabled' : 'disabled'}.',
    );
    if (succeeded) {
      _formHighlightEnabled = enabled;
      notifyListeners();
    }
  }

  Future<void> selectActiveSearchResult(int index) async {
    if (index < 0 || index >= _searchResults.length) {
      _setValidationError('Select a result from the latest search.');
      return;
    }
    final result = _searchResults[index];
    final succeeded = await _execute<void>(
      'Select search result',
      (api) => api.setActiveSearchResult(result, index: index),
      (_) => 'Showing result ${index + 1} of ${_searchResults.length}.',
    );
    if (succeeded) {
      _activeSearchResultIndex = index;
      notifyListeners();
      await refreshSearchState();
    }
  }

  Future<void> inspectChanges() => _execute<bool>(
        'Check changes',
        (api) => api.hasChange(),
        (changed) => 'Document has${changed ? '' : ' no'} unsaved changes.',
      );

  Future<void> exportAndReopen() async {
    var byteCount = 0;
    final succeeded = await _execute<int>(
      'Export and reopen',
      (api) async {
        final bytes = await api.exportPdf(saveAs: true);
        if (bytes.isEmpty) {
          throw StateError('Export returned an empty PDF.');
        }
        byteCount = bytes.length;
        _clearDocumentState();
        await api.loadDocument(
          CPDFWebDocumentSource.bytes(bytes, fileName: 'exported.pdf'),
        );
        return await api.getPageCount();
      },
      (pages) => 'Reopened exported PDF: $pages pages, $byteCount bytes.',
      refreshAfter: true,
    );
    if (succeeded) {
      _currentDocument = WebDocumentInfo(
        displayName: 'exported.pdf',
        sourceKind: WebDocumentSourceKind.bytes,
        byteCount: byteCount,
      );
      notifyListeners();
    }
  }

  Future<void> exportPdf({required bool saveAs}) => _execute<Uint8List>(
        'Export PDF',
        (api) => api.exportPdf(saveAs: saveAs),
        (bytes) => 'Exported ${_formatBytes(bytes.length)} of PDF data.',
      );

  Future<void> download() => _execute<void>(
        'Download PDF',
        (api) => api.download(),
        (_) => 'Browser download requested.',
      );

  Future<void> printDocument() => _execute<void>(
        'Print PDF',
        (api) => api.printDocument(),
        (_) => 'Browser print requested.',
      );

  Future<void> refreshSnapshot({bool showFeedback = true}) async {
    final api = _api;
    if (api == null || _viewerPhase != WebViewerPhase.ready) {
      return;
    }
    try {
      final values = await Future.wait<Object>(<Future<Object>>[
        api.getCurrentPageIndex(),
        api.getPageCount(),
        api.getScale(),
      ]);
      if (!identical(api, _api)) {
        return;
      }
      _pageIndex = values[0] as int;
      _pageCount = values[1] as int;
      _scale = values[2] as double;
      if (showFeedback) {
        _feedback = WebOperationFeedback(
          phase: WebOperationPhase.success,
          title: 'Viewer state',
          message:
              'Page ${_pageIndex + 1} of $_pageCount at ${(_scale! * 100).round()}%.',
        );
      }
      notifyListeners();
    } catch (error) {
      if (showFeedback) {
        _setOperationError('Read viewer state', error);
      }
    }
  }

  void applyConfiguration({
    required bool showToolbar,
    required CPDFWebViewerTheme theme,
    required int timeoutSeconds,
    required String assetBaseUrl,
    CPDFWebSpreadMode? initialSpreadMode,
    CPDFWebScrollMode? initialScrollMode,
    CPDFWebLanguage? initialLanguage,
    bool? initialReadOnly,
    CPDFWebToolbarGroup? initialToolbarGroup,
    CPDFWebSidebar? initialSidebar,
    CPDFWebViewerTool? initialViewerTool,
    bool? keepWorkerOnDispose,
  }) {
    final next = CPDFWebViewerConfiguration(
      assetBaseUrl: assetBaseUrl.trim().isEmpty ? null : assetBaseUrl.trim(),
      showToolbar: showToolbar,
      theme: theme,
      loadTimeout: Duration(seconds: timeoutSeconds),
      keepWorkerOnDispose: keepWorkerOnDispose ?? _keepWorkerOnDispose,
    );
    try {
      next.validate();
    } catch (error) {
      _setValidationError(error.toString());
      return;
    }
    _showToolbar = showToolbar;
    _theme = theme;
    _timeoutSeconds = timeoutSeconds;
    _assetBaseUrl = assetBaseUrl.trim();
    _keepWorkerOnDispose = keepWorkerOnDispose ?? _keepWorkerOnDispose;
    if (initialSpreadMode != null) _spreadMode = initialSpreadMode;
    if (initialScrollMode != null) _scrollMode = initialScrollMode;
    _initialLanguage = initialLanguage;
    _initialReadOnly = initialReadOnly;
    _initialToolbarGroup = initialToolbarGroup;
    _initialSidebar = initialSidebar;
    _initialViewerTool = initialViewerTool;
    _recreate('Applying the new Viewer configuration...');
  }

  void recreate() => _recreate('Recreating WebViewer...');

  void clearEvents() {
    _events.clear();
    notifyListeners();
  }

  void reportLocalError(String title, Object error) {
    _feedback = WebOperationFeedback(
      phase: WebOperationPhase.error,
      title: title,
      message: _formatError(error),
    );
    notifyListeners();
  }

  void reportLocalStatus(String title, String message) {
    _feedback = WebOperationFeedback(
      phase: WebOperationPhase.success,
      title: title,
      message: message,
    );
    notifyListeners();
  }

  void _recreate(String message) {
    _recordEvent('hostDispose', 'The host requested Viewer recreation.');
    _api = null;
    _documentReady = false;
    _viewerPhase = WebViewerPhase.initializing;
    _feedback = WebOperationFeedback(
      phase: WebOperationPhase.running,
      title: 'Viewer lifecycle',
      message: message,
    );
    _viewerGeneration++;
    _activeViewerTool = null;
    _activeRuntimeToolName = null;
    _availableViewerTools = <CPDFWebViewerTool>{};
    _viewerToolsLoaded = false;
    _leftPanelOpen = false;
    _clearCustomUiExtensionState();
    _currentDocument = WebDocumentInfo(
      displayName: webDocumentPresets.first.title,
      sourceKind: WebDocumentSourceKind.url,
      url: sampleDocumentUrl,
    );
    _clearDocumentState();
    _pageIndex = 0;
    _pageCount = null;
    _scale = null;
    notifyListeners();
  }

  void _clearDocumentState() {
    _searchResults = [];
    _activeSearchResultIndex = null;
    _pageIndex = 0;
    _pageCount = null;
    _scale = null;
    _searchQuery = '';
    _searchPerformed = false;
    _searchCleared = false;
    _outlines = <CPDFWebOutline>[];
    _outlineLoaded = false;
    _selectedText = '';
    _selectionRead = false;
    _programmaticSearchResults = <CPDFWebSearchResult>[];
    _programmaticViewerResults = <CPDFWebSearchResult>[];
    _selectedProgrammaticResultIndex = null;
    _programmaticSearchQuery = '';
    _programmaticSearchPerformed = false;
    _programmaticSearchCleared = false;
  }

  void _clearCustomUiExtensionState() {
    _customActionLocations.clear();
    _customPanelAdded = false;
    _customPanelOpen = false;
    _customPanelSide = CPDFWebPanelSide.right;
    _customStampsConfigured = false;
    _customFontsConfigured = false;
    _formHighlightEnabled = null;
  }

  Future<bool> _execute<T>(
    String operation,
    Future<T> Function(WebViewerApi api) action,
    String Function(T value) successMessage, {
    bool refreshAfter = false,
  }) async {
    final api = _api;
    if (api == null || _viewerPhase != WebViewerPhase.ready) {
      _setValidationError('Wait for WebViewer to become ready.');
      return false;
    }
    if (isBusy) {
      return false;
    }
    _feedback = WebOperationFeedback(
      phase: WebOperationPhase.running,
      title: operation,
      message: 'Running...',
    );
    notifyListeners();
    try {
      final result = await action(api);
      if (!identical(api, _api)) {
        if (_api == null && _viewerPhase != WebViewerPhase.ready) {
          _feedback = const WebOperationFeedback.idle(
            'The previous operation was cancelled because the Viewer changed.',
          );
          notifyListeners();
        }
        return false;
      }
      _feedback = WebOperationFeedback(
        phase: WebOperationPhase.success,
        title: operation,
        message: successMessage(result),
      );
      notifyListeners();
      if (refreshAfter) {
        await refreshSnapshot(showFeedback: false);
      }
      return true;
    } catch (error) {
      if (identical(api, _api)) {
        if (error is _DocumentReplacementCancelled) {
          _feedback = const WebOperationFeedback.idle(
            'Document kept. Save or export your changes before replacing it.',
          );
          notifyListeners();
        } else {
          _setOperationError(operation, error);
        }
      }
      return false;
    }
  }

  void _setValidationError(String message) {
    _feedback = WebOperationFeedback(
      phase: WebOperationPhase.error,
      title: 'Check the input',
      message: message,
    );
    notifyListeners();
  }

  void _setOperationError(String operation, Object error) {
    if (error is CPDFWebViewerException &&
        error.code == CPDFWebViewerErrorCode.operationTimedOut) {
      _api = null;
      _viewerPhase = WebViewerPhase.error;
    }
    _feedback = WebOperationFeedback(
      phase: WebOperationPhase.error,
      title: '$operation failed',
      message: _formatError(error),
    );
    notifyListeners();
  }

  String _formatError(Object error) {
    if (error is CPDFWebViewerException) {
      return '${error.code.name}/${error.stage.name}: ${error.message}'
          ' Retryable: ${error.isRetryable}. SDK code: ${error.webSdkCode ?? 'Not provided'}.'
          '${error.cause == null ? '' : ' Cause: ${error.cause}'}';
    }
    return error.toString();
  }

  void _recordEvent(String name, String details) {
    _events.insert(
      0,
      WebLifecycleEvent(
        name: name,
        details: details,
        occurredAt: DateTime.now(),
      ),
    );
    if (_events.length > 24) {
      _events.removeLast();
    }
  }

  String _formatBytes(int bytes) {
    if (bytes >= 1024 * 1024) {
      return '${(bytes / (1024 * 1024)).toStringAsFixed(1)} MiB';
    }
    if (bytes >= 1024) {
      return '${(bytes / 1024).toStringAsFixed(1)} KiB';
    }
    return '$bytes bytes';
  }

  String _fileNameFromUrl(String url) {
    final uri = Uri.tryParse(url);
    if (uri != null && uri.pathSegments.isNotEmpty) {
      final fileName = uri.pathSegments.last.trim();
      if (fileName.isNotEmpty) {
        return fileName;
      }
    }
    return 'Remote PDF';
  }

  @override
  void dispose() {
    _api = null;
    _viewerPhase = WebViewerPhase.disposed;
    super.dispose();
  }
}

String _fitModeLabel(CPDFWebFitMode mode) => switch (mode) {
      CPDFWebFitMode.page => 'Fit page',
      CPDFWebFitMode.width => 'Fit width',
      CPDFWebFitMode.actualSize => 'Actual size',
    };

String _spreadModeLabel(CPDFWebSpreadMode mode) => switch (mode) {
      CPDFWebSpreadMode.singlePage => 'Single page',
      CPDFWebSpreadMode.doublePage => 'Double page',
      CPDFWebSpreadMode.book => 'Book',
    };

String _scrollModeLabel(CPDFWebScrollMode mode) => switch (mode) {
      CPDFWebScrollMode.vertical => 'Vertical',
      CPDFWebScrollMode.horizontal => 'Horizontal',
    };

String _actionLocationLabel(CPDFWebActionLocation location) =>
    switch (location) {
      CPDFWebActionLocation.header => 'Header',
      CPDFWebActionLocation.textPopup => 'Text selection popup',
      CPDFWebActionLocation.annotationPopup => 'Annotation popup',
      CPDFWebActionLocation.contentEditorPopup => 'Content Editor popup',
      CPDFWebActionLocation.cropPagePopup => 'Crop Page popup',
    };
