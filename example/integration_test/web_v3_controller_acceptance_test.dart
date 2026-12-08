// Copyright © 2014-2026 PDF Technologies, Inc. All Rights Reserved.
//
// THIS SOURCE CODE AND ANY ACCOMPANYING DOCUMENTATION ARE PROTECTED BY INTERNATIONAL COPYRIGHT LAW
// AND MAY NOT BE RESOLD OR REDISTRIBUTED. USAGE IS BOUND TO THE ComPDFKit LICENSE AGREEMENT.
// UNAUTHORIZED REPRODUCTION OR DISTRIBUTION IS SUBJECT TO CIVIL AND CRIMINAL PENALTIES.
// This notice may not be removed from this file.

import 'package:compdfkit_flutter_example/examples/web/controller/web_viewer_session_controller.dart';
import 'package:compdfkit_flutter_example/examples/web/controller/web_viewer_api.dart';
import 'package:compdfkit_flutter_example/examples/web/document_business_example.dart';

import 'dart:async';
import 'dart:convert';
import 'dart:js_interop';
import 'dart:js_interop_unsafe';
import 'package:web/web.dart' as web;

import 'package:compdfkit_flutter/compdfkit_web.dart';
import 'package:compdfkit_flutter/annotation/cpdf_ink_annotation.dart';
import 'package:compdfkit_flutter/annotation/cpdf_polygon_annotation.dart';
import 'package:compdfkit_flutter_example/examples/web/shared/web_example_environment.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';

@JS('m2ProbeResult')
external set _probe(JSString value);

