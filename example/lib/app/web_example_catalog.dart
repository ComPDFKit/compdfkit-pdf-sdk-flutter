// Copyright © 2014-2026 PDF Technologies, Inc. All Rights Reserved.
//
// THIS SOURCE CODE AND ANY ACCOMPANYING DOCUMENTATION ARE PROTECTED BY INTERNATIONAL COPYRIGHT LAW
// AND MAY NOT BE RESOLD OR REDISTRIBUTED. USAGE IS BOUND TO THE ComPDFKit LICENSE AGREEMENT.
// UNAUTHORIZED REPRODUCTION OR DISTRIBUTION IS SUBJECT TO CIVIL AND CRIMINAL PENALTIES.
// This notice may not be removed from this file.

import 'package:flutter/material.dart';

import '../examples/web/controller/web_controller_scenario.dart';
import '../examples/web/document_business_scenario.dart';
import 'web_example_routes.dart';

/// A runnable entry displayed in a browser example category.
class WebExampleEntry {
  final String title;
  final String description;
  final IconData icon;
  final String routeName;

  const WebExampleEntry({
    required this.title,
    required this.description,
    required this.icon,
    required this.routeName,
  });
}

/// Metadata used to compose the browser example home and category pages.
class WebExampleCategory {
  final String id;
  final String title;
  final String description;
  final IconData icon;
  final Color iconBackground;
  final List<WebExampleEntry> entries;

  const WebExampleCategory({
    required this.id,
    required this.title,
    required this.description,
    required this.icon,
    required this.iconBackground,
    this.entries = const <WebExampleEntry>[],
  });
}

/// Basic Viewer is the quick-start entry, outside the capability categories.
const webQuickStart = WebExampleEntry(
  title: 'Basic Viewer',
  description: 'Open a PDF with the complete built-in WebViewer interface.',
  icon: Icons.picture_as_pdf_outlined,
  routeName: webViewerRouteName,
);

final List<WebExampleCategory> webExampleCategories = <WebExampleCategory>[
  WebExampleCategory(
    id: 'viewer-documents',
    title: 'Open Documents',
    description: 'Load PDFs from a URL, bytes, or a local file.',
    icon: Icons.folder_open_outlined,
    iconBackground: Color(0xFFEAF2FF),
    entries: [
      _controllerEntry(WebControllerExampleKind.documentUrl, Icons.link),
      _controllerEntry(
          WebControllerExampleKind.documentBytes, Icons.upload_file),
    ],
  ),
  WebExampleCategory(
    id: 'navigation-zoom',
    title: 'View & Search',
    description:
        'Navigate pages, zoom, find text, and switch interaction modes.',
    icon: Icons.manage_search_outlined,
    iconBackground: Color(0xFFEAF2FF),
    entries: [
      _controllerEntry(
          WebControllerExampleKind.pageNavigation, Icons.menu_book_outlined),
      _controllerEntry(WebControllerExampleKind.zoom, Icons.zoom_in),
      _controllerEntry(
          WebControllerExampleKind.readingOptions, Icons.view_week_outlined),
      _controllerEntry(WebControllerExampleKind.documentOutline,
          Icons.account_tree_outlined),
      _controllerEntry(
          WebControllerExampleKind.textSelection, Icons.text_fields_outlined),
      _controllerEntry(WebControllerExampleKind.search, Icons.search),
      _controllerEntry(WebControllerExampleKind.programmaticSearch,
          Icons.find_in_page_outlined),
      _controllerEntry(
          WebControllerExampleKind.toolSelection, Icons.edit_note_outlined),
    ],
  ),
  WebExampleCategory(
    id: 'tools-ui',
    title: 'Customize UI',
    description: 'Adjust panels, toolbar visibility, and appearance.',
    icon: Icons.tune,
    iconBackground: Color(0xFFEAF2FF),
    entries: [
      _controllerEntry(
          WebControllerExampleKind.runtimeViewerSettings, Icons.tune),
      _controllerEntry(
          WebControllerExampleKind.customUiExtensions, Icons.settings_outlined),
      _controllerEntry(
          WebControllerExampleKind.viewerPanels, Icons.view_sidebar_outlined),
      _controllerEntry(
          WebControllerExampleKind.viewerElements, Icons.widgets_outlined),
      _controllerEntry(
          WebControllerExampleKind.configuration, Icons.palette_outlined),
    ],
  ),
  WebExampleCategory(
    id: 'output',
    title: 'Save & Export',
    description: 'Inspect changes, export, download, and print.',
    icon: Icons.file_download_outlined,
    iconBackground: Color(0xFFE6F7F5),
    entries: [
      _controllerEntry(WebControllerExampleKind.exportPdf, Icons.ios_share),
      _controllerEntry(
          WebControllerExampleKind.downloadPrint, Icons.print_outlined),
    ],
  ),
  WebExampleCategory(
    id: 'document-business',
    title: 'Document APIs',
    description: 'Work with annotations, XFDF, form values and outlines.',
    icon: Icons.description_outlined,
    iconBackground: Color(0xFFE6F7F5),
    entries: [
      WebExampleEntry(
          title: 'Document Annotations',
          description:
              'Create and edit annotations, comments and review states.',
          icon: Icons.edit_note_outlined,
          routeName: webDocumentBusinessRouteName('annotations')),
      WebExampleEntry(
          title: 'Document XFDF',
          description: 'Exchange annotation data as XFDF text.',
          icon: Icons.swap_horiz,
          routeName: webDocumentBusinessRouteName('xfdf')),
      WebExampleEntry(
          title: 'Document Forms',
          description: 'Choose a field, apply a value and download a PDF copy.',
          icon: Icons.list_alt,
          routeName: webDocumentBusinessRouteName('forms')),
      WebExampleEntry(
          title: 'Document Outlines',
          description:
              'Browse the outline and select an entry to jump to its page.',
          icon: Icons.account_tree_outlined,
          routeName: webDocumentBusinessRouteName('outlines')),
    ],
  ),
];

