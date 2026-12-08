// Copyright © 2014-2026 PDF Technologies, Inc. All Rights Reserved.
//
// THIS SOURCE CODE AND ANY ACCOMPANYING DOCUMENTATION ARE PROTECTED BY INTERNATIONAL COPYRIGHT LAW
// AND MAY NOT BE RESOLD OR REDISTRIBUTED. USAGE IS BOUND TO THE ComPDFKit LICENSE AGREEMENT.
// UNAUTHORIZED REPRODUCTION OR DISTRIBUTION IS SUBJECT TO CIVIL AND CRIMINAL PENALTIES.
// This notice may not be removed from this file.

import 'package:compdfkit_flutter/compdfkit_web.dart';
import 'package:flutter/material.dart';

import '../../../../app/web_example_design.dart';
import '../web_viewer_session_controller.dart';
import '../web_viewer_tool_metadata.dart';
import '../widgets/web_control_components.dart';

class SearchControls extends StatefulWidget {
  const SearchControls({super.key, required this.session});

  final WebViewerSessionController session;

  @override
  State<SearchControls> createState() => _SearchControlsState();
}

class _SearchControlsState extends State<SearchControls> {
  final TextEditingController _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _clear() {
    _controller.clear();
    widget.session.clearSearch();
  }

  @override
  Widget build(BuildContext context) {
    final hasResults = widget.session.searchResults.isNotEmpty;
    return WebControlSection(
      title: 'Built-in search',
      description:
          'WebViewer owns the highlights. Flutter tracks the latest command and active result.',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          TextField(
            controller: _controller,
            enabled: !widget.session.isBusy,
            textInputAction: TextInputAction.search,
            decoration: webControlInputDecoration(
              label: 'Find in document',
              prefixIcon: const Icon(Icons.search, size: 19),
              suffixIcon: IconButton(
                tooltip: 'Clear search',
                onPressed: widget.session.canRun ? _clear : null,
                icon: const Icon(Icons.close, size: 18),
              ),
            ),
            onSubmitted: widget.session.canRun
                ? (value) => widget.session.search(value)
                : null,
          ),
          const SizedBox(height: 12),
          WebCommandButton(
            label: 'Search document',
            icon: Icons.search,
            primary: true,
            onPressed: widget.session.canRun
                ? () => widget.session.search(_controller.text)
                : null,
          ),
          const SizedBox(height: 8),
          OutlinedButton.icon(
            onPressed: widget.session.canRun &&
                    (hasResults || widget.session.searchPerformed)
                ? _clear
                : null,
            icon: const Icon(Icons.clear, size: 17),
            label: const Text('Clear highlights'),
          ),
          const SizedBox(height: 12),
          _BuiltInSearchState(session: widget.session),
          const SizedBox(height: 8),
          OutlinedButton(
            onPressed: widget.session.canRun
                ? widget.session.refreshSearchState
                : null,
            child: const Text('Refresh controller state'),
          ),
          if (hasResults) ...<Widget>[
            const SizedBox(height: 12),
            _SearchResultNavigation(session: widget.session),
            const SizedBox(height: 8),
            ...widget.session.searchResults.asMap().entries.map(
                  (entry) => ListTile(
                    dense: true,
                    selected:
                        entry.key == widget.session.activeSearchResultIndex,
                    title: Text(
                      entry.value.content.isEmpty
                          ? 'Match ${entry.key + 1}'
                          : entry.value.content,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    subtitle: Text(
                        'Page ${entry.value.pageIndex + 1} · match ${entry.value.pageResultIndex + 1}'),
                    onTap: widget.session.canRun
                        ? () =>
                            widget.session.selectActiveSearchResult(entry.key)
                        : null,
                  ),
                ),
          ],
        ],
      ),
    );
  }
}

class _BuiltInSearchState extends StatelessWidget {
  const _BuiltInSearchState({required this.session});

