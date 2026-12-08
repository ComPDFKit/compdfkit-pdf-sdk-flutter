// Copyright © 2014-2026 PDF Technologies, Inc. All Rights Reserved.
//
// THIS SOURCE CODE AND ANY ACCOMPANYING DOCUMENTATION ARE PROTECTED BY INTERNATIONAL COPYRIGHT LAW
// AND MAY NOT BE RESOLD OR REDISTRIBUTED. USAGE IS BOUND TO THE ComPDFKit LICENSE AGREEMENT.
// UNAUTHORIZED REPRODUCTION OR DISTRIBUTION IS SUBJECT TO CIVIL AND CRIMINAL PENALTIES.
// This notice may not be removed from this file.

import 'package:flutter/material.dart';

import '../../shared/web_example_panel.dart';
import '../scenarios/web_scenario_controls.dart';
import '../web_controller_scenario.dart';
import '../web_viewer_session_controller.dart';
import 'web_operation_feedback.dart';

class WebControlPanel extends StatelessWidget {
  const WebControlPanel({
    super.key,
    required this.scenario,
    required this.session,
    required this.bounded,
  });

  final WebControllerScenario scenario;
  final WebViewerSessionController session;
  final bool bounded;

  @override
  Widget build(BuildContext context) {
    final controls = buildWebScenarioControls(scenario.kind, session);
    final feedback = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        WebOperationFeedbackView(feedback: session.feedback),
        if (session.viewerPhase == WebViewerPhase.error) ...[
          const SizedBox(height: 8),
          FilledButton.icon(
            onPressed: session.recreate,
            icon: const Icon(Icons.refresh),
            label: const Text('Recreate Viewer'),
          ),
          const Text(
              'Restores the default sample. Unsaved Viewer changes are discarded.'),
        ],
      ],
    );
    return WebExamplePanel(
      title: scenario.title,
      description: scenario.description,
      sourcePath: scenario.dartSourcePath,
      apis: scenario.apis,
      controls: controls,
      feedback: feedback,
      bounded: bounded,
    );
  }
}
