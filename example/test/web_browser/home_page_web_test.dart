// Copyright © 2014-2026 PDF Technologies, Inc. All Rights Reserved.
//
// THIS SOURCE CODE AND ANY ACCOMPANYING DOCUMENTATION ARE PROTECTED BY INTERNATIONAL COPYRIGHT LAW
// AND MAY NOT BE RESOLD OR REDISTRIBUTED. USAGE IS BOUND TO THE ComPDFKit LICENSE AGREEMENT.
// UNAUTHORIZED REPRODUCTION OR DISTRIBUTION IS SUBJECT TO CIVIL AND CRIMINAL PENALTIES.
// This notice may not be removed from this file.

@TestOn('browser')
library;

import 'dart:async';
import 'dart:js_interop';
import 'dart:js_interop_unsafe';
import 'dart:ui_web' as ui_web;

import 'package:compdfkit_flutter_example/examples/web/shared/web_example_environment.dart';
import 'package:compdfkit_flutter_example/examples/web/web_example_runtime.dart';

import 'package:compdfkit_flutter_example/examples/web/web_viewer_example.dart';
import 'package:compdfkit_flutter_example/examples/web/document_business_example.dart';
import 'package:compdfkit_flutter_example/examples/web/web_controller_example.dart';
import 'package:compdfkit_flutter_example/examples/web/widgets/web_viewer_search_dialog.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pointer_interceptor/pointer_interceptor.dart';
import 'package:web/web.dart' as web;

