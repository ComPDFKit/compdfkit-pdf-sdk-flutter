// Copyright © 2014-2026 PDF Technologies, Inc. All Rights Reserved.
//
// THIS SOURCE CODE AND ANY ACCOMPANYING DOCUMENTATION ARE PROTECTED BY INTERNATIONAL COPYRIGHT LAW
// AND MAY NOT BE RESOLD OR REDISTRIBUTED. USAGE IS BOUND TO THE ComPDFKit LICENSE AGREEMENT.
// UNAUTHORIZED REPRODUCTION OR DISTRIBUTION IS SUBJECT TO CIVIL AND CRIMINAL PENALTIES.
// This notice may not be removed from this file.

import 'package:compdfkit_flutter/annotation/form/cpdf_combobox_widget.dart';
import 'package:compdfkit_flutter/annotation/form/cpdf_text_widget.dart';
import 'package:compdfkit_flutter/document/cpdf_document_session.dart';
import 'package:compdfkit_flutter_example/examples/web/shared/web_form_persistence.dart';
import 'package:flutter_test/flutter_test.dart';

Map<String, dynamic> _text(String name, String id, String value,
        {bool known = true}) =>
    {
      'type': 'textField',
      'alignment': 'left',
      'title': name,
      'uuid': id,
      'page': 0,
      'rect': {'left': 10.0, 'top': 20.0, 'right': 100.0, 'bottom': 50.0},
      'text': value,
      'isValueKnown': known,
    };
CPDFDocumentForm _field(Map<String, dynamic> json, {bool? readOnly}) =>
    CPDFDocumentForm(
        widget: CPDFTextWidget.fromJson(json),
        rawType: 'textfield',
        isReadOnly: readOnly);

void main() {
  test('reordering and session-local IDs do not change persistence data', () {
    final before = captureWebFormPersistence([
      _field(_text('A', 'old-a', 'one')),
      _field(_text('B', 'old-b', 'two')),
    ]);
    final after = captureWebFormPersistence([
      _field(_text('B', 'new-b', 'two')),
      _field(_text('A', 'new-a', 'one')),
    ]);
    verifyWebFormPersistence(before, after);
  });

  test('duplicate multiplicity, known values and permission loss are rejected',
      () {
    final field = _field(_text('A', 'old', 'one'), readOnly: true);
    final before = captureWebFormPersistence([field, field]);
    expect(
        () => verifyWebFormPersistence(
            before, captureWebFormPersistence([field])),
        throwsStateError);
    for (final changed in [
      _field(_text('A', 'new', 'changed'), readOnly: true),
      _field(_text('A', 'new', 'one', known: false), readOnly: true),
      _field(_text('A', 'new', 'one')),
    ]) {
      expect(
          () => verifyWebFormPersistence(
              before, captureWebFormPersistence([field, changed])),
          throwsStateError);
    }
  });

  test('unknown text defaults are not treated as verified persisted values',
      () {
    verifyWebFormPersistence(
        captureWebFormPersistence(
            [_field(_text('A', 'old', 'default', known: false))]),
        captureWebFormPersistence(
            [_field(_text('A', 'new', 'different', known: false))]));
  });

  test('option labels and export values are checked without a known selection',
      () {
    CPDFDocumentForm choice(String value) => CPDFDocumentForm(
        rawType: 'combobox',
        widget: CPDFComboBoxWidget.fromJson({
          ..._text('Choice', 'id', ''),
          'type': 'comboBox',
          'isValueKnown': false,
          'isSelectionKnown': false,
          'options': [
            {'text': 'Shown', 'value': value}
          ],
        }));
    expect(
        () => verifyWebFormPersistence(
            captureWebFormPersistence([choice('export-a')]),
            captureWebFormPersistence([choice('export-b')])),
        throwsStateError);
  });
}
