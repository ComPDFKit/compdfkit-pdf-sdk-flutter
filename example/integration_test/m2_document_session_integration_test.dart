// Copyright © 2014-2026 PDF Technologies, Inc. All Rights Reserved.
//
// THIS SOURCE CODE AND ANY ACCOMPANYING DOCUMENTATION ARE PROTECTED BY INTERNATIONAL COPYRIGHT LAW
// AND MAY NOT BE RESOLD OR REDISTRIBUTED. USAGE IS BOUND TO THE ComPDFKit LICENSE AGREEMENT.
// UNAUTHORIZED REPRODUCTION OR DISTRIBUTION IS SUBJECT TO CIVIL AND CRIMINAL PENALTIES.
// This notice may not be removed from this file.

import 'dart:convert';
import 'dart:io';

import 'package:compdfkit_flutter/compdfkit.dart';
import 'package:compdfkit_flutter/configuration/cpdf_options.dart';
import 'package:compdfkit_flutter/document/cpdf_document.dart';
import 'package:compdfkit_flutter/document/action/cpdf_goto_action.dart';
import 'package:compdfkit_flutter/document/action/cpdf_uri_action.dart';
import 'package:compdfkit_flutter/document/cpdf_document_session.dart';
import 'package:compdfkit_flutter/annotation/cpdf_note_annotation.dart';
import 'package:compdfkit_flutter/annotation/cpdf_line_annotation.dart';
import 'package:compdfkit_flutter/annotation/cpdf_square_annotation.dart';
import 'package:compdfkit_flutter/annotation/cpdf_circle_annotation.dart';
import 'package:compdfkit_flutter/annotation/cpdf_freetext_annotation.dart';
import 'package:compdfkit_flutter/annotation/cpdf_text_attribute.dart';
import 'package:compdfkit_flutter/platform/cpdf_native_document_session.dart';
import 'package:compdfkit_flutter/util/cpdf_file_util.dart';
import 'package:compdfkit_flutter/util/cpdf_rectf.dart';
import 'package:flutter/foundation.dart'
    show debugPrintSynchronously, listEquals;
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';

import 'support/m2_xfdf_contract.dart';

