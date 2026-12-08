// Copyright © 2014-2026 PDF Technologies, Inc. All Rights Reserved.
//
// THIS SOURCE CODE AND ANY ACCOMPANYING DOCUMENTATION ARE PROTECTED BY INTERNATIONAL COPYRIGHT LAW
// AND MAY NOT BE RESOLD OR REDISTRIBUTED. USAGE IS BOUND TO THE ComPDFKit LICENSE AGREEMENT.
// UNAUTHORIZED REPRODUCTION OR DISTRIBUTION IS SUBJECT TO CIVIL AND CRIMINAL PENALTIES.
// This notice may not be removed from this file.

import '../../../../constants/asset_paths.dart';

class WebDocumentPreset {
  const WebDocumentPreset({
    required this.id,
    required this.title,
    required this.assetPath,
    required this.fileName,
    required this.description,
    required this.sizeLabel,
  });

  final String id;
  final String title;
  final String assetPath;
  final String fileName;
  final String description;
  final String sizeLabel;

  String resolveUrl(Uri applicationUri) =>
      applicationUri.resolve('assets/$assetPath').toString();
}

const List<WebDocumentPreset> webDocumentPresets = <WebDocumentPreset>[
  WebDocumentPreset(
    id: 'general',
    title: 'PDF Document',
    assetPath: AppAssets.pdfDocument,
    fileName: 'PDF_Document.pdf',
    description: 'General multi-page sample',
    sizeLabel: '1.2 MB',
  ),
  WebDocumentPreset(
    id: 'annotations',
    title: 'Annotation Sample',
    assetPath: AppAssets.annotTestPdf,
    fileName: 'annot_test.pdf',
    description: 'Document with annotation content',
    sizeLabel: '2.8 MB',
  ),
  WebDocumentPreset(
    id: 'single-page',
    title: 'Single-page Sample',
    assetPath: AppAssets.thumbnailSamplePdf,
    fileName: 'pdf_document_page_001.pdf',
    description: 'Compact single-page PDF',
    sizeLabel: '254 KB',
  ),
];
