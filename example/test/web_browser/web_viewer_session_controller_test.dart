// Copyright © 2014-2026 PDF Technologies, Inc. All Rights Reserved.
//
// THIS SOURCE CODE AND ANY ACCOMPANYING DOCUMENTATION ARE PROTECTED BY INTERNATIONAL COPYRIGHT LAW
// AND MAY NOT BE RESOLD OR REDISTRIBUTED. USAGE IS BOUND TO THE ComPDFKit LICENSE AGREEMENT.
// UNAUTHORIZED REPRODUCTION OR DISTRIBUTION IS SUBJECT TO CIVIL AND CRIMINAL PENALTIES.
// This notice may not be removed from this file.

@TestOn('browser')
library;

import 'dart:async';
import 'dart:typed_data';

import 'package:compdfkit_flutter_example/examples/web/shared/web_error_formatter.dart';

import 'package:compdfkit_flutter/compdfkit_web.dart';
import 'package:compdfkit_flutter_example/app/web_example_design.dart';
import 'package:compdfkit_flutter_example/examples/web/controller/documents/web_document_catalog.dart';
import 'package:compdfkit_flutter_example/examples/web/controller/documents/web_document_info.dart';
import 'package:compdfkit_flutter_example/examples/web/controller/documents/web_pdf_file_picker.dart';
import 'package:compdfkit_flutter_example/examples/web/controller/scenarios/document_source_controls.dart';
import 'package:compdfkit_flutter_example/examples/web/controller/scenarios/navigation_zoom_controls.dart';
import 'package:compdfkit_flutter_example/examples/web/controller/scenarios/reading_search_controls.dart';
import 'package:compdfkit_flutter_example/examples/web/controller/scenarios/search_tools_controls.dart';
import 'package:compdfkit_flutter_example/examples/web/controller/scenarios/runtime_viewer_settings_controls.dart';
import 'package:compdfkit_flutter_example/examples/web/controller/scenarios/runtime_controls.dart';
import 'package:compdfkit_flutter_example/examples/web/controller/web_viewer_api.dart';
import 'package:compdfkit_flutter_example/examples/web/controller/web_controller_scenario.dart';
import 'package:compdfkit_flutter_example/examples/web/controller/web_viewer_session_controller.dart';
import 'package:compdfkit_flutter_example/examples/web/controller/widgets/web_control_panel.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('controller search snapshots keep identity and actual active index',
      () async {
    final api = _FakeWebViewerApi();
    final session = WebViewerSessionController(
        sampleDocumentUrl: '/sample.pdf', assetBaseUrl: '');
    addTearDown(session.dispose);
    session.attachApi(api);
    final result = CPDFWebSearchResult(pageIndex: 4);
    api.searchResults = [result];
    api.lastActiveSearchResultIndex = null;
    await session.refreshSearchState();
    expect(identical(session.searchResults.single, result), isTrue);
    expect(session.activeSearchResultIndex, isNull);
    api.lastActiveSearchResultIndex = 0;
    await session.refreshSearchState();
    expect(session.activeSearchResultIndex, 0);
    await session.clearSearch();
    expect(session.searchResults, isEmpty);
    expect(session.activeSearchResultIndex, isNull);
  });

  test('license switching preserves modified documents when cancelled',
      () async {
    final api = _FakeWebViewerApi()..modified = true;
    final session = WebViewerSessionController(
        sampleDocumentUrl: '/sample.pdf', assetBaseUrl: '');
    addTearDown(session.dispose);
    session.attachApi(api);
    await session.applyWidgetLicense('test-only', () async => false);
    expect(session.widgetLicense, isNull);
    expect(session.viewerGeneration, 0);
    await session.applyWidgetLicense('test-only', () async => true);
    expect(session.widgetLicense, 'test-only');
    expect(session.viewerGeneration, 1);
  });

  testWidgets('failed Widget license can fall back to global initialization',
      (tester) async {
    final session = WebViewerSessionController(
        sampleDocumentUrl: '/sample.pdf', assetBaseUrl: '');
    addTearDown(session.dispose);
    expect(session.canChangeLicenseSource, isFalse);
    session.attachApi(_FakeWebViewerApi());
    await session.applyWidgetLicense('invalid-test-license', () async => false);
    expect(session.viewerGeneration, 1);
    expect(session.canChangeLicenseSource, isFalse);
    session.onViewerError(const CPDFWebViewerException('Invalid license'));
    expect(session.canRun, isFalse);
    expect(session.canChangeLicenseSource, isTrue);

    await _pumpDocumentControls(
        tester, session, (s) => LicenseSourceControls(session: s));
    final fallback = find.text('Apply global initialization');
    await tester.ensureVisible(fallback);
    await tester.tap(fallback);
    await tester.pump();
    expect(session.widgetLicense, isNull);
    expect(session.viewerGeneration, 2);
    expect(session.viewerPhase, WebViewerPhase.initializing);
    expect(session.canChangeLicenseSource, isFalse);
    expect(find.text('Discard unsaved changes?'), findsNothing);
    session.attachApi(_FakeWebViewerApi());
    expect(session.canRun, isTrue);
  });

  testWidgets('runtime read-only control reads back state without recreation',
      (tester) async {
    final api = _FakeWebViewerApi();
    final session = WebViewerSessionController(
        sampleDocumentUrl: '/sample.pdf', assetBaseUrl: '');
    addTearDown(session.dispose);
    session.attachApi(api);
    await _pumpDocumentControls(
        tester, session, (s) => RuntimeViewerSettingsControls(session: s));
    await tester.pumpAndSettle();
    expect(find.textContaining('SDK state: false'), findsOneWidget);
    final toggle = find.byType(SwitchListTile);
    await tester.ensureVisible(toggle);
    await tester.tap(toggle);
    await tester.pumpAndSettle();
    expect(api.readOnly, isTrue);
    expect(find.textContaining('SDK state: true'), findsOneWidget);
    expect(session.viewerGeneration, 0);
    api.readOnlyError = StateError('Read failed');
    final refresh = find.text('Refresh read-only state');
    await tester.ensureVisible(refresh);
    await tester.tap(refresh);
    await tester.pumpAndSettle();
    expect(find.textContaining('SDK state: Unknown'), findsOneWidget);
    expect(session.feedback.phase, WebOperationPhase.error);
  });

  testWidgets('outline details display URL coordinates and missing targets',
      (tester) async {
    final api = _FakeWebViewerApi()
      ..outlines = [
        CPDFWebOutline(
            title: 'External',
            url: 'https://example.com',
            destinationX: 12,
            destinationY: 34)
      ];
    final session = WebViewerSessionController(
        sampleDocumentUrl: '/sample.pdf', assetBaseUrl: '');
    addTearDown(session.dispose);
    session.attachApi(api);
    await session.loadOutlines();
    await _pumpDocumentControls(
        tester, session, (s) => DocumentOutlineControls(session: s));
    final renderError = tester.takeException();
    if (renderError != null) {
      fail('Outline render error: $renderError');
    }
    expect(find.text('Destination details'), findsOneWidget);
    await tester.ensureVisible(find.text('External').first);
    await tester.tap(find.text('External').first);
    await tester.pumpAndSettle();
    expect(find.text('URL: https://example.com'), findsOneWidget);
    expect(find.text('Destination X: ${api.outlines.single.destinationX}'),
        findsOneWidget);
    expect(find.text('Destination Y: ${api.outlines.single.destinationY}'),
        findsOneWidget);
  });
  test('document readiness survives onDocumentLoaded arriving before onCreated',
      () {
    final session = WebViewerSessionController(
      sampleDocumentUrl: '/sample.pdf',
      assetBaseUrl: '',
    );
    addTearDown(session.dispose);

    session.onDocumentLoaded();
    session.attachApi(_FakeWebViewerApi(), documentLoaded: false);

    expect(session.documentReady, isTrue);
    expect(session.canRun, isTrue);
    expect(session.feedback.phase, WebOperationPhase.idle);
    expect(session.feedback.message, 'WebViewer is ready.');
    expect(
      session.events.take(2).map((event) => event.name),
      orderedEquals(<String>['onCreated', 'onDocumentLoaded']),
    );
  });

  test('session exposes Viewer state and runs navigation through the API',
      () async {
    final api = _FakeWebViewerApi();
    final session = WebViewerSessionController(
      sampleDocumentUrl: '/sample.pdf',
      assetBaseUrl: '',
    );
    addTearDown(session.dispose);

    session.attachApi(api);
    await session.refreshSnapshot(showFeedback: false);

    expect(session.viewerPhase, WebViewerPhase.ready);
    expect(session.pageCount, 12);
    expect(session.pageIndex, 0);
    expect(session.scale, 1);

    await session.nextPage();

    expect(api.nextPageCalls, 1);
    expect(session.pageIndex, 1);
    expect(session.feedback.phase, WebOperationPhase.success);
  });

  test('configuration is applied once and invalidates the previous API', () {
    final session = WebViewerSessionController(
      sampleDocumentUrl: '/sample.pdf',
      assetBaseUrl: '',
    );
    addTearDown(session.dispose);
    session.attachApi(_FakeWebViewerApi());

    session.applyConfiguration(
      showToolbar: false,
      theme: CPDFWebViewerTheme.dark,
      timeoutSeconds: 90,
      assetBaseUrl: 'compdfkit-webviewer',
      keepWorkerOnDispose: true,
    );

    expect(session.viewerGeneration, 1);
    expect(session.viewerPhase, WebViewerPhase.initializing);
    expect(session.canRun, isFalse);
    expect(session.showToolbar, isFalse);
    expect(session.theme, CPDFWebViewerTheme.dark);
    expect(session.configuration.loadTimeout, const Duration(seconds: 90));
    // 3.0.0 worker reuse is carried into the recreated Viewer configuration.
    expect(session.keepWorkerOnDispose, isTrue);
    expect(session.configuration.keepWorkerOnDispose, isTrue);
  });

  test('recreation restores sample metadata after loading a custom document',
      () async {
    final session = WebViewerSessionController(
      sampleDocumentUrl: '/sample.pdf',
      assetBaseUrl: '',
    );
    addTearDown(session.dispose);
    session.attachApi(_FakeWebViewerApi());
    await session.loadUrl('https://example.com/other.pdf',
        displayName: 'Other');
    session.recreate();
    expect(session.currentDocument.url, '/sample.pdf');
    expect(session.searchResults, isEmpty);
    expect(session.activeSearchResultIndex, isNull);
  });

  test(
      'recoverable document error retains API while timeout requires recreation',
      () async {
    final session = WebViewerSessionController(
        sampleDocumentUrl: '/sample.pdf', assetBaseUrl: '');
    addTearDown(session.dispose);
    session.attachApi(_FakeWebViewerApi());
    await session.refreshSnapshot(showFeedback: false);
    session.onViewerError(const CPDFWebViewerException.details(
      code: CPDFWebViewerErrorCode.documentLoadFailed,
      stage: CPDFWebViewerErrorStage.documentLoading,
      message: 'Bad document',
    ));
    expect(session.viewerPhase, WebViewerPhase.ready);
    expect(session.canRun, isTrue);
    expect(session.feedback.message, contains('try again'));
    session.onViewerError(const CPDFWebViewerException.details(
      code: CPDFWebViewerErrorCode.operationTimedOut,
      stage: CPDFWebViewerErrorStage.documentLoading,
      message: 'Timed out',
    ));
    expect(session.viewerPhase, WebViewerPhase.error);
    expect(session.canRun, isFalse);
    expect(session.feedback.message, contains('Recreate'));
  });

  test('operation failures use a typed error result', () async {
    final session = WebViewerSessionController(
      sampleDocumentUrl: '/sample.pdf',
      assetBaseUrl: '',
    );
    addTearDown(session.dispose);
    session
        .attachApi(_FakeWebViewerApi()..nextPageError = StateError('failed'));

    await session.nextPage();

    expect(session.feedback.phase, WebOperationPhase.error);
    expect(session.feedback.title, 'Next page failed');
    expect(session.feedback.message, contains('failed'));
  });

  test('error details expose retryability and optional SDK code', () {
    final session = WebViewerSessionController(
      sampleDocumentUrl: '/sample.pdf',
      assetBaseUrl: '',
    );
    addTearDown(session.dispose);
    for (final retryable in [false, true]) {
      final error = CPDFWebViewerException.details(
        code: CPDFWebViewerErrorCode.unknown,
        stage: CPDFWebViewerErrorStage.unknown,
        message: 'Synthetic error for display verification',
        isRetryable: retryable,
        webSdkCode: retryable ? 'TEST_CODE' : null,
      );
      session.reportLocalError('Test operation', error);
      for (final message in [
        session.feedback.message,
        formatWebExampleError(error),
      ]) {
        expect(message, contains('Retryable: $retryable'));
        expect(message, contains(retryable ? 'TEST_CODE' : 'Not provided'));
      }
    }
  });

  test('stale operations release running state after Viewer recreation',
      () async {
    final completer = Completer<void>();
    final api = _FakeWebViewerApi()..nextPageCompleter = completer;
    final session = WebViewerSessionController(
      sampleDocumentUrl: '/sample.pdf',
      assetBaseUrl: '',
    );
    addTearDown(session.dispose);
    session.attachApi(api);

    final operation = session.nextPage();
    await Future<void>.delayed(Duration.zero);
    expect(session.isBusy, isTrue);

    session.recreate();
    completer.complete();
    await operation;

    expect(session.feedback.phase, WebOperationPhase.idle);
    expect(session.isBusy, isFalse);
    expect(session.feedback.message, contains('Viewer changed'));
  });

  test('initial reading modes are retained by the session', () {
    final session = WebViewerSessionController(
      sampleDocumentUrl: '/sample.pdf',
      assetBaseUrl: '',
      initialSpreadMode: CPDFWebSpreadMode.book,
      initialScrollMode: CPDFWebScrollMode.horizontal,
    );
    addTearDown(session.dispose);

    expect(session.spreadMode, CPDFWebSpreadMode.book);
    expect(session.scrollMode, CPDFWebScrollMode.horizontal);
    expect(session.configuration.initialSpreadMode, CPDFWebSpreadMode.book);
    expect(
      session.configuration.initialScrollMode,
      CPDFWebScrollMode.horizontal,
    );
  });

  test('failed update keeps an existing custom panel registered', () async {
    final api = _FakeWebViewerApi();
    final session = WebViewerSessionController(
      sampleDocumentUrl: '/sample.pdf',
      assetBaseUrl: '',
    );
    addTearDown(session.dispose);
    session.attachApi(api);

    await session.setCustomHelpPanel(CPDFWebPanelSide.right);
    expect(session.customPanelAdded, isTrue);

    api.openElementError = StateError('panel unavailable');
    await session.setCustomHelpPanel(CPDFWebPanelSide.left);

    expect(session.customPanelAdded, isTrue);
    expect(api.removeTextPanelCalls, 0);
    expect(session.feedback.phase, WebOperationPhase.error);
  });

  test('loading another document clears session search state', () async {
    final api = _FakeWebViewerApi()
      ..searchResults = [CPDFWebSearchResult(pageIndex: 1)];
    final session = WebViewerSessionController(
        sampleDocumentUrl: '/sample.pdf', assetBaseUrl: '');
    addTearDown(session.dispose);
    session.attachApi(api);
    await session.search('test');
    expect(session.searchResults, hasLength(1));
    await session.loadUrl('https://example.com/next.pdf');
    expect(session.searchResults, isEmpty);
    expect(session.activeSearchResultIndex, isNull);
    expect(session.pageCount, 12);
  });

  test('export and reopen loads exported bytes and updates document metadata',
      () async {
    final api = _FakeWebViewerApi();
    final session = WebViewerSessionController(
        sampleDocumentUrl: '/sample.pdf', assetBaseUrl: '');
    addTearDown(session.dispose);
    session.attachApi(api);
    await session.exportAndReopen();
    expect(api.loadDocumentCalls, 1);
    expect(api.lastDocumentSource?.type, CPDFWebDocumentSourceType.bytes);
    expect(session.currentDocument.displayName, 'exported.pdf');
    expect(session.feedback.message, contains('12 pages'));
  });

  test('modified documents require confirmation before replacement', () async {
    final api = _FakeWebViewerApi()..modified = true;
    final session = WebViewerSessionController(
        sampleDocumentUrl: '/sample.pdf', assetBaseUrl: '');
    addTearDown(session.dispose);
    session.attachApi(api);
    expect(await session.loadUrl('/next.pdf'), isFalse);
    expect(api.loadDocumentCalls, 0);
    expect(
        await session.loadUrl('/next.pdf', confirmDiscard: () async => false),
        isFalse);
    expect(api.loadDocumentCalls, 0);
    expect(await session.loadUrl('/next.pdf', confirmDiscard: () async => true),
        isTrue);
    expect(api.loadDocumentCalls, 1);
  });

  test('ordinary operation timeout exposes Viewer recreation', () async {
    final session = WebViewerSessionController(
        sampleDocumentUrl: '/sample.pdf', assetBaseUrl: '');
    addTearDown(session.dispose);
    session.attachApi(_FakeWebViewerApi()
      ..nextPageError = const CPDFWebViewerException.details(
        code: CPDFWebViewerErrorCode.operationTimedOut,
        stage: CPDFWebViewerErrorStage.viewerOperation,
        message: 'Timed out',
      ));
    await session.nextPage();
    expect(session.viewerPhase, WebViewerPhase.error);
    expect(session.canRun, isFalse);
    session.recreate();
    expect(session.viewerPhase, WebViewerPhase.initializing);
    expect(session.viewerGeneration, 1);
  });

  test('successful URL load updates document without recreating Viewer',
      () async {
    final api = _FakeWebViewerApi();
    final session = WebViewerSessionController(
      sampleDocumentUrl: '/sample.pdf',
      assetBaseUrl: '',
    );
    addTearDown(session.dispose);
    session.attachApi(api);
    final generation = session.viewerGeneration;

    final succeeded = await session.loadUrl(
      'https://example.com/annual-report.pdf',
      displayName: 'Annual report',
    );

    expect(succeeded, isTrue);
    expect(api.loadDocumentCalls, 1);
    expect(api.lastDocumentSource?.type, CPDFWebDocumentSourceType.url);
    expect(
      api.lastDocumentSource?.url,
      'https://example.com/annual-report.pdf',
    );
    expect(session.currentDocument.displayName, 'Annual report');
    expect(session.currentDocument.sourceKind, WebDocumentSourceKind.url);
    expect(session.viewerGeneration, generation);
  });

  test('failed URL load preserves current document and Viewer instance',
      () async {
    final api = _FakeWebViewerApi();
    final session = WebViewerSessionController(
      sampleDocumentUrl: '/sample.pdf',
      assetBaseUrl: '',
    );
    addTearDown(session.dispose);
    session.attachApi(api);
    await session.loadUrl('/loaded.pdf', displayName: 'Loaded document');
    final previousDocument = session.currentDocument;
    final generation = session.viewerGeneration;
    api.loadDocumentError = StateError('network failed');

    final succeeded = await session.loadUrl('/unavailable.pdf');

    expect(succeeded, isFalse);
    expect(api.loadDocumentCalls, 2);
    expect(session.currentDocument, same(previousDocument));
    expect(session.viewerGeneration, generation);
    expect(session.feedback.phase, WebOperationPhase.error);
  });

  testWidgets('URL controls load a selected bundled document', (
    WidgetTester tester,
  ) async {
    final api = _FakeWebViewerApi();
    final session = WebViewerSessionController(
      sampleDocumentUrl: '/sample.pdf',
      assetBaseUrl: '',
    );
    addTearDown(session.dispose);
    session.attachApi(api);
    await _pumpDocumentControls(
      tester,
      session,
      (session) => UrlDocumentControls(session: session),
    );

    _expectSelectedSegmentColor(
      tester,
      const ValueKey<String>('url-document-mode-selector'),
    );
    final dropdown = tester.widget<DropdownButton<WebDocumentPreset>>(
      find.byType(DropdownButton<WebDocumentPreset>),
    );
    expect(dropdown.style?.fontSize, 12.5);

    await tester.tap(
      find.byKey(const ValueKey<String>('sample-document-selector')),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Annotation Sample').last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Load sample document'));
    await tester.pumpAndSettle();

    expect(api.loadDocumentCalls, 1);
    expect(api.lastDocumentSource?.type, CPDFWebDocumentSourceType.url);
    expect(api.lastDocumentSource?.url, endsWith('assets/pdfs/annot_test.pdf'));
    expect(session.currentDocument.displayName, 'Annotation Sample');
    expect(session.viewerGeneration, 0);
  });

  testWidgets('URL controls load a custom CORS-enabled URL', (
    WidgetTester tester,
  ) async {
    final api = _FakeWebViewerApi();
    final session = WebViewerSessionController(
      sampleDocumentUrl: '/sample.pdf',
      assetBaseUrl: '',
    );
    addTearDown(session.dispose);
    session.attachApi(api);
    await _pumpDocumentControls(
      tester,
      session,
      (session) => UrlDocumentControls(session: session),
    );

    await tester.tap(find.text('Custom URL'));
    await tester.pumpAndSettle();
    const url = 'https://cdn.example.com/customer.pdf';
    await tester.enterText(
      find.byKey(const ValueKey<String>('custom-document-url')),
      url,
    );
    await tester.tap(find.text('Load URL'));
    await tester.pumpAndSettle();

    expect(api.lastDocumentSource?.url, url);
    expect(session.currentDocument.displayName, 'customer.pdf');
    expect(session.viewerGeneration, 0);
  });

  testWidgets('Bytes controls load a selected local PDF', (
    WidgetTester tester,
  ) async {
    final api = _FakeWebViewerApi();
    final session = WebViewerSessionController(
      sampleDocumentUrl: '/sample.pdf',
      assetBaseUrl: '',
    );
    addTearDown(session.dispose);
    session.attachApi(api);
    final picker = _FakePdfFilePicker(
      result: WebPickedPdf(
        fileName: 'local-contract.pdf',
        bytes: Uint8List.fromList(<int>[1, 2, 3, 4]),
      ),
    );
    await _pumpDocumentControls(
      tester,
      session,
      (session) => BytesDocumentControls(
        session: session,
        filePicker: picker,
      ),
    );

    _expectSelectedSegmentColor(
      tester,
      const ValueKey<String>('bytes-document-mode-selector'),
    );

    await tester.tap(find.text('Local PDF'));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey<String>('choose-local-pdf')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Load selected PDF'));
    await tester.pumpAndSettle();

    expect(picker.pickCalls, 1);
    expect(api.lastDocumentSource?.type, CPDFWebDocumentSourceType.bytes);
    expect(api.lastDocumentSource?.fileName, 'local-contract.pdf');
    expect(api.lastDocumentSource?.data, <int>[1, 2, 3, 4]);
    expect(session.currentDocument.displayName, 'local-contract.pdf');
    expect(session.currentDocument.sourceKind, WebDocumentSourceKind.bytes);
    expect(session.viewerGeneration, 0);
  });

  testWidgets('cancelling local PDF selection keeps current document', (
    WidgetTester tester,
  ) async {
    final api = _FakeWebViewerApi();
    final session = WebViewerSessionController(
      sampleDocumentUrl: '/sample.pdf',
      assetBaseUrl: '',
    );
    addTearDown(session.dispose);
    session.attachApi(api);
    final previousDocument = session.currentDocument;
    final picker = _FakePdfFilePicker();
    await _pumpDocumentControls(
      tester,
      session,
      (session) => BytesDocumentControls(
        session: session,
        filePicker: picker,
      ),
    );

    await tester.tap(find.text('Local PDF'));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey<String>('choose-local-pdf')));
    await tester.pumpAndSettle();

    final loadButton = tester.widget<FilledButton>(
      find.widgetWithText(FilledButton, 'Load selected PDF'),
    );
    expect(picker.pickCalls, 1);
    expect(loadButton.onPressed, isNull);
    expect(api.loadDocumentCalls, 0);
    expect(session.currentDocument, same(previousDocument));
  });

  testWidgets('zoom presets stay on one line after selection', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(328, 500);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final api = _FakeWebViewerApi();
    final session = WebViewerSessionController(
      sampleDocumentUrl: '/sample.pdf',
      assetBaseUrl: '',
    );
    addTearDown(session.dispose);
    session.attachApi(api);
    await session.refreshSnapshot(showFeedback: false);

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Center(
            child: SizedBox(
              width: 296,
              child: ListenableBuilder(
                listenable: session,
                builder: (context, _) => ZoomControls(session: session),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pump();
    final segmentedFinder =
        find.byKey(const ValueKey<String>('zoom-preset-selector'));
    final presetLabelFinder = find.descendant(
      of: segmentedFinder,
      matching: find.text('125%'),
    );
    final beforeSize = tester.getSize(segmentedFinder);
    final beforeLabelHeight = tester.getSize(presetLabelFinder).height;

    await tester.tap(presetLabelFinder);
    await tester.pumpAndSettle();

    expect(api.scale, 1.25);
    expect(tester.getSize(segmentedFinder), beforeSize);
    expect(tester.getSize(presetLabelFinder).height, beforeLabelHeight);
    expect(beforeLabelHeight, lessThan(20));
    expect(tester.takeException(), isNull);
  });

  test('search result navigation wraps through matching pages', () async {
    final api = _FakeWebViewerApi()
      ..searchResults = <CPDFWebSearchResult>[
        CPDFWebSearchResult(pageIndex: 1),
        CPDFWebSearchResult(pageIndex: 4),
      ];
    final session = WebViewerSessionController(
      sampleDocumentUrl: '/sample.pdf',
      assetBaseUrl: '',
    );
    addTearDown(session.dispose);
    session.attachApi(api);

    await session.search('invoice');
    await session.previousSearchResult();

    expect(session.searchResults, hasLength(2));
    expect(session.activeSearchResultIndex, 1);
    expect(api.lastActiveSearchResultIndex, 1);

    await session.nextSearchResult();

    expect(session.activeSearchResultIndex, 0);
    expect(api.lastActiveSearchResultIndex, 0);
  });

  test('search can activate a specific result by index', () async {
    final api = _FakeWebViewerApi()
      ..searchResults = <CPDFWebSearchResult>[
        CPDFWebSearchResult(pageIndex: 1),
        CPDFWebSearchResult(pageIndex: 4),
      ];
    final session = WebViewerSessionController(
      sampleDocumentUrl: '/sample.pdf',
      assetBaseUrl: '',
    );
    addTearDown(session.dispose);
    session.attachApi(api);

    await session.search('invoice');
    await session.selectActiveSearchResult(1);

    expect(session.activeSearchResultIndex, 1);
    expect(api.lastActiveSearchResultIndex, 1);
  });

  test('panel controls use typed panel, tab, and element APIs', () async {
    final api = _FakeWebViewerApi();
    final session = WebViewerSessionController(
      sampleDocumentUrl: '/sample.pdf',
      assetBaseUrl: '',
    );
    addTearDown(session.dispose);
    session.attachApi(api);

    await session.setPanel(CPDFWebViewerPanel.leftPanel);
    await session.setLeftPanelOpen(true);
    await session.setPanelTab(CPDFWebViewerTab.outline);
    await session.setHeaderVisible(false);

    expect(api.openedPanel, CPDFWebViewerPanel.leftPanel);
    expect(api.selectedPanelTab, CPDFWebViewerTab.outline);
    expect(api.visibleElements, [CPDFWebViewerElement.header]);
    expect(api.elementsVisible, isFalse);
  });

  test('reading options commit state only after successful SDK calls',
      () async {
    final api = _FakeWebViewerApi();
    final session = WebViewerSessionController(
      sampleDocumentUrl: '/sample.pdf',
      assetBaseUrl: '',
    );
    addTearDown(session.dispose);
    session.attachApi(api);

    await session.setFitMode(CPDFWebFitMode.width);
    await session.setSpreadMode(CPDFWebSpreadMode.book);
    await session.setScrollMode(CPDFWebScrollMode.horizontal);
    await session.rotateView(90);

    expect(session.fitMode, CPDFWebFitMode.width);
    expect(session.spreadMode, CPDFWebSpreadMode.book);
    expect(session.scrollMode, CPDFWebScrollMode.horizontal);
    expect(session.viewRotation, 90);

    api.setFitModeError = StateError('fit failed');
    await session.setFitMode(CPDFWebFitMode.actualSize);
    expect(session.fitMode, CPDFWebFitMode.width);
    expect(session.feedback.phase, WebOperationPhase.error);
  });

  test('outline and selected text expose distinct content states', () async {
    final api = _FakeWebViewerApi()
      ..outlines = <CPDFWebOutline>[
        CPDFWebOutline(
          title: 'Chapter 1',
          pageIndex: 2,
          children: <CPDFWebOutline>[
            CPDFWebOutline(title: 'Website', url: 'https://example.com'),
          ],
        ),
      ]
      ..selectedText = 'Selected PDF text';
    final session = WebViewerSessionController(
      sampleDocumentUrl: '/sample.pdf',
      assetBaseUrl: '',
    );
    addTearDown(session.dispose);
    session.attachApi(api);

    await session.loadOutlines();
    await session.readSelectedText();

    expect(session.outlineLoaded, isTrue);
    expect(session.outlines.single.children.single.pageIndex, isNull);
    expect(session.selectionRead, isTrue);
    expect(session.selectedText, 'Selected PDF text');
  });

  test('current-page typed search freezes the page at submission time',
      () async {
    final result = CPDFWebSearchResult(
      pageIndex: 3,
      query: 'invoice',
      content: 'Invoice total',
      quads: const <CPDFWebTextQuad>[
        CPDFWebTextQuad(left: 1, top: 2, right: 3, bottom: 4),
      ],
    );
    final api = _FakeWebViewerApi()
      ..searchResults = <CPDFWebSearchResult>[result]
      ..typedSearchResults = <CPDFWebSearchResult>[result]
      ..pageIndex = 3;
    final session = WebViewerSessionController(
      sampleDocumentUrl: '/sample.pdf',
      assetBaseUrl: '',
    );
    addTearDown(session.dispose);
    session.attachApi(api);
    await session.refreshSnapshot(showFeedback: false);
    api.onSearch = () => session.onPageChanged(8);

    await session.runProgrammaticSearch(
      'invoice',
      WebProgrammaticSearchScope.currentPage,
    );

    expect(api.callLog, <String>['search', 'searchText', 'selectSearchResult']);
    expect(api.lastTextSearchPageIndex, 3);
    expect(session.selectedProgrammaticResultIndex, 0);
    expect(session.programmaticSearchResults.single.quads, hasLength(1));
  });

  testWidgets('programmatic results show typed PDF geometry', (tester) async {
    final result = CPDFWebSearchResult(
      pageIndex: 1,
      pageResultIndex: 2,
      query: 'invoice',
      content: 'Invoice total',
      quads: const <CPDFWebTextQuad>[
        CPDFWebTextQuad(left: 10, top: 20, right: 30, bottom: 40),
      ],
    );
    final api = _FakeWebViewerApi()
      ..searchResults = <CPDFWebSearchResult>[result]
      ..typedSearchResults = <CPDFWebSearchResult>[result];
    final session = WebViewerSessionController(
      sampleDocumentUrl: '/sample.pdf',
      assetBaseUrl: '',
    );
    addTearDown(session.dispose);
    session.attachApi(api);
    await session.runProgrammaticSearch(
      'invoice',
      WebProgrammaticSearchScope.document,
    );
    await _pumpDocumentControls(
      tester,
      session,
      (session) => ProgrammaticSearchControls(session: session),
    );

    expect(find.text('Page 2 · Match 3'), findsOneWidget);
    expect(find.text('1 quad'), findsOneWidget);
    expect(
      find.text('Quad 1: L 10.0, T 20.0, R 30.0, B 40.0'),
      findsOneWidget,
    );
  });

  testWidgets('search controls show and navigate matching pages', (
    WidgetTester tester,
  ) async {
    final api = _FakeWebViewerApi()
      ..searchResults = <CPDFWebSearchResult>[
        CPDFWebSearchResult(pageIndex: 1),
        CPDFWebSearchResult(pageIndex: 4),
      ];
    final session = WebViewerSessionController(
      sampleDocumentUrl: '/sample.pdf',
      assetBaseUrl: '',
    );
    addTearDown(session.dispose);
    session.attachApi(api);
    await session.search('invoice');
    await _pumpDocumentControls(
      tester,
      session,
      (session) => SearchControls(session: session),
    );

    expect(find.text('Result 1 of 2'), findsOneWidget);
    await tester.tap(find.byTooltip('Next result'));
    await tester.pumpAndSettle();

    expect(find.text('Result 2 of 2'), findsOneWidget);
    expect(api.lastActiveSearchResultIndex, 1);
  });

  test('tool modes use typed, clear, and compatibility controller APIs',
      () async {
    final api = _FakeWebViewerApi();
    final session = WebViewerSessionController(
      sampleDocumentUrl: '/sample.pdf',
      assetBaseUrl: '',
    );
    addTearDown(session.dispose);
    session.attachApi(api);

    await session.refreshAvailableViewerTools();
    expect(session.availableViewerTools, contains(CPDFWebViewerTool.highlight));

    await session.selectViewerTool(CPDFWebViewerTool.textSelection);
    expect(api.viewerTools, <CPDFWebViewerTool>[
      CPDFWebViewerTool.textSelection,
    ]);
    expect(session.activeViewerTool, CPDFWebViewerTool.textSelection);

    api.setViewerToolError = StateError('tool unavailable');
    await session.selectViewerTool(CPDFWebViewerTool.freeText);
    expect(session.activeViewerTool, CPDFWebViewerTool.textSelection);
    expect(session.feedback.phase, WebOperationPhase.error);

    api.setViewerToolError = null;
    await session.selectViewerTool(CPDFWebViewerTool.freeText);
    expect(
      api.viewerTools,
      <CPDFWebViewerTool>[
        CPDFWebViewerTool.textSelection,
        CPDFWebViewerTool.freeText,
        CPDFWebViewerTool.freeText,
      ],
    );
    expect(session.activeViewerTool, CPDFWebViewerTool.freeText);

    await session.clearViewerTool();
    expect(api.clearViewerToolCalls, 1);
    expect(session.activeViewerTool, isNull);

    await session.selectRuntimeTool('vendorTool');
    expect(api.rawToolNames, <String>['vendorTool']);
    expect(session.activeRuntimeToolName, 'vendorTool');
  });

  testWidgets('tool mode controls explain each mode without narrow overflow', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(320, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final session = WebViewerSessionController(
      sampleDocumentUrl: '/sample.pdf',
      assetBaseUrl: '',
    );
    addTearDown(session.dispose);
    session.attachApi(_FakeWebViewerApi());

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SizedBox(
            width: 296,
            child: ListenableBuilder(
              listenable: session,
              builder: (context, _) => ToolSelectionControls(session: session),
            ),
          ),
        ),
      ),
    );
    await tester.pump();

    expect(find.text('Viewer tool mode'), findsOneWidget);
    expect(
      find.byKey(const ValueKey<String>('active-viewer-tool-title')),
      findsOneWidget,
    );
    expect(
      tester
          .widget<Text>(
            find.byKey(const ValueKey<String>('active-viewer-tool-title')),
          )
          .data,
      'View PDF',
    );
    expect(find.textContaining('typed tools available'), findsOneWidget);
    expect(tester.takeException(), isNull);

    await tester.tap(find.text('Select'));
    await tester.pumpAndSettle();
    expect(
      tester
          .widget<Text>(
            find.byKey(const ValueKey<String>('active-viewer-tool-title')),
          )
          .data,
      'Select text',
    );
    expect(
      find.text('Drag across existing PDF text to select it.'),
      findsOneWidget,
    );
    expect(tester.takeException(), isNull);

    await tester.tap(find.text('Free text').first);
    await tester.pumpAndSettle();
    expect(
      tester
          .widget<Text>(
            find.byKey(const ValueKey<String>('active-viewer-tool-title')),
          )
          .data,
      'Free text',
    );
    expect(
      find.text('Click a PDF page to place a Free Text annotation.'),
      findsOneWidget,
    );
    expect(tester.takeException(), isNull);
  });

  for (final entry in _expectedControls.entries) {
    testWidgets('${entry.key.name} renders dedicated controls', (
      WidgetTester tester,
    ) async {
      tester.view.physicalSize = const Size(320, 1200);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      final session = WebViewerSessionController(
        sampleDocumentUrl: '/sample.pdf',
        assetBaseUrl: '',
      );
      addTearDown(session.dispose);
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: SingleChildScrollView(
              child: WebControlPanel(
                scenario: entry.key.scenario,
                session: session,
                bounded: false,
              ),
            ),
          ),
        ),
      );
      await tester.pump();

      expect(
        find.text(entry.value),
        findsWidgets,
        reason: entry.key.name,
      );
      expect(
        find.text(entry.key.scenario.dartClassName),
        findsNothing,
        reason: entry.key.name,
      );
      await tester.ensureVisible(find.text('Example details'));
      await tester.tap(find.text('Example details'));
      await tester.pumpAndSettle();
      if (entry.key == WebControllerExampleKind.viewerElements) {
        await tester.ensureVisible(find.text('Advanced: runtime IDs'));
        await tester.tap(find.text('Advanced: runtime IDs'));
        await tester.pumpAndSettle();
      }
      expect(
        find.text(entry.key.scenario.dartSourcePath),
        findsOneWidget,
        reason: entry.key.name,
      );
      final exception = tester.takeException();
      if (entry.key == WebControllerExampleKind.configuration) {
        expect(find.text('Show Viewer toolbar'), findsOneWidget);
        expect(find.text('Asset base URL'), findsNothing);
        expect(find.text('Load timeout'), findsNothing);
      }
      if (entry.key == WebControllerExampleKind.runtimeConfiguration) {
        expect(find.text('Load timeout'), findsOneWidget);
        expect(find.text('Show Viewer toolbar'), findsNothing);
        expect(find.text('Background color'), findsNothing);
      }
      expect(
        exception,
        isNull,
        reason: '${entry.key.name}: $exception',
      );
    });
  }
}