/// Runs the same persistence contract on Android and iOS devices/simulators.
/// Requires the bundled license to authorize the installed native SDK.
void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  testWidgets(
      'M2 native review states persist without exposing state replies as comments',
      (tester) async {
    final license =
        await CPDFFileUtil.extractAsset('assets/license_key_flutter.xml');
    expect(await ComPDFKit.initWithPath(license.path), true);
    final directory =
        await Directory.systemTemp.createTemp('m2-review-states-');
    addTearDown(() => directory.delete(recursive: true));
    final source = File('${directory.path}/source.pdf');
    final asset = await rootBundle.load('assets/m2_outline_destinations.pdf');
    await source.writeAsBytes(
        asset.buffer.asUint8List(asset.offsetInBytes, asset.lengthInBytes));
    final doc = await CPDFDocument.createInstance();
    addTearDown(doc.close);
    expect(await doc.open(source.path), CPDFDocumentError.success);
    final platform = Platform.isAndroid
        ? CPDFReaderPlatform.android
        : CPDFReaderPlatform.ios;
    CPDFDocumentSession session(CPDFDocument value) =>
        CPDFDocumentSession(CPDFNativeDocumentSessionBackend(value,
            platform: platform, isCurrent: () => true));
    final current = session(doc);
    final note = await current.annotations.createNote(CPDFNoteAnnotation(
        page: 0,
        content: 'M2 reviewed note',
        color: const Color(0xFFFF0000),
        rect: const CPDFRectF(left: 100, top: 100, right: 124, bottom: 124)));
    expect(await current.annotations.getReviewState(note),
        CPDFAnnotationReviewState.none);
    await current.annotations
        .addReply(note, 'Plain comment retained', author: 'Reviewer');
    await expectLater(
        current.annotations
            .setReviewState(note, CPDFAnnotationReviewState.error),
        throwsA(isA<CPDFReaderException>()
            .having((e) => e.code, 'code', 'invalid_argument')));
    for (final state in [
      CPDFAnnotationReviewState.accepted,
      CPDFAnnotationReviewState.rejected,
      CPDFAnnotationReviewState.cancelled,
      CPDFAnnotationReviewState.completed,
      CPDFAnnotationReviewState.none
    ]) {
      expect(await current.annotations.setReviewState(note, state), state);
      expect(await current.annotations.getReviewState(note), state);
      expect((await current.annotations.getReplies(note)).map((e) => e.content),
          ['Plain comment retained']);
      final xfdf = await current.xfdf.export();
      if (const bool.fromEnvironment('M2_EXPORT_REVIEW_XFDF')) {
        final encoded = base64Encode(utf8.encode(xfdf));
        debugPrintSynchronously(
            'M2_REVIEW_XFDF_SIZE ${platform.name} ${state.name} ${encoded.length}');
        for (var offset = 0; offset < encoded.length; offset += 500) {
          final end =
              offset + 500 < encoded.length ? offset + 500 : encoded.length;
          debugPrintSynchronously(
              'M2_REVIEW_XFDF_CHUNK ${platform.name} ${state.name} $offset ${encoded.substring(offset, end)}');
        }
      }
      final importedDocument = await CPDFDocument.createInstance();
      try {
        expect(await importedDocument.open(source.path),
            CPDFDocumentError.success);
        final imported = session(importedDocument);
        await imported.xfdf.import(xfdf);
        final restored = (await imported.annotations.getPage(0))
            .singleWhere((e) => e.annotation.content == 'M2 reviewed note');
        expect(await imported.annotations.getReviewState(restored), state);
        expect(
            (await imported.annotations.getReplies(restored))
                .map((e) => e.content),
            ['Plain comment retained']);
        final importedOutput = File('${directory.path}/${state.name}-xfdf.pdf');
        await importedOutput.writeAsBytes(await imported.exportPdf());
        final importedCopy = await CPDFDocument.createInstance();
        try {
          expect(await importedCopy.open(importedOutput.path),
              CPDFDocumentError.success);
          final copy = session(importedCopy);
          final saved = (await copy.annotations.getPage(0))
              .singleWhere((e) => e.annotation.content == 'M2 reviewed note');
          expect(await copy.annotations.getReviewState(saved), state);
          expect(
              (await copy.annotations.getReplies(saved)).map((e) => e.content),
              ['Plain comment retained']);
        } finally {
          await importedCopy.close();
        }
        debugPrintSynchronously(
            'M2_REVIEW_XFDF_ROUNDTRIP ${platform.name} ${state.name} persisted with one plain comment');
      } finally {
        await importedDocument.close();
      }
      final output = File('${directory.path}/${state.name}.pdf');
      await output.writeAsBytes(await current.exportPdf());
      final reopened = await CPDFDocument.createInstance();
      try {
        expect(await reopened.open(output.path), CPDFDocumentError.success);
        final copy = session(reopened);
        final saved = (await copy.annotations.getPage(0))
            .singleWhere((e) => e.annotation.content == 'M2 reviewed note');
        expect(await copy.annotations.getReviewState(saved), state);
        expect((await copy.annotations.getReplies(saved)).map((e) => e.content),
            ['Plain comment retained']);
        debugPrintSynchronously(
            'M2_REVIEW_STATE ${platform.name} ${state.name} persisted with one plain comment');
      } finally {
        await reopened.close();
      }
    }
  });

  testWidgets(
      'M2 imports native review/mark XFDF dialects with one plain reply',
      (tester) async {
    final license =
        await CPDFFileUtil.extractAsset('assets/license_key_flutter.xml');
    expect(await ComPDFKit.initWithPath(license.path), true);
    final directory = await Directory.systemTemp.createTemp('m2-cross-review-');
    addTearDown(() => directory.delete(recursive: true));
    final source = File('${directory.path}/source.pdf');
    final asset = await rootBundle.load('assets/m2_outline_destinations.pdf');
    await source.writeAsBytes(
        asset.buffer.asUint8List(asset.offsetInBytes, asset.lengthInBytes));
    final platform = Platform.isAndroid
        ? CPDFReaderPlatform.android
        : CPDFReaderPlatform.ios;
    CPDFDocumentSession session(CPDFDocument value) =>
        CPDFDocumentSession(CPDFNativeDocumentSessionBackend(value,
            platform: platform, isCurrent: () => true));
    for (final origin in ['android', 'ios']) {
      final variants = [
        for (final state in CPDFAnnotationReviewState.values
            .where((state) => state != CPDFAnnotationReviewState.error))
          (
            file: 'm2_${origin}_review_${state.name}',
            review: state,
            mark: CPDFAnnotationMarkState.unmarked,
            content: 'M2 reviewed note',
            reply: 'Plain comment retained'
          ),
        for (final state in CPDFAnnotationMarkState.values)
          (
            file: 'm2_${origin}_mark_${state.name}',
            review: CPDFAnnotationReviewState.accepted,
            mark: state,
            content: 'M2 marked and reviewed note',
            reply: 'Plain mark comment'
          ),
      ];
      for (final variant in variants) {
        final doc = await CPDFDocument.createInstance();
        try {
          expect(await doc.open(source.path), CPDFDocumentError.success);
          final current = session(doc);
          await current.xfdf.import(
              await rootBundle.loadString('assets/${variant.file}.xfdf'));
          Future<void> verify(CPDFDocumentSession value) async {
            final note = (await value.annotations.getPage(0))
                .singleWhere((e) => e.annotation.content == variant.content);
            expect(
                await value.annotations.getReviewState(note), variant.review);
            expect(await value.annotations.getMarkState(note), variant.mark);
            expect(note.annotation.reviewState, variant.review);
            expect(note.annotation.markState, variant.mark);
            expect(note.markState, variant.mark);
            expect(note.reviewState, variant.review);
            expect(
                (await value.annotations.getReplies(note))
                    .map((e) => e.content),
                [variant.reply]);
          }

          await verify(current);
          final output = File('${directory.path}/${variant.file}.pdf');
          await output.writeAsBytes(await current.exportPdf());
          final reopened = await CPDFDocument.createInstance();
          try {
            expect(await reopened.open(output.path), CPDFDocumentError.success);
            await verify(session(reopened));
          } finally {
            await reopened.close();
          }
          debugPrintSynchronously(
              'M2_CROSS_STATE ${platform.name} ${variant.file} persisted');
        } finally {
          await doc.close();
        }
      }
    }
  });

  testWidgets(
      'M2 mark and review states coexist through PDF and XFDF persistence',
      (tester) async {
    final license =
        await CPDFFileUtil.extractAsset('assets/license_key_flutter.xml');
    expect(await ComPDFKit.initWithPath(license.path), true);
    final directory = await Directory.systemTemp.createTemp('m2-mark-states-');
    addTearDown(() => directory.delete(recursive: true));
    final source = File('${directory.path}/source.pdf');
    final asset = await rootBundle.load('assets/m2_outline_destinations.pdf');
    await source.writeAsBytes(
        asset.buffer.asUint8List(asset.offsetInBytes, asset.lengthInBytes));
    final platform = Platform.isAndroid
        ? CPDFReaderPlatform.android
        : CPDFReaderPlatform.ios;
    CPDFDocumentSession session(CPDFDocument value) =>
        CPDFDocumentSession(CPDFNativeDocumentSessionBackend(value,
            platform: platform, isCurrent: () => true));
    final doc = await CPDFDocument.createInstance();
    addTearDown(doc.close);
    expect(await doc.open(source.path), CPDFDocumentError.success);
    final current = session(doc);
    final note = await current.annotations.createNote(CPDFNoteAnnotation(
        page: 0,
        content: 'M2 marked and reviewed note',
        color: const Color(0xFFFF0000),
        rect: const CPDFRectF(left: 100, top: 100, right: 124, bottom: 124)));
    expect(await current.annotations.getMarkState(note),
        CPDFAnnotationMarkState.unmarked);
    await current.annotations
        .setReviewState(note, CPDFAnnotationReviewState.accepted);
    await current.annotations
        .addReply(note, 'Plain mark comment', author: 'Reviewer');
    for (final state in CPDFAnnotationMarkState.values) {
      expect(await current.annotations.setMarkState(note, state), state);
      Future<void> verify(CPDFDocumentSession value) async {
        final parent = (await value.annotations.getPage(0)).singleWhere(
            (e) => e.annotation.content == 'M2 marked and reviewed note');
        expect(await value.annotations.getMarkState(parent), state);
        expect(await value.annotations.getReviewState(parent),
            CPDFAnnotationReviewState.accepted);
        expect(
            (await value.annotations.getReplies(parent)).map((e) => e.content),
            ['Plain mark comment']);
      }

      await verify(current);
      final output = File('${directory.path}/${state.name}.pdf');
      await output.writeAsBytes(await current.exportPdf());
      final copy = await CPDFDocument.createInstance();
      try {
        expect(await copy.open(output.path), CPDFDocumentError.success);
        await verify(session(copy));
      } finally {
        await copy.close();
      }
      final xfdf = await current.xfdf.export();
      if (const bool.fromEnvironment('M2_EXPORT_MARK_XFDF')) {
        final encoded = base64Encode(utf8.encode(xfdf));
        debugPrintSynchronously(
            'M2_MARK_XFDF_SIZE ${platform.name} ${state.name} ${encoded.length}');
        for (var offset = 0; offset < encoded.length; offset += 500) {
          final end =
              offset + 500 < encoded.length ? offset + 500 : encoded.length;
          debugPrintSynchronously(
              'M2_MARK_XFDF_CHUNK ${platform.name} ${state.name} $offset ${encoded.substring(offset, end)}');
        }
      }
      final importedDocument = await CPDFDocument.createInstance();
      try {
        expect(await importedDocument.open(source.path),
            CPDFDocumentError.success);
        final imported = session(importedDocument);
        await imported.xfdf.import(xfdf);
        await verify(imported);
        final importedOutput =
            File('${directory.path}/${state.name}-imported.pdf');
        await importedOutput.writeAsBytes(await imported.exportPdf());
        final importedCopy = await CPDFDocument.createInstance();
        try {
          expect(await importedCopy.open(importedOutput.path),
              CPDFDocumentError.success);
          await verify(session(importedCopy));
        } finally {
          await importedCopy.close();
        }
      } finally {
        await importedDocument.close();
      }
      debugPrintSynchronously(
          'M2_MARK_STATE ${platform.name} ${state.name} persisted with Accepted and one plain comment');
    }
  });

  testWidgets(
      'M2 probes multi-select preservation through public field/XFDF APIs',
      (tester) async {
    final license =
        await CPDFFileUtil.extractAsset('assets/license_key_flutter.xml');
    expect(await ComPDFKit.initWithPath(license.path), true);
    final directory = await Directory.systemTemp.createTemp('m2-multi-choice-');
    addTearDown(() => directory.delete(recursive: true));
    final source = File('${directory.path}/source.pdf');
    final asset = await rootBundle.load('assets/m2_multi_choice_values.pdf');
    await source.writeAsBytes(
        asset.buffer.asUint8List(asset.offsetInBytes, asset.lengthInBytes));
    final platform = Platform.isAndroid
        ? CPDFReaderPlatform.android
        : CPDFReaderPlatform.ios;
    CPDFDocumentSession session(CPDFDocument value) =>
        CPDFDocumentSession(CPDFNativeDocumentSessionBackend(value,
            platform: platform, isCurrent: () => true));
    void evidence(String phase, String kind, String encoded) {
      if (!const bool.fromEnvironment('M2_EXPORT_MULTI_EVIDENCE')) {
        return;
      }
      debugPrintSynchronously(
          'M2_MULTI_SIZE ${platform.name} $phase $kind ${encoded.length}');
      for (var offset = 0; offset < encoded.length; offset += 500) {
        final end =
            offset + 500 < encoded.length ? offset + 500 : encoded.length;
        debugPrintSynchronously(
            'M2_MULTI_CHUNK ${platform.name} $phase $kind $offset ${encoded.substring(offset, end)}');
      }
    }

    Future<void> probe(CPDFDocumentSession current, String phase) async {
      final fields = await current.forms.getPage(0);
      expect(fields, hasLength(2));
      expect(fields.where((field) => field.widget.title == 'ListChoice'),
          hasLength(1));
      evidence(
          phase,
          'json',
          base64Encode(utf8.encode(jsonEncode(
              fields.map((field) => field.widget.toJson()).toList()))));
      final xfdf = await current.xfdf.export(forms: true);
      expect(xfdf, isNotEmpty);
      evidence(phase, 'xfdf', base64Encode(utf8.encode(xfdf)));
    }

    final doc = await CPDFDocument.createInstance();
    addTearDown(doc.close);
    expect(await doc.open(source.path), CPDFDocumentError.success);
    final current = session(doc);
    await probe(current, 'source');
    final bytes = await current.exportPdf();
    evidence('copy', 'pdf', base64Encode(bytes));
    final output = File('${directory.path}/copy.pdf');
    await output.writeAsBytes(bytes);
    final reopened = await CPDFDocument.createInstance();
    try {
      expect(await reopened.open(output.path), CPDFDocumentError.success);
      await probe(session(reopened), 'reopened');
    } finally {
      await reopened.close();
    }
  });

  testWidgets('M2 native outlines preserve hierarchy and XYZ destinations',
      (tester) async {
    final license =
        await CPDFFileUtil.extractAsset('assets/license_key_flutter.xml');
    expect(await ComPDFKit.initWithPath(license.path), true);
    final directory = await Directory.systemTemp.createTemp('m2-outlines-');
    addTearDown(() => directory.delete(recursive: true));
    final source = File('${directory.path}/source.pdf');
    final asset = await rootBundle.load('assets/m2_outline_destinations.pdf');
    await source.writeAsBytes(
        asset.buffer.asUint8List(asset.offsetInBytes, asset.lengthInBytes));
    final doc = await CPDFDocument.createInstance();
    addTearDown(doc.close);
    expect(await doc.open(source.path), CPDFDocumentError.success);
    final platform = Platform.isAndroid
        ? CPDFReaderPlatform.android
        : CPDFReaderPlatform.ios;
    CPDFDocumentSession session(CPDFDocument document) =>
        CPDFDocumentSession(CPDFNativeDocumentSessionBackend(document,
            platform: platform, isCurrent: () => true));
    Future<void> verify(CPDFDocumentSession current) async {
      final entries = await current.getOutlines();
      debugPrintSynchronously(
          'M2_OUTLINES ${jsonEncode(entries.map((e) => e.toJson()).toList())}');
      expect(entries.map((e) => e.title), ['Chapter One', 'Chapter Two']);
      expect(entries.map((e) => e.level), [0, 0]);
      final first = entries.first;
      expect(first.destination!.pageIndex, 0);
      expect(first.destination!.positionX, 48);
      expect(first.destination!.positionY, 720);
      expect(first.destination!.zoom, closeTo(1.5, 0.001));
      final child = first.childList.single;
      expect(child.title, 'Section One');
      expect(child.level, 1);
      expect(child.destination!.pageIndex, 1);
      expect(child.destination!.positionX, 72);
      expect(child.destination!.positionY, 640);
      expect(child.destination!.zoom, closeTo(2, 0.001));
      expect(entries.last.destination!.pageIndex, 2);
    }

    final current = session(doc);
    await verify(current);
    final output = File('${directory.path}/saved.pdf');
    await output.writeAsBytes(await current.exportPdf());
    await doc.close();
    final reopened = await CPDFDocument.createInstance();
    addTearDown(reopened.close);
    expect(await reopened.open(output.path), CPDFDocumentError.success);
    await verify(session(reopened));
    await reopened.close();
    final deepAsset = await rootBundle.load('assets/m2_outline_deep.pdf');
    final deepSource = File('${directory.path}/deep.pdf');
    await deepSource.writeAsBytes(deepAsset.buffer
        .asUint8List(deepAsset.offsetInBytes, deepAsset.lengthInBytes));
    final deepDoc = await CPDFDocument.createInstance();
    addTearDown(deepDoc.close);
    expect(await deepDoc.open(deepSource.path), CPDFDocumentError.success);
    await verifyM2DeepOutlines(session(deepDoc));
    final deepOutput = File('${directory.path}/deep-copy.pdf');
    await deepOutput.writeAsBytes(await session(deepDoc).exportPdf());
    await deepDoc.close();
    final deepReopened = await CPDFDocument.createInstance();
    addTearDown(deepReopened.close);
    expect(await deepReopened.open(deepOutput.path), CPDFDocumentError.success);
    await verifyM2DeepOutlines(session(deepReopened));
    await deepReopened.close();
    debugPrintSynchronously('M2_DEEP_OUTLINES $platform 26 nodes preserved');
    final actionsAsset = await rootBundle.load('assets/m2_outline_actions.pdf');
    final actionsSource = File('${directory.path}/actions.pdf');
    await actionsSource.writeAsBytes(actionsAsset.buffer
        .asUint8List(actionsAsset.offsetInBytes, actionsAsset.lengthInBytes));
    final actionsDoc = await CPDFDocument.createInstance();
    addTearDown(actionsDoc.close);
    expect(
        await actionsDoc.open(actionsSource.path), CPDFDocumentError.success);
    Future<void> verifyActions(CPDFDocumentSession current) async {
      final entries = await current.getOutlines();
      debugPrintSynchronously(
          'M2_OUTLINE_ACTIONS ${jsonEncode(entries.map((e) => e.toJson()).toList())}');
      expect(
          entries.map((e) => e.title), ['External Website', 'GoTo Third Page']);
      expect(entries.first.destination, isNull);
      expect((entries.first.action as CPDFUriAction).uri,
          'https://example.com/m2?source=outline');
      expect((entries.last.action as CPDFGoToAction).pageIndex, 2);
    }

    await verifyActions(session(actionsDoc));
    final actionsSaved = File('${directory.path}/actions-saved.pdf');
    await actionsSaved.writeAsBytes(await session(actionsDoc).exportPdf());
    await actionsDoc.close();
    final actionsReopened = await CPDFDocument.createInstance();
    addTearDown(actionsReopened.close);
    expect(await actionsReopened.open(actionsSaved.path),
        CPDFDocumentError.success);
    await verifyActions(session(actionsReopened));
  }, timeout: const Timeout(Duration(minutes: 3)));

  testWidgets('M2 native encrypted permissions reject annotation writes',
      (tester) async {
    final license =
        await CPDFFileUtil.extractAsset('assets/license_key_flutter.xml');
    expect(await ComPDFKit.initWithPath(license.path), true);
    final directory =
        await Directory.systemTemp.createTemp('m2-native-permissions-');
    addTearDown(() => directory.delete(recursive: true));
    final source = File('${directory.path}/restricted.pdf');
    final asset = await rootBundle.load('assets/m2_restricted_annotations.pdf');
    await source.writeAsBytes(
        asset.buffer.asUint8List(asset.offsetInBytes, asset.lengthInBytes));
    final doc = await CPDFDocument.createInstance();
    addTearDown(doc.close);
    expect(await doc.open(source.path), CPDFDocumentError.success);
    final platform = Platform.isAndroid
        ? CPDFReaderPlatform.android
        : CPDFReaderPlatform.ios;
    final session = CPDFDocumentSession(CPDFNativeDocumentSessionBackend(doc,
        platform: platform, isCurrent: () => true));
    final permissions = await doc.getPermissionsInfo();
    debugPrintSynchronously(
        'M2_NATIVE_PERMISSION ${jsonEncode(permissions.toJson())}');
    expect(permissions.allowsCommenting, false);
    expect(await doc.checkOwnerUnlocked(), false);
    await expectLater(
        session.annotations.createNote(CPDFNoteAnnotation(
            page: 0,
            content: 'Forbidden native write',
            color: const Color(0xFFFF0000),
            rect: const CPDFRectF(left: 20, top: 20, right: 44, bottom: 44))),
        throwsA(isA<CPDFReaderException>()
            .having((e) => e.code, 'code', 'permission_denied')));
    final original = (await session.annotations.getPage(0)).single;
    for (final forms in [false, true]) {
      await expectLater(
          session.xfdf.import('<xfdf/>', forms: forms),
          throwsA(isA<CPDFReaderException>()
              .having((e) => e.code, 'code', 'permission_denied')));
    }
    await expectLater(
        session.annotations.delete(original),
        throwsA(isA<CPDFReaderException>()
            .having((e) => e.code, 'code', 'permission_denied')));
    expect(await session.annotations.getPage(0), hasLength(1));
    expect(await session.hasChanges(), false);
    final bytes = await session.exportPdf();
    final encoded = base64Encode(bytes);
    // Android logging truncates long records, so keep each artifact chunk short.
    const chunkSize = 512;
    final chunks = (encoded.length / chunkSize).ceil();
    for (var index = 0; index < chunks; index++) {
      final end = (index + 1) * chunkSize < encoded.length
          ? (index + 1) * chunkSize
          : encoded.length;
      debugPrintSynchronously(
          'M2_SECURITY_COPY $index/$chunks ${encoded.substring(index * chunkSize, end)}');
    }
    final output = File('${directory.path}/saved.pdf');
    await output.writeAsBytes(bytes);
    expect(await session.hasChanges(), false);
    await doc.close();
    final reopened = await CPDFDocument.createInstance();
    addTearDown(reopened.close);
    expect(await reopened.open(output.path), CPDFDocumentError.success);
    expect((await reopened.getPermissionsInfo()).allowsCommenting, false);
    expect(await reopened.checkOwnerUnlocked(), false);
    final restored = CPDFDocumentSession(CPDFNativeDocumentSessionBackend(
        reopened,
        platform: platform,
        isCurrent: () => true));
    await expectLater(
        restored.annotations.createNote(CPDFNoteAnnotation(
            page: 0,
            content: 'Forbidden copy write',
            color: const Color(0xFFFF0000),
            rect: const CPDFRectF(left: 20, top: 20, right: 44, bottom: 44))),
        throwsA(isA<CPDFReaderException>()
            .having((e) => e.code, 'code', 'permission_denied')));
    expect(await restored.annotations.getPage(0), hasLength(1));
    expect(await restored.hasChanges(), false);
  }, timeout: const Timeout(Duration(minutes: 3)));

  testWidgets('M2 native choice writes respect user grants and owner access',
      (tester) async {
    final license =
        await CPDFFileUtil.extractAsset('assets/license_key_flutter.xml');
    expect(await ComPDFKit.initWithPath(license.path), true);
    final directory =
        await Directory.systemTemp.createTemp('m2-choice-permissions-');
    addTearDown(() => directory.delete(recursive: true));
    final platform = Platform.isAndroid
        ? CPDFReaderPlatform.android
        : CPDFReaderPlatform.ios;
    Map<String, dynamic>? deniedPolicy;
    for (final mode in ['denied', 'fill', 'owner']) {
      final source = File('${directory.path}/$mode.pdf');
      final fixture = mode == 'owner' ? 'denied' : mode;
      final asset =
          await rootBundle.load('assets/m2_choice_${fixture}_permissions.pdf');
      await source.writeAsBytes(
          asset.buffer.asUint8List(asset.offsetInBytes, asset.lengthInBytes));
      final doc = await CPDFDocument.createInstance();
      addTearDown(doc.close);
      final password = mode == 'owner' ? 'm2-fixture-owner' : '';
      expect(await doc.open(source.path, password: password),
          CPDFDocumentError.success);
      final session = CPDFDocumentSession(CPDFNativeDocumentSessionBackend(doc,
          platform: platform, isCurrent: () => true));
      expect(await doc.isEncrypted(), true);
      final info = await doc.getPermissionsInfo();
      if (mode == 'denied') {
        deniedPolicy = info.toJson();
      }
      if (mode != 'owner') {
        expect(info.allowsCommenting, false);
        expect(info.allowsFormFieldEntry, mode == 'fill');
      }
      expect(await doc.checkOwnerUnlocked(), mode == 'owner');
      if (mode == 'denied') {
        expect(await doc.checkOwnerPassword('incorrect-fixture-owner'), false);
        expect(await doc.checkOwnerUnlocked(), false);
      }
      final original = await session.forms.getPage(0);
      expect(original, hasLength(2));
      for (final field in original) {
        expect(field.isReadOnly, false);
        expect(field.selectedIndex, 0);
        final update = session.forms
            .updateValue(field, const CPDFDocumentFormValue.selection(1));
        if (mode == 'denied') {
          await expectLater(
              update,
              throwsA(isA<CPDFReaderException>()
                  .having((e) => e.code, 'code', 'permission_denied')));
        } else {
          expect((await update).selectedIndex, 1);
        }
      }
      expect(await session.hasChanges(), mode != 'denied');
      final expected = mode == 'denied' ? 0 : 1;
      for (final field in await session.forms.getPage(0)) {
        expect(field.selectedIndex, expected);
      }
      final output = File('${directory.path}/$mode-saved.pdf');
      await output.writeAsBytes(await session.exportPdf());
      expect(await doc.checkOwnerUnlocked(), mode == 'owner');
      expect(await session.hasChanges(), mode != 'denied');
      await doc.close();
      final reopened = await CPDFDocument.createInstance();
      addTearDown(reopened.close);
      expect(await reopened.open(output.path, password: password),
          CPDFDocumentError.success);
      final restored = CPDFDocumentSession(CPDFNativeDocumentSessionBackend(
          reopened,
          platform: platform,
          isCurrent: () => true));
      expect(await reopened.checkOwnerUnlocked(), mode == 'owner');
      expect(await reopened.isEncrypted(), true);
      expect((await reopened.getPermissionsInfo()).toJson(), info.toJson(),
          reason: 'A saved copy must preserve permissions for the same grant.');
      for (final field in await restored.forms.getPage(0)) {
        expect(field.selectedIndex, expected);
        expect(field.isReadOnly, false);
      }
      if (mode != 'owner') {
        expect((await reopened.getPermissionsInfo()).allowsFormFieldEntry,
            mode == 'fill');
      }
      expect(await restored.hasChanges(), false);
      await reopened.close();
      if (mode == 'owner') {
        final userCopy = await CPDFDocument.createInstance();
        addTearDown(userCopy.close);
        expect(await userCopy.open(output.path), CPDFDocumentError.success);
        expect(await userCopy.isEncrypted(), true);
        expect(await userCopy.checkOwnerUnlocked(), false);
        expect((await userCopy.getPermissionsInfo()).toJson(), deniedPolicy);
        final userSession = CPDFDocumentSession(
            CPDFNativeDocumentSessionBackend(userCopy,
                platform: platform, isCurrent: () => true));
        final field = (await userSession.forms.getPage(0)).first;
        expect(field.selectedIndex, 1);
        await expectLater(
            userSession.forms
                .updateValue(field, const CPDFDocumentFormValue.selection(0)),
            throwsA(isA<CPDFReaderException>()
                .having((e) => e.code, 'code', 'permission_denied')));
        expect(await userSession.hasChanges(), false);
        await userCopy.close();
      }
    }
  }, timeout: const Timeout(Duration(minutes: 3)));

  testWidgets(
      'M2 password failure blocks sessions and correct retry restores access',
      (tester) async {
    final license =
        await CPDFFileUtil.extractAsset('assets/license_key_flutter.xml');
    expect(await ComPDFKit.initWithPath(license.path), true);
    final directory =
        await Directory.systemTemp.createTemp('m2-password-retry-');
    addTearDown(() => directory.delete(recursive: true));
    final source = File('${directory.path}/locked.pdf');
    final asset = await rootBundle.load('assets/m2_choice_user_password.pdf');
    await source.writeAsBytes(
        asset.buffer.asUint8List(asset.offsetInBytes, asset.lengthInBytes));
    final plain =
        await CPDFFileUtil.extractAsset('assets/m2_choice_values.pdf');
    final doc = await CPDFDocument.createInstance();
    addTearDown(doc.close);
    final platform = Platform.isAndroid
        ? CPDFReaderPlatform.android
        : CPDFReaderPlatform.ios;
    CPDFDocumentSession session() =>
        CPDFDocumentSession(CPDFNativeDocumentSessionBackend(doc,
            platform: platform, isCurrent: () => true));
    expect(await doc.open(plain.path), CPDFDocumentError.success);
    final old = session();
    expect(await old.forms.getPage(0), hasLength(2));
    for (final password in ['', 'incorrect-fixture-password']) {
      expect(await doc.open(source.path, password: password),
          CPDFDocumentError.errorPassword);
      expect(old.isCurrent, false);
      final unavailable = session();
      expect(unavailable.isCurrent, false);
      await expectLater(
          unavailable.forms.getPage(0),
          throwsA(isA<CPDFReaderException>()
              .having((e) => e.code, 'code', 'stale_document')));
    }
    expect(await doc.open(source.path, password: 'm2-fixture-user'),
        CPDFDocumentError.success);
    final user = session();
    expect(user.isCurrent, true);
    expect(await doc.checkOwnerUnlocked(), false);
    final userField = (await user.forms.getPage(0)).first;
    await expectLater(
        user.forms
            .updateValue(userField, const CPDFDocumentFormValue.selection(1)),
        throwsA(isA<CPDFReaderException>()
            .having((e) => e.code, 'code', 'permission_denied')));
    expect(await doc.open(source.path, password: 'm2-fixture-owner'),
        CPDFDocumentError.success);
    expect(user.isCurrent, false);
    final owner = session();
    expect(await doc.checkOwnerUnlocked(), true);
    final field = (await owner.forms.getPage(0)).first;
    expect(
        (await owner.forms
                .updateValue(field, const CPDFDocumentFormValue.selection(1)))
            .selectedIndex,
        1);
    final output = File('${directory.path}/saved.pdf');
    await output.writeAsBytes(await owner.exportPdf());
    expect(await doc.open(output.path, password: 'incorrect-fixture-password'),
        CPDFDocumentError.errorPassword);
    expect(owner.isCurrent, false);
    expect(await doc.open(output.path, password: 'm2-fixture-user'),
        CPDFDocumentError.success);
    final restored = session();
    final unlockedState = await restored.hasChanges();
    expect(await doc.isEncrypted(), true);
    expect(await doc.checkOwnerUnlocked(), false);
    final savedField = (await restored.forms.getPage(0)).first;
    expect(savedField.selectedIndex, 1);
    await expectLater(
        restored.forms
            .updateValue(savedField, const CPDFDocumentFormValue.selection(0)),
        throwsA(isA<CPDFReaderException>()
            .having((e) => e.code, 'code', 'permission_denied')));
    // iOS SDK 2.6.9 marks password unlock as modified. Preserve its report;
    // clean-after-unlock remains a documented SDK limitation.
    expect(await restored.hasChanges(), unlockedState,
        reason:
            'Read/rejected write must not alter the SDK modification report.');
  }, timeout: const Timeout(Duration(minutes: 3)));

  testWidgets('M2 shared line endpoints use top-left coordinates',
      (tester) async {
    final watch = Stopwatch()..start();
    void mark(String stage) {
      debugPrintSynchronously(
          'M2_LINE_TIME $stage ${watch.elapsedMilliseconds}ms');
      watch.reset();
    }

    final license =
        await CPDFFileUtil.extractAsset('assets/license_key_flutter.xml');
    mark('license-extract');
    expect(await ComPDFKit.initWithPath(license.path), true);
    mark('SDK-init');
    final source = await CPDFFileUtil.extractAsset('assets/m2_line_styles.pdf');
    final doc = await CPDFDocument.createInstance();
    addTearDown(doc.close);
    expect(await doc.open(source.path), CPDFDocumentError.success);
    mark('source-open');
    final legacy = (await doc.pageAtIndex(0).getAnnotations()).single
        as CPDFLineAnnotation;
    expect(legacy.points, [
      [48.0, 600.0],
      [180.0, 720.0]
    ]);
    mark('legacy-read');
    final platform = Platform.isAndroid
        ? CPDFReaderPlatform.android
        : CPDFReaderPlatform.ios;
    final session = CPDFDocumentSession(CPDFNativeDocumentSessionBackend(doc,
        platform: platform, isCurrent: () => true));
    final snapshot = (await session.annotations.getPage(0)).single;
    mark('shared-read');
    final shared = snapshot.annotation as CPDFLineAnnotation;

    expect(shared.points, [
      [48.0, 242.0],
      [180.0, 122.0]
    ]);
    expect(legacy.points, [
      [48.0, 600.0],
      [180.0, 720.0]
    ]);
    final updated = await session.annotations
        .updateContent(snapshot, 'M2 line contents updated');
    mark('update-content');
    expect(updated.annotation.content, 'M2 line contents updated');
    expect((updated.annotation as CPDFLineAnnotation).points, shared.points);
    expect(
        ((await doc.pageAtIndex(0).getAnnotations()).single
                as CPDFLineAnnotation)
            .points,
        [
          [48.0, 600.0],
          [180.0, 720.0]
        ]);
    mark('legacy-read-after');
    final directory = await Directory.systemTemp.createTemp('m2-line-points-');
    addTearDown(() => directory.delete(recursive: true));
    final output = File('${directory.path}/saved.pdf');
    await output.writeAsBytes(await session.exportPdf());
    mark('export-copy');
    await doc.close();
    mark('close');
    final reopened = await CPDFDocument.createInstance();
    addTearDown(reopened.close);
    expect(await reopened.open(output.path), CPDFDocumentError.success);
    mark('reopen');
    final restored = CPDFDocumentSession(CPDFNativeDocumentSessionBackend(
        reopened,
        platform: platform,
        isCurrent: () => true));
    final saved = (await restored.annotations.getPage(0)).single.annotation
        as CPDFLineAnnotation;
    mark('restored-read');
    expect(saved.points, shared.points);
    expect(saved.content, 'M2 line contents updated');
  }, timeout: const Timeout(Duration(minutes: 3)));

  testWidgets('M2 cropped rotated line coordinates survive export',
      (tester) async {
    final license =
        await CPDFFileUtil.extractAsset('assets/license_key_flutter.xml');
    expect(await ComPDFKit.initWithPath(license.path), true);
    final source = await CPDFFileUtil.extractAsset(
        'assets/m2_line_content_only.pdf',
        shouldOverwrite: true);
    final doc = await CPDFDocument.createInstance();
    addTearDown(doc.close);
    expect(await doc.open(source.path), CPDFDocumentError.success);
    final platform = Platform.isAndroid
        ? CPDFReaderPlatform.android
        : CPDFReaderPlatform.ios;
    CPDFDocumentSession sessionFor(CPDFDocument document) =>
        CPDFDocumentSession(CPDFNativeDocumentSessionBackend(document,
            platform: platform, isCurrent: () => true));
    final expected = <List<List<double>>>[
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
      ],
    ];
    final session = sessionFor(doc);
    final savedBounds = <Map<String, dynamic>>[];
    for (var page = 0; page < 4; page++) {
      final space = await doc.getPageCoordinateSpace(page);
      expect(
          [space.left, space.bottom, space.width, space.height, space.rotation],
          [20, 100, 480, 700, page * 90]);
      final legacy = (await doc.pageAtIndex(page).getAnnotations()).single
          as CPDFLineAnnotation;
      expect(legacy.points, [
        [48.0, 600.0],
        [180.0, 720.0]
      ]);
      final snapshot = (await session.annotations.getPage(page)).single;
      final line = snapshot.annotation as CPDFLineAnnotation;
      expect(line.points, expected[page]);
      expect(line.borderAlpha, closeTo(102, 0.01));
      final fill = line.fillColor.toARGB32();
      expect((fill >> 16) & 255, closeTo(178.5, 1));
      expect((fill >> 8) & 255, closeTo(25.5, 1));
      expect(fill & 255, closeTo(76.5, 1));
      final updated =
          await session.annotations.updateContent(snapshot, 'M2 crop $page');
      expect((updated.annotation as CPDFLineAnnotation).points, expected[page]);
      final before = line.toJson()
        ..remove('content')
        ..remove('modifyDate')
        ..remove('rect');
      final after = updated.annotation.toJson()
        ..remove('content')
        ..remove('modifyDate')
        ..remove('rect');
      expect(after, before,
          reason: 'Content-only edits must not replay line appearance.');
      final rect = updated.annotation.rect;
      for (final point in expected[page]) {
        expect(point[0], inInclusiveRange(rect.left, rect.right));
        expect(point[1], inInclusiveRange(rect.top, rect.bottom));
      }
      savedBounds.add(rect.toJson());
    }
    final directory = await Directory.systemTemp.createTemp('m2-crop-lines-');
    addTearDown(() => directory.delete(recursive: true));
    final output = File('${directory.path}/saved.pdf');
    final exported = await session.exportPdf();
    await output.writeAsBytes(exported);
    // Enable only for independent fixture inspection; normal CI logs stay concise.
    if (const bool.fromEnvironment('M2_EXPORT_FIXTURE_EVIDENCE')) {
      // Fixture-only evidence for independent parsing of saved PDF color/geometry.
      final encoded = base64Encode(exported);
      for (var index = 0; index < encoded.length; index += 1000) {
        debugPrintSynchronously(
            'M2_CONTENT_COPY $index ${encoded.substring(index, index + 1000 > encoded.length ? encoded.length : index + 1000)}');
      }
    }
    final reopened = await CPDFDocument.createInstance();
    addTearDown(reopened.close);
    expect(await reopened.open(output.path), CPDFDocumentError.success);
    final restored = sessionFor(reopened);
    for (var page = 0; page < 4; page++) {
      final line = (await restored.annotations.getPage(page)).single.annotation
          as CPDFLineAnnotation;
      expect(line.points, expected[page]);
      expect(line.content, 'M2 crop $page');
      expect(line.rect.toJson(), savedBounds[page]);
    }
  }, timeout: const Timeout(Duration(minutes: 3)));

  testWidgets('M2 cropped rotated creation and choice writes persist',
      (tester) async {
    final license =
        await CPDFFileUtil.extractAsset('assets/license_key_flutter.xml');
    expect(await ComPDFKit.initWithPath(license.path), true);
    final source =
        await CPDFFileUtil.extractAsset('assets/m2_rotated_crop_forms.pdf');
    final doc = await CPDFDocument.createInstance();
    addTearDown(doc.close);
    expect(await doc.open(source.path), CPDFDocumentError.success);
    final platform = Platform.isAndroid
        ? CPDFReaderPlatform.android
        : CPDFReaderPlatform.ios;
    CPDFDocumentSession sessionFor(CPDFDocument document) =>
        CPDFDocumentSession(CPDFNativeDocumentSessionBackend(document,
            platform: platform, isCurrent: () => true));
    final session = sessionFor(doc);
    final listBounds = <List<double>>[
      [80, 150, 280, 200],
      [500, 80, 550, 280],
      [200, 500, 400, 550],
      [150, 200, 200, 400]
    ];
    final savedBounds = <String, Map<String, dynamic>>{};
    for (var page = 0; page < 4; page++) {
      final fields = await session.forms.getPage(page);
      expect(fields, hasLength(2));
      final list =
          fields.singleWhere((f) => f.widget.title.startsWith('ListChoice'));
      final rect = list.widget.rect;
      expect([rect.left, rect.top, rect.right, rect.bottom], listBounds[page]);
      for (final field in fields) {
        final updated = await session.forms
            .updateValue(field, const CPDFDocumentFormValue.selection(1));
        expect(updated.selectedIndex, 1);
        expect(updated.widget.rect.toJson(), field.widget.rect.toJson());
        savedBounds[updated.widget.title] = updated.widget.rect.toJson();
      }
      final created = await session.annotations.createSquare(
          CPDFSquareAnnotation(
              page: page,
              content: 'M2 crop square $page',
              rect: const CPDFRectF(left: 60, top: 70, right: 160, bottom: 170),
              borderColor: const Color(0xFFFF0000),
              fillColor: const Color(0xFF00FF00),
              borderWidth: 2));
      final square = created.annotation.rect;
      // Border expansion is SDK-dependent, but the visible center must not move.
      expect((square.left + square.right) / 2, closeTo(110, 0.01));
      expect((square.top + square.bottom) / 2, closeTo(120, 0.01));
      savedBounds[created.annotation.content] = square.toJson();
      final note = await session.annotations.createNote(CPDFNoteAnnotation(
          page: page,
          content: 'M2 crop note $page',
          color: const Color(0xFFFF0000),
          rect: const CPDFRectF(left: 220, top: 80, right: 244, bottom: 104)));
      savedBounds[note.annotation.content] = note.annotation.rect.toJson();
    }
    final directory = await Directory.systemTemp.createTemp('m2-crop-forms-');
    addTearDown(() => directory.delete(recursive: true));
    final output = File('${directory.path}/saved.pdf');
    await output.writeAsBytes(await session.exportPdf());
    final reopened = await CPDFDocument.createInstance();
    addTearDown(reopened.close);
    expect(await reopened.open(output.path), CPDFDocumentError.success);
    final restored = sessionFor(reopened);
    for (var page = 0; page < 4; page++) {
      final fields = await restored.forms.getPage(page);
      expect(fields, hasLength(2));
      for (final field in fields) {
        expect(field.selectedIndex, 1);
        expect(field.widget.rect.toJson(), savedBounds[field.widget.title]);
      }
      final annotations = await restored.annotations.getPage(page);
      expect(annotations, hasLength(2));
      for (final value in annotations) {
        expect(value.annotation.rect.toJson(),
            savedBounds[value.annotation.content]);
      }
    }
  }, timeout: const Timeout(Duration(minutes: 3)));

  testWidgets('M2 choice value writes preserve distinct display/export options',
      (tester) async {
    final license =
        await CPDFFileUtil.extractAsset('assets/license_key_flutter.xml');
    expect(await ComPDFKit.initWithPath(license.path), true);
    final directory =
        await Directory.systemTemp.createTemp('m2-choice-values-');
    addTearDown(() => directory.delete(recursive: true));
    final source = File('${directory.path}/source.pdf');
    final asset = await rootBundle.load('assets/m2_choice_values.pdf');
    await source.writeAsBytes(
        asset.buffer.asUint8List(asset.offsetInBytes, asset.lengthInBytes));
    final doc = await CPDFDocument.createInstance();
    addTearDown(doc.close);
    expect(await doc.open(source.path), CPDFDocumentError.success);
    final platform = Platform.isAndroid
        ? CPDFReaderPlatform.android
        : CPDFReaderPlatform.ios;
    CPDFDocumentSession session(CPDFDocument current) =>
        CPDFDocumentSession(CPDFNativeDocumentSessionBackend(current,
            platform: platform, isCurrent: () => true));
    Future<void> verify(CPDFDocumentSession current,
        {int? selectedIndex}) async {
      final fields = await current.forms.getPage(0);
      expect(fields, hasLength(2));
      for (final field in fields) {
        expect(
            field.widget.toJson()['options'],
            [
              {'text': 'Shown A', 'value': 'export_a'},
              {'text': 'Shown B', 'value': 'export_b'},
            ],
            reason: field.widget.title);
        if (selectedIndex != null) {
          expect(field.selectedIndex, selectedIndex,
              reason: field.widget.title);
          expect(field.isValueKnown, true, reason: field.widget.title);
        }
      }
    }

    final current = session(doc);
    await verify(current);
    for (final field in await current.forms.getPage(0)) {
      await current.forms
          .updateValue(field, const CPDFDocumentFormValue.selection(1));
    }
    await verify(current, selectedIndex: 1);
    final output = File('${directory.path}/saved.pdf');
    await output.writeAsBytes(await current.exportPdf());
    await doc.close();
    for (var cycle = 0; cycle < 8; cycle++) {
      final reopened = await CPDFDocument.createInstance();
      addTearDown(reopened.close);
      expect(await reopened.open(output.path), CPDFDocumentError.success);
      final restored = session(reopened);
      final modified = await restored.hasChanges();
      for (var query = 0; query < 6; query++) {
        await verify(restored, selectedIndex: 1);
      }
      expect(await restored.hasChanges(), modified,
          reason: 'Field value reads must not dirty the document.');
      await reopened.close();
    }
  }, timeout: const Timeout(Duration(minutes: 3)));

  testWidgets('M2 native read-only field metadata rejects value writes',
      (tester) async {
    final license =
        await CPDFFileUtil.extractAsset('assets/license_key_flutter.xml');
    expect(await ComPDFKit.initWithPath(license.path), true);
    final directory = await Directory.systemTemp.createTemp('m2-flags-');
    addTearDown(() => directory.delete(recursive: true));
    final source = File('${directory.path}/flags.pdf');
    await source.writeAsBytes(_readOnlyFieldPdf());
    final doc = await CPDFDocument.createInstance();
    addTearDown(doc.close);
    expect(await doc.open(source.path), CPDFDocumentError.success);
    final platform = Platform.isAndroid
        ? CPDFReaderPlatform.android
        : CPDFReaderPlatform.ios;
    final session = CPDFDocumentSession(CPDFNativeDocumentSessionBackend(doc,
        platform: platform, isCurrent: () => true));
    final field = (await session.forms.getPage(0)).single;
    expect(field.widget.title, 'LockedRequired');
    expect(field.isReadOnly, true);
    expect(field.widget.isReadOnly, true);
    expect(field.isRequired, Platform.isAndroid ? true : null);
    await expectLater(
        session.forms
            .updateValue(field, const CPDFDocumentFormValue.text('Blocked')),
        throwsA(isA<CPDFReaderException>()
            .having((e) => e.code, 'code', 'permission_denied')));
    final output = File('${directory.path}/saved.pdf');
    await output.writeAsBytes(await session.exportPdf());
    await doc.close();
    final reopened = await CPDFDocument.createInstance();
    addTearDown(reopened.close);
    expect(await reopened.open(output.path), CPDFDocumentError.success);
    final restored = CPDFDocumentSession(CPDFNativeDocumentSessionBackend(
        reopened,
        platform: platform,
        isCurrent: () => true));
    final saved = (await restored.forms.getPage(0)).single;
    expect(saved.isReadOnly, true);
    expect(saved.isRequired, Platform.isAndroid ? true : null);
    expect(saved.widget.toJson()['text'], 'Original');
  }, timeout: const Timeout(Duration(minutes: 3)));

  testWidgets(
      'M2 export copy retains source, dirty state and issued field handles',
      (tester) async {
    final license =
        await CPDFFileUtil.extractAsset('assets/license_key_flutter.xml');
    expect(await ComPDFKit.initWithPath(license.path), true);
    final directory = await Directory.systemTemp.createTemp('m2-copy-');
    addTearDown(() => directory.delete(recursive: true));
    final source = File('${directory.path}/source.pdf');
    final original = _readOnlyFieldPdf(readOnly: false);
    await source.writeAsBytes(original);
    final doc = await CPDFDocument.createInstance();
    addTearDown(doc.close);
    expect(await doc.open(source.path), CPDFDocumentError.success);
    final platform = Platform.isAndroid
        ? CPDFReaderPlatform.android
        : CPDFReaderPlatform.ios;
    final session = CPDFDocumentSession(CPDFNativeDocumentSessionBackend(doc,
        platform: platform, isCurrent: () => true));
    var field = (await session.forms.getPage(0)).single;
    field = await session.forms
        .updateValue(field, const CPDFDocumentFormValue.text('Pending copy'));
    expect(await session.hasChanges(), true);
    expect(await doc.saveCopy(source.path), false);
    for (var copy = 0; copy < 2; copy++) {
      expect(await session.exportPdf(), isNotEmpty);
      expect(session.isCurrent, true);
      expect(await session.hasChanges(), true);
      expect(listEquals(await source.readAsBytes(), original), true);
      final retained = (await session.forms.getPage(0)).single;
      expect(retained.widget.uuid, field.widget.uuid);
      expect(retained.widget.toJson()['text'], 'Pending copy');
    }
    final changed = await session.forms
        .updateValue(field, const CPDFDocumentFormValue.text('After export'));
    expect(changed.widget.toJson()['text'], 'After export');
    await session.save();
    expect(await session.hasChanges(), false);
    expect((await session.forms.getPage(0)).single.widget.toJson()['text'],
        'After export');
  }, timeout: const Timeout(Duration(minutes: 3)));

  testWidgets('M2 reports distinct creation and modification availability',
      (tester) async {
    final license =
        await CPDFFileUtil.extractAsset('assets/license_key_flutter.xml');
    expect(await ComPDFKit.initWithPath(license.path), true);
    for (final creationDate in [
      'D:20200102030405Z',
      "D:20200102083405+05'30'",
      "D:20200101233405-03'30'",
    ]) {
      final directory = await Directory.systemTemp.createTemp('m2-time-');
      addTearDown(() => directory.delete(recursive: true));
      final source = File('${directory.path}/source.pdf');
      final asset = await rootBundle.load('pdfs/PDF_Document.pdf');
      await source.writeAsBytes(
          asset.buffer.asUint8List(asset.offsetInBytes, asset.lengthInBytes));
      final doc = await CPDFDocument.createInstance();
      addTearDown(doc.close);
      expect(await doc.open(source.path), CPDFDocumentError.success);
      final platform = Platform.isAndroid
          ? CPDFReaderPlatform.android
          : CPDFReaderPlatform.ios;
      CPDFDocumentSession session(CPDFDocument current) =>
          CPDFDocumentSession(CPDFNativeDocumentSessionBackend(current,
              platform: platform, isCurrent: () => true));
      final xml =
          (await rootBundle.loadString('assets/m2_web_annotations.xfdf'))
              .replaceAll('creationdate="D:20261013195333+08\'00\'"',
                  'creationdate="$creationDate"');
      expect(xml, contains('creationdate="$creationDate"'));
      await session(doc).xfdf.import(xml);
      Future<void> verify(CPDFDocumentSession current) async {
        final note = (await current.annotations.getPage(0)).singleWhere(
            (value) => value.annotation.content == 'M2 XFDF audit');
        expect(note.annotation.createDate?.toUtc(),
            Platform.isIOS ? null : DateTime.utc(2020, 1, 2, 3, 4, 5));
        expect(note.annotation.modifyDate?.toUtc(),
            DateTime.utc(2026, 10, 13, 11, 53, 33));
      }

      final current = session(doc);
      await verify(current);
      final output = File('${directory.path}/saved.pdf');
      await output.writeAsBytes(await current.exportPdf());
      await doc.close();
      final reopened = await CPDFDocument.createInstance();
      addTearDown(reopened.close);
      expect(await reopened.open(output.path), CPDFDocumentError.success);
      await verify(session(reopened));
    }
  }, timeout: const Timeout(Duration(minutes: 3)));

  testWidgets(
      'M2 imports three SDK XFDF dialects and preserves note/reply fields',
      (tester) async {
    final license =
        await CPDFFileUtil.extractAsset('assets/license_key_flutter.xml');
    expect(await ComPDFKit.initWithPath(license.path), true);
    for (final origin in ['web', 'android', 'ios']) {
      final directory = await Directory.systemTemp.createTemp('m2-cross-xfdf-');
      addTearDown(() => directory.delete(recursive: true));
      final source = File('${directory.path}/source.pdf');
      final asset = await rootBundle.load('pdfs/PDF_Document.pdf');
      await source.writeAsBytes(
          asset.buffer.asUint8List(asset.offsetInBytes, asset.lengthInBytes));
      final doc = await CPDFDocument.createInstance();
      addTearDown(doc.close);
      expect(await doc.open(source.path), CPDFDocumentError.success);
      final platform = Platform.isAndroid
          ? CPDFReaderPlatform.android
          : CPDFReaderPlatform.ios;
      final session = CPDFDocumentSession(CPDFNativeDocumentSessionBackend(doc,
          platform: platform, isCurrent: () => true));
      await session.xfdf.import(
          await rootBundle.loadString('assets/m2_${origin}_annotations.xfdf'));
      await verifyM2XfdfExchange(session,
          creationTimeKnown: !Platform.isIOS, modificationTimeKnown: true);
      // Opt-in capture keeps the actual SDK dialect available after test cleanup.
      final xml = await session.xfdf.export();
      expect(xml, contains('073f6b34-c0e1-4fed-a3e4-528e2f5b6d50'));
      if (origin == 'web' && const bool.fromEnvironment('M2_CAPTURE_XFDF')) {
        final encoded = base64Encode(gzip.encode(utf8.encode(xml)));
        final count = (encoded.length / 700).ceil();
        for (var index = 0; index < count; index++) {
          final end = (index + 1) * 700;
          debugPrintSynchronously('M2_XFDF_CAPTURE $index/$count '
              '${encoded.substring(index * 700, end < encoded.length ? end : encoded.length)}');
        }
      }
      final output = File('${directory.path}/saved.pdf');
      await output.writeAsBytes(await session.exportPdf());
      await doc.close();
      final reopened = await CPDFDocument.createInstance();
      addTearDown(reopened.close);
      expect(await reopened.open(output.path), CPDFDocumentError.success);
      await verifyM2XfdfExchange(
          CPDFDocumentSession(CPDFNativeDocumentSessionBackend(reopened,
              platform: platform, isCurrent: () => true)),
          creationTimeKnown: !Platform.isIOS,
          modificationTimeKnown: true);
    }
  }, timeout: const Timeout(Duration(minutes: 3)));

  testWidgets('M2 annotation XFDF restores a note and reply after deletion',
      (tester) async {
    final license =
        await CPDFFileUtil.extractAsset('assets/license_key_flutter.xml');
    expect(await ComPDFKit.initWithPath(license.path), true);
    final directory = await Directory.systemTemp.createTemp('m2-xfdf-');
    addTearDown(() => directory.delete(recursive: true));
    final source = File('${directory.path}/source.pdf');
    final asset = await rootBundle.load('pdfs/PDF_Document.pdf');
    await source.writeAsBytes(
        asset.buffer.asUint8List(asset.offsetInBytes, asset.lengthInBytes));
    final doc = await CPDFDocument.createInstance();
    addTearDown(doc.close);
    expect(await doc.open(source.path), CPDFDocumentError.success);
    final platform = Platform.isAndroid
        ? CPDFReaderPlatform.android
        : CPDFReaderPlatform.ios;
    final session = CPDFDocumentSession(CPDFNativeDocumentSessionBackend(doc,
        platform: platform, isCurrent: () => true));
    final parent = await session.annotations.createNote(CPDFNoteAnnotation(
        page: 0,
        content: 'M2 XFDF roundtrip parent',
        color: const Color(0xFFFF0000),
        rect: const CPDFRectF(left: 100, top: 100, right: 124, bottom: 124)));
    final reply = await session.annotations
        .addReply(parent, 'M2 XFDF roundtrip reply', author: 'Reviewer');
    final xml = await session.xfdf.export();
    expect(xml, contains('M2 XFDF roundtrip parent'));
    expect(xml, contains('M2 XFDF roundtrip reply'));
    await session.annotations.deleteReply(reply);
    await session.annotations.delete(parent);
    await session.xfdf.import(xml);
    final restored = (await session.annotations.getPage(0)).singleWhere(
        (value) => value.annotation.content == 'M2 XFDF roundtrip parent');
    final replies = await session.annotations.getReplies(restored);
    expect(replies, hasLength(1));
    expect(replies.single.content, 'M2 XFDF roundtrip reply');
    expect(replies.single.author, 'Reviewer');
    final output = File('${directory.path}/saved.pdf');
    await output.writeAsBytes(await session.exportPdf());
    await doc.close();
    final reopened = await CPDFDocument.createInstance();
    addTearDown(reopened.close);
    expect(await reopened.open(output.path), CPDFDocumentError.success);
    final saved = CPDFDocumentSession(CPDFNativeDocumentSessionBackend(reopened,
        platform: platform, isCurrent: () => true));
    final savedParent = (await saved.annotations.getPage(0)).singleWhere(
        (value) => value.annotation.content == 'M2 XFDF roundtrip parent');
    final savedReplies = await saved.annotations.getReplies(savedParent);
    expect(savedReplies, hasLength(1));
    expect(savedReplies.single.content, 'M2 XFDF roundtrip reply');
  }, timeout: const Timeout(Duration(minutes: 3)));

  testWidgets('M2 document session persists annotations and replies',
      (tester) async {
    final license =
        await CPDFFileUtil.extractAsset('assets/license_key_flutter.xml');
    expect(await ComPDFKit.initWithPath(license.path), true,
        reason: 'Valid native SDK license required.');
    final directory = await Directory.systemTemp.createTemp('m2-persistence-');
    addTearDown(() async {
      await directory.delete(recursive: true);
    });
    final asset = await rootBundle.load('pdfs/PDF_Document.pdf');
    final source = File('${directory.path}/source.pdf');
    await source.writeAsBytes(
        asset.buffer.asUint8List(asset.offsetInBytes, asset.lengthInBytes));
    final platform = Platform.isAndroid
        ? CPDFReaderPlatform.android
        : CPDFReaderPlatform.ios;
    final doc = await CPDFDocument.createInstance();
    addTearDown(() async {
      if (doc.isValid) {
        await doc.close();
      }
    });
    expect(await doc.open(source.path), CPDFDocumentError.success);
    var current = true;
    final session = CPDFDocumentSession(CPDFNativeDocumentSessionBackend(doc,
        platform: platform, isCurrent: () => current));
    final note = await session.annotations.createNote(CPDFNoteAnnotation(
        page: 0,
        content: 'M2 note',
        color: const Color(0xFFFF0000),
        rect: const CPDFRectF(left: 100, top: 100, right: 124, bottom: 124)));
    final updated =
        await session.annotations.updateContent(note, 'M2 updated note');
    final reply = await session.annotations
        .addReply(updated, 'M2 reply', author: 'Reviewer');
    await session.annotations.updateReply(reply, 'M2 updated reply');
    final square = await session.annotations.createSquare(CPDFSquareAnnotation(
        page: 0,
        content: 'M2 square',
        rect: const CPDFRectF(left: 50, top: 80, right: 150, bottom: 180),
        borderColor: const Color(0xFFFF0000),
        fillColor: const Color(0xFF00FF00),
        borderWidth: 3));
    final styled = await session.annotations.updateShapeStyle(
        square,
        const CPDFDocumentShapeStyle(
            borderColor: Color(0xFF0000FF),
            fillColor: Color(0xFFFFFF00),
            borderWidth: 5,
            borderAlpha: 192,
            fillAlpha: 128));
    await session.annotations.createCircle(CPDFCircleAnnotation(
        page: 0,
        content: 'M2 circle',
        rect: const CPDFRectF(left: 200, top: 80, right: 300, bottom: 180),
        borderColor: const Color(0xFF0000FF),
        fillColor: const Color(0xFFFFFF00),
        borderWidth: 3));
    await session.annotations.createFreeText(CPDFFreeTextAnnotation(
        title: '',
        page: 0,
        uuid: '',
        content: 'M2 text',
        rect: const CPDFRectF(left: 80, top: 200, right: 300, bottom: 260),
        textAttribute: CPDFTextAttribute(
            color: const Color(0xFF0000FF),
            familyName: 'Helvetica',
            styleName: 'Regular',
            fontSize: 18),
        alpha: 192,
        alignment: CPDFAlignment.center));
    expect(await session.hasChanges(), true);
    final bytes = await session.exportPdf();
    expect(bytes, isNotEmpty);
    final output = File('${directory.path}/exported.pdf');
    await output.writeAsBytes(bytes);
    current = false;
    await doc.close();
    expect(session.isCurrent, false);
    await expectLater(
        session.hasChanges(), throwsA(isA<CPDFReaderException>()));
    final reopened = await CPDFDocument.createInstance();
    addTearDown(() async {
      await reopened.close();
    });
    expect(await reopened.open(output.path), CPDFDocumentError.success);
    final restored = CPDFDocumentSession(CPDFNativeDocumentSessionBackend(
        reopened,
        platform: platform,
        isCurrent: () => true));
    final values = await restored.annotations.getPage(0);
    CPDFDocumentAnnotation find(String content) =>
        values.singleWhere((v) => v.annotation.content == content);
    final savedNote = find('M2 updated note');
    final replies = await restored.annotations.getReplies(savedNote);
    final savedReply =
        replies.singleWhere((r) => r.content == 'M2 updated reply');
    expect(savedReply.parentId, savedNote.annotation.uuid);
    final savedSquare = find('M2 square').annotation as CPDFSquareAnnotation;
    expect(savedSquare.borderWidth, 5);
    expect(savedSquare.borderAlpha, closeTo(192, 1));
    expect(savedSquare.fillAlpha, closeTo(128, 1));
    // Native SDKs may expand outer bounds when a border is attached.
    // Verify persistence against returned geometry, not a fabricated echo.
    final beforeSave = styled.annotation.rect;
    expect(savedSquare.rect.left, closeTo(beforeSave.left, 0.01));
    expect(savedSquare.rect.top, closeTo(beforeSave.top, 0.01));
    expect(savedSquare.rect.right, closeTo(beforeSave.right, 0.01));
    expect(savedSquare.rect.bottom, closeTo(beforeSave.bottom, 0.01));
    expect(savedSquare.rect.bottom, greaterThan(savedSquare.rect.top));
    expect(find('M2 circle').annotation, isA<CPDFCircleAnnotation>());
    final text = find('M2 text').annotation as CPDFFreeTextAnnotation;
    expect(text.textAttribute.fontSize, closeTo(18, 0.01));
    expect(text.alignment, CPDFAlignment.center);
    expect(text.textAttribute.color, const Color(0xFF0000FF));
    await restored.annotations.deleteReply(savedReply);
    expect(await restored.annotations.getReplies(savedNote), isEmpty);
    expect(
        (await restored.annotations.getPage(0))
            .where((v) => v.annotation.content == 'M2 updated note'),
        hasLength(1));
  }, timeout: const Timeout(Duration(minutes: 3)));
  testWidgets('M2 form snapshots retain canonical bounds after export/reopen',
      (tester) async {
    final license =
        await CPDFFileUtil.extractAsset('assets/license_key_flutter.xml');
    expect(await ComPDFKit.initWithPath(license.path), true);
    final directory = await Directory.systemTemp.createTemp('m2-forms-');
    addTearDown(() async {
      await directory.delete(recursive: true);
    });
    final asset = await rootBundle.load('pdfs/annot_test.pdf');
    final source = File('${directory.path}/forms.pdf');
    await source.writeAsBytes(
        asset.buffer.asUint8List(asset.offsetInBytes, asset.lengthInBytes));
    final platform = Platform.isAndroid
        ? CPDFReaderPlatform.android
        : CPDFReaderPlatform.ios;
    final doc = await CPDFDocument.createInstance();
    addTearDown(() async {
      if (doc.isValid) {
        await doc.close();
      }
    });
    expect(await doc.open(source.path), CPDFDocumentError.success);
    final session = CPDFDocumentSession(CPDFNativeDocumentSessionBackend(doc,
        platform: platform, isCurrent: () => true));
    final before = <CPDFDocumentForm>[];
    for (var page = 0; page < await doc.getPageCount(); page++) {
      before.addAll(await session.forms.getPage(page));
    }
    expect(before, hasLength(7));
    final valuesToWrite = <String, CPDFDocumentFormValue>{
      'textField': const CPDFDocumentFormValue.text('M2 saved field value'),
      'checkBox': const CPDFDocumentFormValue.checked(true),
      'radioButton': const CPDFDocumentFormValue.checked(true),
      'listBox': const CPDFDocumentFormValue.selection(1),
      'comboBox': const CPDFDocumentFormValue.selection(1),
    };
    for (final field in before) {
      final value = valuesToWrite[field.widget.type.name];
      if (value != null) {
        await session.forms.updateValue(field, value);
      }
    }

    for (final field in before) {
      expect(field.widget.rect.bottom, greaterThan(field.widget.rect.top));
      expect(field.widget.rect.right, greaterThan(field.widget.rect.left));
    }
    final originalBytes = await source.readAsBytes();
    expect(await doc.saveCopy(source.path), false,
        reason: 'A copy must reject overwriting the open source.');
    final current = await session.forms.getPage(1);
    final wasModified = await session.hasChanges();
    final output = File('${directory.path}/reopened.pdf');
    await output.writeAsBytes(await session.exportPdf());
    expect(session.isCurrent, true);
    expect(listEquals(await source.readAsBytes(), originalBytes), true,
        reason: 'Export must not overwrite the open source.');
    expect(await session.hasChanges(), wasModified,
        reason: 'Export must retain the current modification state.');
    final retained = await session.forms.getPage(1);
    for (final field in current) {
      final same =
          retained.singleWhere((v) => v.widget.title == field.widget.title);
      expect(same.widget.uuid, field.widget.uuid,
          reason: 'Export must retain the current field identity.');
      expect(same.widget.toJson(), field.widget.toJson(),
          reason: 'Export must retain pending field edits.');
    }
    await doc.close();
    final reopened = await CPDFDocument.createInstance();
    addTearDown(() async {
      await reopened.close();
    });
    expect(await reopened.open(output.path), CPDFDocumentError.success);
    final restored = CPDFDocumentSession(CPDFNativeDocumentSessionBackend(
        reopened,
        platform: platform,
        isCurrent: () => true));
    final after = <CPDFDocumentForm>[];
    for (var page = 0; page < await reopened.getPageCount(); page++) {
      after.addAll(await restored.forms.getPage(page));
    }
    expect(after, hasLength(before.length));
    for (final field in before) {
      final saved = after.singleWhere((v) =>
          v.widget.title == field.widget.title && v.rawType == field.rawType);
      final value = valuesToWrite[field.widget.type.name];
      final json = saved.widget.toJson();
      switch (value) {
        case CPDFDocumentTextValue():
          expect(json['text'], value.text);
        case CPDFDocumentCheckValue():
          expect(json['isChecked'], value.checked);
        case CPDFDocumentChoiceValue():
          expect(saved.selectedIndex, value.index,
              reason: '${field.rawType} ${field.widget.title} saved selection');
        case null:
          break;
      }
      expect(saved.widget.rect.left, closeTo(field.widget.rect.left, 0.01));
      expect(saved.widget.rect.top, closeTo(field.widget.rect.top, 0.01));
      expect(saved.widget.rect.right, closeTo(field.widget.rect.right, 0.01));
      expect(saved.widget.rect.bottom, closeTo(field.widget.rect.bottom, 0.01));
    }
  }, timeout: const Timeout(Duration(minutes: 3)));
  testWidgets('M2 same native instance replacement expires its old session',
      (tester) async {
    final license =
        await CPDFFileUtil.extractAsset('assets/license_key_flutter.xml');
    expect(await ComPDFKit.initWithPath(license.path), true);
    final first = await CPDFFileUtil.extractAsset('pdfs/PDF_Document.pdf');
    final second = await CPDFFileUtil.extractAsset('pdfs/annot_test.pdf');
    final doc = await CPDFDocument.createInstance();
    addTearDown(() async {
      await doc.close();
    });
    expect(await doc.open(first.path), CPDFDocumentError.success);
    final platform = Platform.isAndroid
        ? CPDFReaderPlatform.android
        : CPDFReaderPlatform.ios;
    final old = CPDFDocumentSession(CPDFNativeDocumentSessionBackend(doc,
        platform: platform, isCurrent: () => true));
    expect(await doc.getPageCount(), 9);
    expect(await doc.open(second.path), CPDFDocumentError.success);
    expect(old.isCurrent, false);
    await expectLater(old.exportPdf(), throwsA(isA<CPDFReaderException>()));
    final fresh = CPDFDocumentSession(CPDFNativeDocumentSessionBackend(doc,
        platform: platform, isCurrent: () => true));
    expect(fresh.isCurrent, true);
    expect(await doc.getPageCount(), 2);
    expect(await fresh.forms.getPage(1), hasLength(7));
  }, timeout: const Timeout(Duration(minutes: 3)));
}