final webIntegrationCategory = WebExampleCategory(
  id: 'integration-guides',
  title: 'Integration Guides',
  description:
      'Configure runtime loading and troubleshoot the Viewer lifecycle.',
  icon: Icons.integration_instructions_outlined,
  iconBackground: Color(0xFFF3F6FA),
  entries: [
    _controllerEntry(
        WebControllerExampleKind.runtimeConfiguration, Icons.settings_ethernet),
    _controllerEntry(WebControllerExampleKind.lifecycle, Icons.bolt_outlined),
  ],
);

/// Old category URLs stay valid without duplicating cards on the home page.
final Map<String, WebExampleCategory> webCategoryRoutes = {
  for (final category in [...webExampleCategories, webIntegrationCategory])
    category.id: category,
  'search': webExampleCategories[1],
  'events-state': webIntegrationCategory,
  'runtime-errors': webIntegrationCategory,
};

Iterable<WebExampleEntry> get webAllExamples sync* {
  yield webQuickStart;
  for (final category in [...webExampleCategories, webIntegrationCategory]) {
    yield* category.entries;
  }
}

List<WebExampleEntry> searchWebExamples(String query) {
  final term = query.trim().toLowerCase();
  if (term.isEmpty) return [];
  return webAllExamples.where((entry) {
    final apiNames = webControllerScenarios
        .where((s) => webControllerExampleRouteName(s.id) == entry.routeName)
        .expand((s) => s.apis)
        .join(' ');
    final documentApis = WebDocumentBusinessKind.values
        .where((kind) =>
            webDocumentBusinessRouteName(kind.name) == entry.routeName)
        .expand((kind) => kind.example.apis)
        .join(' ');
    return '${entry.title} ${entry.description} $apiNames $documentApis'
        .toLowerCase()
        .contains(term);
  }).toList(growable: false);
}

WebExampleEntry _controllerEntry(
  WebControllerExampleKind kind,
  IconData icon,
) {
  final scenario = kind.scenario;
  return WebExampleEntry(
    title: scenario.title,
    description: scenario.description,
    icon: icon,
    routeName: webControllerExampleRouteName(scenario.id),
  );
}

WebExampleCategory? webExampleCategoryForId(String id) {
  return webCategoryRoutes[id];
}
