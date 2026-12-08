// Copyright © 2014-2026 PDF Technologies, Inc. All Rights Reserved.
//
// THIS SOURCE CODE AND ANY ACCOMPANYING DOCUMENTATION ARE PROTECTED BY INTERNATIONAL COPYRIGHT LAW
// AND MAY NOT BE RESOLD OR REDISTRIBUTED. USAGE IS BOUND TO THE ComPDFKit LICENSE AGREEMENT.
// UNAUTHORIZED REPRODUCTION OR DISTRIBUTION IS SUBJECT TO CIVIL AND CRIMINAL PENALTIES.
// This notice may not be removed from this file.

// Exercises the MethodChannel contract (#73) against the real Android and iOS
// handlers: argument decoding, INVALID_ARGUMENT errors and the remove_edit_area
// page checks.
//
// Usage: flutter test integration_test/compdfkit_channel_contract_integration_test.dart -d <deviceId>

import 'dart:async';
import 'dart:io';

import 'package:compdfkit_flutter/compdfkit.dart';
import 'package:compdfkit_flutter/configuration/cpdf_configuration.dart';
import 'package:compdfkit_flutter/configuration/cpdf_options.dart';
import 'package:compdfkit_flutter/document/cpdf_document.dart';
import 'package:compdfkit_flutter/edit/cpdf_edit_area.dart';
import 'package:compdfkit_flutter/util/cpdf_file_util.dart';
import 'package:compdfkit_flutter/widgets/cpdf_reader_widget.dart';
import 'package:compdfkit_flutter/widgets/cpdf_reader_widget_controller.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';

const MethodChannel _sdkChannel = MethodChannel('com.compdfkit.flutter.plugin');

Future<void> _initializeSdk() async {
  final licenseFile =
      await CPDFFileUtil.extractAsset('assets/license_key_flutter.xml');
  final ok = await ComPDFKit.initWithPath(licenseFile.path);
  if (!ok) {
    fail('ComPDFKit SDK initialization failed (license: ${licenseFile.path}).');
  }
}

/// Matches a [PlatformException] with the contract's INVALID_ARGUMENT code.
final Matcher _invalidArgument = isA<PlatformException>()
    .having((e) => e.code, 'code', 'INVALID_ARGUMENT')
    .having((e) => e.message, 'message', isNotEmpty);

/// Opens `pdfs/annot_test.pdf` in a reader and returns its controller.
Future<CPDFReaderWidgetController> _pumpReader(WidgetTester tester) async {
  final file = await CPDFFileUtil.extractAsset('pdfs/annot_test.pdf');
  final completer = Completer<CPDFReaderWidgetController>();
  await tester.pumpWidget(
    MaterialApp(
      home: Scaffold(
        body: CPDFReaderWidget(
          document: file.path,
          configuration: CPDFConfiguration(),
          onCreated: completer.complete,
        ),
      ),
    ),
  );
  await tester.pump();
  final controller = await completer.future.timeout(
    const Duration(seconds: 20),
    onTimeout: () => fail('onCreated callback did not fire'),
  );
  await controller.ready.timeout(const Duration(seconds: 20));
  return controller;
}

