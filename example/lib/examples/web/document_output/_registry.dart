// Copyright © 2014-2026 PDF Technologies, Inc. All Rights Reserved.
//
// THIS SOURCE CODE AND ANY ACCOMPANYING DOCUMENTATION ARE PROTECTED BY INTERNATIONAL COPYRIGHT LAW
// AND MAY NOT BE RESOLD OR REDISTRIBUTED. USAGE IS BOUND TO THE ComPDFKit LICENSE AGREEMENT.
// UNAUTHORIZED REPRODUCTION OR DISTRIBUTION IS SUBJECT TO CIVIL AND CRIMINAL PENALTIES.
// This notice may not be removed from this file.

import 'package:flutter/material.dart';

import '../../shared/category_info.dart';
import '../../shared/example_item.dart';
import '../../shared/example_route_type.dart';
import 'document_status_export_example.dart';
import 'download_print_example.dart';

/// Web examples for document state, export, download, and printing.
final CategoryInfo webDocumentOutputCategory = CategoryInfo(
  id: 'web-document-output',
  name: 'Document Output',
  icon: Icons.output,
  description: 'Inspect changes and hand PDF output to the browser',
  examples: <ExampleItem>[
    ExampleItem(
      title: 'Document Status & Export',
      description: 'Read modification state and export PDF bytes',
      routeType: ExampleRouteType.pageBuilder,
      pageBuilder: (_) => const WebDocumentStatusExportExample(),
      visual: const ExampleVisual(icon: Icons.data_object),
    ),
    ExampleItem(
      title: 'Download & Print',
      description: 'Request browser download and print flows',
      routeType: ExampleRouteType.pageBuilder,
      pageBuilder: (_) => const WebDownloadPrintExample(),
      visual: const ExampleVisual(icon: Icons.print),
    ),
  ],
);
