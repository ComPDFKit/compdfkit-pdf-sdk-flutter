// Copyright © 2014-2026 PDF Technologies, Inc. All Rights Reserved.
//
// THIS SOURCE CODE AND ANY ACCOMPANYING DOCUMENTATION ARE PROTECTED BY INTERNATIONAL COPYRIGHT LAW
// AND MAY NOT BE RESOLD OR REDISTRIBUTED. USAGE IS BOUND TO THE ComPDFKit LICENSE AGREEMENT.
// UNAUTHORIZED REPRODUCTION OR DISTRIBUTION IS SUBJECT TO CIVIL AND CRIMINAL PENALTIES.
// This notice may not be removed from this file.

import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../app/web_example_design.dart';
import '../controller/widgets/web_code_disclosure.dart';

/// Common page chrome for browser examples, independent of SDK state.
class WebExamplePage extends StatelessWidget {
  const WebExamplePage({super.key, required this.title, required this.child});
  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) => Scaffold(
        backgroundColor: WebExampleDesign.background,
        body: SafeArea(
          bottom: false,
          child: Column(children: [
            Material(
              color: WebExampleDesign.surface,
              child: Container(
                height: 56,
                padding: const EdgeInsets.symmetric(horizontal: 16),
                decoration: const BoxDecoration(
                  border: Border(
                      bottom: BorderSide(color: WebExampleDesign.border)),
                ),
                child: Row(children: [
                  IconButton(
                    tooltip: 'Back to examples',
                    onPressed: () => Navigator.maybePop(context),
                    icon: const Icon(Icons.arrow_back, size: 18),
                    color: WebExampleDesign.textMuted,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                      child: Text(title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                              color: WebExampleDesign.text,
                              fontSize: 14,
                              fontWeight: FontWeight.w700))),
                ]),
              ),
            ),
            Expanded(child: child),
          ]),
        ),
      );
}

/// Responsive presentation slots shared by controller and document examples.
class WebExampleWorkspace extends StatefulWidget {
  const WebExampleWorkspace(
      {super.key,
      required this.viewer,
      required this.panelBuilder,
      required this.code});
  final Widget viewer;
  final Widget Function(bool bounded) panelBuilder;
  final String code;

  @override
  State<WebExampleWorkspace> createState() => _WebExampleWorkspaceState();
}

class _WebExampleWorkspaceState extends State<WebExampleWorkspace> {
  // Reparent the same viewer when crossing the breakpoint; never reload the PDF.
  final _viewerKey = GlobalKey();
  final _panelKey = GlobalKey();

  @override
  Widget build(BuildContext context) =>
      LayoutBuilder(builder: (context, constraints) {
        final wide =
            constraints.maxWidth >= WebExampleDesign.workspaceBreakpoint;
        final viewer = KeyedSubtree(key: _viewerKey, child: widget.viewer);
        final panel =
            KeyedSubtree(key: _panelKey, child: widget.panelBuilder(wide));
        final height = math.max(WebExampleDesign.workspaceMinimumViewerHeight,
            constraints.maxHeight - 92);
        return SingleChildScrollView(
          key: const ValueKey('web-workspace-scroll'),
          padding: wide
              ? const EdgeInsets.all(16)
              : const EdgeInsets.fromLTRB(12, 12, 12, 24),
          child: Column(children: [
            if (wide)
              SizedBox(
                  height: height,
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Expanded(child: viewer),
                      const SizedBox(width: 16),
                      SizedBox(
                          width: WebExampleDesign.workspacePanelWidth,
                          child: panel)
                    ],
                  ))
            else ...[
              SizedBox(
                  height: (constraints.maxHeight * .62).clamp(500.0, 720.0),
                  child: viewer),
              const SizedBox(height: 12),
              panel,
            ],
            const SizedBox(height: 12),
            WebCodeDisclosure(code: widget.code),
          ]),
        );
      });
}

/// Viewer decoration; the caller owns the SDK widget and its lifecycle.
class WebExampleViewerSurface extends StatelessWidget {
  const WebExampleViewerSurface({super.key, required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) => DecoratedBox(
        key: const ValueKey('web-viewer-stage'),
        decoration: BoxDecoration(
            color: WebExampleDesign.workspace,
            border: Border.all(color: WebExampleDesign.borderDark),
            borderRadius: BorderRadius.circular(6)),
        child: ClipRRect(borderRadius: BorderRadius.circular(5), child: child),
      );
}
