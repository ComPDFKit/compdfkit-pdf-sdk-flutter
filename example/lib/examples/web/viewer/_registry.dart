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
import 'basic_viewer_example.dart';
import 'document_sources_example.dart';
import 'unified_reader_example.dart';

/// Basic Viewer entry retained by the `/webviewer` compatibility route.
final ExampleItem webBasicViewerExample = ExampleItem(
  title: 'Basic Viewer',
  description: 'Initialize WebViewer and open a bundled PDF from a URL',
  routeType: ExampleRouteType.pageBuilder,
  pageBuilder: (_) => const BasicWebViewerExample(),
  visual: const ExampleVisual(icon: Icons.picture_as_pdf),
);

/// Web examples for viewer creation and document loading.
final CategoryInfo webViewerCategory = CategoryInfo(
  id: 'web-viewer',
  name: 'Viewer',
  icon: Icons.chrome_reader_mode,
  description: 'Create a viewer and load PDF document sources',
  examples: <ExampleItem>[
    webBasicViewerExample,
    ExampleItem(
      title: 'Document Sources & Reload',
      description: 'Reload one viewer from distinct URL and in-memory sources',
      routeType: ExampleRouteType.pageBuilder,
      pageBuilder: (_) => const WebDocumentSourcesExample(),
      visual: const ExampleVisual(icon: Icons.swap_horiz),
    ),
    ExampleItem(
      title: 'Unified Reader',
      description: 'Use the platform-neutral controller and lifecycle contract',
      routeType: ExampleRouteType.pageBuilder,
      pageBuilder: (_) => const UnifiedWebReaderExample(),
      visual: const ExampleVisual(icon: Icons.layers),
    ),
  ],
);
