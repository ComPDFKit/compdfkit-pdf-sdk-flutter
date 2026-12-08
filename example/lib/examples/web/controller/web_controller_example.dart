// Copyright © 2014-2026 PDF Technologies, Inc. All Rights Reserved.
//
// THIS SOURCE CODE AND ANY ACCOMPANYING DOCUMENTATION ARE PROTECTED BY INTERNATIONAL COPYRIGHT LAW
// AND MAY NOT BE RESOLD OR REDISTRIBUTED. USAGE IS BOUND TO THE ComPDFKit LICENSE AGREEMENT.
// UNAUTHORIZED REPRODUCTION OR DISTRIBUTION IS SUBJECT TO CIVIL AND CRIMINAL PENALTIES.
// This notice may not be removed from this file.

import 'package:compdfkit_flutter/compdfkit_web.dart';
import 'package:flutter/material.dart';

import '../shared/web_example_workspace.dart';
import '../../../constants/asset_paths.dart';
import '../web_example_runtime.dart';
import 'web_controller_scenario.dart';
import 'web_viewer_session_controller.dart';
import 'widgets/web_controller_workspace.dart';
import 'scenarios/runtime_controls.dart';

/// A runnable browser example for one group of WebViewer controller APIs.
class WebControllerExample extends StatefulWidget {
  const WebControllerExample({super.key, required this.kind});

  final WebControllerExampleKind kind;

  @override
  State<WebControllerExample> createState() => _WebControllerExampleState();
}

class _WebControllerExampleState extends State<WebControllerExample> {
  late final WebViewerSessionController _session;

  @override
  void initState() {
    super.initState();
    if (compdfkitWebExampleLicense.isNotEmpty) {
      ComPDFKitWeb.initialize(compdfkitWebExampleLicense);
    }
    _session = WebViewerSessionController(
      sampleDocumentUrl:
          Uri.base.resolve('assets/${AppAssets.pdfDocument}').toString(),
      assetBaseUrl: compdfkitWebAssetBaseUrl,
    );
    if (compdfkitWebExampleLicense.trim().isEmpty &&
        widget.kind == WebControllerExampleKind.runtimeConfiguration &&
        LicenseSourceControls.widgetLicense.trim().isNotEmpty) {
      _session.widgetLicense = LicenseSourceControls.widgetLicense;
    }
  }

  @override
  void dispose() {
    _session.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (compdfkitWebExampleLicense.trim().isEmpty &&
        _session.widgetLicense == null) {
      return const Scaffold(
        body: Center(child: Text('A WebViewer license is required.')),
      );
    }
    final scenario = widget.kind.scenario;
    return WebExamplePage(
      title: scenario.title,
      child: ListenableBuilder(
        listenable: _session,
        builder: (context, _) =>
            WebControllerWorkspace(scenario: scenario, session: _session),
      ),
    );
  }
}
