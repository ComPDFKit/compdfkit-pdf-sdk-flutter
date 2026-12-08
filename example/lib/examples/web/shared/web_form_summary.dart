// Copyright © 2014-2026 PDF Technologies, Inc. All Rights Reserved.
//
// THIS SOURCE CODE AND ANY ACCOMPANYING DOCUMENTATION ARE PROTECTED BY INTERNATIONAL COPYRIGHT LAW
// AND MAY NOT BE RESOLD OR REDISTRIBUTED. USAGE IS BOUND TO THE ComPDFKit LICENSE AGREEMENT.
// UNAUTHORIZED REPRODUCTION OR DISTRIBUTION IS SUBJECT TO CIVIL AND CRIMINAL PENALTIES.
// This notice may not be removed from this file.

import 'package:compdfkit_flutter/annotation/form/cpdf_checkbox_widget.dart';
import 'package:compdfkit_flutter/annotation/form/cpdf_combobox_widget.dart';
import 'package:compdfkit_flutter/annotation/form/cpdf_listbox_widget.dart';
import 'package:compdfkit_flutter/annotation/form/cpdf_pushbutton_widget.dart';
import 'package:compdfkit_flutter/annotation/form/cpdf_radiobutton_widget.dart';
import 'package:compdfkit_flutter/annotation/form/cpdf_text_widget.dart';
import 'package:compdfkit_flutter/annotation/form/cpdf_widget_item.dart';
import 'package:compdfkit_flutter/document/cpdf_document_session.dart';

/// Describes a queried field without guessing missing values or permissions.
/// Choice labels and export values are listed independently of selection
/// availability. An empty list means no options were reported, not a known
/// empty field value or proof that the SDK has no additional options.
String describeWebDocumentForm(CPDFDocumentForm field) {
  final widget = field.widget;
  final name = widget.title.isEmpty ? 'Unnamed field' : widget.title;
  final value = switch (widget) {
    CPDFTextWidget() => field.isValueKnown == true
        ? 'Value: ${widget.text.isEmpty ? '(empty)' : widget.text}'
        : 'Value: unknown',
    CPDFCheckBoxWidget() => field.isValueKnown == true
        ? 'Value: ${widget.isChecked ? 'checked' : 'unchecked'}'
        : 'Value: unknown',
    CPDFRadioButtonWidget() => field.isValueKnown == true
        ? 'Value: ${widget.isChecked ? 'checked' : 'unchecked'}'
        : 'Value: unknown',
    CPDFComboBoxWidget() => _choice(widget.selectedIndex, widget.options),
    CPDFListBoxWidget() => _choice(widget.selectedIndex, widget.options),
    CPDFPushButtonWidget() => widget.caption == null
        ? 'Caption: unavailable'
        : 'Caption: ${widget.caption!.isEmpty ? '(empty)' : widget.caption}',
    _ => 'Value: unavailable for this field type',
  };
  final access = switch (field.isReadOnly) {
    true => 'Read-only',
    false => 'Not read-only',
    null => 'Read-only status unknown',
  };
  final required = switch (field.isRequired) {
    true => 'Required',
    false => 'Optional',
    null => 'Requirement unknown',
  };
  return 'Page ${widget.page + 1}: $name (${field.rawType})\n$value\n$access · $required';
}

String _choice(int? index, List<CPDFWidgetItem>? options) {
  final selection = index == null || options == null
      ? 'Selection: unknown'
      : 'Selection: ${_option(options[index])}';
  if (options == null) {
    return '$selection\nOptions: unavailable';
  }
  if (options.isEmpty) {
    return '$selection\nOptions: none reported';
  }
  return '$selection\nOptions (${options.length}):\n'
      '${[
    for (var i = 0; i < options.length; i++) '${i + 1}. ${_option(options[i])}'
  ].join('\n')}';
}

String _option(CPDFWidgetItem item) =>
    '${item.text.isEmpty ? '(empty label)' : item.text}'
    '${item.value == item.text ? '' : ' (value: ${item.value.isEmpty ? '(empty)' : item.value})'}';
