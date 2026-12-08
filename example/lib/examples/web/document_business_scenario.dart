// Copyright © 2014-2026 PDF Technologies, Inc. All Rights Reserved.
//
// THIS SOURCE CODE AND ANY ACCOMPANYING DOCUMENTATION ARE PROTECTED BY INTERNATIONAL COPYRIGHT LAW
// AND MAY NOT BE RESOLD OR REDISTRIBUTED. USAGE IS BOUND TO THE ComPDFKit LICENSE AGREEMENT.
// UNAUTHORIZED REPRODUCTION OR DISTRIBUTION IS SUBJECT TO CIVIL AND CRIMINAL PENALTIES.
// This notice may not be removed from this file.

/// Document workflows exposed by the browser examples.
enum WebDocumentBusinessKind { annotations, xfdf, forms, outlines }

/// Search and teaching metadata for the same runnable document scenarios.
class WebDocumentBusinessScenario {
  const WebDocumentBusinessScenario(
      {required this.title,
      required this.description,
      required this.apis,
      required this.code,
      required this.sourcePath});
  final String title;
  final String description;
  final List<String> apis;
  final String code;
  final String sourcePath;
}

extension WebDocumentBusinessMetadata on WebDocumentBusinessKind {
  WebDocumentBusinessScenario get example => switch (this) {
        WebDocumentBusinessKind.annotations =>
          const WebDocumentBusinessScenario(
              title: 'Document Annotations',
              description:
                  'Choose a task, create or select an annotation, then edit it.',
              sourcePath:
                  'lib/examples/web/document_business/annotation_controls.dart',
              apis: [
                'annotations.getPage',
                'annotations.createNote',
                'annotations.createFreeText',
                'annotations.createSquare',
                'annotations.createCircle',
                'annotations.createPolygon',
                'annotations.createInk',
                'annotations.createLine',
                'annotations.createArrow',
                'annotations.createUriLink',
                'annotations.createPageLink',
                'annotations.createHighlight',
                'annotations.createUnderline',
                'annotations.createStrikeout',
                'annotations.createSquiggly',
                'annotations.updateContent',
                'annotations.updateShapeStyle',
                'annotations.updatePolygonStyle',
                'annotations.updateInkStyle',
                'annotations.updateLineStyle',
                'annotations.updateMarkupStyle',
                'annotations.delete',
                'annotations.addReply',
                'annotations.getReplies',
                'annotations.updateReply',
                'annotations.deleteReply',
                'annotations.setReviewState',
                'annotations.getReviewState',
                'annotations.setMarkState',
                'annotations.getMarkState',
                'exportPdf',
                'hasChanges'
              ],
              code:
                  "final annotations = await document.annotations.getPage(pageIndex);\n"
                  "final note = await document.annotations.createNote(\n"
                  "  CPDFNoteAnnotation(page: pageIndex, content: 'Document note',\n"
                  "    color: Colors.red,\n"
                  "    rect: const CPDFRectF(left: 100, top: 100, right: 124, bottom: 124)),\n);\n"
                  "await document.annotations.updateContent(note, 'Updated note');"),
        WebDocumentBusinessKind.forms => const WebDocumentBusinessScenario(
            title: 'Document Forms',
            description:
                'Choose a field, edit its value and apply. Download a PDF copy when ready.',
            sourcePath: 'lib/examples/web/document_business/form_controls.dart',
            apis: [
              'forms.getPage',
              'forms.updateValue',
              'xfdf.export',
              'exportPdf',
              'hasChanges'
            ],
            code: "final fields = await document.forms.getPage(pageIndex);\n"
                "final textField = fields.firstWhere((field) => field.widget is CPDFTextWidget);\n"
                "final updated = await document.forms.updateValue(\n"
                "  textField, CPDFDocumentFormValue.text('Updated value'),\n);\n"
                "final bytes = await document.exportPdf();"),
        WebDocumentBusinessKind.xfdf => const WebDocumentBusinessScenario(
            title: 'Document XFDF',
            description:
                'Export annotation data, or import XFDF from a file or pasted text.',
            sourcePath: 'lib/examples/web/document_business/xfdf_controls.dart',
            apis: [
              'annotations.getPage',
              'annotations.createNote',
              'xfdf.export',
              'xfdf.import',
              'exportPdf',
              'hasChanges'
            ],
            code: "final xfdf = await document.xfdf.export();\n"
                "await document.xfdf.import(xfdf);\n"
                "// Import can invalidate object handles. Read the current document again.\n"
                "final annotations = await document.annotations.getPage(pageIndex);"),
        WebDocumentBusinessKind.outlines => const WebDocumentBusinessScenario(
            title: 'Document Outlines',
            description: 'Select an outline entry to go to its page.',
            sourcePath:
                'lib/examples/web/document_business/outline_controls.dart',
            apis: [
              'getOutlines',
              'setCurrentPageIndex',
            ],
            code: "final outlines = await document.getOutlines();\n"
                "final destination = outlines.isEmpty ? null : outlines.first.destination;\n"
                "if (destination != null) {\n"
                "  await reader.setCurrentPageIndex(destination.pageIndex);\n}\n"
                "// This example navigates by page; position and zoom are not applied."),
      };
}
