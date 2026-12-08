// Copyright © 2014-2026 PDF Technologies, Inc. All Rights Reserved.
//
// THIS SOURCE CODE AND ANY ACCOMPANYING DOCUMENTATION ARE PROTECTED BY INTERNATIONAL COPYRIGHT LAW
// AND MAY NOT BE RESOLD OR REDISTRIBUTED. USAGE IS BOUND TO THE ComPDFKit LICENSE AGREEMENT.
// UNAUTHORIZED REPRODUCTION OR DISTRIBUTION IS SUBJECT TO CIVIL AND CRIMINAL PENALTIES.
// This notice may not be removed from this file.

import 'dart:convert';
import 'dart:io';

import 'package:compdfkit_flutter/compdfkit.dart';
import 'package:compdfkit_flutter/document/cpdf_document_session.dart';
import 'package:compdfkit_flutter/configuration/cpdf_options.dart';
import 'package:compdfkit_flutter/document/cpdf_document.dart';
import 'package:compdfkit_flutter/platform/cpdf_native_document_session.dart';
import 'package:compdfkit_flutter/util/cpdf_file_util.dart';
import 'package:flutter/foundation.dart' show debugPrintSynchronously;
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';

/// Observes SDK constraint behavior independently of the general M2 suite.
void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  testWidgets('M2 probes required and maximum-length text writes',
      (tester) async {
    final license =
        await CPDFFileUtil.extractAsset('assets/license_key_flutter.xml');
    expect(await ComPDFKit.initWithPath(license.path), true);
    final directory = await Directory.systemTemp.createTemp('m2-text-rules-');
    addTearDown(() => directory.delete(recursive: true));
    final asset = await rootBundle.load('assets/m2_text_constraints.pdf');
    final source = File('${directory.path}/source.pdf');
    await source.writeAsBytes(
        asset.buffer.asUint8List(asset.offsetInBytes, asset.lengthInBytes));
    final platform = Platform.isAndroid
        ? CPDFReaderPlatform.android
        : CPDFReaderPlatform.ios;
    CPDFDocumentSession session(CPDFDocument doc) =>
        CPDFDocumentSession(CPDFNativeDocumentSessionBackend(doc,
            platform: platform, isCurrent: () => true));
    for (final requested in ['abcdef', '']) {
      final doc = await CPDFDocument.createInstance();
      addTearDown(doc.close);
      expect(await doc.open(source.path), CPDFDocumentError.success);
      final current = session(doc);
      final field = (await current.forms.getPage(0)).single;
      expect((field.value as CPDFDocumentTextValue).text, 'abcd');
      String? errorCode;
      try {
        await current.forms
            .updateValue(field, CPDFDocumentFormValue.text(requested));
      } on CPDFReaderException catch (error) {
        errorCode = error.code;
      }
      // Observe the actual SDK result even after a reported write failure.
      // A successful probe is not proof of constraint enforcement.
      final actual = ((await current.forms.getPage(0)).single.value
              as CPDFDocumentTextValue)
          .text;
      debugPrintSynchronously('M2_TEXT_RULES ${platform.name} '
          '${jsonEncode({
            'requested': requested,
            'actual': actual,
            'error': errorCode,
            'required': field.isRequired
          })}');
      final output = File('${directory.path}/copy.pdf');
      await output.writeAsBytes(await current.exportPdf());
      await doc.close();
      final reopened = await CPDFDocument.createInstance();
      addTearDown(reopened.close);
      expect(await reopened.open(output.path), CPDFDocumentError.success);
      final restored = (await session(reopened).forms.getPage(0)).single;
      expect((restored.value as CPDFDocumentTextValue).text, actual);
      await reopened.close();
    }
  }, timeout: const Timeout(Duration(minutes: 3)));
}
