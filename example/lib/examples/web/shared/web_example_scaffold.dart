// Copyright © 2014-2026 PDF Technologies, Inc. All Rights Reserved.
//
// THIS SOURCE CODE AND ANY ACCOMPANYING DOCUMENTATION ARE PROTECTED BY INTERNATIONAL COPYRIGHT LAW
// AND MAY NOT BE RESOLD OR REDISTRIBUTED. USAGE IS BOUND TO THE ComPDFKit LICENSE AGREEMENT.
// UNAUTHORIZED REPRODUCTION OR DISTRIBUTION IS SUBJECT TO CIVIL AND CRIMINAL PENALTIES.
// This notice may not be removed from this file.

import 'package:flutter/material.dart';

import '../../../widgets/app_toolbar.dart';

/// Shared visual structure for a focused Web SDK example.
class WebExampleScaffold extends StatelessWidget {
  /// Creates a page with controls, a WebViewer surface, and optional feedback.
  const WebExampleScaffold({
    super.key,
    required this.title,
    required this.subtitle,
    required this.viewer,
    this.controls = const <Widget>[],
    this.status,
    this.error,
    this.feedbackTextAlign = TextAlign.center,
  });

  /// Page title shown in the application toolbar.
  final String title;

  /// Short explanation of the API group demonstrated by this page.
  final String subtitle;

  /// WebViewer Widget supplied by the example page.
  final Widget viewer;

  /// Controls supplied by the example page and arranged responsively.
  final List<Widget> controls;

  /// Optional operation result displayed below the viewer.
  final String? status;

  /// Optional concise error displayed below the viewer.
  final String? error;

  /// Feedback alignment; structured field lists can use start alignment.
  final TextAlign feedbackTextAlign;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: Column(
          children: <Widget>[
            AppToolbar(
              title: title,
              subtitle: subtitle,
              onBack: () => Navigator.maybePop(context),
            ),
            if (controls.isNotEmpty)
              Material(
                color: colorScheme.surfaceContainerLow,
                child: Padding(
                  padding: const EdgeInsets.all(8),
                  child: SizedBox(
                    width: double.infinity,
                    child: ConstrainedBox(
                      constraints: BoxConstraints(
                          maxHeight: MediaQuery.sizeOf(context).height * 0.35),
                      child: _WebExampleScrollRegion(
                        // Floating input labels paint beyond the field bounds.
                        padding: const EdgeInsets.fromLTRB(0, 8, 8, 8),
                        child: Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          children: <Widget>[
                            for (final control in controls)
                              ConstrainedBox(
                                constraints:
                                    const BoxConstraints(minHeight: 44),
                                child: control,
                              ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            Expanded(child: viewer),
            if (status != null || error != null)
              Material(
                color: error == null
                    ? colorScheme.surfaceContainerLow
                    : colorScheme.errorContainer,
                child: Padding(
                  padding: const EdgeInsets.all(8),
                  child: SizedBox(
                    width: double.infinity,
                    child: Semantics(
                      label: error ?? status!,
                      liveRegion: true,
                      excludeSemantics: true,
                      child: ConstrainedBox(
                        constraints: BoxConstraints(
                            maxHeight: MediaQuery.sizeOf(context).height * 0.2),
                        child: _WebExampleScrollRegion(
                            child: SelectableText(
                          error ?? status!,
                          key: const ValueKey<String>('web-example-feedback'),
                          textAlign: feedbackTextAlign,
                          style: TextStyle(
                            color: error == null
                                ? colorScheme.onSurfaceVariant
                                : colorScheme.onErrorContainer,
                          ),
                        )),
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

// Each region owns its controller so controls and feedback scroll independently.
class _WebExampleScrollRegion extends StatefulWidget {
  const _WebExampleScrollRegion({
    required this.child,
    this.padding = const EdgeInsets.only(right: 8),
  });
  final Widget child;
  final EdgeInsets padding;

  @override
  State<_WebExampleScrollRegion> createState() =>
      _WebExampleScrollRegionState();
}

class _WebExampleScrollRegionState extends State<_WebExampleScrollRegion> {
  final _controller = ScrollController();

  @override
  Widget build(BuildContext context) {
    return ScrollConfiguration(
      behavior: ScrollConfiguration.of(context).copyWith(scrollbars: false),
      child: Scrollbar(
        controller: _controller,
        thumbVisibility: true,
        thickness: 4,
        child: SingleChildScrollView(
            controller: _controller,
            child: Padding(padding: widget.padding, child: widget.child)),
      ),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }
}
