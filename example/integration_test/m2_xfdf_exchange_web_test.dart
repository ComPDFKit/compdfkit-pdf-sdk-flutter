// Copyright © 2014-2026 PDF Technologies, Inc. All Rights Reserved.
//
// THIS SOURCE CODE AND ANY ACCOMPANYING DOCUMENTATION ARE PROTECTED BY INTERNATIONAL COPYRIGHT LAW
// AND MAY NOT BE RESOLD OR REDISTRIBUTED. USAGE IS BOUND TO THE ComPDFKit LICENSE AGREEMENT.
// UNAUTHORIZED REPRODUCTION OR DISTRIBUTION IS SUBJECT TO CIVIL AND CRIMINAL PENALTIES.
// This notice may not be removed from this file.

import 'dart:async';
import 'dart:js_interop';

import 'package:compdfkit_flutter/compdfkit_web.dart';
import 'package:compdfkit_flutter/document/action/cpdf_goto_action.dart';
import 'package:compdfkit_flutter/annotation/cpdf_ink_annotation.dart';
import 'package:compdfkit_flutter/annotation/cpdf_polygon_annotation.dart';
import 'package:compdfkit_flutter_example/examples/web/shared/web_example_environment.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:web/web.dart' as web;

import 'support/m2_xfdf_contract.dart';

@JS('m2ProbeResult')
external set _result(JSString value);

@JS('m2ProbeResult')
external JSString get _currentResult;

