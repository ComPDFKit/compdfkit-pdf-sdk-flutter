// Copyright © 2014-2026 PDF Technologies, Inc. All Rights Reserved.
//
// THIS SOURCE CODE AND ANY ACCOMPANYING DOCUMENTATION ARE PROTECTED BY INTERNATIONAL COPYRIGHT LAW
// AND MAY NOT BE RESOLD OR REDISTRIBUTED. USAGE IS BOUND TO THE ComPDFKit LICENSE AGREEMENT.
// UNAUTHORIZED REPRODUCTION OR DISTRIBUTION IS SUBJECT TO CIVIL AND CRIMINAL PENALTIES.
// This notice may not be removed from this file.

import 'dart:convert';

import 'package:compdfkit_flutter/annotation/form/cpdf_combobox_widget.dart';
import 'package:compdfkit_flutter/annotation/form/cpdf_listbox_widget.dart';
import 'package:compdfkit_flutter/annotation/form/cpdf_pushbutton_widget.dart';
import 'package:compdfkit_flutter/document/cpdf_document_session.dart';
import 'package:flutter/foundation.dart';

/// Captures comparable, detached data for the Forms Demo's PDF reopen check.
/// Includes field count/multiplicity, names, types, pages, geometry, permission
/// availability, choice options, known typed values and known button captions.
/// Sorting ignores SDK query order; duplicate records remain duplicated.
/// Session-local IDs, dates and unverified style defaults are excluded.
/// Unknown values stay null rather than comparing a widget's default value.
/// This checks only available snapshot data, not full AcroForm/appearance fidelity.
List<String> captureWebFormPersistence(List<CPDFDocumentForm> fields) {
  final result = <String>[];
  for (final field in fields) {
    final widget = field.widget;
    final options = switch (widget) {
      CPDFComboBoxWidget(options: final items) ||
      CPDFListBoxWidget(options: final items) =>
        items?.map((item) => item.toJson()).toList(),
      _ => null,
    };
    final value = switch (field.value) {
      CPDFDocumentTextValue(text: final text) => {'text': text},
      CPDFDocumentCheckValue(checked: final checked) => {'checked': checked},
      CPDFDocumentChoiceValue(index: final index) => {'index': index},
      null => null,
    };
    result.add(jsonEncode({
      'name': widget.title,
      'rawType': field.rawType,
      'type': widget.type.name,
      'page': widget.page,
      'rect': widget.rect.toJson(),
      'readOnly': field.isReadOnly,
      'required': field.isRequired,
      'valueKnown': field.isValueKnown == true,
      'value': value,
      'options': options,
      'caption': widget is CPDFPushButtonWidget ? widget.caption : null,
    }));
  }
  return result..sort();
}

/// Rejects changed snapshot data, including lost duplicate fields, after reopen.
/// Inputs must come from [captureWebFormPersistence]. A failure does not undo
/// SDK export/replacement; callers must query the current session before retrying.
void verifyWebFormPersistence(List<String> before, List<String> after) {
  if (!listEquals(before, after)) {
    throw StateError('Form snapshots changed after PDF export/reopen. '
        'Read fields again to inspect the current SDK data.');
  }
}
