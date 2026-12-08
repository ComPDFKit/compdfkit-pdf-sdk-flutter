// Copyright © 2014-2026 PDF Technologies, Inc. All Rights Reserved.
//
// THIS SOURCE CODE AND ANY ACCOMPANYING DOCUMENTATION ARE PROTECTED BY INTERNATIONAL COPYRIGHT LAW
// AND MAY NOT BE RESOLD OR REDISTRIBUTED. USAGE IS BOUND TO THE ComPDFKit LICENSE AGREEMENT.
// UNAUTHORIZED REPRODUCTION OR DISTRIBUTION IS SUBJECT TO CIVIL AND CRIMINAL PENALTIES.
// This notice may not be removed from this file.

import 'package:compdfkit_flutter/compdfkit_web.dart';

enum WebViewerToolCategory {
  selectionMarkup('Selection & markup'),
  drawingShapes('Drawing & shapes'),
  content('Content'),
  measurement('Measurement'),
  forms('Forms'),
  signatures('Signatures');

  const WebViewerToolCategory(this.label);

  final String label;
}

extension WebViewerToolMetadata on CPDFWebViewerTool {
  String get label => switch (this) {
        CPDFWebViewerTool.textSelection => 'Select text',
        CPDFWebViewerTool.highlight => 'Highlight',
        CPDFWebViewerTool.underline => 'Underline',
        CPDFWebViewerTool.squiggly => 'Squiggly underline',
        CPDFWebViewerTool.strikeout => 'Strikeout',
        CPDFWebViewerTool.ink => 'Ink',
        CPDFWebViewerTool.ellipse => 'Ellipse',
        CPDFWebViewerTool.arc => 'Arc',
        CPDFWebViewerTool.rectangle => 'Rectangle',
        CPDFWebViewerTool.polygon => 'Polygon',
        CPDFWebViewerTool.cloud => 'Cloud',
        CPDFWebViewerTool.polyline => 'Polyline',
        CPDFWebViewerTool.arrow => 'Arrow',
        CPDFWebViewerTool.line => 'Line',
        CPDFWebViewerTool.freeText => 'Free text',
        CPDFWebViewerTool.callout => 'Callout',
        CPDFWebViewerTool.image => 'Image',
        CPDFWebViewerTool.link => 'Link',
        CPDFWebViewerTool.lineMeasurement => 'Line measurement',
        CPDFWebViewerTool.polylineMeasurement => 'Polyline measurement',
        CPDFWebViewerTool.curveMeasurement => 'Curve measurement',
        CPDFWebViewerTool.arcMeasurement => 'Arc measurement',
        CPDFWebViewerTool.ellipseMeasurement => 'Ellipse measurement',
        CPDFWebViewerTool.rectangleMeasurement => 'Rectangle measurement',
        CPDFWebViewerTool.polygonMeasurement => 'Polygon measurement',
        CPDFWebViewerTool.eraser => 'Eraser',
        CPDFWebViewerTool.textField => 'Text field',
        CPDFWebViewerTool.checkbox => 'Checkbox',
        CPDFWebViewerTool.radioButton => 'Radio button',
        CPDFWebViewerTool.listBox => 'List box',
        CPDFWebViewerTool.comboBox => 'Combo box',
        CPDFWebViewerTool.pushButton => 'Push button',
        CPDFWebViewerTool.signatureField => 'Signature field',
        CPDFWebViewerTool.digitalSignature => 'Digital signature',
        CPDFWebViewerTool.electronicSignature => 'Electronic signature',
      };