/// Tests real SDK-produced XFDF dialects through the Flutter Web adapter.
/// Build this target as a Web app with the bundled WebViewer assets available.
/// `m2ProbeResult` exposes completion to the external browser test runner.
void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  _result = 'Running'.toJS;
  testWidgets('M2 Web imports three SDK XFDF dialects and persists fields',
      (tester) async {
    try {
      // Preload only for the explicit original-byte diagnostic, so asset I/O
      // does not insert a delay between the two document loads being compared.
      final replacementSource = Uri.base.queryParameters['m2ReplacementSource'];
      final originalLinkData = replacementSource == 'originalBytes'
          ? await rootBundle.load('assets/m2_page_links.pdf')
          : null;
      await WebExampleEnvironment.initialize();
      final ready = Completer<CPDFWebReaderController>();
      await tester.pumpWidget(MaterialApp(
          home: Scaffold(
              body: CPDFReaderWidget(
        document:
            CPDFWebDocumentSource.url(WebExampleEnvironment.sampleDocumentUrl),
        configuration: WebExampleEnvironment.configuration(),
        onCreated: ready.complete,
        onError: (error) {
          if (!ready.isCompleted) {
            ready.completeError(error);
          }
        },
      ))));
      final deadline = DateTime.now().add(const Duration(seconds: 45));
      while (!ready.isCompleted && DateTime.now().isBefore(deadline)) {
        await tester.pump(const Duration(milliseconds: 100));
      }
      final controller = await ready.future.timeout(const Duration(seconds: 1));
      final reader = CPDFReaderController(CPDFWebReaderBackend(controller));
      // SDK iframe exceptions must fail this gate even when API futures resolve.
      // Do not suppress browser defaults: external runners retain full stacks.
      final sdkRuntimeErrors = <String>[];
      final sdkFrame =
          web.document.querySelector('iframe') as web.HTMLIFrameElement;
      final sdkWindow = sdkFrame.contentWindow!;
      final onSdkError = ((web.ErrorEvent event) {
        sdkRuntimeErrors.add('${_currentResult.toDart}: ${event.message}');
      }).toJS;
      final onSdkRejection = ((web.Event _) {
        sdkRuntimeErrors
            .add('${_currentResult.toDart}: unhandled SDK rejection');
      }).toJS;
      sdkWindow.addEventListener('error', onSdkError);
      sdkWindow.addEventListener('unhandledrejection', onSdkRejection);
      // Test-only negative control: validate the runtime gate without altering
      // the SDK bundle, document, or production application behavior.
      if (Uri.base.queryParameters['m2RuntimeGateProbe'] == '1') {
        sdkWindow.dispatchEvent(web.ErrorEvent('error',
            web.ErrorEventInit(message: 'Injected runtime gate probe')));
      }

      addTearDown(() {
        sdkWindow.removeEventListener('error', onSdkError);
        sdkWindow.removeEventListener('unhandledrejection', onSdkRejection);
      });

      if (Uri.base.queryParameters['m2PlainContents'] == 'fixtures') {
        for (final origin in ['web', 'android', 'ios']) {
          _result = 'Verifying $origin XFDF dialect with plain contents'.toJS;
          await controller.loadDocument(CPDFWebDocumentSource.url(
              WebExampleEnvironment.sampleDocumentUrl));
          await reader.document.xfdf.import(await rootBundle
              .loadString('assets/m2_${origin}_annotations.xfdf'));
          await verifyM2XfdfExchange(reader.document);
        }
        await Future<void>.delayed(const Duration(seconds: 1));
        expect(sdkRuntimeErrors, isEmpty);
        await tester.pumpWidget(const SizedBox.shrink());
        _result =
            'PASS three SDK XFDF dialects with plain-content verification'.toJS;
        return;
      }

      if (Uri.base.queryParameters['m2PlainContents'] == '1') {
        String note(String? name, String body) =>
            '<text page="0" ${name == null ? '' : 'name="$name"'} '
            'rect="80,100,104,124"><contents>$body</contents></text>';
        Future<void> importRecords(String records) => reader.document.xfdf.import(
            '<xfdf xmlns="http://ns.adobe.com/xfdf/"><annots>$records</annots></xfdf>');
        _result = 'Importing same-name changed plain contents'.toJS;
        await importRecords(note('m2-plain', 'old'));
        await importRecords(note('m2-plain', 'new &amp; &lt;text&gt;'));
        _result = 'Importing explicit empty contents'.toJS;
        await importRecords(note('m2-empty', ''));
        _result = 'Importing CDATA contents'.toJS;
        await importRecords(
            note(null, '<![CDATA[first line\nsecond & <text>]]>'));
        Future<void> verifyContents() async {
          final values = await reader.document.annotations.getPage(0);
          // Separate imports update the same SDK identity. Only a single
          // batch with a name collision creates two distinct annotations.
          expect(
              values
                  .singleWhere((v) => v.annotation.uuid == 'm2-plain')
                  .annotation
                  .content,
              'new & <text>');
          expect(
              values
                  .singleWhere((v) => v.annotation.uuid == 'm2-empty')
                  .annotation
                  .content,
              '');
          expect(
              values.any(
                  (v) => v.annotation.content == 'first line\nsecond & <text>'),
              isTrue);
        }

        await verifyContents();
        _result = 'Exporting and reopening plain contents'.toJS;
        final bytes = await reader.document.exportPdf();
        await controller.loadDocument(
            CPDFWebDocumentSource.bytes(bytes, fileName: 'plain-contents.pdf'));
        await verifyContents();
        await Future<void>.delayed(const Duration(seconds: 1));
        expect(sdkRuntimeErrors, isEmpty);
        await tester.pumpWidget(const SizedBox.shrink());
        _result =
            'PASS XFDF plain contents, identity collision, empty, CDATA and PDF reopen'
                .toJS;
        return;
      }

      // Diagnostic modes stop after one replacement stage. The observation
      // interval follows the operation; it never delays or masks its trigger.
      Future<bool> finishReplacementProbe(String mode) async {
        if (Uri.base.queryParameters['m2ReplacementProbe'] != mode) {
          return false;
        }
        await Future<void>.delayed(const Duration(seconds: 1));
        expect(sdkRuntimeErrors, isEmpty,
            reason: 'Runtime errors in replacement probe $mode');
        await tester.pumpWidget(const SizedBox.shrink());
        _result = 'PASS replacement probe $mode'.toJS;
        return true;
      }

      if (Uri.base.queryParameters['m2PageLinkCreate'] == '1') {
        final pageCount = await controller.getPageCount();
        final before = (await reader.document.annotations.getPage(0))
            .map((value) => value.annotation.uuid)
            .toSet();
        final expected = <String, int>{};
        for (final target in [0, pageCount - 1]) {
          final created = await reader.document.annotations.createPageLink(
              CPDFLinkAnnotation(
                  title: '',
                  page: 0,
                  content: '',
                  rect: CPDFRectF(
                      left: 80,
                      top: 180 + target * 10.0,
                      right: 220,
                      bottom: 210 + target * 10.0),
                  action: CPDFGoToAction(pageIndex: target)));
          expected[created.annotation.uuid] = target;
        }
        Future<List<CPDFDocumentAnnotation>> verifyCreatedLinks() async {
          final values = (await reader.document.annotations.getPage(0))
              .where((value) => !before.contains(value.annotation.uuid))
              .toList();
          expect(values.length, 2);
          for (final value in values) {
            expect(value.annotation, isA<CPDFLinkAnnotation>());
            expect((value.annotation as CPDFLinkAnnotation).action!.toJson(), {
              'actionType': 'goTo',
              'pageIndex': expected[value.annotation.uuid]
            });
          }
          return values;
        }

        await verifyCreatedLinks();
        _result = 'Running created page-link export/reopen'.toJS;
        final bytes = await reader.document.exportPdf();
        await controller.loadDocument(CPDFWebDocumentSource.bytes(bytes,
            fileName: 'created-page-links.pdf'));
        final reopened = await verifyCreatedLinks();
        for (final value in reopened) {
          await reader.document.annotations.delete(value);
        }
        final deleted = await reader.document.exportPdf();
        await controller.loadDocument(CPDFWebDocumentSource.bytes(deleted,
            fileName: 'deleted-page-links.pdf'));
        expect(
            (await reader.document.annotations.getPage(0))
                .where((value) => expected.containsKey(value.annotation.uuid)),
            isEmpty);
        await Future<void>.delayed(const Duration(seconds: 1));
        expect(sdkRuntimeErrors, isEmpty);
        await tester.pumpWidget(const SizedBox.shrink());
        _result = 'PASS page link create, read, PDF reopen and delete'.toJS;
        return;
      }

      _result = 'Running page-link load'.toJS;
      await controller.loadDocument(CPDFWebDocumentSource.url(
          Uri.base.resolve('assets/assets/m2_page_links.pdf').toString()));
      if (await finishReplacementProbe('load')) {
        return;
      }
      _result = 'Running page-link query'.toJS;
      Future<void> verifyPageLinks() async {
        final links = await reader.document.annotations.getPage(0);
        for (final entry in {'goto-first': 0, 'goto-last': 2}.entries) {
          final annotation = links
              .singleWhere((value) => value.annotation.uuid == entry.key)
              .annotation;
          expect(annotation, isA<CPDFLinkAnnotation>());
          expect((annotation as CPDFLinkAnnotation).action!.toJson(),
              {'actionType': 'goTo', 'pageIndex': entry.value});
        }
      }

      await verifyPageLinks();
      if (await finishReplacementProbe('query')) {
        return;
      }
      if (replacementSource == 'originalUrl') {
        _result = 'Running page-link URL reopen'.toJS;
        await controller.loadDocument(CPDFWebDocumentSource.url(
            Uri.base.resolve('assets/assets/m2_page_links.pdf').toString()));
      } else if (originalLinkData != null) {
        _result = 'Running page-link original-byte reopen'.toJS;
        await controller.loadDocument(CPDFWebDocumentSource.bytes(
            originalLinkData.buffer.asUint8List(originalLinkData.offsetInBytes,
                originalLinkData.lengthInBytes)));
      } else {
        _result = 'Running page-link export'.toJS;
        final pageLinkBytes = await reader.document.exportPdf();
        _result = 'Running page-link reopen'.toJS;
        await controller
            .loadDocument(CPDFWebDocumentSource.bytes(pageLinkBytes));
      }
      await verifyPageLinks();
      if (await finishReplacementProbe('reopen')) {
        return;
      }
      _result = 'Running duplicate-name multiplicity'.toJS;
      await reader.document.xfdf
          .import('<xfdf xmlns="http://ns.adobe.com/xfdf/"><annots>'
              '<text page="0" name="m2-duplicate" rect="100,700,124,724">'
              '<contents>duplicate first</contents></text>'
              '<text page="0" name="m2-duplicate" rect="150,700,174,724">'
              '<contents>duplicate second</contents></text>'
              '</annots></xfdf>');
      final expectedDuplicates = {
        'duplicate first': '100,700,124,724',
        'duplicate second': '150,700,174,724',
      };
      Future<Map<String, String>> readDuplicateIds() async {
        final xml = web.DOMParser().parseFromString(
            (await reader.document.xfdf.export()).toJS, 'application/xml');
        final records = xml.getElementsByTagName('text');
        final ids = <String, String>{};
        for (var i = 0; i < records.length; i++) {
          final record = records.item(i)!;
          final content =
              record.getElementsByTagName('contents').item(0)?.textContent;
          if (!expectedDuplicates.containsKey(content)) {
            continue;
          }
          expect(record.getAttribute('page'), '0');
          expect(record.getAttribute('rect'), expectedDuplicates[content]);
          expect(ids, isNot(contains(content)));
          final id = record.getAttribute('name');
          expect(id, isNot(isNull));
          expect(id, isNotEmpty);
          ids[content!] = id!;
        }
        expect(ids.keys, unorderedEquals(expectedDuplicates.keys));
        expect(ids.values.toSet(), hasLength(2));
        expect(ids.values, contains('m2-duplicate'));
        return ids;
      }

      final duplicateIds = await readDuplicateIds();
      await controller.loadDocument(
          CPDFWebDocumentSource.bytes(await reader.document.exportPdf()));
      expect(await readDuplicateIds(), duplicateIds);
      _result = 'Running duplicate-name object isolation'.toJS;
      final duplicateSession = reader.document;
      Future<List<CPDFDocumentAnnotation>> readDuplicates(
              CPDFDocumentSession session) async =>
          (await session.annotations.getPage(0))
              .where(
                  (value) => duplicateIds.containsValue(value.annotation.uuid))
              .toList();
      final duplicateValues = await readDuplicates(duplicateSession);
      expect(duplicateValues.length, 2);
      for (final value in duplicateValues) {
        expect(value.annotation.uuid, duplicateIds[value.annotation.content]);
      }
      final selectedDuplicate = duplicateValues.singleWhere(
          (value) => value.annotation.uuid == duplicateIds['duplicate second']);
      final updatedDuplicate = await duplicateSession.annotations
          .updateContent(selectedDuplicate, 'only second updated');
      expect(
          (await readDuplicates(duplicateSession))
              .map((value) => value.annotation.content),
          unorderedEquals(['duplicate first', 'only second updated']));
      await duplicateSession.annotations.delete(updatedDuplicate);
      expect(
          (await readDuplicates(duplicateSession))
              .map((value) => value.annotation.content),
          ['duplicate first']);
      await expectLater(
          duplicateSession.annotations
              .updateContent(selectedDuplicate, 'must not target sibling'),
          throwsA(isA<CPDFReaderException>()
              .having((error) => error.code, 'code', 'annotation_not_found')));
      await controller.loadDocument(
          CPDFWebDocumentSource.bytes(await duplicateSession.exportPdf()));
      expect(
          (await readDuplicates(reader.document))
              .map((value) => value.annotation.content),
          ['duplicate first']);
      await expectLater(
          duplicateSession.annotations.getPage(0),
          throwsA(isA<CPDFReaderException>()
              .having((error) => error.code, 'code', 'stale_document')));
      if (Uri.base.queryParameters['m2DuplicateOnly'] == '1') {
        await Future<void>.delayed(const Duration(seconds: 1));
        expect(sdkRuntimeErrors, isEmpty);
        await tester.pumpWidget(const SizedBox.shrink());
        _result =
            'PASS same-name XFDF import, reopen and object isolation'.toJS;
        return;
      }
      for (final origin in ['web', 'android', 'ios']) {
        _result = 'Running $origin'.toJS;
        await controller.loadDocument(
            CPDFWebDocumentSource.url(WebExampleEnvironment.sampleDocumentUrl));
        final session = reader.document;
        final initialRevision = session.handleRevision;
        await session.xfdf.import(await rootBundle
            .loadString('assets/m2_${origin}_annotations.xfdf'));
        expect(session.handleRevision, initialRevision + 1);
        await verifyM2XfdfExchange(session);
        final note = (await session.annotations.getPage(0)).singleWhere(
            (value) => value.annotation.content == 'M2 XFDF audit');
        expect(note.annotation.uuid, '073f6b34-c0e1-4fed-a3e4-528e2f5b6d50');
        final revision = session.handleRevision;
        for (final invalid in [
          '<xfdf><fields><field name="Field"><value>ignored</value></field></fields></xfdf>',
          '<xfdf><widgets><textfield page="0" rect="1,2,3,4"/></widgets></xfdf>',
          '<xfdf xmlns="http://ns.adobe.com/xfdf/"><annots xmlns="urn:wrong"><text page="0"/></annots></xfdf>',
        ]) {
          await expectLater(
              session.xfdf.import(invalid),
              throwsA(isA<CPDFReaderException>()
                  .having((e) => e.code, 'code', 'invalid_argument')));
        }
        expect(session.handleRevision, revision);
        expect(await session.annotations.getReplies(note), hasLength(1));
        final bytes = await session.exportPdf();
        await controller.loadDocument(
            CPDFWebDocumentSource.bytes(bytes, fileName: 'cross-$origin.pdf'));
        await verifyM2XfdfExchange(reader.document);
        final restored = (await reader.document.annotations.getPage(0))
            .singleWhere(
                (value) => value.annotation.content == 'M2 XFDF audit');
        expect(restored.annotation.uuid, note.annotation.uuid);
      }
      for (final origin in ['android', 'ios']) {
        final variants = [
          for (final state in [
            'accepted',
            'rejected',
            'cancelled',
            'completed',
            'none'
          ])
            (
              file: 'm2_${origin}_review_$state',
              review: state,
              mark: null,
              content: 'M2 reviewed note',
              reply: 'Plain comment retained'
            ),
          for (final state in ['marked', 'unmarked'])
            (
              file: 'm2_${origin}_mark_$state',
              review: 'accepted',
              mark: state,
              content: 'M2 marked and reviewed note',
              reply: 'Plain mark comment'
            ),
        ];
        for (final variant in variants) {
          _result = 'Running state ${variant.file}'.toJS;
          await controller.loadDocument(CPDFWebDocumentSource.url(Uri.base
              .resolve('assets/assets/m2_outline_destinations.pdf')
              .toString()));
          await reader.document.xfdf.import(
              await rootBundle.loadString('assets/${variant.file}.xfdf'));
          Future<void> verifyState() async {
            final note = (await reader.document.annotations.getPage(0))
                .singleWhere((e) => e.annotation.content == variant.content);
            expect(note.markState, isNull);
            expect(note.reviewState, isNull);
            expect(
                (await reader.document.annotations.getReplies(note))
                    .map((e) => e.content),
                [variant.reply]);
            final xml = web.DOMParser().parseFromString(
                (await reader.document.xfdf.export()).toJS, 'application/xml');
            expect(xml.getElementsByTagName('parsererror').length, 0);
            final records = xml.getElementsByTagName('*');
            final states = <(String, String)>[];
            for (var index = 0; index < records.length; index++) {
              final record = records.item(index)!;
              final model = record.getAttribute('statemodel')?.toLowerCase();
              if (model == 'review' || model == 'marked') {
                states
                    .add((model!, record.getAttribute('state')!.toLowerCase()));
                expect(record.getAttribute('inreplyto'), note.annotation.uuid);
              }
            }
            expect(
                states,
                unorderedEquals([
                  ('review', variant.review),
                  if (variant.mark != null) ('marked', variant.mark!)
                ]));
          }

          await verifyState();
          final bytes = await reader.document.exportPdf();
          await controller.loadDocument(CPDFWebDocumentSource.bytes(bytes,
              fileName: '${variant.file}.pdf'));
          await verifyState();
          debugPrint(
              'M2_WEB_STATE ${variant.file} persisted with one plain comment');
        }
      }
      _result = 'Running plain line creation'.toJS;
      await controller.loadDocument(CPDFWebDocumentSource.url(
          Uri.base.resolve('assets/assets/m2_line_annotation.pdf').toString()));
      final createdLine = await reader.document.annotations.createLine(
          CPDFLineAnnotation(
              type: CPDFAnnotationType.line,
              page: 0,
              uuid: '',
              content: 'M2 created plain line',
              rect:
                  const CPDFRectF(left: 80, top: 180, right: 220, bottom: 240),
              points: [
                [80, 240],
                [220, 180]
              ],
              borderWidth: 2,
              borderColor: const Color(0xFF336699),
              borderAlpha: 128,
              fillColor: Colors.black,
              fillAlpha: 0));
      expect(createdLine.annotation, isA<CPDFLineAnnotation>());
      Future<void> verifyCreatedLine() async {
        final model = (await reader.document.annotations.getPage(0))
            .singleWhere((v) => v.annotation.content == 'M2 created plain line')
            .annotation as CPDFLineAnnotation;
        expect(model.points, [
          [80, 240],
          [220, 180]
        ]);
        expect(model.borderWidth, 2);
        expect(model.borderColor, const Color(0xFF336699));
        expect(model.borderAlpha, closeTo(128, 1));
        expect(model.lineHeadType, CPDFLineType.none);
        expect(model.lineTailType, CPDFLineType.none);
      }

      await verifyCreatedLine();
      final lineCopy = await reader.document.exportPdf();
      await controller.loadDocument(CPDFWebDocumentSource.bytes(lineCopy,
          fileName: 'created-line-roundtrip.pdf'));
      await verifyCreatedLine();
      _result = 'Running arrow creation'.toJS;
      await controller.loadDocument(CPDFWebDocumentSource.url(
          Uri.base.resolve('assets/assets/m2_line_annotation.pdf').toString()));
      final createdArrow = await reader.document.annotations.createArrow(
          CPDFLineAnnotation(
              type: CPDFAnnotationType.arrow,
              page: 0,
              uuid: '',
              content: 'M2 created arrow',
              rect:
                  const CPDFRectF(left: 80, top: 180, right: 220, bottom: 240),
              points: [
                [80, 240],
                [220, 180]
              ],
              borderWidth: 2,
              borderColor: const Color(0xFF336699),
              borderAlpha: 128,
              fillColor: Colors.black,
              lineTailType: CPDFLineType.closedArrow,
              fillAlpha: 0));
      expect(createdArrow.annotation, isA<CPDFLineAnnotation>());
      await reader.document.annotations.updateLineStyle(
          createdArrow,
          const CPDFDocumentLineStyle(
              color: Color(0xFF0000FF), width: 5, alpha: 192));
      Future<void> verifyCreatedArrow() async {
        final model = (await reader.document.annotations.getPage(0))
            .singleWhere((v) => v.annotation.content == 'M2 created arrow')
            .annotation as CPDFLineAnnotation;
        expect(model.points, [
          [80, 240],
          [220, 180]
        ]);
        expect(model.borderWidth, 5);
        expect(model.borderColor, const Color(0xFF0000FF));
        expect(model.borderAlpha, closeTo(192, 1));
        expect(model.lineHeadType, CPDFLineType.none);
        expect(model.lineTailType, CPDFLineType.closedArrow);
      }

      await verifyCreatedArrow();
      final arrowCopy = await reader.document.exportPdf();
      await controller.loadDocument(CPDFWebDocumentSource.bytes(arrowCopy,
          fileName: 'created-line-roundtrip.pdf'));
      await verifyCreatedArrow();
      _result = 'Running URI link creation'.toJS;
      final uriLink = await reader.document.annotations.createUriLink(
          CPDFLinkAnnotation(
              title: '',
              page: 0,
              content: '',
              rect:
                  const CPDFRectF(left: 80, top: 180, right: 220, bottom: 220),
              action:
                  CPDFUriAction(uri: 'https://example.com/m2-link?x=1&y=2')));
      Future<CPDFDocumentAnnotation> verifyLink() async {
        final value = (await reader.document.annotations.getPage(0))
            .singleWhere((v) => v.annotation is CPDFLinkAnnotation);
        final model = value.annotation as CPDFLinkAnnotation;
        expect((model.action as CPDFUriAction).uri,
            'https://example.com/m2-link?x=1&y=2');
        expect(model.rect.toJson(), uriLink.annotation.rect.toJson());
        return value;
      }

      await verifyLink();
      final linkCopy = await reader.document.exportPdf();
      await controller.loadDocument(
          CPDFWebDocumentSource.bytes(linkCopy, fileName: 'uri-link-copy.pdf'));
      await reader.document.annotations.delete(await verifyLink());
      final deletedLinkCopy = await reader.document.exportPdf();
      await controller.loadDocument(CPDFWebDocumentSource.bytes(deletedLinkCopy,
          fileName: 'deleted-link-copy.pdf'));
      expect(
          (await reader.document.annotations.getPage(0))
              .where((v) => v.annotation is CPDFLinkAnnotation),
          isEmpty);
      final beforeOmission = reader.document.handleRevision;
      final oldForOmission =
          (await reader.document.annotations.getPage(0)).firstOrNull;
      try {
        await reader.document.xfdf.import(
            '<xfdf xmlns="http://ns.adobe.com/xfdf/"><annots>'
            '<text page="0" name="m2-presence-partial" rect="80,700,104,724"><contents>M2 partial presence</contents></text>'
            '<m2-unsupported page="0" name="m2-presence-missing" rect="80,700,104,724"/>'
            '</annots></xfdf>');
        fail('Partially ignored import must report failure');
      } on CPDFReaderException catch (error) {
        expect(error.code, 'operation_failed');
        expect((error.cause as List).single, {
          'type': 'm2-unsupported',
          'pageIndex': 0,
          'name': 'm2-presence-missing'
        });
      }
      expect(reader.document.handleRevision, beforeOmission + 1);
      if (oldForOmission != null) {
        await expectLater(
            reader.document.annotations
                .updateContent(oldForOmission, 'obsolete'),
            throwsA(isA<CPDFReaderException>()
                .having((e) => e.code, 'code', 'invalid_argument')));
      }
      final partial = (await reader.document.annotations.getPage(0))
          .singleWhere((v) => v.annotation.content == 'M2 partial presence');
      final partialCopy = await reader.document.exportPdf();
      await controller.loadDocument(CPDFWebDocumentSource.bytes(partialCopy));
      final partialReopened = (await reader.document.annotations.getPage(0))
          .singleWhere((v) => v.annotation.content == 'M2 partial presence');
      expect(partialReopened.annotation.uuid, partial.annotation.uuid);
      await reader.document.annotations.delete(partialReopened);
      await reader.document.xfdf.import(
          '<xfdf><annots><text page="0" rect="80,700,104,724"><contents>M2 unnamed presence</contents></text></annots></xfdf>');
      final unnamed = (await reader.document.annotations.getPage(0))
          .singleWhere((v) => v.annotation.content == 'M2 unnamed presence');
      await reader.document.annotations.delete(unnamed);
      _result = 'Running rectangular highlight'.toJS;
      await reader.document.annotations.createPolygon(CPDFPolygonAnnotation(
          page: 0,
          content: 'M2 polygon read',
          rect: const CPDFRectF(left: 80, top: 180, right: 180, bottom: 260),
          vertices: [
            [80, 180],
            [180, 180],
            [130, 260]
          ],
          borderColor: const Color(0xFFFF0000),
          borderWidth: 3,
          borderAlpha: 127.5,
          fillColor: const Color(0xFFFFFF00),
          fillAlpha: 63.75));
      Future<CPDFDocumentAnnotation> verifyPolygon() async {
        final handle = (await reader.document.annotations.getPage(0))
            .singleWhere((v) => v.annotation.content == 'M2 polygon read');
        final polygon = handle.annotation as CPDFPolygonAnnotation;
        expect(polygon.vertices, [
          [80, 180],
          [180, 180],
          [130, 260]
        ]);
        expect(polygon.borderColor, const Color(0xFFFF0000));
        expect(polygon.borderWidth, 3);
        expect(polygon.borderAlpha, 127.5);
        expect(polygon.fillColor, const Color(0xFFFFFF00));
        expect(polygon.fillAlpha, 63.75);
        return handle;
      }

      final polygonHandle = await verifyPolygon();
      final changedPolygon = await reader.document.annotations
          .updatePolygonStyle(
              polygonHandle,
              const CPDFDocumentShapeStyle(
                  borderColor: Color(0xFF0000FF),
                  fillColor: Color(0xFF00FF00),
                  borderWidth: 5,
                  borderAlpha: 191.25,
                  fillAlpha: 127.5));
      final changed = changedPolygon.annotation as CPDFPolygonAnnotation;
      expect(changed.vertices,
          (polygonHandle.annotation as CPDFPolygonAnnotation).vertices);
      expect(changed.borderColor, const Color(0xFF0000FF));
      expect(changed.fillColor, const Color(0xFF00FF00));
      expect(changed.borderWidth, 5);
      expect(changed.borderAlpha, 191.25);
      expect(changed.fillAlpha, 127.5);
      final polygonCopy = await reader.document.exportPdf();
      await controller.loadDocument(CPDFWebDocumentSource.bytes(polygonCopy));
      final reopenedPolygon = (await reader.document.annotations.getPage(0))
          .singleWhere((v) => v.annotation.uuid == changed.uuid);
      final reopened = reopenedPolygon.annotation as CPDFPolygonAnnotation;
      expect(reopened.vertices, changed.vertices);
      expect(reopened.borderColor, changed.borderColor);
      expect(reopened.fillColor, changed.fillColor);
      expect(reopened.borderWidth, changed.borderWidth);
      expect(reopened.borderAlpha, changed.borderAlpha);
      expect(reopened.fillAlpha, changed.fillAlpha);
      await reader.document.annotations.updatePolygonStyle(
          reopenedPolygon,
          const CPDFDocumentShapeStyle(
              borderColor: Color(0xFF0000FF),
              fillColor: Color(0xFFFF0000),
              borderWidth: 5,
              borderAlpha: 191.25,
              fillAlpha: 0));
      await controller.loadDocument(
          CPDFWebDocumentSource.bytes(await reader.document.exportPdf()));
      final removedFill = (await reader.document.annotations.getPage(0))
          .singleWhere((v) => v.annotation.uuid == changed.uuid);
      expect((removedFill.annotation as CPDFPolygonAnnotation).fillAlpha, 0);
      expect((removedFill.annotation as CPDFPolygonAnnotation).vertices,
          changed.vertices);
      await reader.document.annotations.delete(removedFill);
      await reader.document.annotations.createPolygon(CPDFPolygonAnnotation(
          page: 0,
          content: 'M2 unfilled polygon',
          rect: const CPDFRectF(left: 80, top: 180, right: 180, bottom: 260),
          vertices: [
            [80, 180],
            [180, 180],
            [130, 260]
          ],
          borderColor: const Color(0xFFFF0000),
          borderWidth: 3,
          fillColor: const Color(0xFFFFFF00),
          fillAlpha: 0));
      await controller.loadDocument(
          CPDFWebDocumentSource.bytes(await reader.document.exportPdf()));
      final unfilled = (await reader.document.annotations.getPage(0))
          .singleWhere((v) => v.annotation.content == 'M2 unfilled polygon');
      expect((unfilled.annotation as CPDFPolygonAnnotation).fillAlpha, 0);
      await reader.document.annotations.delete(unfilled);
      _result = 'Running Ink style and PDF persistence'.toJS;
      final originalInk = await reader.document.annotations.createInk(
          CPDFInkAnnotation(
              page: 0,
              content: 'M2 ink read',
              color: const Color(0xFFFF0000),
              alpha: 128,
              borderWidth: 3,
              rect:
                  const CPDFRectF(left: 80, top: 180, right: 180, bottom: 260),
              inkPath: [
            [
              [80, 180],
              [120, 220],
              [160, 180]
            ],
            [
              [90, 240],
              [180, 260]
            ]
          ]));
      Future<void> verifyInk(double expectedAlpha) async {
        final model = (await reader.document.annotations.getPage(0))
            .singleWhere((v) => v.annotation.content == 'M2 ink read')
            .annotation as CPDFInkAnnotation;
        expect(model.inkPath, [
          [
            [80, 180],
            [120, 220],
            [160, 180]
          ],
          [
            [90, 240],
            [180, 260]
          ]
        ]);
        expect(model.alpha, closeTo(expectedAlpha, 0.01));
        expect(model.color, const Color(0xFF0000FF));
        expect(model.borderWidth, 5);
      }

      await reader.document.annotations.updateInkStyle(
          originalInk,
          const CPDFDocumentInkStyle(
              color: Color(0xFF0000FF), width: 5, alpha: 192));
      await verifyInk(192);
      final inkCopy = await reader.document.exportPdf();
      await controller.loadDocument(CPDFWebDocumentSource.bytes(inkCopy));
      // WebViewer 3.0.0 preserves the written alpha on PDF reopen. The older
      // 2.9.4 expectation (191.25) came from its two-decimal opacity rounding.
      await verifyInk(192);
      final inkHandle = (await reader.document.annotations.getPage(0))
          .singleWhere((v) => v.annotation.content == 'M2 ink read');
      await reader.document.annotations.delete(inkHandle);
      final highlight = await reader.document.annotations.createHighlight(
          CPDFMarkupAnnotation(
              type: CPDFAnnotationType.highlight,
              page: 0,
              content: 'M2 created highlight',
              markedText: '',
              quadPoints: [
                [80, 180],
                [220, 180],
                [80, 200],
                [220, 200],
                [80, 240],
                [180, 240],
                [80, 260],
                [180, 260]
              ],
              rect:
                  const CPDFRectF(left: 80, top: 180, right: 220, bottom: 260),
              color: const Color(0xFFFFFF00),
              alpha: 128));
      await reader.document.annotations.updateMarkupStyle(highlight,
          const CPDFDocumentMarkupStyle(color: Color(0xFFFF0000), alpha: 192));
      Future<CPDFDocumentAnnotation> verifyHighlight() async {
        final value = (await reader.document.annotations.getPage(0))
            .singleWhere((v) => v.annotation.content == 'M2 created highlight');
        final model = value.annotation as CPDFMarkupAnnotation;
        expect(model.quadPoints, [
          [80, 180],
          [220, 180],
          [80, 200],
          [220, 200],
          [80, 240],
          [180, 240],
          [80, 260],
          [180, 260]
        ]);
        expect(model.alpha, closeTo(192, 0.01));
        expect(model.color, const Color(0xFFFF0000));
        expect(model.rect.toJson(), highlight.annotation.rect.toJson());
        return value;
      }

      await verifyHighlight();
      final highlightCopy = await reader.document.exportPdf();
      await controller.loadDocument(CPDFWebDocumentSource.bytes(highlightCopy,
          fileName: 'highlight-copy.pdf'));
      await reader.document.annotations.delete(await verifyHighlight());
      final noHighlightCopy = await reader.document.exportPdf();
      await controller.loadDocument(CPDFWebDocumentSource.bytes(noHighlightCopy,
          fileName: 'no-highlight.pdf'));
      expect(
          (await reader.document.annotations.getPage(0))
              .where((v) => v.annotation.content == 'M2 created highlight'),
          isEmpty);
      _result = 'Running rectangular underline'.toJS;
      final underline = await reader.document.annotations.createUnderline(
          CPDFMarkupAnnotation(
              type: CPDFAnnotationType.underline,
              page: 0,
              content: 'M2 created underline',
              markedText: '',
              quadPoints: [
                [80, 180],
                [220, 180],
                [80, 200],
                [220, 200],
                [80, 240],
                [180, 240],
                [80, 260],
                [180, 260]
              ],
              rect:
                  const CPDFRectF(left: 80, top: 180, right: 220, bottom: 260),
              color: const Color(0xFFFFFF00),
              alpha: 128));
      await reader.document.annotations.updateMarkupStyle(underline,
          const CPDFDocumentMarkupStyle(color: Color(0xFFFF0000), alpha: 192));
      Future<CPDFDocumentAnnotation> verifyUnderline() async {
        final value = (await reader.document.annotations.getPage(0))
            .singleWhere((v) => v.annotation.content == 'M2 created underline');
        final model = value.annotation as CPDFMarkupAnnotation;
        expect(model.quadPoints, [
          [80, 180],
          [220, 180],
          [80, 200],
          [220, 200],
          [80, 240],
          [180, 240],
          [80, 260],
          [180, 260]
        ]);
        expect(model.alpha, closeTo(192, 0.01));
        expect(model.color, const Color(0xFFFF0000));
        expect(model.rect.toJson(), underline.annotation.rect.toJson());
        return value;
      }

      await verifyUnderline();
      final underlineCopy = await reader.document.exportPdf();
      await controller.loadDocument(CPDFWebDocumentSource.bytes(underlineCopy,
          fileName: 'underline-copy.pdf'));
      await reader.document.annotations.delete(await verifyUnderline());
      final noUnderlineCopy = await reader.document.exportPdf();
      await controller.loadDocument(CPDFWebDocumentSource.bytes(noUnderlineCopy,
          fileName: 'no-underline.pdf'));
      expect(
          (await reader.document.annotations.getPage(0))
              .where((v) => v.annotation.content == 'M2 created underline'),
          isEmpty);
      _result = 'Running rectangular strikeout'.toJS;
      final strikeout = await reader.document.annotations.createStrikeout(
          CPDFMarkupAnnotation(
              type: CPDFAnnotationType.strikeout,
              page: 0,
              content: 'M2 created strikeout',
              markedText: '',
              quadPoints: [
                [80, 180],
                [220, 180],
                [80, 200],
                [220, 200],
                [80, 240],
                [180, 240],
                [80, 260],
                [180, 260]
              ],
              rect:
                  const CPDFRectF(left: 80, top: 180, right: 220, bottom: 260),
              color: const Color(0xFFFFFF00),
              alpha: 128));
      await reader.document.annotations.updateMarkupStyle(strikeout,
          const CPDFDocumentMarkupStyle(color: Color(0xFFFF0000), alpha: 192));
      Future<CPDFDocumentAnnotation> verifyStrikeout() async {
        final value = (await reader.document.annotations.getPage(0))
            .singleWhere((v) => v.annotation.content == 'M2 created strikeout');
        final model = value.annotation as CPDFMarkupAnnotation;
        expect(model.quadPoints, [
          [80, 180],
          [220, 180],
          [80, 200],
          [220, 200],
          [80, 240],
          [180, 240],
          [80, 260],
          [180, 260]
        ]);
        expect(model.alpha, closeTo(192, 0.01));
        expect(model.color, const Color(0xFFFF0000));
        expect(model.rect.toJson(), strikeout.annotation.rect.toJson());
        return value;
      }

      await verifyStrikeout();
      final strikeoutCopy = await reader.document.exportPdf();
      await controller.loadDocument(CPDFWebDocumentSource.bytes(strikeoutCopy,
          fileName: 'strikeout-copy.pdf'));
      await reader.document.annotations.delete(await verifyStrikeout());
      final noStrikeoutCopy = await reader.document.exportPdf();
      await controller.loadDocument(CPDFWebDocumentSource.bytes(noStrikeoutCopy,
          fileName: 'no-strikeout.pdf'));
      expect(
          (await reader.document.annotations.getPage(0))
              .where((v) => v.annotation.content == 'M2 created strikeout'),
          isEmpty);
      _result = 'Running rectangular squiggly'.toJS;
      final squiggly = await reader.document.annotations.createSquiggly(
          CPDFMarkupAnnotation(
              type: CPDFAnnotationType.squiggly,
              page: 0,
              content: 'M2 created squiggly',
              markedText: '',
              quadPoints: [
                [80, 180],
                [220, 180],
                [80, 200],
                [220, 200],
                [80, 240],
                [180, 240],
                [80, 260],
                [180, 260]
              ],
              rect:
                  const CPDFRectF(left: 80, top: 180, right: 220, bottom: 260),
              color: const Color(0xFFFFFF00),
              alpha: 128));
      await reader.document.annotations.updateMarkupStyle(squiggly,
          const CPDFDocumentMarkupStyle(color: Color(0xFFFF0000), alpha: 192));
      Future<CPDFDocumentAnnotation> verifySquiggly() async {
        final value = (await reader.document.annotations.getPage(0))
            .singleWhere((v) => v.annotation.content == 'M2 created squiggly');
        final model = value.annotation as CPDFMarkupAnnotation;
        expect(model.type, CPDFAnnotationType.squiggly);
        expect(model.quadPoints, [
          [80, 180],
          [220, 180],
          [80, 200],
          [220, 200],
          [80, 240],
          [180, 240],
          [80, 260],
          [180, 260]
        ]);
        expect(model.alpha, closeTo(192, 0.01));
        expect(model.color, const Color(0xFFFF0000));
        expect(model.rect.toJson(), squiggly.annotation.rect.toJson());
        return value;
      }

      await verifySquiggly();
      final squigglyCopy = await reader.document.exportPdf();
      await controller.loadDocument(CPDFWebDocumentSource.bytes(squigglyCopy,
          fileName: 'squiggly-copy.pdf'));
      await reader.document.annotations.delete(await verifySquiggly());
      final noSquigglyCopy = await reader.document.exportPdf();
      await controller.loadDocument(CPDFWebDocumentSource.bytes(noSquigglyCopy,
          fileName: 'no-squiggly.pdf'));
      expect(
          (await reader.document.annotations.getPage(0))
              .where((v) => v.annotation.content == 'M2 created squiggly'),
          isEmpty);
      _result = 'Running outline destinations'.toJS;
      await controller.loadDocument(CPDFWebDocumentSource.url(Uri.base
          .resolve('assets/assets/m2_outline_destinations.pdf')
          .toString()));
      Future<void> verifyOutlines() async {
        final entries = await reader.document.getOutlines();
        expect(entries.map((entry) => entry.title),
            ['Chapter One', 'Chapter Two']);
        expect(entries.map((entry) => entry.level), [0, 0]);
        final first = entries.first;
        expect(first.destination!.pageIndex, 0);
        expect(first.destination!.positionX, 48);
        expect(first.destination!.positionY, 720);
        final child = first.childList.single;
        expect(child.title, 'Section One');
        expect(child.level, 1);
        expect(child.destination!.pageIndex, 1);
        expect(child.destination!.positionX, 72);
        expect(child.destination!.positionY, 640);
        expect(entries.last.destination!.pageIndex, 2);
        // WebViewer 3.0.0 reports the target position through
        // Bookmark.getDestinationPosition() but omits the XYZ zoom and the
        // destination mode. Zero is the legacy unspecified zoom, not the
        // fixture's actual 1.5/2.
        expect(first.destination!.zoom, 0);
      }

      await verifyOutlines();
      final outlineBytes = await reader.document.exportPdf();
      await controller.loadDocument(CPDFWebDocumentSource.bytes(outlineBytes,
          fileName: 'outline-roundtrip.pdf'));
      await verifyOutlines();
      _result = 'Running deep outline hierarchy'.toJS;
      await controller.loadDocument(CPDFWebDocumentSource.url(
          Uri.base.resolve('assets/assets/m2_outline_deep.pdf').toString()));
      await verifyM2DeepOutlines(reader.document);
      final deepBytes = await reader.document.exportPdf();
      await controller.loadDocument(CPDFWebDocumentSource.bytes(deepBytes,
          fileName: 'deep-outline-roundtrip.pdf'));
      await verifyM2DeepOutlines(reader.document);
      debugPrint('M2_DEEP_OUTLINES web 26 nodes preserved');
      _result = 'Running outline actions'.toJS;
      await controller.loadDocument(CPDFWebDocumentSource.url(
          Uri.base.resolve('assets/assets/m2_outline_actions.pdf').toString()));
      Future<void> verifyActions() async {
        final entries = await reader.document.getOutlines();
        expect(entries.map((entry) => entry.title),
            ['External Website', 'GoTo Third Page']);
        expect(entries.first.destination, isNull);
        expect(entries.first.action!.toJson()['uri'],
            'https://example.com/m2?source=outline');
        expect(entries.last.destination!.pageIndex, 2);
        expect(entries.last.destination!.positionX, 36);
        expect(entries.last.destination!.positionY, 600);
      }

      await verifyActions();
      final actionsBytes = await reader.document.exportPdf();
      await controller.loadDocument(CPDFWebDocumentSource.bytes(actionsBytes,
          fileName: 'outline-actions-roundtrip.pdf'));
      await verifyActions();
      _result = 'Running basic line snapshot and PDF persistence'.toJS;
      await controller.loadDocument(CPDFWebDocumentSource.url(
          Uri.base.resolve('assets/assets/m2_line_annotation.pdf').toString()));
      Future<void> verifyBasicLine() async {
        final value = (await reader.document.annotations.getPage(0)).single;
        expect(value.rawType, 'line');
        expect(value.annotation, isA<CPDFLineAnnotation>());
        final line = value.annotation as CPDFLineAnnotation;
        expect(line.uuid, 'm2-line-1');
        expect(line.toJson()['type'], 'line');
        expect(line.content, 'M2 unknown line snapshot');
        expect(line.title, 'M2 author');
        expect(line.points, [
          [48, 242],
          [180, 122]
        ]);
        expect(line.lineHeadType, CPDFLineType.none);
        expect(line.lineTailType, CPDFLineType.none);
        expect(line.borderWidth, 1);
        expect(line.borderColor, const Color(0xFF000000));
        expect(line.borderAlpha, 255);
        expect(line.fillAlpha, 0);
      }

      await verifyBasicLine();
      final lineBytes = await reader.document.exportPdf();
      await controller.loadDocument(CPDFWebDocumentSource.bytes(lineBytes,
          fileName: 'line-roundtrip.pdf'));
      await verifyBasicLine();
      _result = 'Running line style reading'.toJS;
      await controller.loadDocument(CPDFWebDocumentSource.url(
          Uri.base.resolve('assets/assets/m2_line_styles.pdf').toString()));
      Future<void> verifyLine() async {
        final value = (await reader.document.annotations.getPage(0))
            .singleWhere((value) => value.rawType == 'line');
        expect(value.rawType, 'line');
        expect(value.annotation, isA<CPDFLineAnnotation>(),
            reason: value.annotation.toJson().toString());
        final line = value.annotation as CPDFLineAnnotation;
        expect(line.points, [
          [48.0, 242.0],
          [180.0, 122.0]
        ]);
        expect(line.lineHeadType.name, 'none');
        expect(line.lineTailType.name, 'closedArrow');
        expect(line.borderColor.toARGB32(), 0xFF336699);
        // Fixture /IC [0.7 0.1 0.3]: WebViewer 3.0.0 exposes #B21A4D.
        expect(line.fillColor.toARGB32(), 0xFFB21A4D);
        expect(line.fillAlpha, 255);
      }

      expect(await reader.document.hasChanges(), false);
      for (var query = 0; query < 6; query++) {
        await verifyLine();
        expect(await reader.document.hasChanges(), false,
            reason: 'Line XFDF reads must not dirty a clean document.');
      }
      await reader.document.annotations.createNote(CPDFNoteAnnotation(
          page: 0,
          uuid: '',
          content: 'M2 line read dirty state',
          color: const Color(0xFFFF0000),
          rect: const CPDFRectF(left: 20, top: 20, right: 44, bottom: 44)));
      expect(await reader.document.hasChanges(), true);
      for (var query = 0; query < 6; query++) {
        await verifyLine();
        expect(await reader.document.hasChanges(), true,
            reason: 'Line XFDF reads must not clear pending edits.');
      }
      final styledBytes = await reader.document.exportPdf();
      expect(await reader.document.hasChanges(), true,
          reason: 'Exporting a copy must retain pending edits in the source.');
      await controller.loadDocument(CPDFWebDocumentSource.bytes(styledBytes,
          fileName: 'line-style-roundtrip.pdf'));
      expect(await reader.document.hasChanges(), false);
      await verifyLine();
      final persisted = await reader.document.annotations.getPage(0);
      expect(
          persisted.where((value) =>
              value.annotation.content == 'M2 line read dirty state'),
          hasLength(1));
      expect(await reader.document.hasChanges(), false,
          reason: 'Reads of the reopened copy must remain clean.');
      _result = 'Running cropped rotated lines'.toJS;
      await controller.loadDocument(CPDFWebDocumentSource.url(Uri.base
          .resolve('assets/assets/m2_rotated_crop_lines.pdf')
          .toString()));
      Future<void> verifyCropLines(
          {double alpha = 255,
          bool updated = false,
          List<Map<String, dynamic>>? expectedBounds}) async {
        final points = <List<List<double>>>[
          [
            [28, 200],
            [160, 80]
          ],
          [
            [500, 28],
            [620, 160]
          ],
          [
            [452, 500],
            [320, 620]
          ],
          [
            [200, 452],
            [80, 320]
          ]
        ];
        for (var page = 0; page < 4; page++) {
          final line = (await reader.document.annotations.getPage(page))
              .single
              .annotation as CPDFLineAnnotation;
          expect(line.points, points[page]);
          expect(line.borderAlpha, closeTo(alpha, 0.01));
          expect(line.fillAlpha, closeTo(alpha, 0.01));
          if (updated) {
            expect(line.content, 'M2 Web opacity $page');
          }
          final xs = points[page].map((p) => p[0]).toList()..sort();
          final ys = points[page].map((p) => p[1]).toList()..sort();
          expect(line.borderColor.toARGB32(), 0xFF336699);
          expect(line.fillColor.toARGB32(), 0xFFB21A4D);
          if (expectedBounds != null) {
            expect(line.rect.toJson(), expectedBounds[page]);
          } else if (updated) {
            for (final point in points[page]) {
              expect(
                  point[0], inInclusiveRange(line.rect.left, line.rect.right));
              expect(
                  point[1], inInclusiveRange(line.rect.top, line.rect.bottom));
            }
          } else {
            expect(line.rect.toJson(), {
              'left': xs.first,
              'top': ys.first,
              'right': xs.last,
              'bottom': ys.last
            });
          }
        }
      }

      await verifyCropLines();
      final cropBytes = await reader.document.exportPdf();
      await controller.loadDocument(
          CPDFWebDocumentSource.bytes(cropBytes, fileName: 'crop-lines.pdf'));
      await verifyCropLines();
      _result = 'Running explicit line opacity'.toJS;
      await controller.loadDocument(CPDFWebDocumentSource.url(Uri.base
          .resolve('assets/assets/m2_line_content_only.pdf')
          .toString()));
      await verifyCropLines(alpha: 102);
      for (var page = 0; page < 4; page++) {
        final line = (await reader.document.annotations.getPage(page)).single;
        await reader.document.annotations
            .updateContent(line, 'M2 Web opacity $page');
      }
      await verifyCropLines(alpha: 102, updated: true);
      _result = 'Running explicit opacity export/reopen'.toJS;
      final opacityBytes = await reader.document.exportPdf();
      await controller.loadDocument(CPDFWebDocumentSource.bytes(opacityBytes,
          fileName: 'line-opacity.pdf'));
      // The runtime keeps the previous in-memory rect until the PDF is
      // reopened. The saved appearance has a normalized envelope;
      // endpoints/styles stay fixed.
      await verifyCropLines(alpha: 102, updated: true);
      final savedBounds = <Map<String, dynamic>>[];
      for (var page = 0; page < 4; page++) {
        savedBounds.add((await reader.document.annotations.getPage(page))
            .single
            .annotation
            .rect
            .toJson());
      }
      final secondOpacityBytes = await reader.document.exportPdf();
      await controller.loadDocument(CPDFWebDocumentSource.bytes(
          secondOpacityBytes,
          fileName: 'line-opacity-second.pdf'));
      await verifyCropLines(
          alpha: 102, updated: true, expectedBounds: savedBounds);
      for (final permissionCase in ['modify_only', 'fill_only']) {
        await controller.loadDocument(CPDFWebDocumentSource.url(Uri.base
            .resolve('assets/assets/m2_annotation_$permissionCase.pdf')
            .toString()));
        Future<void> verifyPermissionCase() async {
          final handle = (await reader.document.annotations.getPage(0)).single;
          if (permissionCase == 'fill_only') {
            final before = handle.annotation.content;
            await expectLater(
                reader.document.annotations
                    .updateContent(handle, 'Forbidden modification'),
                throwsA(isA<CPDFReaderException>()
                    .having((e) => e.code, 'code', 'permission_denied')));
            expect(
                (await reader.document.annotations.getPage(0))
                    .single
                    .annotation
                    .content,
                before);
            expect(await reader.document.hasChanges(), false);
          } else {
            final updated = await reader.document.annotations
                .updateContent(handle, 'Allowed document modification');
            expect(updated.annotation.content, 'Allowed document modification');
          }
        }

        await verifyPermissionCase();
        final copy = await reader.document.exportPdf();
        await controller.loadDocument(CPDFWebDocumentSource.bytes(copy,
            fileName: '$permissionCase-copy.pdf'));
        if (permissionCase == 'modify_only') {
          expect(
              (await reader.document.annotations.getPage(0))
                  .single
                  .annotation
                  .content,
              'Allowed document modification');
        }
        await verifyPermissionCase();
      }
      _result = 'Running restricted annotation document'.toJS;
      await controller.loadDocument(CPDFWebDocumentSource.url(Uri.base
          .resolve('assets/assets/m2_restricted_annotations.pdf')
          .toString()));
      Future<void> verifyRestricted() async {
        await verifyLine();
        await expectLater(
            reader.document.annotations.createNote(CPDFNoteAnnotation(
                page: 0,
                content: 'Forbidden write',
                color: const Color(0xFFFF0000),
                rect:
                    const CPDFRectF(left: 20, top: 20, right: 44, bottom: 44))),
            throwsA(isA<CPDFReaderException>()
                .having((e) => e.code, 'code', 'permission_denied')));
        expect(await reader.document.annotations.getPage(0), hasLength(1));
        expect(await reader.document.hasChanges(), false);
      }

      await verifyRestricted();
      final restrictedBytes = await reader.document.exportPdf();
      await controller.loadDocument(CPDFWebDocumentSource.bytes(restrictedBytes,
          fileName: 'restricted-roundtrip.pdf'));
      await verifyRestricted();
      expect(reader.document.supports(CPDFDocumentOperation.importFormXfdf),
          false);
      final retainedLine =
          (await reader.document.annotations.getPage(0)).single;
      await expectLater(
          reader.document.xfdf.import('<xfdf><fields/></xfdf>', forms: true),
          throwsA(isA<CPDFReaderException>()
              .having((e) => e.code, 'code', 'capability_unavailable')));
      // A rejected unsupported request must not invalidate handles or queue reads.
      expect(
          await reader.document.annotations.getReplies(retainedLine), isEmpty);
      expect(await reader.document.annotations.getPage(0), hasLength(1));
      _result = 'Running distinct choice labels'.toJS;
      await controller.loadDocument(CPDFWebDocumentSource.url(
          Uri.base.resolve('assets/assets/m2_choice_values.pdf').toString()));
      final distinct = await reader.document.forms.getPage(0);
      expect(distinct, hasLength(2));
      for (final field in distinct) {
        expect(field.widget.toJson()['options'], [
          {'text': 'Shown A', 'value': 'export_a'},
          {'text': 'Shown B', 'value': 'export_b'},
        ]);
        expect(field.selectedIndex, 0,
            reason: 'Distinct ${field.widget.title} ${field.widget.toJson()}');
        expect(field.isValueKnown, true);
      }
      _result = 'Running form indexes'.toJS;
      await controller.loadDocument(CPDFWebDocumentSource.url(
          WebExampleEnvironment.formSampleDocumentUrl));
      final fields = await reader.document.forms.getPage(0);
      expect(fields, hasLength(4));
      final choices = fields.where((field) =>
          field.rawType == 'choiceWidget' || field.rawType == 'listWidget');
      expect(choices, hasLength(2));
      for (final choice in choices) {
        expect(choice.selectedIndex, 0,
            reason:
                'Original ${choice.widget.title} ${choice.widget.toJson()}');
        expect(choice.isValueKnown, true);
      }
      await tester.pump();
      expect(sdkRuntimeErrors, isEmpty,
          reason:
              'SDK runtime exceptions invalidate otherwise passing data assertions.');
      await tester.pumpWidget(const SizedBox.shrink());
      _result = 'PASS Web/Android/iOS XFDF import and PDF persistence'.toJS;
    } catch (error, stack) {
      final stage = _currentResult.toDart;
      _result = 'FAIL $stage: $error\n$stack'.toJS;
      rethrow;
    }
  }, timeout: const Timeout(Duration(minutes: 3)));
}
