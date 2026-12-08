// Copyright © 2014-2026 PDF Technologies, Inc. All Rights Reserved.
//
// THIS SOURCE CODE AND ANY ACCOMPANYING DOCUMENTATION ARE PROTECTED BY INTERNATIONAL COPYRIGHT LAW
// AND MAY NOT BE RESOLD OR REDISTRIBUTED. USAGE IS BOUND TO THE ComPDFKit LICENSE AGREEMENT.
// UNAUTHORIZED REPRODUCTION OR DISTRIBUTION IS SUBJECT TO CIVIL AND CRIMINAL PENALTIES.
// This notice may not be removed from this file.

import 'package:flutter/material.dart';

import '../../../app/web_example_design.dart';
import '../controller/widgets/web_control_components.dart';

/// Shared browser panel with persistent context and a scrollable workflow.
class WebExamplePanel extends StatefulWidget {
  const WebExamplePanel(
      {super.key,
      required this.title,
      required this.description,
      required this.sourcePath,
      required this.apis,
      required this.controls,
      required this.feedback,
      required this.bounded,
      this.icon = Icons.tune_rounded,
      this.groupedControls = false});
  final String title;
  final String description;
  final String sourcePath;
  final List<String> apis;
  final Widget controls;
  final Widget feedback;
  final bool bounded;
  final IconData icon;
  final bool groupedControls;

  @override
  State<WebExamplePanel> createState() => _WebExamplePanelState();
}