const _expectedControls = <WebControllerExampleKind, String>{
  WebControllerExampleKind.viewerElements: 'Viewer elements',
  WebControllerExampleKind.runtimeViewerSettings: 'Runtime Viewer settings',
  WebControllerExampleKind.documentUrl: 'Document source',
  WebControllerExampleKind.documentBytes: 'Byte source',
  WebControllerExampleKind.pageNavigation: 'Go to page',
  WebControllerExampleKind.zoom: 'Zoom level',
  WebControllerExampleKind.readingOptions: 'Page fit',
  WebControllerExampleKind.documentOutline: 'Document outline',
  WebControllerExampleKind.textSelection: 'Selected text',
  WebControllerExampleKind.search: 'Built-in search',
  WebControllerExampleKind.programmaticSearch: 'Search result data',
  WebControllerExampleKind.toolSelection: 'Viewer tool mode',
  WebControllerExampleKind.viewerPanels: 'Panels & tabs',
  WebControllerExampleKind.customUiExtensions: 'Custom action',
  WebControllerExampleKind.exportPdf: 'Check unsaved changes',
  WebControllerExampleKind.downloadPrint: 'Download PDF',
  WebControllerExampleKind.configuration: 'Apply configuration',
  WebControllerExampleKind.runtimeConfiguration: 'Asset base URL',
  WebControllerExampleKind.lifecycle: 'Recent events',
};