void main() {
  test('all Web examples use the same runtime license configuration', () {
    expect(WebExampleEnvironment.license == compdfkitWebExampleLicense, isTrue);
  });
  late _FakePlatformViewRegistry platformViewRegistry;

  setUp(() {
    platformViewRegistry = _FakePlatformViewRegistry();
    platformViewRegistry.registerViewFactory(
      ui_web.PlatformViewRegistry.defaultVisibleViewType,
      _createElementFromTagName,
    );
    platformViewRegistry.registerViewFactory(
      ui_web.PlatformViewRegistry.defaultInvisibleViewType,
      _createElementFromTagName,
      isVisible: false,
    );
    ui_web.debugOverridePlatformViewRegistry(platformViewRegistry);
  });

  tearDown(() {
    globalContext.delete('WebViewer'.toJS);
    ui_web.debugOverridePlatformViewRegistry(null);
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(SystemChannels.platform_views, null);
  });

  testWidgets('Basic Viewer uses the Web example header without action tools', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(320, 640);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    _installPendingWebViewerRuntime();

    await tester.pumpWidget(const MaterialApp(home: WebViewerExample()));
    await tester.pump();

    expect(find.text('Basic Viewer'), findsOneWidget);
    expect(find.byTooltip('Back to examples'), findsOneWidget);
    expect(find.byTooltip('Zoom out'), findsNothing);
    expect(find.byTooltip('Zoom in'), findsNothing);
    expect(find.byTooltip('Search'), findsNothing);
    expect(find.byTooltip('Download'), findsNothing);
    expect(find.byTooltip('Print'), findsNothing);
    expect(find.byTooltip('More actions'), findsNothing);
    expect(tester.takeException(), isNull);

    tester.view.physicalSize = const Size(800, 640);
    await tester.pump();

    expect(find.text('Basic Viewer'), findsOneWidget);
    expect(find.byTooltip('Zoom out'), findsNothing);
    expect(find.byTooltip('Zoom in'), findsNothing);
    expect(find.byTooltip('Search'), findsNothing);
    expect(find.byTooltip('Download'), findsNothing);
    expect(find.byTooltip('Print'), findsNothing);
    expect(tester.takeException(), isNull);

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump();
  });

  testWidgets('M2 workflows share the workspace at desktop and narrow sizes',
      (tester) async {
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    for (final kind in WebDocumentBusinessKind.values) {
      _installPendingWebViewerRuntime();
      await tester.pumpWidget(MaterialApp(
          home: WebDocumentBusinessExample(key: ValueKey(kind), kind: kind)));
      for (final size in [
        const Size(1440, 1000),
        const Size(1280, 720),
        const Size(1080, 900),
        const Size(1079, 900),
        const Size(390, 844),
        const Size(320, 640)
      ]) {
        tester.view.physicalSize = size;
        await tester.pump();
        final viewer = find.byKey(const ValueKey('web-viewer-stage'));
        final panel = find.byKey(const ValueKey('web-control-panel'));
        expect(viewer, findsOneWidget);
        expect(panel, findsOneWidget);
        expect(find.text('Flutter usage'), findsOneWidget);
        expect(find.text('Example details'), findsOneWidget);
        expect(tester.getSize(viewer).height, greaterThanOrEqualTo(500));
        expect(tester.takeException(), isNull, reason: '${kind.name} at $size');
      }
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump();
    }
  });

  testWidgets('M2 forms report the unavailable object-model capability',
      (tester) async {
    tester.view.physicalSize = const Size(1440, 1000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    _installReadyFormRuntime();
    await tester.pumpWidget(const MaterialApp(
        home: WebDocumentBusinessExample(kind: WebDocumentBusinessKind.forms)));
    const failedDetails = 'Operation failed. View details';
    for (var i = 0;
        i < 20 && find.text(failedDetails).evaluate().isEmpty;
        i++) {
      await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 10)));
      await tester.pump();
    }
    // WebViewer 3.0.0 moved annotation/form object-model operations behind
    // the dedicated Core.Annotations integration, so the field read reports
    // an explicit capability gap instead of listing form fields. The failed
    // feedback card collapses its message into an expandable details tile.
    expect(find.text('Operation failed'), findsOneWidget);
    await tester.tap(find.text(failedDetails));
    await tester.pumpAndSettle();
    const unavailable = 'This operation is unavailable for the current '
        'object or runtime.';
    final messages = tester
        .widgetList<SelectableText>(find.byType(SelectableText))
        .map((text) => text.data)
        .whereType<String>()
        .toList();
    expect(messages, contains(unavailable));
    expect(find.text('Fields not loaded.'), findsOneWidget);
    expect(find.text('Fields (2)'), findsNothing);
    expect(
        find.widgetWithText(FilledButton, 'Update field value'), findsNothing);
    expect(find.text('Save verification'), findsNothing);
    expect(find.text('Export and reopen'), findsNothing);
    await tester.ensureVisible(find.text('Flutter usage'));
    await tester.tap(find.text('Flutter usage'));
    await tester.pumpAndSettle();
    final code = tester
        .widget<SelectableText>(find
            .descendant(
                of: find.byKey(const ValueKey('web-code-content')),
                matching: find.byType(SelectableText))
            .first)
        .data!;
    // With no selectable field, the usage snippet only shows the guarded
    // field read; it must not leak legacy rawType workarounds.
    expect(code, contains('document.forms.getPage(pageIndex)'));
    expect(code, contains('Select a supported field'));
    expect(code, isNot(contains('rawType ==')));
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump();
  });

  testWidgets('Web search dialog wraps its interactive surface', (
    WidgetTester tester,
  ) async {
    String? result;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Builder(
            builder: (context) => TextButton(
              onPressed: () async {
                result = await WebViewerSearchDialog.show(context);
              },
              child: const Text('Open search'),
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('Open search'));
    await tester.pumpAndSettle();

    expect(find.byType(PointerInterceptor), findsOneWidget);
    expect(find.byType(AlertDialog), findsOneWidget);

    await tester.enterText(find.byType(TextField), 'ComPDFKit');
    await tester.pump();
    await tester.tap(find.widgetWithText(FilledButton, 'Search'));
    await tester.pumpAndSettle();

    expect(result, 'ComPDFKit');
    expect(tester.takeException(), isNull);
  });

  testWidgets('Controller workspace remains usable across browser widths', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(1280, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    _installPendingWebViewerRuntime();

    await tester.pumpWidget(
      const MaterialApp(
        home: WebControllerExample(
          kind: WebControllerExampleKind.pageNavigation,
        ),
      ),
    );
    await tester.pump();

    expect(find.text('Page Navigation'), findsNWidgets(2));
    expect(
      find.byKey(const ValueKey<String>('web-viewer-stage')),
      findsOneWidget,
    );
    expect(
      find.byKey(const ValueKey<String>('web-control-panel')),
      findsOneWidget,
    );
    expect(find.text('Flutter usage'), findsOneWidget);
    expect(
      find.byKey(const ValueKey<String>('web-code-content')),
      findsNothing,
    );
    final desktopViewerSize = tester.getSize(
      find.byKey(const ValueKey<String>('web-viewer-stage')),
    );
    expect(desktopViewerSize.width, greaterThanOrEqualTo(880));
    expect(desktopViewerSize.height, greaterThanOrEqualTo(680));

    await tester.tap(
      find.byKey(const ValueKey<String>('web-code-disclosure')),
    );
    await tester.pumpAndSettle();
    expect(
      find.byKey(const ValueKey<String>('web-code-content')),
      findsOneWidget,
    );
    expect(find.byTooltip('Copy code'), findsOneWidget);
    expect(
      tester.getSize(find.byKey(const ValueKey<String>('web-viewer-stage'))),
      desktopViewerSize,
    );
    expect(tester.takeException(), isNull);

    tester.view.physicalSize = const Size(390, 844);
    await tester.pump();

    final narrowViewerSize = tester.getSize(
      find.byKey(const ValueKey<String>('web-viewer-stage')),
    );
    expect(narrowViewerSize.width, lessThanOrEqualTo(366));
    expect(narrowViewerSize.height, greaterThanOrEqualTo(500));
    expect(find.text('Page Navigation'), findsNWidgets(2));
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump();
  });
}

