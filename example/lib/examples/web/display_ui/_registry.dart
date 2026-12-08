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
import '../controller/web_controller_example.dart';
import '../controller/web_controller_scenario.dart';

/// Web examples for page display modes and built-in viewer UI controls.
final CategoryInfo webDisplayUiCategory = CategoryInfo(
  id: 'web-display-ui',
  name: 'Display & UI',
  icon: Icons.dashboard_customize,
  description: 'Configure page layout and built-in WebViewer controls',
  examples: <ExampleItem>[
    ExampleItem(
      title: 'Viewer Elements',
      description: 'Open containers and change element visibility',
      routeType: ExampleRouteType.pageBuilder,
      pageBuilder: (_) => const WebControllerExample(
          kind: WebControllerExampleKind.viewerElements),
      visual: const ExampleVisual(icon: Icons.widgets_outlined),
    ),
    ExampleItem(
      title: 'Runtime Viewer Settings',
      description: 'Set language, toolbar, read-only mode and sidebar state',
      routeType: ExampleRouteType.pageBuilder,
      pageBuilder: (_) => const WebControllerExample(
          kind: WebControllerExampleKind.runtimeViewerSettings),
      visual: const ExampleVisual(icon: Icons.tune),
    ),
    ExampleItem(
      title: 'Reading Options',
      description: 'Change page fit, spread, scrolling, and view rotation',
      routeType: ExampleRouteType.pageBuilder,
      pageBuilder: (_) => const WebControllerExample(
        kind: WebControllerExampleKind.readingOptions,
      ),
      visual: const ExampleVisual(icon: Icons.view_week),
    ),
    ExampleItem(
      title: 'Document Outline',
      description: 'Read the outline tree and navigate page destinations',
      routeType: ExampleRouteType.pageBuilder,
      pageBuilder: (_) => const WebControllerExample(
        kind: WebControllerExampleKind.documentOutline,
      ),
      visual: const ExampleVisual(icon: Icons.account_tree_outlined),
    ),
    ExampleItem(
      title: 'Text Selection',
      description: 'Read selected text after the Viewer selection event',
      routeType: ExampleRouteType.pageBuilder,
      pageBuilder: (_) => const WebControllerExample(
        kind: WebControllerExampleKind.textSelection,
      ),
      visual: const ExampleVisual(icon: Icons.text_fields_outlined),
    ),
    ExampleItem(
      title: 'Custom UI Extensions',
      description: 'Add actions, panels, fonts, stamps, and form highlighting',
      routeType: ExampleRouteType.pageBuilder,
      pageBuilder: (_) => const WebControllerExample(
        kind: WebControllerExampleKind.customUiExtensions,
      ),
      visual: const ExampleVisual(icon: Icons.tune),
    ),
  ],
);