class _FakeWebViewerApi implements WebViewerApi {
  @override
  Future<void> setSearchHighlightColors(
      {required String searchResult,
      required String activeSearchResult}) async {}

  bool readOnly = false;
  Object? readOnlyError;
  @override
  int? get activeSearchResultIndex => lastActiveSearchResultIndex;
  @override
  Future<void> setElementsVisible(List<String> elements,
      {required bool visible}) async {
    elementsVisible = visible;
  }

  bool modified = false;
  int pageIndex = 0;
  int nextPageCalls = 0;
  int loadDocumentCalls = 0;
  int activeSearchResultCalls = 0;
  int previousSearchResultCalls = 0;
  int nextSearchResultCalls = 0;
  int clearViewerToolCalls = 0;
  double scale = 1;
  Object? nextPageError;
  Completer<void>? nextPageCompleter;
  Object? loadDocumentError;
  Object? openElementError;
  int removeTextPanelCalls = 0;
  CPDFWebDocumentSource? lastDocumentSource;
  @override
  List<CPDFWebSearchResult> searchResults = <CPDFWebSearchResult>[];
  CPDFWebSearchResult? lastActiveSearchResult;
  int? lastActiveSearchResultIndex;
  CPDFWebFitMode fitMode = CPDFWebFitMode.page;
  CPDFWebSpreadMode spreadMode = CPDFWebSpreadMode.singlePage;
  CPDFWebScrollMode scrollMode = CPDFWebScrollMode.vertical;
  int viewRotation = 0;
  String selectedText = '';
  List<CPDFWebOutline> outlines = <CPDFWebOutline>[];
  List<CPDFWebSearchResult> typedSearchResults = <CPDFWebSearchResult>[];
  final List<String> rawToolNames = <String>[];
  final List<CPDFWebViewerTool> viewerTools = <CPDFWebViewerTool>[];
  int? lastTextSearchPageIndex;
  Object? setFitModeError;
  Object? setViewerToolError;
  VoidCallback? onSearch;
  final List<String> callLog = <String>[];
  CPDFWebViewerPanel? openedPanel;
  CPDFWebViewerTab? selectedPanelTab;
  List<CPDFWebViewerElement> visibleElements = <CPDFWebViewerElement>[];
  bool? elementsVisible;

