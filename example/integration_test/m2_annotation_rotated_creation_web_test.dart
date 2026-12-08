// Copyright © 2014-2026 PDF Technologies, Inc. All Rights Reserved.
//
// THIS SOURCE CODE AND ANY ACCOMPANYING DOCUMENTATION ARE PROTECTED BY INTERNATIONAL COPYRIGHT LAW
// AND MAY NOT BE RESOLD OR REDISTRIBUTED. USAGE IS BOUND TO THE ComPDFKit LICENSE AGREEMENT.
// UNAUTHORIZED REPRODUCTION OR DISTRIBUTION IS SUBJECT TO CIVIL AND CRIMINAL PENALTIES.
// This notice may not be removed from this file.

import 'dart:async';
import 'dart:convert';
import 'dart:js_interop';

import 'package:compdfkit_flutter/compdfkit_web.dart';
import 'package:compdfkit_flutter/annotation/cpdf_ink_annotation.dart';
import 'package:compdfkit_flutter/annotation/cpdf_polygon_annotation.dart';
import 'package:compdfkit_flutter/document/action/cpdf_goto_action.dart';
import 'package:compdfkit_flutter_example/examples/web/shared/web_example_environment.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:web/web.dart' as web;

@JS('m2RotationPdf')
external set _pdf(JSUint8Array value);

@JS('m2RotationReport')
external set _report(JSString value);

@JS('m2ProbeResult')
external set _result(JSString value);

@JS('m2ProbeResult')
external JSString get _currentResult;

