// Copyright © 2014-2026 PDF Technologies, Inc. All Rights Reserved.
//
// THIS SOURCE CODE AND ANY ACCOMPANYING DOCUMENTATION ARE PROTECTED BY INTERNATIONAL COPYRIGHT LAW
// AND MAY NOT BE RESOLD OR REDISTRIBUTED. USAGE IS BOUND TO THE ComPDFKit LICENSE AGREEMENT.
// UNAUTHORIZED REPRODUCTION OR DISTRIBUTION IS SUBJECT TO CIVIL AND CRIMINAL PENALTIES.
// This notice may not be removed from this file.

import 'package:flutter/material.dart';

import '../web_controller_scenario.dart';
import '../web_viewer_session_controller.dart';
import '../widgets/web_control_components.dart';
import 'document_source_controls.dart';
import 'navigation_zoom_controls.dart';
import 'output_controls.dart';
import 'reading_search_controls.dart';
import 'runtime_controls.dart';
import 'runtime_viewer_settings_controls.dart';
import 'search_tools_controls.dart';
import 'custom_ui_extensions_controls.dart';

Widget buildWebScenarioControls(
  WebControllerExampleKind kind,
  WebViewerSessionController session,
) {
  return switch (kind) {
    WebControllerExampleKind.runtimeViewerSettings =>
      RuntimeViewerSettingsControls(
          key: ValueKey(
              '${session.viewerGeneration}:${session.documentLoadedCount}'),
          session: session),
    WebControllerExampleKind.documentUrl =>
      UrlDocumentControls(session: session),
    WebControllerExampleKind.documentBytes =>
      BytesDocumentControls(session: session),
    WebControllerExampleKind.pageNavigation =>
      PageNavigationControls(session: session),
    WebControllerExampleKind.zoom => ZoomControls(session: session),
    WebControllerExampleKind.readingOptions =>
      ReadingOptionsControls(session: session),
    WebControllerExampleKind.documentOutline =>
      DocumentOutlineControls(session: session),
    WebControllerExampleKind.textSelection =>
      PdfTextSelectionControls(session: session),
    WebControllerExampleKind.search => SearchControls(session: session),
    WebControllerExampleKind.programmaticSearch =>
      ProgrammaticSearchControls(session: session),
    WebControllerExampleKind.toolSelection =>
      ToolSelectionControls(session: session),
    WebControllerExampleKind.viewerPanels =>
      ViewerPanelControls(session: session),
    WebControllerExampleKind.viewerElements => WebControlSection(
        title: 'Viewer elements',
        description:
            'Open containers or change element visibility. Commands do not track changes made inside the Viewer.',
        child: ViewerElementControls(
            key: ValueKey(session.viewerGeneration), session: session)),
    WebControllerExampleKind.customUiExtensions =>
      CustomUiExtensionsControls(session: session),
    WebControllerExampleKind.exportPdf => ExportPdfControls(session: session),
    WebControllerExampleKind.downloadPrint =>
      DownloadPrintControls(session: session),
    WebControllerExampleKind.configuration =>
      ViewerConfigurationControls(session: session),
    WebControllerExampleKind.runtimeConfiguration =>
      RuntimeConfigurationControls(session: session),
    WebControllerExampleKind.lifecycle => LifecycleControls(session: session),
  };
}