  @override
  Future<void> clearSearchResults() async {
    searchResults = [];
    lastActiveSearchResultIndex = null;
  }

  @override
  Future<void> clearViewerTool() async {
    clearViewerToolCalls++;
  }

  @override
  Future<void> closeElement(String dataElement) async {}

  @override
  Future<void> setViewerElementsVisible(
    Iterable<CPDFWebViewerElement> elements, {
    required bool visible,
  }) async {
    visibleElements = elements.toList();
    elementsVisible = visible;
  }

  @override
  Future<void> openViewerElement(CPDFWebViewerElement element) async {}

  @override
  Future<void> closeViewerElement(CPDFWebViewerElement element) async {}

  @override
  Future<void> openViewerPanel(CPDFWebViewerPanel panel) async {
    openedPanel = panel;
  }

  @override
  Future<void> closeViewerPanel(CPDFWebViewerPanel panel) async {}

  @override
  Future<void> setViewerPanelTab(
    CPDFWebViewerPanel panel,
    CPDFWebViewerTab tab,
  ) async {
    openedPanel = panel;
    selectedPanelTab = tab;
  }

  @override
  Future<void> setLanguage(CPDFWebLanguage language) async {}

  @override
  Future<void> setReadOnly(bool readOnly) async {
    this.readOnly = readOnly;
  }