  String get runtimeName => switch (this) {
        CPDFWebViewerTool.textSelection => 'text',
        CPDFWebViewerTool.highlight => 'highlight',
        CPDFWebViewerTool.underline => 'underline',
        CPDFWebViewerTool.squiggly => 'squiggly',
        CPDFWebViewerTool.strikeout => 'strikeout',
        CPDFWebViewerTool.ink => 'ink',
        CPDFWebViewerTool.ellipse => 'circle',
        CPDFWebViewerTool.arc => 'arc',
        CPDFWebViewerTool.rectangle => 'square',
        CPDFWebViewerTool.polygon => 'polygon',
        CPDFWebViewerTool.cloud => 'cloudy',
        CPDFWebViewerTool.polyline => 'polyline',
        CPDFWebViewerTool.arrow => 'arrow',
        CPDFWebViewerTool.line => 'line',
        CPDFWebViewerTool.freeText => 'freetext',
        CPDFWebViewerTool.callout => 'callout',
        CPDFWebViewerTool.image => 'image',
        CPDFWebViewerTool.link => 'link',
        CPDFWebViewerTool.lineMeasurement => 'lineMeasurement',
        CPDFWebViewerTool.polylineMeasurement => 'polylineMeasurement',
        CPDFWebViewerTool.curveMeasurement => 'curveMeasurement',
        CPDFWebViewerTool.arcMeasurement => 'arcMeasurement',
        CPDFWebViewerTool.ellipseMeasurement => 'circleMeasurement',
        CPDFWebViewerTool.rectangleMeasurement => 'rectangleMeasurement',
        CPDFWebViewerTool.polygonMeasurement => 'polygonMeasurement',
        CPDFWebViewerTool.eraser => 'eraser',
        CPDFWebViewerTool.textField => 'textfield',
        CPDFWebViewerTool.checkbox => 'checkbox',
        CPDFWebViewerTool.radioButton => 'radiobutton',
        CPDFWebViewerTool.listBox => 'listbox',
        CPDFWebViewerTool.comboBox => 'combobox',
        CPDFWebViewerTool.pushButton => 'pushbutton',
        CPDFWebViewerTool.signatureField => 'signatureFields',
        CPDFWebViewerTool.digitalSignature => 'addDigitalSign',
        CPDFWebViewerTool.electronicSignature => 'addElectronicSign',
      };

  WebViewerToolCategory get category => switch (this) {
        CPDFWebViewerTool.textSelection ||
        CPDFWebViewerTool.highlight ||
        CPDFWebViewerTool.underline ||
        CPDFWebViewerTool.squiggly ||
        CPDFWebViewerTool.strikeout =>
          WebViewerToolCategory.selectionMarkup,
        CPDFWebViewerTool.ink ||
        CPDFWebViewerTool.ellipse ||
        CPDFWebViewerTool.arc ||
        CPDFWebViewerTool.rectangle ||
        CPDFWebViewerTool.polygon ||
        CPDFWebViewerTool.cloud ||
        CPDFWebViewerTool.polyline ||
        CPDFWebViewerTool.arrow ||
        CPDFWebViewerTool.line ||
        CPDFWebViewerTool.eraser =>
          WebViewerToolCategory.drawingShapes,
        CPDFWebViewerTool.freeText ||
        CPDFWebViewerTool.callout ||
        CPDFWebViewerTool.image ||
        CPDFWebViewerTool.link =>
          WebViewerToolCategory.content,
        CPDFWebViewerTool.lineMeasurement ||
        CPDFWebViewerTool.polylineMeasurement ||
        CPDFWebViewerTool.curveMeasurement ||
        CPDFWebViewerTool.arcMeasurement ||
        CPDFWebViewerTool.ellipseMeasurement ||
        CPDFWebViewerTool.rectangleMeasurement ||
        CPDFWebViewerTool.polygonMeasurement =>
          WebViewerToolCategory.measurement,
        CPDFWebViewerTool.textField ||
        CPDFWebViewerTool.checkbox ||
        CPDFWebViewerTool.radioButton ||
        CPDFWebViewerTool.listBox ||
        CPDFWebViewerTool.comboBox ||
        CPDFWebViewerTool.pushButton ||
        CPDFWebViewerTool.signatureField =>
          WebViewerToolCategory.forms,
        CPDFWebViewerTool.digitalSignature ||
        CPDFWebViewerTool.electronicSignature =>
          WebViewerToolCategory.signatures,
      };

  String get instruction => switch (this) {
        CPDFWebViewerTool.textSelection =>
          'Drag across existing PDF text to select it.',
        CPDFWebViewerTool.freeText =>
          'Click a PDF page to place a Free Text annotation.',
        CPDFWebViewerTool.eraser =>
          'Drag across a supported annotation to erase it.',
        CPDFWebViewerTool.digitalSignature ||
        CPDFWebViewerTool.electronicSignature =>
          'Click the PDF to continue the signature workflow.',
        CPDFWebViewerTool.textField ||
        CPDFWebViewerTool.checkbox ||
        CPDFWebViewerTool.radioButton ||
        CPDFWebViewerTool.listBox ||
        CPDFWebViewerTool.comboBox ||
        CPDFWebViewerTool.pushButton ||
        CPDFWebViewerTool.signatureField =>
          'Click or drag on a PDF page to place the form field.',
        _ => 'Click or drag on a PDF page to use this tool.',
      };
}