  final WebViewerSessionController session;

  @override
  Widget build(BuildContext context) {
    final results = session.searchResults;
    final message = session.searchCleared
        ? 'Highlights cleared.'
        : !session.searchPerformed
            ? 'No search has been run.'
            : results.isEmpty
                ? 'No matches for “${session.searchQuery}”.'
                : '${results.length} matches for “${session.searchQuery}”.';
    return DecoratedBox(
      decoration: BoxDecoration(
        color: WebExampleDesign.surfaceMuted,
        border: Border.all(color: WebExampleDesign.border),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Padding(
        padding: const EdgeInsets.all(10),
        child: Row(
          children: <Widget>[
            const Icon(Icons.manage_search,
                size: 18, color: WebExampleDesign.textMuted),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                message,
                style: const TextStyle(
                  color: WebExampleDesign.textMuted,
                  fontSize: 11.5,
                ),
              ),
            ),
            if (session.searchPerformed && results.isNotEmpty)
              Text(
                'Page ${session.pageIndex + 1}',
                style: const TextStyle(
                  color: WebExampleDesign.textMuted,
                  fontSize: 10.5,
                  fontWeight: FontWeight.w600,
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _SearchResultNavigation extends StatelessWidget {
  const _SearchResultNavigation({required this.session});

  final WebViewerSessionController session;

  @override
  Widget build(BuildContext context) {
    final active = (session.activeSearchResultIndex ?? 0) + 1;
    final total = session.searchResults.length;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: const Color(0xFFEAF2FF),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
        child: Row(
          children: <Widget>[
            Expanded(
              child: Text(
                'Result $active of $total',
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            IconButton(
              tooltip: 'Previous result',
              onPressed: session.canRun ? session.previousSearchResult : null,
              icon: const Icon(Icons.keyboard_arrow_up, size: 19),
            ),
            IconButton(
              tooltip: 'Next result',
              onPressed: session.canRun ? session.nextSearchResult : null,
              icon: const Icon(Icons.keyboard_arrow_down, size: 19),
            ),
          ],
        ),
      ),
    );
  }
}

class ToolSelectionControls extends StatefulWidget {
  const ToolSelectionControls({super.key, required this.session});

  final WebViewerSessionController session;

  @override
  State<ToolSelectionControls> createState() => _ToolSelectionControlsState();
}

class _ToolSelectionControlsState extends State<ToolSelectionControls> {
  final TextEditingController _runtimeNameController = TextEditingController();

  @override
  void dispose() {
    _runtimeNameController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final session = widget.session;
    final activeTool = session.activeViewerTool;
    final activeRuntimeName = session.activeRuntimeToolName;
    final availableTools = session.availableViewerTools.toList(growable: false);
    final quickSelection = switch (activeTool) {
      CPDFWebViewerTool.textSelection => <String>{'select'},
      CPDFWebViewerTool.freeText => <String>{'freeText'},
      _ when activeTool == null && activeRuntimeName == null => <String>{
          'view'
        },
      _ => <String>{},
    };
    final title = activeTool?.label ??
        (activeRuntimeName == null ? 'View PDF' : 'Runtime tool');
    final description = activeTool?.instruction ??
        (activeRuntimeName == null
            ? 'Navigate PDF pages without an active editing tool.'
            : 'The runtime-specific tool is active in WebViewer.');
    final api = activeTool == null
        ? activeRuntimeName == null
            ? 'clearViewerTool()'
            : "setTool('$activeRuntimeName')"
        : 'setViewerTool(${activeTool.name})';
    return WebControlSection(
      title: 'Viewer tool mode',
      description:
          'Use typed tools when possible. Availability is read from the active WebViewer runtime.',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          SegmentedButton<String>(
            showSelectedIcon: false,
            emptySelectionAllowed: true,
            style: SegmentedButton.styleFrom(
              textStyle: const TextStyle(fontSize: 11.5),
              padding: const EdgeInsets.symmetric(horizontal: 4),
              selectedBackgroundColor: WebExampleDesign.primarySoft,
              selectedForegroundColor: WebExampleDesign.primary,
            ),
            segments: const <ButtonSegment<String>>[
              ButtonSegment<String>(
                value: 'view',
                icon: Icon(Icons.pan_tool_alt_outlined, size: 16),
                label: Text('View'),
              ),
              ButtonSegment<String>(
                value: 'select',
                icon: Icon(Icons.text_fields_outlined, size: 16),
                label: Text('Select'),
              ),
              ButtonSegment<String>(
                value: 'freeText',
                icon: Icon(Icons.edit_note_outlined, size: 16),
                label: Text('Free text'),
              ),
            ],
            selected: quickSelection,
            onSelectionChanged: session.canRun
                ? (selection) {
                    switch (selection.first) {
                      case 'view':
                        session.clearViewerTool();
                      case 'select':
                        session.selectViewerTool(
                          CPDFWebViewerTool.textSelection,
                        );
                      case 'freeText':
                        session.selectViewerTool(CPDFWebViewerTool.freeText);
                    }
                  }
                : null,
          ),
          const SizedBox(height: 12),
          Row(
            children: <Widget>[
              Expanded(
                child: Text(
                  session.viewerToolsLoaded
                      ? '${availableTools.length} of ${CPDFWebViewerTool.values.length} typed tools available'
                      : 'Reading available tools...',
                  style: const TextStyle(
                    color: WebExampleDesign.textMuted,
                    fontSize: 11.5,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              IconButton(
                tooltip: 'Refresh available tools',
                onPressed:
                    session.canRun ? session.refreshAvailableViewerTools : null,
                icon: const Icon(Icons.refresh, size: 18),
              ),
            ],
          ),
          const SizedBox(height: 4),
          DropdownButtonFormField<CPDFWebViewerTool>(
            key: ValueKey<CPDFWebViewerTool?>(activeTool),
            initialValue:
                availableTools.contains(activeTool) ? activeTool : null,
            isExpanded: true,
            decoration: webControlInputDecoration(
              label: 'All available typed tools',
              prefixIcon: const Icon(Icons.build_outlined, size: 18),
            ),
            hint: Text(
              availableTools.isEmpty
                  ? 'No typed tools available'
                  : 'Choose tool',
            ),
            items: availableTools
                .map(
                  (tool) => DropdownMenuItem<CPDFWebViewerTool>(
                    value: tool,
                    child: Text(
                      '${tool.category.label} · ${tool.label}',
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(fontSize: 12),
                    ),
                  ),
                )
                .toList(growable: false),
            onChanged: session.canRun && availableTools.isNotEmpty
                ? (tool) {
                    if (tool != null) {
                      session.selectViewerTool(tool);
                    }
                  }
                : null,
          ),
          const SizedBox(height: 12),
          DecoratedBox(
            decoration: BoxDecoration(
              color: WebExampleDesign.surfaceMuted,
              border: Border.all(color: WebExampleDesign.border),
              borderRadius: BorderRadius.circular(6),
            ),
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  const Icon(
                    Icons.touch_app_outlined,
                    size: 18,
                    color: WebExampleDesign.primary,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text(
                          title,
                          key: const ValueKey<String>(
                            'active-viewer-tool-title',
                          ),
                          style: const TextStyle(
                            color: WebExampleDesign.text,
                            fontSize: 12.5,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 3),
                        Text(
                          description,
                          style: const TextStyle(
                            color: WebExampleDesign.textMuted,
                            fontSize: 11.5,
                            height: 1.4,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          api,
                          key: const ValueKey<String>(
                            'active-viewer-tool-api',
                          ),
                          style: const TextStyle(
                            color: WebExampleDesign.primary,
                            fontFamily: 'monospace',
                            fontSize: 10.5,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          ExpansionTile(
            tilePadding: EdgeInsets.zero,
            childrenPadding: EdgeInsets.zero,
            title: const Text(
              'Runtime-name compatibility',
              style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w700),
            ),
            subtitle: const Text(
              'Advanced: use only for tools missing from the typed enum.',
              style: TextStyle(fontSize: 11.5),
            ),
            children: <Widget>[
              TextField(
                controller: _runtimeNameController,
                enabled: session.canRun,
                decoration: webControlInputDecoration(
                  label: 'Runtime tool name',
                  hint: 'vendorToolName',
                  prefixIcon: const Icon(Icons.code, size: 18),
                ),
                onSubmitted: session.canRun ? session.selectRuntimeTool : null,
              ),
              const SizedBox(height: 8),
              WebCommandButton(
                label: 'Activate runtime tool',
                icon: Icons.play_arrow,
                onPressed: session.canRun
                    ? () => session.selectRuntimeTool(
                          _runtimeNameController.text,
                        )
                    : null,
              ),
            ],
          ),
          const SizedBox(height: 4),
          const Text(
            'A tool can still be rejected by the license, document permissions, or read-only state.',
            style: TextStyle(
              color: WebExampleDesign.textMuted,
              fontSize: 11,
              height: 1.4,
            ),
          ),
        ],
      ),
    );
  }
}

class ViewerPanelControls extends StatelessWidget {
  const ViewerPanelControls({super.key, required this.session});

  final WebViewerSessionController session;

  @override
  Widget build(BuildContext context) {
    final panel = session.activePanel;
    final supportsTabs = panel == CPDFWebViewerPanel.leftPanel;
    return WebControlSection(
      title: 'Panels & tabs',
      description:
          'Open a panel and choose its tab. Commands do not track changes made inside the Viewer.',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          DropdownButtonFormField<CPDFWebViewerPanel>(
            initialValue: panel,
            isExpanded: true,
            decoration: webControlInputDecoration(
              label: 'Panel',
              prefixIcon: const Icon(Icons.view_sidebar_outlined, size: 18),
            ),
            items: CPDFWebViewerPanel.values
                .where((value) => value.runtimeName != 'rightPanel')
                .map((value) => DropdownMenuItem(
                      value: value,
                      child: Text(value.name),
                    ))
                .toList(growable: false),
            onChanged: session.canRun
                ? (value) {
                    if (value != null) session.setPanel(value);
                  }
                : null,
          ),
          const SizedBox(height: 10),
          if (supportsTabs)
            DropdownButtonFormField<CPDFWebViewerTab>(
              initialValue: session.activePanelTab,
              isExpanded: true,
              decoration: webControlInputDecoration(
                label: 'Panel tab',
                prefixIcon: const Icon(Icons.tab_outlined, size: 18),
              ),
              items: CPDFWebViewerTab.values
                  .map((value) => DropdownMenuItem(
                        value: value,
                        child: Text(value.name),
                      ))
                  .toList(growable: false),
              onChanged: session.canRun
                  ? (value) {
                      if (value != null) session.setPanelTab(value);
                    }
                  : null,
            ),
          const SizedBox(height: 10),
          Wrap(spacing: 8, runSpacing: 8, children: [
            OutlinedButton(
                onPressed: session.canRun
                    ? () => session.setLeftPanelOpen(true)
                    : null,
                child: const Text('Open panel')),
            OutlinedButton(
                onPressed: session.canRun
                    ? () => session.setLeftPanelOpen(false)
                    : null,
                child: const Text('Close panel')),
          ]),
          const SizedBox(height: 8),
          const Text(
            'Only the left tab container supports tab selection. Other entries open their own SDK panel.',
            style: TextStyle(
              color: WebExampleDesign.textMuted,
              fontSize: 11,
              height: 1.4,
            ),
          ),
        ],
      ),
    );
  }
}