  @override
  Future<bool> isReadOnly() async {
    if (readOnlyError case final error?) {
      throw error;
    }
    return readOnly;
  }

  @override
  Future<void> setToolbarGroup(CPDFWebToolbarGroup group) async {}

  @override
  Future<void> showSidebar(CPDFWebSidebar sidebar) async {}

  @override
  Future<void> hideSidebar(CPDFWebSidebar sidebar) async {}

  @override
  Future<bool> isSidebarOpen(CPDFWebSidebar sidebar) async => false;

  @override
  Future<void> setFontSizes(List<double> sizes) async {}

  @override
  Future<void> setCustomFonts(List<CPDFWebFont> fonts) async {}

  @override
  Future<void> setFormHighlight(bool enabled) async {}

  @override
  Future<void> setCustomStamps(List<String> images) async {}

  @override
  Future<void> setUiAction({
    required CPDFWebActionLocation location,
    required String id,
    required String title,
    required VoidCallback onPressed,
  }) async {}

  @override
  Future<void> removeUiAction(
      CPDFWebActionLocation location, String id) async {}

  @override
  Future<void> setTextPanel({
    required String id,
    required String title,
    required String text,
    CPDFWebPanelSide side = CPDFWebPanelSide.right,
  }) async {}

  @override
  Future<void> removeTextPanel(String id) async {
    removeTextPanelCalls++;
  }

