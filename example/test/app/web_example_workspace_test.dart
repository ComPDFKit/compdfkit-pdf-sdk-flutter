// Copyright © 2014-2026 PDF Technologies, Inc. All Rights Reserved.
//
// THIS SOURCE CODE AND ANY ACCOMPANYING DOCUMENTATION ARE PROTECTED BY INTERNATIONAL COPYRIGHT LAW
// AND MAY NOT BE RESOLD OR REDISTRIBUTED. USAGE IS BOUND TO THE ComPDFKit LICENSE AGREEMENT.
// UNAUTHORIZED REPRODUCTION OR DISTRIBUTION IS SUBJECT TO CIVIL AND CRIMINAL PENALTIES.
// This notice may not be removed from this file.

import 'package:compdfkit_flutter_example/examples/web/shared/web_example_panel.dart';
import 'package:compdfkit_flutter_example/examples/web/shared/web_example_workspace.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('editing panel controls preserves the inherited theme',
      (tester) async {
    late ThemeData panelTheme;
    await tester.pumpWidget(MaterialApp(
      theme: ThemeData(
          outlinedButtonTheme: OutlinedButtonThemeData(
              style: OutlinedButton.styleFrom(foregroundColor: Colors.blue))),
      home: Scaffold(
        body: StatefulBuilder(builder: (context, update) {
          return WebExamplePanel(
            title: 'Document form',
            description: 'Edit a field value.',
            sourcePath: 'example.dart',
            apis: const ['setText'],
            bounded: false,
            controls: Builder(builder: (context) {
              panelTheme = Theme.of(context);
              return TextField(onChanged: (_) => update(() {}));
            }),
            feedback: const Text('Ready'),
          );
        }),
      ),
    ));
    await tester.pumpAndSettle();
    final initialTheme = panelTheme;
    await tester.tap(find.byType(TextField));
    for (final value in ['a', 'ab', 'a', 'acb']) {
      await tester.enterText(find.byType(TextField), value);
      await tester.pumpAndSettle();
      expect(panelTheme, initialTheme,
          reason: 'Typing must not restart the panel theme animation.');
      expect(
          tester
              .widget<EditableText>(find.byType(EditableText))
              .focusNode
              .hasFocus,
          isTrue);
    }
  });

  testWidgets(
      'responsive workspace retains viewer state and PDF-sized surface across breakpoints',
      (tester) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(1440, 1000);
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    var created = 0;
    var disposed = 0;
    await tester.pumpWidget(MaterialApp(
        home: WebExamplePage(
            title: 'Document example',
            child: WebExampleWorkspace(
              viewer: WebExampleViewerSurface(
                  child: _ViewerProbe(
                      onCreated: () => created++,
                      onDisposed: () => disposed++)),
              panelBuilder: (bounded) => WebExamplePanel(
                  title: 'Document example',
                  description: 'Inspect and edit document objects.',
                  sourcePath: 'example.dart',
                  apis: const ['getPage'],
                  controls: const Text('Controls'),
                  feedback: const Text('Ready'),
                  bounded: bounded),
              code: 'await document.exportPdf();',
            ))));
    await tester.pumpAndSettle();
    final viewer = find.byKey(const ValueKey('web-viewer-stage'));
    final panel = find.byKey(const ValueKey('web-control-panel'));
    expect(tester.getRect(viewer).right, lessThan(tester.getRect(panel).left));
    final state = tester.state(find.byType(_ViewerProbe));
    for (final size in [
      const Size(1079, 900),
      const Size(1080, 900),
      const Size(390, 844),
      const Size(320, 640),
      const Size(1440, 1000)
    ]) {
      tester.view.physicalSize = size;
      await tester.pumpAndSettle();
      expect(identical(tester.state(find.byType(_ViewerProbe)), state), isTrue);
      expect(created, 1);
      expect(disposed, 0);
      expect(tester.getSize(viewer).height, greaterThanOrEqualTo(500));
      if (size.width < 1080) {
        expect(tester.getRect(panel).top,
            greaterThan(tester.getRect(viewer).bottom));
        expect(
            tester.getSize(viewer).width, lessThanOrEqualTo(size.width - 24));
      }
      expect(tester.takeException(), isNull);
    }
    await tester.pumpWidget(const SizedBox.shrink());
    expect(disposed, 1);
  });
}

class _ViewerProbe extends StatefulWidget {
  const _ViewerProbe({required this.onCreated, required this.onDisposed});
  final VoidCallback onCreated;
  final VoidCallback onDisposed;
  @override
  State<_ViewerProbe> createState() => _ViewerProbeState();
}

class _ViewerProbeState extends State<_ViewerProbe> {
  @override
  void initState() {
    super.initState();
    widget.onCreated();
  }

  @override
  void dispose() {
    widget.onDisposed();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => const SizedBox.expand();
}
