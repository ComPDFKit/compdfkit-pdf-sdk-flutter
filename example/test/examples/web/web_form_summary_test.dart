// Copyright © 2014-2026 PDF Technologies, Inc. All Rights Reserved.
//
// THIS SOURCE CODE AND ANY ACCOMPANYING DOCUMENTATION ARE PROTECTED BY INTERNATIONAL COPYRIGHT LAW
// AND MAY NOT BE RESOLD OR REDISTRIBUTED. USAGE IS BOUND TO THE ComPDFKit LICENSE AGREEMENT.
// UNAUTHORIZED REPRODUCTION OR DISTRIBUTION IS SUBJECT TO CIVIL AND CRIMINAL PENALTIES.
// This notice may not be removed from this file.

import 'package:compdfkit_flutter/annotation/form/cpdf_combobox_widget.dart';
import 'package:compdfkit_flutter/annotation/form/cpdf_listbox_widget.dart';
import 'package:compdfkit_flutter/annotation/form/cpdf_text_widget.dart';
import 'package:compdfkit_flutter/annotation/form/cpdf_pushbutton_widget.dart';
import 'package:compdfkit_flutter/document/cpdf_document_session.dart';
import 'package:compdfkit_flutter_example/examples/web/shared/web_form_summary.dart';
import 'package:flutter_test/flutter_test.dart';

Map<String, dynamic> _field(String type) => {
      'type': type,
      'title': 'Choice',
      'page': 1,
      'rect': {'left': 10.0, 'top': 20.0, 'right': 100.0, 'bottom': 50.0},
      'alignment': 'left',
    };

void main() {
  test('button captions distinguish unavailable, empty and known labels', () {
    for (final (json, expected) in [
      (<String, dynamic>{}, 'Caption: unavailable'),
      ({'isCaptionKnown': true, 'buttonTitle': ''}, 'Caption: (empty)'),
      ({'isCaptionKnown': true, 'buttonTitle': 'Open'}, 'Caption: Open'),
    ]) {
      final widget =
          CPDFPushButtonWidget.fromJson({..._field('pushButton'), ...json});
      expect(
          describeWebDocumentForm(
              CPDFDocumentForm(widget: widget, rawType: 'pushbutton')),
          contains(expected));
    }
  });
  test('unknown choice and permissions never display the default first option',
      () {
    final widget = CPDFComboBoxWidget.fromJson({
      ..._field('comboBox'),
      'selectItemAtIndex': 0,
      'isSelectionKnown': false,
      'options': [
        {'text': 'First', 'value': 'first'}
      ],
    });
    final summary = describeWebDocumentForm(
        CPDFDocumentForm(widget: widget, rawType: 'combobox'));
    expect(summary, contains('Options (1):\n1. First (value: first)'));
    expect(summary, contains('Page 2: Choice'));
    expect(summary, contains('Selection: unknown'));
    expect(summary, contains('Read-only status unknown'));
    expect(summary, contains('Requirement unknown'));
    expect(summary, isNot(contains('Selection: First')));
  });

  test('choice options distinguish absent, empty and empty export values', () {
    for (final (options, expected) in [
      (null, 'Options: unavailable'),
      (<Map<String, dynamic>>[], 'Options: none reported'),
      (
        [
          {'text': 'Visible label', 'value': ''}
        ],
        'Options (1):\n1. Visible label (value: (empty))'
      ),
      (
        [
          {'text': '', 'value': 'export-only'}
        ],
        'Options (1):\n1. (empty label) (value: export-only)'
      ),
    ]) {
      final widget = CPDFListBoxWidget.fromJson({
        ..._field('listBox'),
        'options': options,
        'isSelectionKnown': false,
      });
      final summary = describeWebDocumentForm(
          CPDFDocumentForm(widget: widget, rawType: 'listbox'));
      expect(summary, contains('Selection: unknown'));
      expect(summary, contains(expected));
    }
  });

  test('known choices display label, export value and permission state', () {
    final widget = CPDFListBoxWidget.fromJson({
      ..._field('listBox'),
      'selectItemAtIndex': 0,
      'isSelectionKnown': true,
      'options': [
        {'text': 'First', 'value': 'first'}
      ],
    });
    final summary = describeWebDocumentForm(CPDFDocumentForm(
        widget: widget,
        rawType: 'listbox',
        isReadOnly: true,
        isRequired: false));
    expect(summary, contains('Selection: First (value: first)'));
    expect(summary, contains('Read-only · Optional'));
  });

  test('text absence remains unknown and known empty values are explicit', () {
    final unknown = CPDFTextWidget.fromJson(_field('textField'));
    expect(
        describeWebDocumentForm(
            CPDFDocumentForm(widget: unknown, rawType: 'textfield')),
        contains('Value: unknown'));
    final empty =
        CPDFTextWidget.fromJson({..._field('textField'), 'isValueKnown': true});
    expect(
        describeWebDocumentForm(
            CPDFDocumentForm(widget: empty, rawType: 'textfield')),
        contains('Value: (empty)'));
  });
}
