// Copyright © 2014-2026 PDF Technologies, Inc. All Rights Reserved.
//
// THIS SOURCE CODE AND ANY ACCOMPANYING DOCUMENTATION ARE PROTECTED BY INTERNATIONAL COPYRIGHT LAW
// AND MAY NOT BE RESOLD OR REDISTRIBUTED. USAGE IS BOUND TO THE ComPDFKit LICENSE AGREEMENT.
// UNAUTHORIZED REPRODUCTION OR DISTRIBUTION IS SUBJECT TO CIVIL AND CRIMINAL PENALTIES.
// This notice may not be removed from this file.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:compdfkit_flutter_example/examples/web/shared/web_example_scaffold.dart';

void main() {
  testWidgets(
      'structured feedback can align to the start without changing other pages',
      (tester) async {
    for (final alignment in [TextAlign.center, TextAlign.start]) {
      await tester.pumpWidget(MaterialApp(
          home: WebExampleScaffold(
        title: 'Forms',
        subtitle: 'Read fields',
        viewer: const SizedBox(),
        status: 'Fields: 7',
        feedbackTextAlign: alignment,
      )));
      final feedback = tester.widget<SelectableText>(
          find.byKey(const ValueKey<String>('web-example-feedback')));
      expect(feedback.textAlign, alignment);
    }
  });
  testWidgets(
      'long feedback scrolls without obscuring the viewer on a narrow screen',
      (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(MaterialApp(
        home: WebExampleScaffold(
            title: 'Document Forms',
            subtitle: 'Read fields',
            status: List.generate(100, (i) => 'Field $i: value').join('\n'),
            controls: [
              OutlinedButton(onPressed: () {}, child: const Text('Read fields'))
            ],
            viewer: const SizedBox.expand(key: ValueKey('viewer')))));
    expect(tester.takeException(), isNull);
    expect(tester.getSize(find.byKey(const ValueKey('viewer'))).height,
        greaterThan(300));
    expect(find.byType(SingleChildScrollView), findsNWidgets(2));
  });
  testWidgets('controls and feedback scroll independently on a narrow screen',
      (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(MaterialApp(
        home: WebExampleScaffold(
      title: 'Document Annotations',
      subtitle: 'Choose objects',
      controls: [
        for (var i = 0; i < 20; i++)
          SizedBox(width: 280, height: 44, child: Text('Operation $i'))
      ],
      status: List.generate(100, (i) => 'Annotation $i').join('\n'),
      viewer: const SizedBox.expand(key: ValueKey('viewer')),
    )));
    await tester.pumpAndSettle();
    final regions = find.byType(SingleChildScrollView);
    final controls =
        tester.widget<SingleChildScrollView>(regions.at(0)).controller!;
    final feedback =
        tester.widget<SingleChildScrollView>(regions.at(1)).controller!;
    await tester.drag(regions.at(0), const Offset(0, -160));
    await tester.pumpAndSettle();
    expect(controls.offset, greaterThan(0));
    expect(feedback.offset, 0);
    final controlOffset = controls.offset;
    await tester.drag(regions.at(1), const Offset(0, -100));
    await tester.pumpAndSettle();
    expect(feedback.offset, greaterThan(0));
    expect(controls.offset, controlOffset);
    expect(tester.takeException(), isNull);
  });
}
