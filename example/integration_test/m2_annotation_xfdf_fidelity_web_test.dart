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
import 'package:compdfkit_flutter_example/examples/web/shared/web_example_environment.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';

@JS('m2ProbeResult')
external set _result(JSString value);
@JS('m2ProbeResult')
external JSString get _stage;
@JS('m2FidelityReport')
external set _report(JSString value);

/// Exercises all currently creatable Web annotation families through public APIs.
/// Snapshots are first stabilized by a PDF reopen, then compared after XFDF
/// import into the original blank document and a second PDF reopen. Every model
/// JSON field is checked; bounded RGB/opacity precision differences are recorded.
/// The runtime still fails the strict Ink rect assertion after XFDF import on
/// the WebViewer 3.0.0 baseline. Keep that failure visible.
/// M2_FREETEXT_FONT=Helvetica reproduces the separate
/// mixed-script creation timeout; the default uses the bundled CJK font.
void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  _result = 'Running annotation XFDF fidelity'.toJS;
  testWidgets('Web annotation families retain public fields through XFDF',
      (tester) async {
    final differences = <Map<String, Object?>>[];
    final precision = <Map<String, Object?>>[];
    Map<String, Object?>? completedReport;
    try {
      await WebExampleEnvironment.initialize();
      final ready = Completer<CPDFWebReaderController>();
      final source = CPDFWebDocumentSource.url(Uri.base
          .resolve('assets/assets/m2_outline_destinations.pdf')
          .toString());
      await tester.pumpWidget(MaterialApp(
          home: Scaffold(
              body: CPDFReaderWidget(
        document: source,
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
      final ids = <String>[];
      final expectedTypes = <String, CPDFAnnotationType>{};
      void track(CPDFDocumentAnnotation value) {
        ids.add(value.annotation.uuid);
        expectedTypes[value.annotation.uuid] = value.annotation.type;
      }

      const rect = CPDFRectF(left: 80, top: 180, right: 220, bottom: 260);
      const stroke = Color(0xFF336699);
      const fill = Color(0xFFABCDEF);
      // Keep the original failing Helvetica sample reproducible via dart-define.
      // The default bundled font covers the unchanged mixed-language contents.
      const freeTextFont = String.fromEnvironment('M2_FREETEXT_FONT',
          defaultValue: 'DroidSansFallbackFull');
      for (var page = 0; page < await reader.getPageCount(); page++) {
        expect(await reader.document.annotations.getPage(page), isEmpty);
      }
      _result = 'Creating note'.toJS;
      final note = await reader.document.annotations.createNote(
          CPDFNoteAnnotation(
              page: 0,
              rect:
                  const CPDFRectF(left: 80, top: 100, right: 104, bottom: 124),
              content: 'XFDF note <>& " 中文',
              color: const Color(0xFF123456),
              alpha: 192));
      track(note);
      await reader.document.annotations
          .addReply(note, 'Reply 日本語 & <tag>', author: 'Reviewer');
      _result = 'Creating createFreeText'.toJS;
      track(await reader.document.annotations.createFreeText(
          CPDFFreeTextAnnotation(
              title: '',
              page: 0,
              uuid: '',
              content: 'M2 free text\n第二行 & <tag>',
              rect: rect,
              textAttribute: CPDFTextAttribute(
                  color: stroke,
                  familyName: freeTextFont,
                  styleName: 'Regular',
                  fontSize: 18),
              alignment: CPDFAlignment.center,
              alpha: 192)));
      _result = 'Creating createSquare'.toJS;
      track(await reader.document.annotations.createSquare(CPDFSquareAnnotation(
          page: 1,
          rect: rect,
          content: 'XFDF square',
          borderColor: stroke,
          borderWidth: 3,
          borderAlpha: 128,
          fillColor: fill,
          fillAlpha: 192)));
      _result = 'Creating createCircle'.toJS;
      track(await reader.document.annotations.createCircle(CPDFCircleAnnotation(
          page: 0,
          rect: rect,
          content: 'XFDF circle',
          borderColor: stroke,
          borderWidth: 3,
          borderAlpha: 128,
          fillColor: fill,
          fillAlpha: 192)));
      CPDFLineAnnotation line(CPDFAnnotationType type) => CPDFLineAnnotation(
          type: type,
          page: 1,
          uuid: '',
          rect: rect,
          content: 'XFDF ${type.name}',
          points: [
            [80, 260],
            [220, 180]
          ],
          borderWidth: 3,
          borderColor: stroke,
          borderAlpha: 128,
          fillColor: Colors.black,
          fillAlpha: 0,
          lineTailType: type == CPDFAnnotationType.arrow
              ? CPDFLineType.closedArrow
              : CPDFLineType.none);
      _result = 'Creating line'.toJS;
      track(await reader.document.annotations
          .createLine(line(CPDFAnnotationType.line)));
      track(await reader.document.annotations
          .createArrow(line(CPDFAnnotationType.arrow)));
      _result = 'Creating createInk'.toJS;
      track(await reader.document.annotations.createInk(CPDFInkAnnotation(
          page: 1,
          rect: rect,
          content: 'XFDF ink',
          color: stroke,
          alpha: 128,
          borderWidth: 3,
          inkPath: [
            [
              [80, 180],
              [130, 220],
              [180, 180]
            ],
            [
              [90, 240],
              [220, 260]
            ]
          ])));
      track(
          await reader.document.annotations.createPolygon(CPDFPolygonAnnotation(
              page: 1,
              rect: rect,
              content: 'XFDF polygon',
              vertices: [
                [80, 180],
                [220, 180],
                [150, 260]
              ],
              borderColor: stroke,
              borderWidth: 3,
              borderAlpha: 128,
              fillColor: fill,
              fillAlpha: 192)));
      _result = 'Creating createUriLink'.toJS;
      track(await reader.document.annotations.createUriLink(CPDFLinkAnnotation(
          title: '',
          content: '',
          page: 0,
          rect: rect,
          action: CPDFUriAction(uri: 'https://example.com/m2?x=1&y=%20'))));
      for (final type in [
        CPDFAnnotationType.highlight,
        CPDFAnnotationType.underline,
        CPDFAnnotationType.strikeout,
        CPDFAnnotationType.squiggly
      ]) {
        final value = CPDFMarkupAnnotation(
            type: type,
            page: 1,
            rect: rect,
            markedText: '',
            content: 'XFDF ${type.name}',
            color: stroke,
            alpha: 128,
            quadPoints: [
              [80, 180],
              [220, 180],
              [80, 200],
              [220, 200],
              [80, 240],
              [180, 240],
              [80, 260],
              [180, 260]
            ]);
        _result = 'Creating ${type.name}'.toJS;
        track(await switch (type) {
          CPDFAnnotationType.highlight =>
            reader.document.annotations.createHighlight(value),
          CPDFAnnotationType.underline =>
            reader.document.annotations.createUnderline(value),
          CPDFAnnotationType.strikeout =>
            reader.document.annotations.createStrikeout(value),
          _ => reader.document.annotations.createSquiggly(value),
        });
      }
      expect(ids.toSet(), hasLength(13));
      _result = 'Running source PDF stabilization'.toJS;
      await controller.loadDocument(
          CPDFWebDocumentSource.bytes(await reader.document.exportPdf()));
      Future<Map<String, CPDFDocumentAnnotation>> snapshots() async {
        final result = <String, CPDFDocumentAnnotation>{};
        for (var page = 0; page < await reader.getPageCount(); page++) {
          for (final value in await reader.document.annotations.getPage(page)) {
            if (ids.contains(value.annotation.uuid)) {
              expect(result.containsKey(value.annotation.uuid), false);
              result[value.annotation.uuid] = value;
            }
          }
        }
        expect(result.keys.toSet(), ids.toSet());
        return result;
      }

      final baseline = await snapshots();
      for (final entry in baseline.entries) {
        expect(entry.value.annotation.type, expectedTypes[entry.key],
            reason:
                'PDF stabilization must not hide fields behind an unknown model.');
      }
      final baselineNote = baseline[note.annotation.uuid]!;
      final baselineReplies =
          await reader.document.annotations.getReplies(baselineNote);
      expect(baselineReplies, hasLength(1));
      expect(baselineNote.annotation.content, 'XFDF note <>& " 中文');
      expect(baselineReplies.single.content, 'Reply 日本語 & <tag>');
      expect(
          baseline.values
              .singleWhere(
                  (v) => v.annotation.type == CPDFAnnotationType.freetext)
              .annotation
              .content,
          'M2 free text\n第二行 & <tag>');
      final xml = await reader.document.xfdf.export();
      final types = baseline.values
          .map((v) => v.annotation.type.name)
          .toSet()
          .toList()
        ..sort();
      void compare(
          String phase, String path, Object? expected, Object? actual) {
        void mismatch() => differences.add({
              'phase': phase,
              'field': path,
              'expected': expected,
              'actual': actual
            });
        if (expected is Map && actual is Map) {
          for (final key in {...expected.keys, ...actual.keys}) {
            compare(phase, '$path.$key', expected[key], actual[key]);
          }
        } else if (expected is List && actual is List) {
          if (expected.length != actual.length) {
            mismatch();
            return;
          }
          for (var i = 0; i < expected.length; i++) {
            compare(phase, '$path[$i]', expected[i], actual[i]);
          }
        } else if (expected is num && actual is num) {
          final delta = (expected - actual).abs();
          final opacity = ['alpha', 'borderAlpha', 'fillAlpha']
              .contains(path.split('.').last);
          final sdkGeometry = path.endsWith('.rect.top') ||
              path.endsWith('.rect.right') ||
              path.endsWith('.rect.bottom') ||
              path.endsWith('.rect.left');
          if (delta >
              (opacity
                  ? 1.3
                  : sdkGeometry
                      ? 0.2
                      : 0.001)) {
            mismatch();
          } else if (delta > 0.001) {
            precision.add({
              'phase': phase,
              'field': path,
              'expected': expected,
              'actual': actual
            });
          }
        } else if (expected is String &&
            actual is String &&
            RegExp(r'^#[a-fA-F0-9]{8}$').hasMatch(expected) &&
            RegExp(r'^#[a-fA-F0-9]{8}$').hasMatch(actual)) {
          final a = int.parse(expected.substring(1), radix: 16);
          final b = int.parse(actual.substring(1), radix: 16);
          if (((a >> 24) & 255) != ((b >> 24) & 255) ||
              [0, 8, 16].any((shift) =>
                  (((a >> shift) & 255) - ((b >> shift) & 255)).abs() > 1)) {
            mismatch();
          } else if (a != b) {
            precision.add({
              'phase': phase,
              'field': path,
              'expected': expected,
              'actual': actual
            });
          }
        } else if (expected != actual) {
          mismatch();
        }
      }

      Future<void> verify(String phase) async {
        final values = await snapshots();
        for (final id in ids) {
          final expected = baseline[id]!;
          final actual = values[id]!;
          final label = expected.annotation.content.isEmpty
              ? 'link'
              : expected.annotation.content;
          compare(phase, label, expected.annotation.toJson(),
              actual.annotation.toJson());
          compare(phase, '$label.rawType', expected.rawType, actual.rawType);
          compare(phase, '$label.snapshotMarkState', expected.markState?.name,
              actual.markState?.name);
          compare(phase, '$label.snapshotReviewState',
              expected.reviewState?.name, actual.reviewState?.name);
        }
        final replies = await reader.document.annotations
            .getReplies(values[note.annotation.uuid]!);
        expect(replies, hasLength(1));
        final reply = replies.single;
        final original = baselineReplies.single;
        compare(phase, 'reply', [
          original.id,
          original.parentId,
          original.pageIndex,
          original.content,
          original.author
        ], [
          reply.id,
          reply.parentId,
          reply.pageIndex,
          reply.content,
          reply.author
        ]);
      }

      _result = 'Running all-type XFDF import'.toJS;
      await controller.loadDocument(source);
      await reader.document.xfdf.import(xml);
      await verify('xfdfImport');
      _result = 'Running all-type imported PDF reopen'.toJS;
      await controller.loadDocument(
          CPDFWebDocumentSource.bytes(await reader.document.exportPdf()));
      await verify('pdfReopen');
      final passedTypes = baseline.values
          .where((value) {
            final label = value.annotation.content.isEmpty
                ? 'link'
                : value.annotation.content;
            return !differences.any((difference) =>
                (difference['field'] as String).startsWith('$label.'));
          })
          .map((value) => value.annotation.type.name)
          .toSet()
          .toList()
        ..sort();
      final report = {
        'types': types,
        'passedTypes': passedTypes,
        'fullFidelityPassed': differences.isEmpty,
        'replyFieldsPassed': !differences.any((difference) =>
            (difference['field'] as String).startsWith('reply')),
        'freeTextFont': freeTextFont,
        'annotations': ids.length,
        'replies': 1,
        'differences': differences,
        'boundedPrecision': precision
      };
      completedReport = report;
      _report = jsonEncode(report).toJS;
      debugPrint('M2_XFDF_FIDELITY ${jsonEncode(report)}');
      expect(differences, isEmpty,
          reason: 'Public fields changed through XFDF/PDF exchange');
      await tester.pumpWidget(const SizedBox.shrink());
      _result = 'PASS all 13 Web annotation variants XFDF fidelity'.toJS;
    } catch (error, stack) {
      _report = jsonEncode(completedReport ??
              {
                'stage': _stage.toDart,
                'differences': differences,
                'boundedPrecision': precision
              })
          .toJS;
      _result =
          'FAIL ${_stage.toDart}: ${error is CPDFReaderException && error.cause is CPDFWebViewerException ? (error.cause as CPDFWebViewerException).cause : error}\n$stack'
              .toJS;
      rethrow;
    }
  }, timeout: const Timeout(Duration(minutes: 3)));
}