  @override
  Future<void> download() async {}

  @override
  Future<Uint8List> exportPdf({bool saveAs = false}) async => Uint8List(16);

  @override
  Future<int> getCurrentPageIndex() async => pageIndex;

  @override
  Future<int> getPageCount() async => 12;

  @override
  Future<double> getScale() async => scale;

  @override
  Future<Set<CPDFWebViewerTool>> getAvailableViewerTools() async =>
      CPDFWebViewerTool.values.toSet();

  @override
  Future<List<CPDFWebOutline>> getOutlines() async => outlines;

  @override
  Future<String> getSelectedText() async => selectedText;

  @override
  Future<int> getViewRotation() async => viewRotation;

  @override
  Future<bool> hasChange() async => modified;

  @override
  Future<void> loadDocument(CPDFWebDocumentSource source) async {
    loadDocumentCalls++;
    lastDocumentSource = source;
    if (loadDocumentError case final error?) {
      throw error;
    }
  }

  @override
  Future<void> nextPage() async {
    nextPageCalls++;
    await nextPageCompleter?.future;
    if (nextPageError case final error?) {
      throw error;
    }
    pageIndex++;
  }

  @override
  Future<void> openElement(String dataElement) async {
    if (openElementError case final error?) {
      throw error;
    }
  }

