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
import 'page_zoom_example.dart';

/// Web examples for page navigation, zoom, and text search.
final CategoryInfo webNavigationSearchCategory = CategoryInfo(
  id: 'web-navigation-search',
  name: 'Navigation & Search',
  icon: Icons.manage_search,
  description: 'Navigate pages, change zoom, and search PDF text',
  examples: <ExampleItem>[
    ExampleItem(
      title: 'Page & Zoom',
      description: 'Read and change the current page and zoom scale',
      routeType: ExampleRouteType.pageBuilder,
      pageBuilder: (_) => const WebPageZoomExample(),
      visual: const ExampleVisual(icon: Icons.zoom_in),
    ),
    ExampleItem(
      title: 'Built-in Search',
      description: 'Search and navigate highlights managed by WebViewer',
      routeType: ExampleRouteType.pageBuilder,
      pageBuilder: (_) => const WebControllerExample(
        kind: WebControllerExampleKind.search,
      ),
      visual: const ExampleVisual(icon: Icons.search),
    ),
    ExampleItem(
      title: 'Programmatic Search Results',
      description: 'Inspect typed match context and PDF geometry',
      routeType: ExampleRouteType.pageBuilder,
      pageBuilder: (_) => const WebControllerExample(
        kind: WebControllerExampleKind.programmaticSearch,
      ),
      visual: const ExampleVisual(icon: Icons.find_in_page_outlined),
    ),
  ],
);
