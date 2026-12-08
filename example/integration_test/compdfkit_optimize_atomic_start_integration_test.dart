// Copyright © 2014-2026 PDF Technologies, Inc. All Rights Reserved.
//
// THIS SOURCE CODE AND ANY ACCOMPANYING DOCUMENTATION ARE PROTECTED BY INTERNATIONAL COPYRIGHT LAW
// AND MAY NOT BE RESOLD OR REDISTRIBUTED. USAGE IS BOUND TO THE ComPDFKit LICENSE AGREEMENT.
// UNAUTHORIZED REPRODUCTION OR DISTRIBUTION IS SUBJECT TO CIVIL AND CRIMINAL PENALTIES.
// This notice may not be removed from this file.

// Integration test: run on an Android/iOS device.
// Usage: flutter test integration_test/compdfkit_optimize_atomic_start_integration_test.dart -d <deviceId>
//
// Covers the start without options (atomic start, default_options fallback)
// and the unknown native flag bits, against the real native SDK.

import 'dart:async';
import 'dart:io';

import 'package:compdfkit_flutter/compdfkit.dart';
import 'package:compdfkit_flutter/configuration/cpdf_options.dart';
import 'package:compdfkit_flutter/document/cpdf_document.dart';
import 'package:compdfkit_flutter/util/cpdf_file_util.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  late String sourcePath;
  late String outputDirectory;

  setUpAll(() async {
    final licenseFile =
        await CPDFFileUtil.extractAsset('assets/license_key_flutter.xml');
    expect(await ComPDFKit.initWithPath(licenseFile.path), isTrue);
    sourcePath = (await CPDFFileUtil.extractAsset('pdfs/annot_test.pdf')).path;
    final temp = await ComPDFKit.getTemporaryDirectory();
    final directory = Directory('${temp.path}/optimize_atomic');
    if (directory.existsSync()) {
      directory.deleteSync(recursive: true);
    }
    directory.createSync(recursive: true);
    outputDirectory = directory.path;
  });

  Future<CPDFDocument> openDocument() async {
    final document = await CPDFDocument.createInstance();
    addTearDown(document.close);
    expect(await document.open(sourcePath), CPDFDocumentError.success);
    return document;
  }

  testWidgets('a start without options writes the same copy as the defaults',
      timeout: const Timeout(Duration(minutes: 3)), (tester) async {
    final document = await openDocument();
    final pageCount = await document.getPageCount();
    final withoutOptions = '$outputDirectory/no_options.pdf';
    final withDefaults = '$outputDirectory/defaults.pdf';
    final progress = <int>[];

    final first =
        await document.optimizeToFile(withoutOptions, onProgress: progress.add);
    final second = await document.optimizeToFile(withDefaults,
        options: const CPDFOptimizeOptions());

    debugPrint('[atomic] no options: $first, '
        '${File(withoutOptions).lengthSync()} bytes, '
        'progress ${progress.length} events');
    debugPrint('[atomic] defaults  : $second, '
        '${File(withDefaults).lengthSync()} bytes');
    expect(first.ok, isTrue);
    expect(first.pagesProcessed, pageCount);
    expect(progress, isNotEmpty);
    expect(progress.last, pageCount - 1);
    expect(second.ok, isTrue);
    expect(File(withoutOptions).lengthSync(), greaterThan(0));
    expect(
        (File(withoutOptions).lengthSync() - File(withDefaults).lengthSync())
            .abs(),
        lessThan(File(withDefaults).lengthSync() * 0.05),
        reason: 'the native default options and the contract defaults should '
            'give (nearly) the same output');
    expect(await document.getPageCount(), pageCount);
  });

  testWidgets('a cancel right after a start without options reaches the run',
      timeout: const Timeout(Duration(minutes: 3)), (tester) async {
    final document = await openDocument();
    final outputPath = '$outputDirectory/cancel_now.pdf';

    // No await between the start and the cancel: before the fix the snapshot
    // read let the cancel reach native first, where it was a no-op.
    final pending = document.optimizeToFile(outputPath);
    unawaited(document.cancelOptimize());

    Object? outcome;
    try {
      outcome = await pending;
    } on CPDFOptimizeException catch (e) {
      outcome = e;
    }
    debugPrint('[atomic] immediate cancel outcome: $outcome');
    debugPrint('[atomic] output exists: ${File(outputPath).existsSync()}');
    // Android always finds the run in flight and stops it. On iOS the core
    // races the cancel flag against the start of the run, which is unchanged
    // by this work, so only Android is asserted strictly.
    if (Platform.isAndroid) {
      expect((outcome as dynamic).cancelled, isTrue,
          reason:
              'the cancel was lost, the run completed as if never cancelled');
      expect(File(outputPath).existsSync(), isFalse,
          reason: 'a cancelled run leaves no output behind');
    }
    expect(await document.getPageCount(), greaterThan(0));
  });

  testWidgets('options read from native keep an unknown flag bit end to end',
      timeout: const Timeout(Duration(minutes: 3)), (tester) async {
    final document = await openDocument();
    final native = await document.getOptimizeOptions();
    final json = native.toJson();
    const unknownBit = 1 << 31;
    json['flags'] = (json['flags'] as int) | unknownBit;
    final options = CPDFOptimizeOptions.fromJson(json);

    expect(options.flags, native.flags);
    expect(options.toJson()['flags'], json['flags']);

    final outputPath = '$outputDirectory/unknown_bit.pdf';
    final result = await document.optimizeToFile(outputPath, options: options);
    debugPrint('[atomic] unknown bit run: $result');
    expect(result.ok, isTrue);
    expect(File(outputPath).lengthSync(), greaterThan(0));
    expect(await document.getPageCount(), greaterThan(0));
  });
}
