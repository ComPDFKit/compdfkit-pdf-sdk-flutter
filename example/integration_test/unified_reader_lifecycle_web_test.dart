// Copyright © 2014-2026 PDF Technologies, Inc. All Rights Reserved.
//
// THIS SOURCE CODE AND ANY ACCOMPANYING DOCUMENTATION ARE PROTECTED BY INTERNATIONAL COPYRIGHT LAW
// AND MAY NOT BE RESOLD OR REDISTRIBUTED. USAGE IS BOUND TO THE ComPDFKit LICENSE AGREEMENT.
// UNAUTHORIZED REPRODUCTION OR DISTRIBUTION IS SUBJECT TO CIVIL AND CRIMINAL PENALTIES.
// This notice may not be removed from this file.

import 'dart:js_interop';

import 'package:compdfkit_flutter/compdfkit_web.dart';
import 'package:compdfkit_flutter_example/examples/web/shared/web_example_environment.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';

@JS('m2ProbeResult')
external set _result(JSString value);

@JS('unifiedLifecyclePdf')
external set _pdf(JSUint8Array value);

/// Runs against the application-hosted WebViewer, without a fake SDK runtime.
/// Build as a Web target and inspect m2ProbeResult for PASS/FAIL completion.
void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  _result = 'Running'.toJS;

  testWidgets('unified bytes rebuild retains real annotation edits',
      (tester) async {
    try {
      await WebExampleEnvironment.initialize();
      final data = await rootBundle.load('assets/m2_line_annotation.pdf');
      final bytes =
          data.buffer.asUint8List(data.offsetInBytes, data.lengthInBytes);
      final source = CPDFReaderDocumentSource.bytes(bytes);
      final readers = <CPDFReaderController>[];
      final errors = <Object>[];

      Widget reader(CPDFReaderDocumentSource document) => MaterialApp(
            home: Scaffold(
              body: CPDFReaderWidget.unified(
                document: document,
                configuration: WebExampleEnvironment.configuration(),
                onCreated: readers.add,
                onError: errors.add,
              ),
            ),
          );

      Future<void> waitForReader(int count) async {
        final deadline = DateTime.now().add(const Duration(seconds: 45));
        while (readers.length < count &&
            errors.isEmpty &&
            DateTime.now().isBefore(deadline)) {
          await tester.pump(const Duration(milliseconds: 100));
        }
        expect(errors, isEmpty);
        expect(readers, hasLength(count));
      }

      await tester.pumpWidget(reader(source));
      await waitForReader(1);
      final first = readers.single;
      final session = first.document;
      final note = await session.annotations.createNote(CPDFNoteAnnotation(
        page: 0,
        content: 'unified lifecycle edit retained',
        rect: const CPDFRectF(left: 40, top: 40, right: 64, bottom: 64),
        color: Colors.yellow,
      ));
      await first.setScale(1.25);
      final scale = await first.getScale();
      expect(await session.hasChanges(), isTrue);

      for (var rebuild = 0; rebuild < 3; rebuild++) {
        await tester.pumpWidget(reader(source));
        await tester.pump(const Duration(milliseconds: 100));
        expect(readers, hasLength(1));
        expect(first.document, same(session));
        expect(session.isCurrent, isTrue);
        expect(await first.getScale(), scale);
        final notes = await session.annotations.getPage(0);
        expect(
            notes.where((item) =>
                item.annotation.uuid == note.annotation.uuid &&
                item.annotation.content == 'unified lifecycle edit retained'),
            hasLength(1));
      }
      // Prove that an issued handle still supports writes after rebuilds.
      await session.annotations
          .updateContent(note, 'unified lifecycle updated');
      _pdf = (await session.exportPdf()).toJS;

      // A different source replaces the document and invalidates old handles.
      await tester.pumpWidget(reader(CPDFReaderDocumentSource.bytes(bytes)));
      await waitForReader(2);
      expect(session.isCurrent, isFalse);
      await expectLater(
          session.hasChanges(),
          throwsA(isA<CPDFReaderException>()
              .having((error) => error.code, 'code', 'stale_document')));
      final fresh = await readers.last.document.annotations.getPage(0);
      expect(
          fresh.where((item) =>
              item.annotation.content.startsWith('unified lifecycle')),
          isEmpty);
      expect(errors, isEmpty);
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump();
      _result =
          'PASS: edit, scale and session retained; replacement invalidates old session'
              .toJS;
    } catch (error) {
      _result = 'FAIL: $error'.toJS;
      rethrow;
    }
  });
}