// A small deterministic text field PDF with optional ReadOnly/Required flags.
// Offsets are computed from ASCII bytes so the fixture has a valid xref table.
List<int> _readOnlyFieldPdf({bool readOnly = true}) {
  final objects = [
    '<< /Type /Catalog /Pages 2 0 R /AcroForm 5 0 R >>',
    '<< /Type /Pages /Kids [3 0 R] /Count 1 >>',
    '<< /Type /Page /Parent 2 0 R /MediaBox [0 0 612 792] /Resources << /Font << /Helv 6 0 R >> >> /Annots [4 0 R] >>',
    '<< /Type /Annot /Subtype /Widget /FT /Tx /T (LockedRequired) /V (Original) /Ff ${readOnly ? 3 : 0} /F 4 /Rect [72 700 240 730] /P 3 0 R /DA (/Helv 12 Tf 0 g) >>',
    '<< /Fields [4 0 R] /DR << /Font << /Helv 6 0 R >> >> /DA (/Helv 12 Tf 0 g) /NeedAppearances true >>',
    '<< /Type /Font /Subtype /Type1 /BaseFont /Helvetica >>',
  ];
  var pdf = '%PDF-1.4\n';
  final offsets = <int>[0];
  for (var i = 0; i < objects.length; i++) {
    offsets.add(ascii.encode(pdf).length);
    pdf += '${i + 1} 0 obj\n${objects[i]}\nendobj\n';
  }
  final xref = ascii.encode(pdf).length;
  pdf += 'xref\n0 ${objects.length + 1}\n0000000000 65535 f \n';
  for (final offset in offsets.skip(1)) {
    pdf += '${offset.toString().padLeft(10, '0')} 00000 n \n';
  }
  pdf +=
      'trailer\n<< /Size ${objects.length + 1} /Root 1 0 R >>\nstartxref\n$xref\n%%EOF\n';
  return ascii.encode(pdf);
}