  @override
  Future<void> previousPage() async {
    pageIndex--;
  }

  @override
  Future<void> printDocument() async {}

  @override
  Future<List<CPDFWebSearchResult>> search(String text) async {
    lastActiveSearchResultIndex = searchResults.isEmpty ? null : 0;
    callLog.add('search');
    onSearch?.call();
    return searchResults;
  }

  @override
  Future<List<CPDFWebSearchResult>> searchText(
    String query, {
    int? pageIndex,
  }) async {
    callLog.add('searchText');
    lastTextSearchPageIndex = pageIndex;
    return typedSearchResults;
  }

  @override
  Future<void> selectSearchResult(CPDFWebSearchResult result) async {
    callLog.add('selectSearchResult');
    lastActiveSearchResult = result;
  }

  @override
  Future<void> setActiveSearchResult(
    CPDFWebSearchResult result, {
    required int index,
  }) async {
    activeSearchResultCalls++;
    lastActiveSearchResult = result;
    lastActiveSearchResultIndex = index;
  }

  @override
  Future<void> previousSearchResult() async {
    previousSearchResultCalls++;
    final current = lastActiveSearchResultIndex ?? 0;
    lastActiveSearchResultIndex =
        (current - 1 + searchResults.length) % searchResults.length;
  }

  @override
  Future<void> nextSearchResult() async {
    nextSearchResultCalls++;
    final current = lastActiveSearchResultIndex ?? 0;
    lastActiveSearchResultIndex = (current + 1) % searchResults.length;
  }