/// Real WebViewer 3.0.0 controller acceptance. The external runner waits for
/// the JSON result; every assertion below is against an SDK read-back.
void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  _probe = 'Running'.toJS;
  testWidgets('WebViewer 3 controller API acceptance', (tester) async {
    final failures = <String>[];
    final passed = <String>[];
    final manual = <String>[
      'printDocument: OS/browser print dialog requires manual verification',
    ];
    Future<void> check(String name, FutureOr<void> Function() action) async {
      try {
        web.window.setProperty('acceptancePhase'.toJS, name.toJS);
        await action();
        passed.add(name);
      } catch (error, stack) {
        failures.add(
            '$name: $error\n${error is CPDFReaderException && error.cause is CPDFWebViewerException ? (error.cause as CPDFWebViewerException).cause : error}\n$stack');
      }
    }

    try {
      await WebExampleEnvironment.initialize();
      final created = Completer<CPDFWebReaderController>();
      final errors = <Object>[];
      final source = CPDFWebDocumentSource.url(
          WebExampleEnvironment.formSampleDocumentUrl);
      await tester.pumpWidget(MaterialApp(
        home: Scaffold(
          body: CPDFReaderWidget(
            document: source,
            configuration: WebExampleEnvironment.configuration(),
            onCreated: created.complete,
            onError: errors.add,
          ),
        ),
      ));
      final deadline = DateTime.now().add(const Duration(seconds: 60));
      while (!created.isCompleted &&
          errors.isEmpty &&
          DateTime.now().isBefore(deadline)) {
        await tester.pump(const Duration(milliseconds: 100));
      }
      if (errors.isNotEmpty) throw StateError('viewer errors: $errors');
      final controller =
          await created.future.timeout(const Duration(seconds: 2));

      final frame =
          web.document.querySelector('iframe') as web.HTMLIFrameElement;
      final instance =
          (frame.contentWindow! as JSObject)['instance'] as JSObject;
      final ui = instance['UI'] as JSObject;
      List<Object?> readArray(JSObject array) {
        final length = array.getProperty<JSNumber>('length'.toJS).toDartInt;
        return [
          for (var i = 0; i < length; i++)
            array.getProperty<JSAny?>(i.toJS)?.dartify()
        ];
      }

      final count = await controller.getPageCount();
      expect(count, greaterThan(0));
      await check('page navigation', () async {
        await controller.setCurrentPageIndex(count - 1);
        expect(await controller.getCurrentPageIndex(), count - 1);
        await controller.previousPage();
        expect(await controller.getCurrentPageIndex(),
            count - 2 < 0 ? 0 : count - 2);
        await controller.nextPage();
        expect(await controller.getCurrentPageIndex(), count - 1);
      });
      await check('scale fit rotation readback', () async {
        await controller.setScale(1.25);
        expect(await controller.getScale(), closeTo(1.25, .03));
        await controller.setFitMode(CPDFWebFitMode.width);
        await controller.setViewRotation(90);
        expect(await controller.getViewRotation(), 90);
        await controller.setViewRotation(0);
      });
      await check('built-in search', () async {
        final results = await controller.search('a');
        expect(results, isNotEmpty);
        expect(results.first.content, isNotEmpty);
        expect(results.first.quads, isNotEmpty);
        await controller.selectSearchResult(results.first);
        await controller.nextSearchResult();
        await controller.previousSearchResult();
        expect(controller.searchResults, isNotEmpty);
        await controller.clearSearchResults();
        expect(controller.searchResults, isEmpty);
      });
      await check('typed search full and page', () async {
        final all = await controller.searchText('a');
        expect(all, isNotEmpty);
        expect(all.first.content, isNotEmpty);
        expect(all.first.quads, isNotEmpty);
        final page = await controller.searchText('a', pageIndex: 0);
        expect(page, isNotEmpty);
        expect(page.every((item) => item.pageIndex == 0), isTrue);
      });
      await check('Demo search and click every typed result', () async {
        final session = WebViewerSessionController(
          sampleDocumentUrl: WebExampleEnvironment.formSampleDocumentUrl,
          assetBaseUrl: 'compdfkit-webviewer/',
        );
        session.attachApi(CPDFWebViewerApi(controller));
        await tester.pump(const Duration(milliseconds: 300));
        for (final scope in WebProgrammaticSearchScope.values) {
          await session.runProgrammaticSearch('a', scope);
          expect(session.feedback.phase, WebOperationPhase.success,
              reason: session.feedback.message);
          expect(session.programmaticSearchResults, isNotEmpty);
          for (var i = 0; i < session.programmaticSearchResults.length; i++) {
            await session.selectProgrammaticResult(i);
            expect(session.feedback.phase, WebOperationPhase.success,
                reason: session.feedback.message);
            expect(await controller.getCurrentPageIndex(),
                session.programmaticSearchResults[i].pageIndex);
          }
          await session.clearProgrammaticSearch();
          expect(session.programmaticSearchResults, isEmpty);
        }
        await session.runProgrammaticSearch(
            'unfindable-qzx-987', WebProgrammaticSearchScope.document);
        expect(session.feedback.phase, WebOperationPhase.success);
        expect(session.programmaticSearchResults, isEmpty);
        session.dispose();
      });
      await check('document note CRUD and reopen', () async {
        var reader = CPDFReaderController(CPDFWebReaderBackend(controller));
        var note = await reader.document.annotations.createNote(
            CPDFNoteAnnotation(
                page: 0,
                rect: const CPDFRectF(
                    left: 80, top: 100, right: 104, bottom: 124),
                content: 'Review 中文',
                color: const Color(0xff123456),
                alpha: 192));
        expect(note.annotation.content, 'Review 中文');
        note =
            await reader.document.annotations.updateContent(note, 'Updated 中文');
        expect(note.annotation.content, 'Updated 中文');
        final id = note.annotation.uuid;
        final bytes = await controller.exportPdf();
        await controller.loadDocument(
            CPDFWebDocumentSource.bytes(bytes, fileName: 'note.pdf'));
        reader = CPDFReaderController(CPDFWebReaderBackend(controller));
        note = (await reader.document.annotations.getPage(0))
            .singleWhere((v) => v.annotation.uuid == id);
        expect(note.annotation.content, 'Updated 中文');
        await reader.document.annotations.delete(note);
        expect(
            (await reader.document.annotations.getPage(0))
                .any((v) => v.annotation.uuid == id),
            isFalse);
      });
      await check('form values and reopen', () async {
        await controller.loadDocument(CPDFWebDocumentSource.url(
            Uri.base.resolve('assets/assets/m2_form_sample.pdf').toString()));
        var reader = CPDFReaderController(CPDFWebReaderBackend(controller));
        final fields = await reader.document.forms.getPage(0);
        expect(fields, hasLength(4));
        final edits = <String, CPDFDocumentFormValue>{
          'textWidget': const CPDFDocumentFormValue.text('Updated 中文'),
          'checkButtonWidget': const CPDFDocumentFormValue.checked(true),
          'choiceWidget': const CPDFDocumentFormValue.selection(0),
          'listWidget': const CPDFDocumentFormValue.selection(0),
        };
        final expected = <String, Object?>{};
        for (final field in fields) {
          final updated = await reader.document.forms
              .updateValue(field, edits[field.rawType]!);
          expected[updated.widget.title] = updated.widget.toJson();
        }
        final bytes = await controller.exportPdf();
        await controller.loadDocument(
            CPDFWebDocumentSource.bytes(bytes, fileName: 'forms.pdf'));
        reader = CPDFReaderController(CPDFWebReaderBackend(controller));
        final reopenedFields = await reader.document.forms.getPage(0);
        expect(reopenedFields, hasLength(expected.length));
        for (final field in reopenedFields) {
          final before = expected[field.widget.title] as Map;
          final after = field.widget.toJson();
          for (final key in [
            'text',
            'isChecked',
            'selectItemAtIndex',
            'isValueKnown',
            'isSelectionKnown'
          ]) {
            expect(after[key], before[key], reason: '${field.rawType}: $key');
          }
        }
        await controller.loadDocument(source);
      });
      await controller.loadDocument(source);
      await check('form highlighting SDK readback', () async {
        final core = instance['Core'] as JSObject;
        final manager = (core['annotationManager'] as JSObject)
            .callMethod<JSObject>('getFieldManager'.toJS);
        await controller.setFormHighlight(true);
        expect(
            manager
                .callMethod<JSAny?>('isWidgetHighlightingEnabled'.toJS)
                .dartify(),
            isTrue);
        await controller.setFormHighlight(false);
        expect(
            manager
                .callMethod<JSAny?>('isWidgetHighlightingEnabled'.toJS)
                .dartify(),
            isFalse);
      });
      await check('custom stamps SDK readback', () async {
        const stamp =
            'data:image/png;base64,iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAQAAAC1HAwCAAAAC0lEQVR42mNk+A8AAQUBAScY42YAAAAASUVORK5CYII=';
        await controller.setCustomStamps([stamp]);
        final stamps = ui.callMethod<JSAny?>('getCustomStamps'.toJS);
        expect(readArray(stamps as JSObject), hasLength(1));
        await controller.setCustomStamps([]);
      });
      await check('markup style update', () async {
        final reader = CPDFReaderController(CPDFWebReaderBackend(controller));
        final markup = await reader.document.annotations.createHighlight(
            CPDFMarkupAnnotation(
                type: CPDFAnnotationType.highlight,
                page: 0,
                content: 'acceptance markup',
                markedText: '',
                rect: const CPDFRectF(
                    left: 80, top: 180, right: 220, bottom: 220),
                color: const Color(0xFFFFFF00),
                alpha: 128));
        final changedMarkup = await reader.document.annotations
            .updateMarkupStyle(
                markup,
                const CPDFDocumentMarkupStyle(
                    color: Color(0xFFFF0000), alpha: 192));
        expect((changedMarkup.annotation as CPDFMarkupAnnotation).color,
            const Color(0xFFFF0000));
        await reader.document.annotations.delete(changedMarkup);
      });
      for (final circle in [false, true]) {
        await check('${circle ? 'ellipse' : 'rectangle'} shape style update',
            () async {
          final reader = CPDFReaderController(CPDFWebReaderBackend(controller));
          final model = CPDFSquareAnnotation(
              page: 0,
              content: 'acceptance shape',
              rect:
                  const CPDFRectF(left: 240, top: 180, right: 320, bottom: 260),
              borderColor: const Color(0xFFFF0000),
              fillColor: const Color(0xFFFFFF00),
              borderWidth: 2,
              borderAlpha: 128,
              fillAlpha: 64);
          final shape = circle
              ? await reader.document.annotations.createCircle(
                  CPDFCircleAnnotation.fromJson(
                      model.toJson()..['type'] = 'circle'))
              : await reader.document.annotations.createSquare(model);
          final changedShape = await reader.document.annotations
              .updateShapeStyle(
                  shape,
                  const CPDFDocumentShapeStyle(
                      borderColor: Color(0xFF0000FF),
                      fillColor: Color(0xFF00FF00),
                      borderWidth: 5,
                      borderAlpha: 192,
                      fillAlpha: 128));
          final json = changedShape.annotation.toJson();
          expect(json['borderColor'].toString().toLowerCase(), '#ff0000ff');
          expect(json['fillColor'].toString().toLowerCase(), '#ff00ff00');
          for (final key in ['borderWidth', 'borderAlpha', 'fillAlpha']) {
            expect(json[key],
                {'borderWidth': 5, 'borderAlpha': 192, 'fillAlpha': 128}[key]);
          }
          expect(changedShape.annotation.uuid, shape.annotation.uuid);
          expect(changedShape.annotation.content, model.content);
          expect(changedShape.annotation.rect.toJson(), model.rect.toJson());
          final bytes = await controller.exportPdf();
          await controller.loadDocument(
              CPDFWebDocumentSource.bytes(bytes, fileName: 'shape-style.pdf'));
          final reopenedReader =
              CPDFReaderController(CPDFWebReaderBackend(controller));
          final reopened = (await reopenedReader.document.annotations
                  .getPage(0))
              .singleWhere((a) => a.annotation.uuid == shape.annotation.uuid);
          final persisted = reopened.annotation.toJson();
          for (final key in [
            'borderColor',
            'fillColor',
            'borderWidth',
            'borderAlpha',
            'fillAlpha',
            'rect',
            'content'
          ]) {
            expect(
                persisted[key],
                // PDF persistence quantizes opacity; allow half one 8-bit alpha step.
                key.endsWith('Alpha')
                    ? closeTo(json[key] as num, .5)
                    : json[key],
                reason: 'reopened $key');
          }
          await reopenedReader.document.annotations.delete(reopened);
        });
      }
      await check('polygon, ink and line style SDK readback', () async {
        final annotations =
            CPDFReaderController(CPDFWebReaderBackend(controller))
                .document
                .annotations;
        final polygon = await annotations.createPolygon(CPDFPolygonAnnotation(
            page: 0,
            content: 'polygon style regression',
            rect: const CPDFRectF(left: 50, top: 50, right: 150, bottom: 150),
            vertices: [
              [50, 50],
              [150, 50],
              [100, 150]
            ],
            borderColor: Colors.red,
            fillColor: Colors.green,
            borderWidth: 2,
            borderAlpha: 128,
            fillAlpha: 64));
        final changedPolygon = await annotations.updatePolygonStyle(
            polygon,
            const CPDFDocumentShapeStyle(
                borderColor: Colors.blue,
                fillColor: Colors.yellow,
                borderWidth: 5,
                borderAlpha: 192,
                fillAlpha: 128));
        expect((changedPolygon.annotation as CPDFPolygonAnnotation).fillAlpha,
            closeTo(128, .001));
        await annotations.delete(changedPolygon);
        final ink = await annotations.createInk(CPDFInkAnnotation(
            page: 0,
            content: 'ink style regression',
            color: Colors.red,
            borderWidth: 2,
            alpha: 128,
            rect: const CPDFRectF(left: 50, top: 50, right: 150, bottom: 150),
            inkPath: [
              [
                [50, 50],
                [150, 150]
              ]
            ]));
        final changedInk = await annotations.updateInkStyle(
            ink,
            const CPDFDocumentInkStyle(
                color: Colors.blue, width: 5, alpha: 192));
        expect((changedInk.annotation as CPDFInkAnnotation).color.toARGB32(),
            Colors.blue.toARGB32());
        await annotations.delete(changedInk);
        final line = await annotations.createLine(CPDFLineAnnotation(
            type: CPDFAnnotationType.line,
            uuid: '',
            page: 0,
            content: 'line style regression',
            rect: const CPDFRectF(left: 50, top: 50, right: 150, bottom: 150),
            borderColor: Colors.red,
            borderWidth: 2,
            borderAlpha: 128,
            fillColor: Colors.transparent,
            fillAlpha: 0,
            points: [
              [50, 50],
              [150, 150]
            ]));
        final changedLine = await annotations.updateLineStyle(
            line,
            const CPDFDocumentLineStyle(
                color: Colors.blue, width: 5, alpha: 192));
        expect(
            (changedLine.annotation as CPDFLineAnnotation)
                .borderColor
                .toARGB32(),
            Colors.blue.toARGB32());
        await annotations.delete(changedLine);
      });
      await check('annotation XFDF import capability and real dispatch',
          () async {
        final document =
            CPDFReaderController(CPDFWebReaderBackend(controller)).document;
        expect(document.supports(CPDFDocumentOperation.importAnnotationXfdf),
            isTrue);
        await document.xfdf.import('<xfdf xmlns="http://ns.adobe.com/xfdf/"/>');
        final text = await document.xfdf.export();
        expect(text, contains('xfdf'));
      });
      await check('UI options and tools', () async {
        await controller.setReadOnly(true);
        expect(await controller.isReadOnly(), isTrue);
        await controller.setReadOnly(false);
        expect(await controller.isReadOnly(), isFalse);
      });
      await check('font sizes SDK readback', () async {
        await controller.setFontSizes(const [8, 12, 18]);
        expect(
            readArray((ui['Fonts'] as JSObject)
                .callMethod<JSObject>('getFontSizes'.toJS)),
            [8, 12, 18]);
      });
      await check('custom fonts SDK readback', () async {
        await controller.setCustomFonts(const [
          CPDFWebFont(fontFamily: 'Arial', fontName: 'Arial'),
        ]);
        final fonts = (ui['Fonts'] as JSObject)
            .callMethod<JSArray<JSObject>>('getAnnotationFonts'.toJS)
            .toDart;
        expect(fonts, hasLength(1));
        expect(fonts.single['fontFamily']?.dartify(), 'Arial');
        expect(fonts.single['fontName']?.dartify(), 'Arial');
      });
      await check('sidebar tools and UI action click', () async {
        await controller.setViewerElementsVisible(
            [CPDFWebViewerElement.searchButton],
            visible: false);
        await controller.setViewerElementsVisible(
            [CPDFWebViewerElement.searchButton],
            visible: true);
        await controller.showSidebar(CPDFWebSidebar.thumbnails);
        expect(
            await controller.isSidebarOpen(CPDFWebSidebar.thumbnails), isTrue);
        await controller.hideSidebar(CPDFWebSidebar.thumbnails);
        final tools = await controller.getAvailableViewerTools();
        expect(tools, isNotEmpty);
        var clicked = false;
        await controller.setUiAction(
          location: CPDFWebActionLocation.header,
          id: 'acceptance',
          title: 'Acceptance',
          onPressed: () {
            clicked = true;
          },
        );
        await tester.pump(const Duration(milliseconds: 300));
        final button = frame.contentDocument!
                .querySelector('[data-element="flutter-acceptance"]')
            as web.HTMLElement?;
        expect(button, isNotNull);
        button!.click();
        await tester.pump(const Duration(milliseconds: 100));
        expect(clicked, isTrue);
        await controller.removeUiAction(
            CPDFWebActionLocation.header, 'acceptance');
      });
      await check('custom text panel DOM', () async {
        await controller.setTextPanel(
            id: 'acceptance',
            title: 'Acceptance panel',
            text: 'Literal <b>acceptance</b>');
        await controller.openElement('flutter-panel-acceptance');
        await tester.pump(const Duration(milliseconds: 500));
        expect(frame.contentDocument!.body!.textContent,
            contains('Literal <b>acceptance</b>'));
        await controller.closeElement('flutter-panel-acceptance');
        await controller.removeTextPanel('acceptance');
        await tester.pump(const Duration(milliseconds: 300));
        expect(frame.contentDocument!.body!.textContent,
            isNot(contains('Literal <b>acceptance</b>')));
      });
      await check('download PDF', () async {
        await controller.download();
        await tester.pump(const Duration(seconds: 2));
      });
      await check('export and reopen readback', () async {
        final bytes = await controller.exportPdf();
        expect(bytes.length, greaterThan(100));
        expect(String.fromCharCodes(bytes.take(5)), '%PDF-');
        for (var repeat = 0; repeat < 3; repeat++) {
          web.window.setProperty(
              'acceptancePhase'.toJS, 'reopen-$repeat-before-wait'.toJS);
          await tester.pump(const Duration(seconds: 2));
          await controller.loadDocument(CPDFWebDocumentSource.bytes(bytes,
              fileName: 'acceptance-export-$repeat.pdf'));
          expect(await controller.getPageCount(), count);
          web.window.setProperty(
              'acceptancePhase'.toJS, 'reopen-$repeat-after-load'.toJS);
          await tester.pump(const Duration(seconds: 2));
          expect(await controller.searchText('a'), isNotEmpty);
        }
      });
      await check('Document Annotations Demo Update shape style button',
          () async {
        await tester.binding.setSurfaceSize(const Size(1440, 1100));
        await tester.pumpWidget(const MaterialApp(
            home: WebDocumentBusinessExample(
                kind: WebDocumentBusinessKind.annotations)));
        Future<void> waitFor(bool Function() ready) async {
          final deadline = DateTime.now().add(const Duration(seconds: 45));
          while (!ready() && DateTime.now().isBefore(deadline)) {
            await tester.pump(const Duration(milliseconds: 100));
          }
          expect(ready(), isTrue, reason: 'Demo phase timed out');
        }

        await waitFor(
            () => find.textContaining('annotations:').evaluate().isNotEmpty);
        final task = find.byWidgetPredicate((w) =>
            w is DropdownButton &&
            w.items!.any(
                (i) => i.child is Text && (i.child as Text).data == 'Shapes'));
        await tester.ensureVisible(task);
        await tester.tap(task);
        await tester.pump(const Duration(milliseconds: 300));
        await tester.tap(find.text('Shapes').last);
        await tester.pump(const Duration(milliseconds: 300));
        await tester.ensureVisible(find.text('Create rectangle'));
        await tester.tap(find.text('Create rectangle'));
        await waitFor(() =>
            find.textContaining('Created rectangle:').evaluate().isNotEmpty);
        await tester.ensureVisible(find.text('Update shape style'));
        await tester.tap(find.text('Update shape style'));
        await waitFor(() => find
            .textContaining('Updated shape appearance:')
            .evaluate()
            .isNotEmpty);
        expect(find.text('Operation failed'), findsNothing);
        final demoFrame =
            web.document.querySelector('iframe') as web.HTMLIFrameElement;
        final demoInstance =
            (demoFrame.contentWindow! as JSObject)['instance'] as JSObject;
        final manager =
            (demoInstance['Core'] as JSObject)['annotationManager'] as JSObject;
        final annotationArray =
            manager.callMethod<JSObject>('getAnnotationsList'.toJS);
        final annotations = [
          for (var i = 0;
              i <
                  annotationArray
                      .getProperty<JSNumber>('length'.toJS)
                      .toDartInt;
              i++)
            annotationArray.getProperty<JSObject>(i.toJS)
        ];
        final square = annotations.singleWhere((a) =>
            a['elementName']?.dartify() == 'square' &&
            a
                .callMethod<JSString>('getContents'.toJS)
                .toDart
                .startsWith('M2 rectangle'));
        expect(
            (square['StrokeColor'] as JSObject)
                .callMethod<JSString>('toHexString'.toJS)
                .toDart,
            '#0000ff');
        expect(
            (square['FillColor'] as JSObject)
                .callMethod<JSString>('toHexString'.toJS)
                .toDart,
            '#ffff00');
        expect(square['StrokeThickness']?.dartify(), 5);
        expect((square['FillColor'] as JSObject)['A']?.dartify(),
            closeTo(128 / 255, .00001));
      });
      _probe = jsonEncode(<String, Object?>{
        'status': failures.isEmpty ? 'PASS' : 'FAIL',
        'pageCount': count,
        'passed': passed,
        'failures': failures,
        'manualBoundary': manual,
        'realRuntime': true,
      }).toJS;
    } catch (error, stack) {
      _probe = jsonEncode(<String, Object?>{
        'status': 'FAIL',
        'failures': ['$error\n$stack'],
        'realRuntime': true,
      }).toJS;
      rethrow;
    }
  });
}