/// Pending WebViewer 3.0.0 runtime: the callable `WebViewer` with a version
/// marker exists, but instance creation never resolves.
void _installPendingWebViewerRuntime() {
  final initialization = Completer<JSObject>();
  final webViewer = ((JSObject _, web.HTMLElement __) {
    return initialization.future.toJS;
  }).toJS;
  webViewer['version'] = '3.0.0'.toJS;
  globalContext['WebViewer'] = webViewer;
}

Object _createElementFromTagName(int _, {Object? params}) {
  final values = params! as Map<Object?, Object?>;
  return web.document.createElement(values['tagName']! as String);
}

class _FakePlatformViewRegistry implements ui_web.PlatformViewRegistry {
  final Map<String, Function> _factories = <String, Function>{};
  final Map<int, Object> _views = <int, Object>{};

  _FakePlatformViewRegistry() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(SystemChannels.platform_views, _onMethodCall);
  }

  @override
  Object getViewById(int viewId) => _views[viewId]!;

  @override
  bool registerViewFactory(
    String viewType,
    Function viewFactory, {
    bool isVisible = true,
  }) {
    if (_factories.containsKey(viewType)) {
      return false;
    }
    _factories[viewType] = viewFactory;
    return true;
  }

  Future<void> _onMethodCall(MethodCall call) async {
    switch (call.method) {
      case 'create':
        final arguments = call.arguments as Map<Object?, Object?>;
        final id = arguments['id']! as int;
        final viewType = arguments['viewType']! as String;
        final factory =
            _factories[viewType]! as ui_web.ParameterizedPlatformViewFactory;
        _views[id] = factory(id, params: arguments['params']);
        break;
      case 'dispose':
        _views.remove(call.arguments! as int);
        break;
    }
  }
}

