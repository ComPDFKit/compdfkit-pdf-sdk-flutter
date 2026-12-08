// Copyright © 2014-2026 PDF Technologies, Inc. All Rights Reserved.
//
// THIS SOURCE CODE AND ANY ACCOMPANYING DOCUMENTATION ARE PROTECTED BY INTERNATIONAL COPYRIGHT LAW
// AND MAY NOT BE RESOLD OR REDISTRIBUTED. USAGE IS BOUND TO THE ComPDFKit LICENSE AGREEMENT.
// UNAUTHORIZED REPRODUCTION OR DISTRIBUTION IS SUBJECT TO CIVIL AND CRIMINAL PENALTIES.
// This notice may not be removed from this file.

// Integration test: verifies CPDFWidget.isRequired against a PDF whose fields
// mix the Required flag (Ff bit 2).
// Usage: flutter test integration_test/compdfkit_form_required_integration_test.dart -d <deviceId>

import 'dart:io';

import 'package:compdfkit_flutter/compdfkit.dart';
import 'package:compdfkit_flutter/configuration/cpdf_options.dart';
import 'package:compdfkit_flutter/document/cpdf_document.dart';
import 'package:compdfkit_flutter/util/cpdf_file_util.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';

Future<void> initializeComPDFKitSDK() async {
  final licenseFile =
      await CPDFFileUtil.extractAsset('assets/license_key_flutter.xml');
  final ok = await ComPDFKit.initWithPath(licenseFile.path);
  if (!ok) {
    fail('ComPDFKit SDK initialization failed (license: ${licenseFile.path}).');
  }
}

/// Expected Required flag per field name in `pdfs/required_fields_test.pdf`.
const Map<String, bool> _expectedRequired = {
  'name_required': true,
  'nickname_optional': false,
  'email_required_readonly': true,
  'agree_required': true,
  'newsletter_optional': false,
  'gender_required': true,
  'country_required': true,
  'hobby_optional': false,
  'signature_required': true,
};

/// Push buttons are only enumerated by `getWidgets` on Android; the iOS SDK
/// does not return them at all, so the field is checked per platform.
const bool _iosListsPushButtons = false;

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() async {
    await initializeComPDFKitSDK();
  });

  testWidgets('getWidgets reports isRequired from the PDF field flags',
      timeout: const Timeout(Duration(seconds: 60)), (tester) async {
    final file =
        await CPDFFileUtil.extractAsset('pdfs/required_fields_test.pdf');
    final document = await CPDFDocument.createInstance();
    addTearDown(() async {
      await document.close();
    });

    expect(await document.open(file.path), CPDFDocumentError.success);

    final widgets = await document.pageAtIndex(0).getWidgets();
    final actual = <String, bool>{};
    for (final widget in widgets) {
      // ignore: avoid_print
      print('[isRequired] ${widget.type.name} ${widget.title} '
          '-> ${widget.isRequired}');
      actual[widget.title] = widget.isRequired;
    }

    final expected = Map<String, bool>.from(_expectedRequired);
    if (Platform.isAndroid || _iosListsPushButtons) {
      expected['submit_button'] = false;
    }
    expect(actual, expected);
  });
}
