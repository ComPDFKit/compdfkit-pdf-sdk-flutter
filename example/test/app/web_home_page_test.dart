// Copyright © 2014-2026 PDF Technologies, Inc. All Rights Reserved.
//
// THIS SOURCE CODE AND ANY ACCOMPANYING DOCUMENTATION ARE PROTECTED BY INTERNATIONAL COPYRIGHT LAW
// AND MAY NOT BE RESOLD OR REDISTRIBUTED. USAGE IS BOUND TO THE ComPDFKit LICENSE AGREEMENT.
// UNAUTHORIZED REPRODUCTION OR DISTRIBUTION IS SUBJECT TO CIVIL AND CRIMINAL PENALTIES.
// This notice may not be removed from this file.

import 'package:compdfkit_flutter_example/app/home_page_web.dart';
import 'package:compdfkit_flutter_example/app/web_category_page.dart';
import 'package:compdfkit_flutter_example/app/web_example_catalog.dart';
import 'package:compdfkit_flutter_example/app/web_example_routes.dart';
import 'package:compdfkit_flutter_example/examples/web/controller/web_controller_scenario.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('task categories have unique examples and legacy links resolve', () {
    expect(searchWebExamples('setScale').single.title, 'Zoom Controls');
    expect(searchWebExamples('loadTimeout').single.title, 'Runtime Setup');
    expect(searchWebExamples('not-an-api'), isEmpty);
    expect(webExampleCategories.map((e) => e.title), [
      'Open Documents',
      'View & Search',
      'Customize UI',
      'Save & Export',
      'Document APIs',
    ]);
    expect(webAllExamples.map((e) => e.routeName).toSet().length, 24);
    expect(webAllExamples.length, 24);
    expect(
      webReadingOptionsRouteName,
      webControllerExampleRouteName(WebControllerExampleKind.readingOptions.id),
    );
    expect(
      webTypedSearchRouteName,
      webControllerExampleRouteName(
        WebControllerExampleKind.programmaticSearch.id,
      ),
    );
    expect(webCategoryRoutes['search'], same(webExampleCategories[1]));
    expect(webCategoryRoutes['runtime-errors'], same(webIntegrationCategory));
    expect(webCategoryRoutes['events-state'], same(webIntegrationCategory));
    expect(
        webExampleCategories
            .expand((c) => c.entries)
            .any((e) => e.routeName == webViewerRouteName),
        isFalse);
  });

  test('M2 method names are searchable without losing legacy routes', () {
    expect(searchWebExamples('setReviewState').single.routeName,
        webDocumentBusinessRouteName('annotations'));
    expect(searchWebExamples('updateValue').single.routeName,
        webDocumentBusinessRouteName('forms'));
    expect(searchWebExamples('xfdf.import').single.routeName,
        webDocumentBusinessRouteName('xfdf'));
    expect(searchWebExamples('getOutlines').map((entry) => entry.routeName),
        contains(webDocumentBusinessRouteName('outlines')));
    expect(searchWebExamples('setScale').single.title, 'Zoom Controls');
    expect(webAllExamples.map((entry) => entry.routeName).toSet().length, 24);
  });

  testWidgets('integration guides open runnable scenarios and return',
      (tester) async {
    await tester.pumpWidget(_WebHomeTestApp());
    for (final entry in webIntegrationCategory.entries) {
      final guide = find.byKey(ValueKey('guide-${entry.routeName}'));
      await tester.ensureVisible(guide);
      await tester.tap(guide);
      await tester.pumpAndSettle();
      expect(find.text('Scenario: ${entry.title}'), findsOneWidget);
      Navigator.of(tester.element(find.text('Scenario: ${entry.title}'))).pop();
      await tester.pumpAndSettle();
    }
    expect(tester.takeException(), isNull);
  });

  testWidgets('Web home matches the browser example information architecture', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(1440, 1024);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const MaterialApp(home: HomePage()));
    await tester.pump();

    expect(find.text('Flutter Web Example'), findsOneWidget);
    expect(find.text('Web Examples'), findsOneWidget);
    expect(find.text('Start with the PDF Viewer'), findsOneWidget);
    expect(
      find.byKey(const ValueKey('launch-webviewer-demo')),
      findsOneWidget,
    );
    expect(find.text('Explore by task'), findsOneWidget);
    expect(find.text('Open Documents'), findsOneWidget);
    expect(find.text('View & Search'), findsOneWidget);
    expect(find.text('Integration Guides'), findsOneWidget);
    expect(find.byKey(const ValueKey('flutter-sdk-version')), findsOneWidget);
    expect(
      find.byKey(const ValueKey('webviewer-runtime-version')),
      findsOneWidget,
    );
    expect(find.text('Annotations'), findsNothing);
    expect(find.text('Company Information'), findsNothing);
    expect(find.text('Privacy Policy'), findsOneWidget);
    expect(find.text('Terms of Service'), findsOneWidget);
    expect(find.text('support@compdf.com'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Web home uses named routes for the viewer and categories', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(_WebHomeTestApp());
    await tester.pump();

    await tester.tap(find.byKey(const ValueKey('launch-webviewer-demo')));
    await tester.pumpAndSettle();
    expect(find.text('Named WebViewer route'), findsOneWidget);

    Navigator.of(tester.element(find.text('Named WebViewer route'))).pop();
    await tester.pumpAndSettle();
    await tester.ensureVisible(
      find.byKey(const ValueKey('category-viewer-documents')),
    );
    await tester.tap(find.byKey(const ValueKey('category-viewer-documents')));
    await tester.pumpAndSettle();

    expect(find.text('Open Documents'), findsOneWidget);
    expect(find.text('Load from URL'), findsOneWidget);
    expect(find.text('No runnable Web examples yet.'), findsNothing);

    await tester.tap(find.byKey(const ValueKey('back-to-examples')));
    await tester.pumpAndSettle();
    expect(find.text('Web Examples'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Every Web category exposes runnable API examples', (
    WidgetTester tester,
  ) async {
    for (final category in webExampleCategories) {
      expect(category.entries, isNotEmpty, reason: category.title);
    }
    expect(
      webExampleCategories.expand((category) => category.entries).length,
      21,
    );

    await tester.pumpWidget(MaterialApp(
      home: WebCategoryPage(category: webExampleCategories[1]),
    ));

    expect(find.text('View & Search'), findsOneWidget);
    expect(find.text('Page Navigation'), findsOneWidget);
    expect(find.text('Reading Options'), findsOneWidget);
    expect(find.text('Document Outline'), findsOneWidget);
    expect(find.text('Text Selection'), findsOneWidget);
    expect(find.text('Built-in Search'), findsOneWidget);
    expect(find.text('Programmatic Search Results'), findsOneWidget);
    expect(find.text('No runnable Web examples yet.'), findsNothing);
    expect(find.text('Basic Viewer'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  test('Controller scenarios are complete and use unique routes', () {
    final ids = webControllerScenarios.map((scenario) => scenario.id).toSet();

    expect(ids.length, webControllerScenarios.length);
    expect(
      webControllerScenarios.map((scenario) => scenario.kind).toSet(),
      WebControllerExampleKind.values.toSet(),
    );
    for (final scenario in webControllerScenarios) {
      expect(scenario.title, isNotEmpty, reason: scenario.id);
      expect(scenario.description, isNotEmpty, reason: scenario.id);
      expect(scenario.dartClassName, isNotEmpty, reason: scenario.id);
      expect(scenario.dartSourcePath, isNotEmpty, reason: scenario.id);
      expect(scenario.apis, isNotEmpty, reason: scenario.id);
      expect(scenario.codeExample, isNotEmpty, reason: scenario.id);
      final catalogEntries = webAllExamples.where(
        (entry) =>
            entry.routeName == webControllerExampleRouteName(scenario.id),
      );
      expect(catalogEntries, hasLength(1), reason: scenario.id);
      expect(catalogEntries.single.title, scenario.title);
    }
  });

  testWidgets('Web home adapts to narrow browser widths without overflow', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const MaterialApp(home: HomePage()));
    await tester.pump();

    expect(find.text('Web Examples'), findsOneWidget);
    expect(
      find.byKey(const ValueKey('category-viewer-documents')),
      findsOneWidget,
    );
    expect(tester.takeException(), isNull);
  });
}

class _WebHomeTestApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      initialRoute: '/',
      routes: <String, WidgetBuilder>{
        '/': (_) => const HomePage(),
        webViewerRouteName: (_) =>
            const Scaffold(body: Text('Named WebViewer route')),
        for (final entry in webCategoryRoutes.entries)
          webCategoryRouteName(entry.key): (_) =>
              WebCategoryPage(category: entry.value),
        for (final scenario in webControllerScenarios)
          webControllerExampleRouteName(scenario.id): (_) =>
              Scaffold(body: Text('Scenario: ${scenario.title}')),
      },
    );
  }
}
