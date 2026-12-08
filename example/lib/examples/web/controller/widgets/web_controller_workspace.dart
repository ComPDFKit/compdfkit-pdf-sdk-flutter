// Copyright © 2014-2026 PDF Technologies, Inc. All Rights Reserved.
//
// THIS SOURCE CODE AND ANY ACCOMPANYING DOCUMENTATION ARE PROTECTED BY INTERNATIONAL COPYRIGHT LAW
// AND MAY NOT BE RESOLD OR REDISTRIBUTED. USAGE IS BOUND TO THE ComPDFKit LICENSE AGREEMENT.
// UNAUTHORIZED REPRODUCTION OR DISTRIBUTION IS SUBJECT TO CIVIL AND CRIMINAL PENALTIES.
// This notice may not be removed from this file.

import 'package:flutter/material.dart';

import '../../shared/web_example_workspace.dart';
import '../web_controller_scenario.dart';
import '../web_viewer_session_controller.dart';
import 'web_control_panel.dart';
import 'web_viewer_stage.dart';

class WebControllerWorkspace extends StatelessWidget {
  const WebControllerWorkspace(
      {super.key, required this.scenario, required this.session});
  final WebControllerScenario scenario;
  final WebViewerSessionController session;

  @override
  Widget build(BuildContext context) => WebExampleWorkspace(
        viewer: WebViewerStage(session: session),
        panelBuilder: (bounded) => WebControlPanel(
            scenario: scenario, session: session, bounded: bounded),
        code: scenario.codeExample,
      );
}
