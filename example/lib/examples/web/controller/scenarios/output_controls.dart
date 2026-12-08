// Copyright © 2014-2026 PDF Technologies, Inc. All Rights Reserved.
//
// THIS SOURCE CODE AND ANY ACCOMPANYING DOCUMENTATION ARE PROTECTED BY INTERNATIONAL COPYRIGHT LAW
// AND MAY NOT BE RESOLD OR REDISTRIBUTED. USAGE IS BOUND TO THE ComPDFKit LICENSE AGREEMENT.
// UNAUTHORIZED REPRODUCTION OR DISTRIBUTION IS SUBJECT TO CIVIL AND CRIMINAL PENALTIES.
// This notice may not be removed from this file.

import 'package:flutter/material.dart';

import '../web_viewer_session_controller.dart';
import '../widgets/web_control_components.dart';

class ExportPdfControls extends StatefulWidget {
  const ExportPdfControls({super.key, required this.session});

  final WebViewerSessionController session;

  @override
  State<ExportPdfControls> createState() => _ExportPdfControlsState();
}

class _ExportPdfControlsState extends State<ExportPdfControls> {
  @override
  Widget build(BuildContext context) {
    return WebControlSection(
      title: 'Export options',
      description:
          'Export returns PDF bytes to the app. Download starts a browser file download.',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          WebCommandButton(
            label: 'Export PDF bytes',
            icon: Icons.ios_share_outlined,
            primary: true,
            onPressed: widget.session.canRun
                ? () => widget.session.exportPdf(saveAs: false)
                : null,
          ),
          const SizedBox(height: 8),
          WebCommandButton(
            label: 'Download PDF',
            icon: Icons.download_outlined,
            onPressed: widget.session.canRun ? widget.session.download : null,
          ),
          const SizedBox(height: 8),
          WebCommandButton(
            label: 'Check unsaved changes',
            icon: Icons.manage_search_outlined,
            onPressed:
                widget.session.canRun ? widget.session.inspectChanges : null,
          ),
          const SizedBox(height: 8),
          WebCommandButton(
            label: 'Export and reopen',
            icon: Icons.refresh,
            onPressed:
                widget.session.canRun ? widget.session.exportAndReopen : null,
          ),
          const Text(
              'Export PDF bytes keeps the result in the app. Download PDF uses the browser download flow.'),
        ],
      ),
    );
  }
}

class DownloadPrintControls extends StatelessWidget {
  const DownloadPrintControls({super.key, required this.session});

  final WebViewerSessionController session;

  @override
  Widget build(BuildContext context) {
    return WebControlSection(
      title: 'Browser output',
      description: 'These commands run directly from the user gesture.',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          WebCommandButton(
            label: 'Download PDF',
            icon: Icons.download_outlined,
            primary: true,
            onPressed: session.canRun ? session.download : null,
          ),
          const SizedBox(height: 10),
          WebCommandButton(
            label: 'Print document',
            icon: Icons.print_outlined,
            onPressed: session.canRun ? session.printDocument : null,
          ),
        ],
      ),
    );
  }
}
