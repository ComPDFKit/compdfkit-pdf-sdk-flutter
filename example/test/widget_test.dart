// Copyright © 2014-2026 PDF Technologies, Inc. All Rights Reserved.
//
// THIS SOURCE CODE AND ANY ACCOMPANYING DOCUMENTATION ARE PROTECTED BY INTERNATIONAL COPYRIGHT LAW
// AND MAY NOT BE RESOLD OR REDISTRIBUTED. USAGE IS BOUND TO THE ComPDFKit LICENSE AGREEMENT.
// UNAUTHORIZED REPRODUCTION OR DISTRIBUTION IS SUBJECT TO CIVIL AND CRIMINAL PENALTIES.
// This notice may not be removed from this file.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:compdfkit_flutter_example/app/home_page.dart';
import 'package:compdfkit_flutter_example/app/widgets/home_header.dart';

void main() {
  testWidgets('Native HomePage renders the Native example catalog',
      (WidgetTester tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: HomePage(),
      ),
    );

    expect(find.text('ComPDF'), findsOneWidget);
    expect(find.text('Flutter PDF SDK · Examples'), findsOneWidget);
    expect(find.text('PDF Viewer'), findsOneWidget);
    expect(find.text('Viewer'), findsOneWidget);
    expect(find.byIcon(Icons.settings), findsOneWidget);
    expect(find.text('Web PDF Viewer'), findsNothing);
  });

  testWidgets('HomeHeader keeps the Web subtitle within narrow constraints',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(320, 640);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: HomeHeader(
            subtitle: 'ComPDFKit Flutter Web Demo',
          ),
        ),
      ),
    );

    expect(tester.takeException(), isNull);
    expect(find.text('ComPDFKit Flutter Web Demo'), findsOneWidget);
  });
}