  @override
  Future<void> setCurrentPageIndex(int pageIndex) async {
    this.pageIndex = pageIndex;
  }

  @override
  Future<void> setFitMode(CPDFWebFitMode mode) async {
    if (setFitModeError case final error?) {
      throw error;
    }
    fitMode = mode;
  }

  @override
  Future<void> setScrollMode(CPDFWebScrollMode mode) async {
    scrollMode = mode;
  }

  @override
  Future<void> setScale(double scale) async {
    this.scale = scale;
  }

  @override
  Future<void> setSpreadMode(CPDFWebSpreadMode mode) async {
    spreadMode = mode;
  }

  @override
  Future<void> setTool(String toolName) async {
    rawToolNames.add(toolName);
  }

  @override
  Future<void> setViewerTool(CPDFWebViewerTool tool) async {
    viewerTools.add(tool);
    if (setViewerToolError case final error?) {
      throw error;
    }
  }

  @override
  Future<void> setViewRotation(int degrees) async {
    viewRotation = degrees % 360;
  }

  @override
  Future<void> zoomIn() async {}

  @override
  Future<void> zoomOut() async {}
}

Future<void> _pumpDocumentControls(
  WidgetTester tester,
  WebViewerSessionController session,
  Widget Function(WebViewerSessionController session) builder,
) async {
  tester.view.physicalSize = const Size(390, 900);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
  await tester.pumpWidget(
    MaterialApp(
      home: Scaffold(
        body: SingleChildScrollView(
          child: SizedBox(
            width: 390,
            child: ListenableBuilder(
              listenable: session,
              builder: (context, _) => builder(session),
            ),
          ),
        ),
      ),
    ),
  );
  await tester.pump();
}

class _FakePdfFilePicker implements WebPdfFilePicker {
  _FakePdfFilePicker({this.result});

  final WebPickedPdf? result;
  int pickCalls = 0;

  @override
  Future<WebPickedPdf?> pickPdf() async {
    pickCalls++;
    return result;
  }
}

void _expectSelectedSegmentColor(WidgetTester tester, Key key) {
  final selector = tester.widget<SegmentedButton<dynamic>>(find.byKey(key));
  const selected = <WidgetState>{WidgetState.selected};
  expect(
    selector.style?.backgroundColor?.resolve(selected),
    WebExampleDesign.primarySoft,
  );
  expect(
    selector.style?.foregroundColor?.resolve(selected),
    WebExampleDesign.primary,
  );
  expect(
    selector.style?.overlayColor?.resolve(
      const <WidgetState>{WidgetState.hovered},
    ),
    WebExampleDesign.primary.withValues(alpha: 0.08),
  );
  expect(
    selector.style?.overlayColor?.resolve(
      const <WidgetState>{WidgetState.pressed},
    ),
    WebExampleDesign.primary.withValues(alpha: 0.16),
  );
}
