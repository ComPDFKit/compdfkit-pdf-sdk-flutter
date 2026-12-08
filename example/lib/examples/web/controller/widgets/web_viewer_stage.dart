// Copyright © 2014-2026 PDF Technologies, Inc. All Rights Reserved.
//
// THIS SOURCE CODE AND ANY ACCOMPANYING DOCUMENTATION ARE PROTECTED BY INTERNATIONAL COPYRIGHT LAW
// AND MAY NOT BE RESOLD OR REDISTRIBUTED. USAGE IS BOUND TO THE ComPDFKit LICENSE AGREEMENT.
// UNAUTHORIZED REPRODUCTION OR DISTRIBUTION IS SUBJECT TO CIVIL AND CRIMINAL PENALTIES.
// This notice may not be removed from this file.

import 'package:compdfkit_flutter/compdfkit_web.dart';
import 'package:flutter/material.dart';

import '../../shared/web_example_workspace.dart';
import '../web_viewer_session_controller.dart';

class WebViewerStage extends StatelessWidget {
  const WebViewerStage({super.key, required this.session});

  final WebViewerSessionController session;

  @override
  Widget build(BuildContext context) {
    return WebExampleViewerSurface(
      child: CPDFReaderWidget(
        key: ValueKey<int>(session.viewerGeneration),
        document: session.initialDocument,
        license: session.widgetLicense,
        configuration: session.configuration,
        onCreated: session.attach,
        onPageChanged: session.onPageChanged,
        onDocumentLoaded: session.onDocumentLoaded,
        onScaleChanged: session.onScaleChanged,
        onTextSelected: session.onTextSelected,
        onError: session.onViewerError,
      ),
    );
  }
}
