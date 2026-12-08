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
import 'package:compdfkit_flutter/annotation/form/cpdf_signature_widget.dart';
import 'package:compdfkit_flutter/annotation/form/cpdf_widget.dart';
import 'package:compdfkit_flutter/configuration/cpdf_options.dart';

import 'cpdf_text_widget.dart';
import 'cpdf_unknown_widget.dart';

typedef CPDFWidgetFactory = CPDFWidget Function(Map<String, dynamic> json);

/// Registry that maps [CPDFFormType] to concrete [CPDFWidget] implementations.
///
/// Use [fromJson] to create the right widget subtype based on the `type` field
/// in the JSON map. Unrecognized SDK types retain their name in [CPDFUnknownWidget].
///
/// {@category forms}
class CPDFWidgetRegistry {
  static final Map<CPDFFormType, CPDFWidgetFactory> _factories = {
    CPDFFormType.textField: CPDFTextWidget.fromJson,
    CPDFFormType.checkBox: CPDFCheckBoxWidget.fromJson,
    CPDFFormType.radioButton: CPDFRadioButtonWidget.fromJson,
    CPDFFormType.comboBox: CPDFComboBoxWidget.fromJson,
    CPDFFormType.listBox: CPDFListBoxWidget.fromJson,
    CPDFFormType.pushButton: CPDFPushButtonWidget.fromJson,
    CPDFFormType.signaturesFields: CPDFSignatureWidget.fromJson,
  };

  static CPDFWidget fromJson(Map<String, dynamic> json) {
    final rawType = json['type'];
    if (rawType is String &&
        rawType.isNotEmpty &&
        !CPDFFormType.values.any((type) => type.name == rawType)) {
      return CPDFUnknownWidget.fromJson(json);
    }
    final type = CPDFFormType.fromString(rawType);
    final factory = _factories[type] ?? CPDFWidget.fromJson;
    return factory(json);
  }
}