/// Finds the platform view id of the mounted reader. Platform view ids are not
/// exposed publicly, so probe the reader's document channel for the id whose
/// page count matches [document].
Future<int> _readerViewId(CPDFDocument document) async {
  final expected = await document.getPageCount();
  for (var id = 0; id < 64; id++) {
    final channel = MethodChannel('com.compdfkit.flutter.document_$id');
    try {
      final count = await channel
          .invokeMethod<int>('get_page_count')
          .timeout(const Duration(milliseconds: 500));
      if (count == expected) {
        return id;
      }
    } on MissingPluginException {
      continue;
    } on TimeoutException {
      continue;
    }
  }
  fail('Could not find the reader view id');
}

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(_initializeSdk);

  group('SDK channel', () {
    testWidgets('migrated SDK calls still return values', (tester) async {
      expect(await ComPDFKit.getVersionCode(), isNotEmpty);
      expect(await ComPDFKit.getSDKBuildTag(), isNotEmpty);
      expect((await ComPDFKit.getTemporaryDirectory()).path, isNotEmpty);
    });

    testWidgets('a call missing a required key reports INVALID_ARGUMENT',
        (tester) async {
      await expectLater(
        _sdkChannel.invokeMethod('init_sdk', <String, dynamic>{}),
        throwsA(_invalidArgument),
      );
      // init_sdk is a map call, so a bare value is rejected.
      await expectLater(
        _sdkChannel.invokeMethod('init_sdk', 'not-a-map'),
        throwsA(_invalidArgument),
      );
    });
  });

  group('Document channel', () {
    late CPDFDocument document;

    setUp(() async {
      final file = await CPDFFileUtil.extractAsset('pdfs/annot_test.pdf');
      document = await CPDFDocument.createInstance();
      expect(await document.open(file.path), CPDFDocumentError.success);
    });

    tearDown(() => document.close());

    testWidgets('getPageSize reads page_index on every page', (tester) async {
      final count = await document.getPageCount();
      expect(count, greaterThan(0));
      for (var i = 0; i < count; i++) {
        final size = await document.getPageSize(i);
        expect(size.width, greaterThan(0), reason: 'page $i');
        expect(size.height, greaterThan(0), reason: 'page $i');
      }
    });

    testWidgets('renderPage returns PNG and JPEG bytes', (tester) async {
      final png =
          await document.renderPage(pageIndex: 0, width: 200, height: 280);
      expect(png.sublist(0, 4), <int>[0x89, 0x50, 0x4E, 0x47]);
      final jpeg = await document.renderPage(
        pageIndex: 0,
        width: 200,
        height: 280,
        compression: CPDFPageCompression.jpeg,
      );
      expect(jpeg.sublist(0, 2), <int>[0xFF, 0xD8]);
    });

    testWidgets('getOptimizeOptions still decodes after the migration',
        (tester) async {
      final options = await document.getOptimizeOptions();
      expect(options.toJson(), isNotEmpty);
    });
  });

  group('Reader document channel', () {
    testWidgets('raw calls are checked against the contract', (tester) async {
      final controller = await _pumpReader(tester);
      final document = controller.document;
      addTearDown(document.close);
      final channel = MethodChannel(
          'com.compdfkit.flutter.document_${await _readerViewId(document)}');

      // Legacy shapes that used to fall back to page 0 are now rejected.
      await expectLater(
          channel.invokeMethod('get_page_size', 0), throwsA(_invalidArgument));
      await expectLater(
          channel.invokeMethod('get_page_size', <String, dynamic>{'page': 0}),
          throwsA(_invalidArgument));
      final size = await channel.invokeMethod<Map>(
          'get_page_size', <String, dynamic>{'page_index': 0});
      expect(size?['width'], greaterThan(0));

      // jpeg_quality is an optional key: sending it must not be rejected.
      final bytes = await channel.invokeMethod<Uint8List>('render_page', {
        'page_index': 0,
        'width': 120,
        'height': 160,
        'background_color': '#FFFFFF',
        'draw_annot': true,
        'draw_form': true,
        'compression': 'jpeg',
        'jpeg_quality': 60,
      });
      expect(bytes, isNotEmpty);
    });

    testWidgets('removeEditArea validates the page before touching the view',
        (tester) async {
      final controller = await _pumpReader(tester);
      final document = controller.document;
      addTearDown(document.close);
      final pageCount = await document.getPageCount();
      await controller.setPreviewMode(CPDFViewMode.contentEditor);
      await tester.pump(const Duration(milliseconds: 500));

      for (final page in <int>[-1, pageCount, 4294967296, -4294967296]) {
        await expectLater(
          document.removeEditArea(CPDFEditArea(
              type: CPDFEditAreaType.text, uuid: 'missing', page: page)),
          throwsA(_invalidArgument),
          reason: 'page $page',
        );
      }

      // A valid page with no matching selection is not an error. The reply
      // differs by platform and is recorded in the contract notes:
      // Android replies true, iOS replies false.
      final removed = await document.removeEditArea(const CPDFEditArea(
          type: CPDFEditAreaType.text, uuid: 'missing', page: 0));
      expect(removed, Platform.isAndroid ? isTrue : isFalse);
    });
  });
}