/// Verifies shared creation coordinates on four cropped page rotations.
/// Build this target as a Web app with the bundled WebViewer assets available.
/// `m2ProbeResult` exposes completion to the external browser test runner.
/// Exact rect/quad comparisons remain strict; runtime errors also fail the gate.
void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  _result = 'Running'.toJS;
  testWidgets('M2 Web creates annotations on cropped rotated pages',
      (tester) async {
    try {
      await WebExampleEnvironment.initialize();
      final ready = Completer<CPDFWebReaderController>();
      await tester.pumpWidget(MaterialApp(
          home: Scaffold(
              body: CPDFReaderWidget(
        document: CPDFWebDocumentSource.url(Uri.base
            .resolve('assets/assets/m2_rotated_crop_lines.pdf')
            .toString()),
        configuration:
            WebExampleEnvironment.configuration(webFontUrl: 'compdfkit-fonts/'),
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

      final failures = <String>[];
      final expected = <String, Map<String, dynamic>>{};
      const rect = CPDFRectF(left: 80, top: 100, right: 200, bottom: 140);
      for (var page = 0; page < 4; page++) {
        final manager = reader.document.annotations;
        final jobs = <String, Future<CPDFDocumentAnnotation> Function()>{
          'freeText': () => manager.createFreeText(CPDFFreeTextAnnotation(
              uuid: '',
              title: '',
              page: page,
              content: 'Rotated text $page',
              rect: rect,
              textAttribute: CPDFTextAttribute(
                  color: const Color(0xFF336699),
                  familyName: 'DroidSansFallbackFull',
                  styleName: 'Regular',
                  fontSize: 18),
              alignment: CPDFAlignment.left,
              alpha: 255)),
          'ink': () => manager.createInk(CPDFInkAnnotation(
                  page: page,
                  rect: rect,
                  content: 'rotation ink $page',
                  color: const Color(0xFF336699),
                  alpha: 255,
                  borderWidth: 3,
                  inkPath: [
                    [
                      [80, 100],
                      [140, 120],
                      [200, 140]
                    ],
                    [
                      [90, 140],
                      [190, 100]
                    ]
                  ])),
          'polygon': () => manager.createPolygon(CPDFPolygonAnnotation(
              page: page,
              rect: rect,
              content: 'rotation polygon $page',
              vertices: [
                [80, 100],
                [200, 100],
                [140, 140]
              ],
              borderColor: const Color(0xFF336699),
              borderWidth: 3,
              borderAlpha: 255,
              fillColor: const Color(0xFFABCDEF),
              fillAlpha: 255)),
          for (final type in [
            CPDFAnnotationType.line,
            CPDFAnnotationType.arrow
          ])
            type.name: () {
              final line = CPDFLineAnnotation(
                  uuid: '',
                  type: type,
                  page: page,
                  rect: rect,
                  content: 'rotation ${type.name} $page',
                  points: [
                    [80, 140],
                    [200, 100]
                  ],
                  borderWidth: 3,
                  borderColor: const Color(0xFF336699),
                  borderAlpha: 255,
                  fillColor: const Color(0xFF000000),
                  fillAlpha: 0,
                  lineTailType: type == CPDFAnnotationType.arrow
                      ? CPDFLineType.closedArrow
                      : CPDFLineType.none);
              return type == CPDFAnnotationType.line
                  ? manager.createLine(line)
                  : manager.createArrow(line);
            },
          'note': () => manager.createNote(CPDFNoteAnnotation(
              page: page,
              content: 'rotation note $page',
              color: const Color(0xFFFFFF00),
              rect: const CPDFRectF(
                  left: 80, top: 100, right: 104, bottom: 124))),
          'square': () => manager.createSquare(CPDFSquareAnnotation(
              page: page,
              content: 'rotation square $page',
              borderColor: const Color(0xFF336699),
              fillColor: const Color(0xFFABCDEF),
              rect: rect)),
          'circle': () => manager.createCircle(CPDFCircleAnnotation(
              page: page,
              content: 'rotation circle $page',
              borderColor: const Color(0xFF336699),
              fillColor: const Color(0xFFABCDEF),
              rect: rect)),
          'uri': () => manager.createUriLink(CPDFLinkAnnotation(
              title: '',
              page: page,
              content: '',
              rect: rect,
              action:
                  CPDFUriAction(uri: 'https://example.com/rotation/$page'))),
          'pageLink': () => manager.createPageLink(CPDFLinkAnnotation(
              title: '',
              page: page,
              content: '',
              rect: rect,
              action: CPDFGoToAction(pageIndex: (page + 1) % 4))),
          for (final type in [
            CPDFAnnotationType.highlight,
            CPDFAnnotationType.underline,
            CPDFAnnotationType.strikeout,
            CPDFAnnotationType.squiggly
          ])
            type.name: () {
              final value = CPDFMarkupAnnotation(
                  type: type,
                  page: page,
                  markedText: '',
                  rect: rect,
                  color: const Color(0xFFFFFF00),
                  alpha: 255);
              return switch (type) {
                CPDFAnnotationType.highlight => manager.createHighlight(value),
                CPDFAnnotationType.underline => manager.createUnderline(value),
                CPDFAnnotationType.strikeout => manager.createStrikeout(value),
                _ => manager.createSquiggly(value),
              };
            },
        };
        for (final job in jobs.entries) {
          _result = 'Creating ${job.key} rotation ${page * 90}'.toJS;
          try {
            final created = await job.value();
            final json = created.annotation.toJson();
            final requested = job.key == 'note'
                ? const CPDFRectF(left: 80, top: 100, right: 104, bottom: 124)
                : rect;
            expect(created.annotation.page, page);
            expect(created.annotation.rect.toJson(), requested.toJson());
            if (created.annotation is CPDFMarkupAnnotation) {
              expect((created.annotation as CPDFMarkupAnnotation).quadPoints, [
                [80, 100],
                [200, 100],
                [80, 140],
                [200, 140]
              ]);
            }
            // The public contracts allow these SDK appearance bounds to be
            // recalculated on PDF save. Pin this width-3 fixture's exact saved
            // bounds independently of rotation; never ignore or widen rect checks.
            final savedRect = switch (job.key) {
              'ink' => const CPDFRectF(
                  left: 78.5, top: 98.5, right: 201.5, bottom: 141.5),
              'line' =>
                const CPDFRectF(left: 74, top: 94, right: 206, bottom: 146),
              'arrow' =>
                const CPDFRectF(left: 74, top: 86.9, right: 213.1, bottom: 146),
              _ => requested,
            };
            expected[created.annotation.uuid] = {
              'page': page,
              'type': json['type'],
              'rect': savedRect.toJson(),
              if (json.containsKey('quadPoints'))
                'quadPoints': json['quadPoints'],
              if (json.containsKey('action')) 'action': json['action'],
              for (final key in ['inkPath', 'vertices', 'points'])
                if (json.containsKey(key)) key: json[key],
            };
          } catch (error) {
            failures.add('${job.key} rotation ${page * 90}: $error');
          }
        }
      }
      _result = 'Exporting rotated creations'.toJS;
      final bytes = await reader.document.exportPdf();
      _pdf = bytes.toJS;
      await controller.loadDocument(CPDFWebDocumentSource.bytes(bytes,
          fileName: 'rotated-creations.pdf'));
      Future<void> verifyReopened() async {
        for (var page = 0; page < 4; page++) {
          final values = await reader.document.annotations.getPage(page);
          for (final entry
              in expected.entries.where((e) => e.value['page'] == page)) {
            try {
              final actual = values
                  .singleWhere((v) => v.annotation.uuid == entry.key)
                  .annotation
                  .toJson();
              for (final field in entry.value.entries) {
                expect(actual[field.key], field.value,
                    reason: 'Reopened page $page ${entry.key} ${field.key}');
              }
            } catch (error) {
              failures.add('Reopen page $page ${entry.key}: $error');
            }
          }
        }
      }

      await verifyReopened();
      _result = 'Exporting stabilized rotated creations'.toJS;
      final stabilized = await reader.document.exportPdf();
      await controller.loadDocument(CPDFWebDocumentSource.bytes(stabilized,
          fileName: 'rotated-creations-stable.pdf'));
      await verifyReopened();
      await Future<void>.delayed(const Duration(seconds: 1));
      failures.addAll(sdkRuntimeErrors);
      _report = jsonEncode({
        'created': expected.length,
        'expected': 56,
        'objects': expected,
        'failures': failures
      }).toJS;
      expect(failures, isEmpty);
      expect(expected.length, 56);
      await tester.pumpWidget(const SizedBox.shrink());
      _result = 'PASS rotated crop annotation creation and PDF reopen'.toJS;
    } catch (error) {
      _result = 'FAIL: $error'.toJS;
      rethrow;
    }
  });
}