// Exercise the real document adapter with a ready, deterministic WebViewer
// 3.0.0 runtime: `WebViewer(options, container)` resolves to
// `{ Core: { documentViewer, annotationManager, Tools }, UI }`.
void _installReadyFormRuntime() {
  final viewer = JSObject();
  final document = JSObject();
  final ui = JSObject();
  final manager = JSObject();
  final listeners = <String, List<JSFunction>>{};
  viewer['getPageCount'] = (() => 1.toJS).toJS;
  viewer['getCurrentPage'] = (() => 1.toJS).toJS;
  viewer['setCurrentPage'] = ((JSNumber page) {}).toJS;
  viewer['getZoomLevel'] = (() => 1.toJS).toJS;
  viewer['setFitMode'] = ((JSString _) {}).toJS;
  viewer['getRotation'] = (() => 0.toJS).toJS;
  viewer['setRotation'] = ((JSNumber _) {}).toJS;
  viewer['getSelectedText'] = (() => ''.toJS).toJS;
  viewer['getDocument'] = (() => document).toJS;
  viewer['clearSearchResults'] = (() {}).toJS;
  viewer['getAnnotationManager'] = (() => manager).toJS;
  viewer['addEventListener'] = ((JSString name, JSFunction callback) {
    listeners.putIfAbsent(name.toDart, () => []).add(callback);
  }).toJS;
  viewer['removeEventListener'] = ((JSString _, JSFunction __) {}).toJS;
  viewer['removeAllEventListeners'] = (() {
    listeners.clear();
  }).toJS;
  document['getFileData'] = ((JSObject _) =>
      Future<JSAny?>.value([37, 80, 68, 70].jsify()).toJS).toJS;
  document['exportAnnotations'] =
      (() => Future<JSAny?>.value('<xfdf/>'.toJS).toJS).toJS;
  document['importAnnotations'] =
      ((JSString _) => Future<JSAny?>.value().toJS).toJS;
  document['exportWidgetsXfdf'] =
      (() => Future<JSAny?>.value('<xfdf><fields/></xfdf>'.toJS).toJS).toJS;
  document['getBookmarks'] = (() => Future<JSAny?>.value([].jsify()).toJS).toJS;
  document['getPermissions'] = (() => Future<JSAny?>.value(<String, Object?>{
        'printing': true,
        'highQualityPrinting': true,
        'copying': true,
        'documentChanges': true,
        'commenting': true,
        'formFilling': true,
      }.jsify())
          .toJS).toJS;
  manager['enableWidgetHighlighting'] = (() {}).toJS;
  manager['disableWidgetHighlighting'] = (() {}).toJS;
  manager['isWidgetHighlightingEnabled'] = (() => true.toJS).toJS;
  manager['addEventListener'] = ((JSString _, JSFunction __) {}).toJS;
  manager['removeEventListener'] = ((JSString _, JSFunction __) {}).toJS;
  final fonts = JSObject();
  fonts['setFontSizes'] = ((JSArray<JSNumber> _) {}).toJS;
  fonts['setAnnotationFonts'] = ((JSArray<JSAny?> _) {}).toJS;
  ui['fonts'] = fonts;
  ui['enableElements'] = ((JSAny _) {}).toJS;
  ui['disableElements'] = ((JSAny _) {}).toJS;
  ui['setCustomStamps'] = ((JSArray<JSString> _) {}).toJS;
  ui['loadDocument'] = ((JSAny? _, JSObject? __) {
    scheduleMicrotask(() {
      for (final callback
          in List<JSFunction>.of(listeners['documentLoaded'] ?? [])) {
        callback.callAsFunction(viewer, null);
      }
    });
    return Future<JSAny?>.value().toJS;
  }).toJS;
  ui['closeDocument'] = (() => Future<JSAny?>.value().toJS).toJS;
  ui['dispose'] = (() => Future<JSAny?>.value().toJS).toJS;
  ui['setLanguage'] = ((JSString _) => Future<JSAny?>.value().toJS).toJS;
  ui['setToolbarGroup'] = ((JSString _) {}).toJS;
  ui['openElements'] = ((JSAny _) {}).toJS;
  ui['closeElements'] = ((JSAny _) {}).toJS;
  ui['isElementOpen'] = ((JSString _) => false.toJS).toJS;
  ui['setActiveTabInPanel'] = ((JSObject _) {}).toJS;
  ui['setToolMode'] = ((JSString _) {}).toJS;
  ui['getToolMode'] = (() => 'Pan'.toJS).toJS;
  ui['setLayoutMode'] = ((JSString _) {}).toJS;
  ui['setScrollMode'] = ((JSString _) {}).toJS;
  ui['setZoomLevel'] = ((JSAny? _) {}).toJS;
  ui['getZoomLevel'] = (() => 1.toJS).toJS;
  ui['enableViewOnlyMode'] = (() {}).toJS;
  ui['disableViewOnlyMode'] = (() {}).toJS;
  ui['downloadPdf'] = ((JSObject? _) => Future<JSAny?>.value().toJS).toJS;
  ui['print'] = (() {}).toJS;
  final tools = JSObject();
  tools['ToolNames'] = JSObject();
  final core = JSObject();
  core['documentViewer'] = viewer;
  core['annotationManager'] = manager;
  core['Tools'] = tools;
  final instance = JSObject();
  instance['Core'] = core;
  instance['UI'] = ui;
  final webViewer = ((JSObject _, web.HTMLElement __) =>
      Future<JSObject>.value(instance).toJS).toJS;
  webViewer['version'] = '3.0.0'.toJS;
  globalContext['WebViewer'] = webViewer;
}