class _WebExamplePanelState extends State<WebExamplePanel> {
  final _scroll = ScrollController();
  // Keep the theme stable when typing rebuilds the panel controls.
  static final WidgetStateProperty<BorderSide> _outlineSide =
      WidgetStateProperty.resolveWith((states) => BorderSide(
          color: states.contains(WidgetState.disabled)
              ? WebExampleDesign.border
              : WebExampleDesign.borderDark));

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final inputText = theme.textTheme.bodyMedium
        ?.copyWith(fontSize: 13, height: 1.5, color: WebExampleDesign.text);
    final content = Padding(
      padding: const EdgeInsets.all(12),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        if (widget.groupedControls)
          widget.controls
        else
          Material(
              color: WebExampleDesign.surface,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(6),
                  side: const BorderSide(color: WebExampleDesign.border)),
              child: Padding(
                  padding: const EdgeInsets.all(12), child: widget.controls)),
        const SizedBox(height: 12),
        Material(
            color: WebExampleDesign.surface,
            shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(6),
                side: const BorderSide(color: WebExampleDesign.border)),
            clipBehavior: Clip.antiAlias,
            child: ExpansionTile(
              tilePadding: const EdgeInsets.symmetric(horizontal: 12),
              childrenPadding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
              iconColor: WebExampleDesign.textMuted,
              collapsedIconColor: WebExampleDesign.textMuted,
              dense: true,
              leading: const Icon(Icons.code_rounded,
                  size: 17, color: WebExampleDesign.textMuted),
              title: const Text('Example details',
                  style: TextStyle(
                      fontSize: 12, color: WebExampleDesign.textMuted)),
              children: [
                Align(
                    alignment: Alignment.centerLeft,
                    child: SelectableText(widget.sourcePath,
                        style: const TextStyle(
                            color: WebExampleDesign.textMuted,
                            fontSize: 11,
                            height: 1.5))),
                const SizedBox(height: 12),
                Align(
                    alignment: Alignment.centerLeft,
                    child: Wrap(
                        spacing: 5,
                        runSpacing: 5,
                        children: widget.apis
                            .map((api) => WebApiChip(label: api))
                            .toList()))
              ],
            )),
      ]),
    );
    return Theme(
      data: theme.copyWith(
        textTheme: theme.textTheme.copyWith(
            bodyMedium: inputText,
            bodyLarge: inputText,
            titleMedium: inputText?.copyWith(fontWeight: FontWeight.w500)),
        filledButtonTheme: FilledButtonThemeData(
            style: theme.filledButtonTheme.style?.copyWith(
                textStyle: const WidgetStatePropertyAll(
                    TextStyle(fontSize: 13, fontWeight: FontWeight.w600)))),
        outlinedButtonTheme: OutlinedButtonThemeData(
            style: theme.outlinedButtonTheme.style?.copyWith(
                textStyle: const WidgetStatePropertyAll(
                    TextStyle(fontSize: 13, fontWeight: FontWeight.w500)),
                side: _outlineSide)),
        expansionTileTheme: const ExpansionTileThemeData(
            shape: Border(),
            collapsedShape: Border(),
            iconColor: WebExampleDesign.textMuted,
            collapsedIconColor: WebExampleDesign.textMuted),
      ),
      child: Material(
        key: const ValueKey('web-control-panel'),
        color: WebExampleDesign.panelBackground,
        shape: RoundedRectangleBorder(
            side: const BorderSide(color: WebExampleDesign.border),
            borderRadius: BorderRadius.circular(6)),
        clipBehavior: Clip.antiAlias,
        child: Column(
            mainAxisSize: widget.bounded ? MainAxisSize.max : MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Container(
                  key: const ValueKey('web-panel-heading'),
                  padding: const EdgeInsets.all(16),
                  decoration: const BoxDecoration(
                      color: WebExampleDesign.surface,
                      border: Border(
                          bottom: BorderSide(color: WebExampleDesign.border))),
                  child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(children: [
                          Container(
                              width: 32,
                              height: 32,
                              decoration: BoxDecoration(
                                  color: WebExampleDesign.primarySoft,
                                  borderRadius: BorderRadius.circular(6)),
                              child: Icon(widget.icon,
                                  size: 18, color: WebExampleDesign.primary)),
                          const SizedBox(width: 10),
                          Expanded(
                              child: Text(widget.title,
                                  style: const TextStyle(
                                      color: WebExampleDesign.text,
                                      fontSize: 15,
                                      height: 1.3,
                                      fontWeight: FontWeight.w600))),
                        ]),
                        const SizedBox(height: 10),
                        Text(widget.description,
                            style: const TextStyle(
                                color: WebExampleDesign.textMuted,
                                fontSize: 12,
                                height: 1.5)),
                      ])),
              if (widget.bounded)
                Expanded(
                    child: ScrollConfiguration(
                        behavior: ScrollConfiguration.of(context)
                            .copyWith(scrollbars: false),
                        child: Scrollbar(
                            controller: _scroll,
                            thumbVisibility: true,
                            thickness: 3,
                            radius: const Radius.circular(8),
                            child: SingleChildScrollView(
                                controller: _scroll, child: content))))
              else
                content,
              Container(
                  padding: const EdgeInsets.all(12),
                  decoration: const BoxDecoration(
                      color: WebExampleDesign.surface,
                      border: Border(
                          top: BorderSide(color: WebExampleDesign.border))),
                  child: widget.feedback),
            ]),
      ),
    );
  }
}

/// A typed section boundary keeps M2 controls grouped without inspecting labels.
class WebPanelSectionHeading extends StatelessWidget {
  const WebPanelSectionHeading(
      {super.key, required this.title, this.description});
  final String title;
  final String? description;

  @override
  Widget build(BuildContext context) =>
      Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(title,
            style: const TextStyle(
                fontSize: 12,
                height: 1.4,
                fontWeight: FontWeight.w600,
                color: WebExampleDesign.text)),
        if (description != null) ...[
          const SizedBox(height: 4),
          Text(description!,
              style: const TextStyle(
                  fontSize: 12, height: 1.5, color: WebExampleDesign.textMuted))
        ],
      ]);
}

/// Subtle bordered groups match the cards on the example catalog.
class WebPanelSection extends StatelessWidget {
  const WebPanelSection(
      {super.key, required this.heading, required this.children});
  final WebPanelSectionHeading heading;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => Material(
        color: WebExampleDesign.surface,
        shape: RoundedRectangleBorder(
            side: const BorderSide(color: WebExampleDesign.border),
            borderRadius: BorderRadius.circular(6)),
        clipBehavior: Clip.antiAlias,
        child: Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  heading,
                  for (final child in children) ...[
                    const SizedBox(height: 10),
                    child
                  ],
                ])),
      );
}
