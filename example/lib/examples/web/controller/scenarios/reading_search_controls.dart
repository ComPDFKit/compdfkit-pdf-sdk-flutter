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
import '../widgets/web_control_components.dart';

class ReadingOptionsControls extends StatelessWidget {
  const ReadingOptionsControls({super.key, required this.session});

  final WebViewerSessionController session;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        WebControlSection(
          title: 'Page fit',
          description: session.scale == null
              ? 'Choose how the current page fits the Viewer.'
              : 'Live scale: ${(session.scale! * 100).round()}%',
          child: _CompactSegmentedButton<CPDFWebFitMode>(
            key: const ValueKey<String>('reading-fit-mode'),
            values: CPDFWebFitMode.values,
            selected: session.fitMode,
            label: _fitLabel,
            enabled: session.canRun,
            onSelected: session.setFitMode,
          ),
        ),
        const _SectionDivider(),
        WebControlSection(
          title: 'Page spread',
          description: 'Control how many PDF pages are shown together.',
          child: _CompactSegmentedButton<CPDFWebSpreadMode>(
            key: const ValueKey<String>('reading-spread-mode'),
            values: CPDFWebSpreadMode.values,
            selected: session.spreadMode,
            label: _spreadLabel,
            enabled: session.canRun,
            onSelected: session.setSpreadMode,
          ),
        ),
        const _SectionDivider(),
        WebControlSection(
          title: 'Scrolling',
          description: 'Choose how pages advance through the viewport.',
          child: _CompactSegmentedButton<CPDFWebScrollMode>(
            key: const ValueKey<String>('reading-scroll-mode'),
            values: CPDFWebScrollMode.values,
            selected: session.scrollMode,
            label: _scrollLabel,
            enabled: session.canRun,
            onSelected: session.setScrollMode,
          ),
        ),
        const _SectionDivider(),
        WebControlSection(
          title: 'View rotation',
          description: 'Rotates the Viewer without changing PDF page metadata.',
          child: Row(
            children: <Widget>[
              IconButton.outlined(
                tooltip: 'Rotate counterclockwise',
                onPressed:
                    session.canRun ? () => session.rotateView(-90) : null,
                icon: const Icon(Icons.rotate_left),
              ),
              Expanded(
                child: Text(
                  '${session.viewRotation}°',
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    color: WebExampleDesign.text,
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              IconButton.outlined(
                tooltip: 'Rotate clockwise',
                onPressed: session.canRun ? () => session.rotateView(90) : null,
                icon: const Icon(Icons.rotate_right),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class DocumentOutlineControls extends StatelessWidget {
  const DocumentOutlineControls({super.key, required this.session});

  final WebViewerSessionController session;

  @override
  Widget build(BuildContext context) {
    return WebControlSection(
      title: 'Document outline',
      description:
          'Read the immutable outline tree and navigate page destinations.',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          WebCommandButton(
            label: session.outlineLoaded ? 'Refresh outline' : 'Read outline',
            icon: Icons.account_tree_outlined,
            primary: !session.outlineLoaded,
            onPressed: session.canRun ? session.loadOutlines : null,
          ),
          const SizedBox(height: 8),
          OutlinedButton(
            onPressed: session.canRun
                ? () async {
                    final loaded = await session.loadUrl(
                      Uri.base
                          .resolve('assets/assets/web_outline_details.pdf')
                          .toString(),
                    );
                    if (loaded) {
                      await session.loadOutlines();
                    }
                  }
                : null,
            child: const Text('Load outline details sample'),
          ),
          const SizedBox(height: 12),
          Container(
            key: const ValueKey<String>('document-outline-results'),
            constraints: const BoxConstraints(minHeight: 180, maxHeight: 420),
            decoration: BoxDecoration(
              color: WebExampleDesign.surfaceMuted,
              border: Border.all(color: WebExampleDesign.border),
              borderRadius: BorderRadius.circular(6),
            ),
            child: _OutlineContent(
                key: ValueKey(
                    '${session.viewerGeneration}:${session.documentLoadedCount}'),
                session: session),
          ),
        ],
      ),
    );
  }
}

class _OutlineContent extends StatefulWidget {
  const _OutlineContent({super.key, required this.session});

  final WebViewerSessionController session;

  @override
  State<_OutlineContent> createState() => _OutlineContentState();
}

class _OutlineContentState extends State<_OutlineContent> {
  CPDFWebOutline? selected;
  WebViewerSessionController get session => widget.session;
  @override
  Widget build(BuildContext context) {
    if (!session.outlineLoaded) {
      return const _PanelEmptyState(
        icon: Icons.toc_outlined,
        title: 'Outline not loaded',
        message: 'Read the outline to inspect document destinations.',
      );
    }
    if (session.outlines.isEmpty) {
      return const _PanelEmptyState(
        icon: Icons.format_list_bulleted,
        title: 'No outline',
        message: 'This PDF does not contain outline entries.',
      );
    }
    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Column(
        children: <Widget>[
          for (final outline in session.outlines)
            _OutlineTile(
                outline: outline,
                session: session,
                onSelected: (value) => setState(() => selected = value)),
          const Divider(height: 24),
          Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Text('Destination details',
                      style: TextStyle(fontWeight: FontWeight.w600)),
                  const SizedBox(height: 8),
                  if (selected == null)
                    const Text(
                        'Select an outline item to inspect its destination.')
                  else ...[
                    Text(selected!.title),
                    const SizedBox(height: 8),
                    SelectableText('URL: ${selected!.url ?? 'Not provided'}'),
                    Text(
                        'Destination X: ${selected!.destinationX ?? 'Not provided'}'),
                    Text(
                        'Destination Y: ${selected!.destinationY ?? 'Not provided'}'),
                    const SizedBox(height: 12),
                    OutlinedButton(
                        onPressed: session.canRun && selected!.pageIndex != null
                            ? () => session.openOutline(selected!)
                            : null,
                        child: const Text('Go to page')),
                    const Text(
                        'Raw SDK coordinates, not Flutter pixels. Navigation uses the page only.'),
                  ],
                ],
              )),
        ],
      ),
    );
  }
}

class _OutlineTile extends StatelessWidget {
  const _OutlineTile(
      {required this.outline,
      required this.session,
      required this.onSelected,
      this.depth = 0});

  final CPDFWebOutline outline;
  final WebViewerSessionController session;
  final int depth;
  final ValueChanged<CPDFWebOutline> onSelected;

  @override
  Widget build(BuildContext context) {
    final pageIndex = outline.pageIndex;
    return Column(
      children: <Widget>[
        InkWell(
          onTap: () => onSelected(outline),
          child: Padding(
            padding: EdgeInsets.fromLTRB(10 + depth * 14, 8, 8, 8),
            child: Row(
              children: <Widget>[
                Icon(
                  pageIndex == null
                      ? Icons.link_outlined
                      : Icons.bookmark_border,
                  size: 17,
                  color: WebExampleDesign.textMuted,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    outline.title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontSize: 12.5),
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  pageIndex == null
                      ? (outline.url == null ? 'No page target' : 'External')
                      : 'Page ${pageIndex + 1}',
                  style: const TextStyle(
                    color: WebExampleDesign.textMuted,
                    fontSize: 10.5,
                  ),
                ),
              ],
            ),
          ),
        ),
        for (final child in outline.children)
          _OutlineTile(
              outline: child,
              session: session,
              onSelected: onSelected,
              depth: depth + 1),
      ],
    );
  }
}

class PdfTextSelectionControls extends StatelessWidget {
  const PdfTextSelectionControls({super.key, required this.session});

  final WebViewerSessionController session;

  @override
  Widget build(BuildContext context) {
    final hasText = session.selectedText.isNotEmpty;
    return WebControlSection(
      title: 'Selected text',
      description:
          'Select text in the PDF. The callback reads it automatically, or refresh it manually.',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          WebCommandButton(
            label: 'Refresh selection',
            icon: Icons.refresh,
            onPressed: session.canRun ? session.readSelectedText : null,
          ),
          const SizedBox(height: 12),
          Container(
            key: const ValueKey<String>('selected-text-result'),
            constraints: const BoxConstraints(minHeight: 160),
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: WebExampleDesign.surfaceMuted,
              border: Border.all(color: WebExampleDesign.border),
              borderRadius: BorderRadius.circular(6),
            ),
            child: SelectableText(
              hasText
                  ? session.selectedText
                  : session.selectionRead
                      ? 'No text is currently selected.'
                      : 'No selection has been read yet.',
              style: TextStyle(
                color: hasText
                    ? WebExampleDesign.text
                    : WebExampleDesign.textMuted,
                fontSize: 12.5,
                height: 1.5,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class ProgrammaticSearchControls extends StatefulWidget {
  const ProgrammaticSearchControls({super.key, required this.session});

  final WebViewerSessionController session;

  @override
  State<ProgrammaticSearchControls> createState() =>
      _ProgrammaticSearchControlsState();
}

class _ProgrammaticSearchControlsState
    extends State<ProgrammaticSearchControls> {
  final TextEditingController _queryController = TextEditingController();
  WebProgrammaticSearchScope _scope = WebProgrammaticSearchScope.document;

  @override
  void dispose() {
    _queryController.dispose();
    super.dispose();
  }

  void _search() {
    widget.session.runProgrammaticSearch(_queryController.text, _scope);
  }

  @override
  Widget build(BuildContext context) {
    final session = widget.session;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        WebControlSection(
          title: 'Search result data',
          description:
              'Reads typed search data and selects the corresponding Viewer search result by page and match index.',
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              TextField(
                controller: _queryController,
                enabled: !session.isBusy,
                textInputAction: TextInputAction.search,
                decoration: webControlInputDecoration(
                  label: 'Find result data',
                  prefixIcon: const Icon(Icons.data_object, size: 19),
                ),
                onSubmitted: session.canRun ? (_) => _search() : null,
              ),
              const SizedBox(height: 10),
              _CompactSegmentedButton<WebProgrammaticSearchScope>(
                key: const ValueKey<String>('programmatic-search-scope'),
                values: WebProgrammaticSearchScope.values,
                selected: _scope,
                label: (value) => switch (value) {
                  WebProgrammaticSearchScope.document => 'Document',
                  WebProgrammaticSearchScope.currentPage => 'Current page',
                },
                enabled: session.canRun,
                onSelected: (value) => setState(() => _scope = value),
              ),
              const SizedBox(height: 10),
              Row(
                children: <Widget>[
                  Expanded(
                    child: WebCommandButton(
                      label: 'Search data',
                      icon: Icons.search,
                      primary: true,
                      onPressed: session.canRun ? _search : null,
                    ),
                  ),
                  const SizedBox(width: 8),
                  IconButton.outlined(
                    tooltip: 'Clear results',
                    onPressed: session.canRun &&
                            session.programmaticSearchResults.isNotEmpty
                        ? session.clearProgrammaticSearch
                        : null,
                    icon: const Icon(Icons.clear),
                  ),
                ],
              ),
            ],
          ),
        ),
        const _SectionDivider(),
        WebControlSection(
          title: 'Typed matches',
          description: _resultSummary(session),
          child: _ProgrammaticResults(session: session),
        ),
      ],
    );
  }
}

class _ProgrammaticResults extends StatelessWidget {
  const _ProgrammaticResults({required this.session});

  final WebViewerSessionController session;

  @override
  Widget build(BuildContext context) {
    final results = session.programmaticSearchResults;
    if (results.isEmpty) {
      return SizedBox(
        height: 170,
        child: _PanelEmptyState(
          icon: session.programmaticSearchCleared
              ? Icons.clear_all
              : Icons.manage_search,
          title: session.programmaticSearchCleared
              ? 'Results cleared'
              : session.programmaticSearchPerformed
                  ? 'No matches'
                  : 'No search yet',
          message: session.programmaticSearchPerformed
              ? 'Try another query or search the entire document.'
              : 'Search to inspect typed text and PDF coordinates.',
        ),
      );
    }
    return SizedBox(
      height: 360,
      child: ListView.separated(
        itemCount: results.length,
        separatorBuilder: (_, __) => const SizedBox(height: 6),
        itemBuilder: (context, index) {
          final result = results[index];
          final selected = index == session.selectedProgrammaticResultIndex;
          return _ProgrammaticResultTile(
            result: result,
            selected: selected,
            onTap: session.canRun
                ? () => session.selectProgrammaticResult(index)
                : null,
          );
        },
      ),
    );
  }
}

class _ProgrammaticResultTile extends StatelessWidget {
  const _ProgrammaticResultTile({
    required this.result,
    required this.selected,
    required this.onTap,
  });

  final CPDFWebSearchResult result;
  final bool selected;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final content = result.content.isEmpty ? result.query : result.content;
    return Material(
      color: selected ? WebExampleDesign.primarySoft : WebExampleDesign.surface,
      shape: RoundedRectangleBorder(
        side: BorderSide(
          color:
              selected ? WebExampleDesign.primary : WebExampleDesign.borderDark,
        ),
        borderRadius: BorderRadius.circular(6),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(6),
        child: Padding(
          padding: const EdgeInsets.all(10),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Row(
                children: <Widget>[
                  Expanded(
                    child: Text(
                      'Page ${result.pageIndex + 1} · Match ${result.pageResultIndex + 1}',
                      style: const TextStyle(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  Text(
                    '${result.quads.length} quad${result.quads.length == 1 ? '' : 's'}',
                    style: const TextStyle(
                      color: WebExampleDesign.textMuted,
                      fontSize: 10.5,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              Text.rich(
                TextSpan(children: _highlightMatches(content, result.query)),
                maxLines: selected ? 5 : 3,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(fontSize: 12, height: 1.4),
              ),
              if (selected && result.quads.isNotEmpty) ...<Widget>[
                const SizedBox(height: 8),
                const Divider(height: 1, color: WebExampleDesign.border),
                const SizedBox(height: 8),
                for (var index = 0; index < result.quads.length; index++)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 3),
                    child: Text(
                      'Quad ${index + 1}: ${_formatQuad(result.quads[index])}',
                      style: const TextStyle(
                        color: WebExampleDesign.textMuted,
                        fontFamily: 'monospace',
                        fontSize: 10.5,
                      ),
                    ),
                  ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _CompactSegmentedButton<T> extends StatelessWidget {
  const _CompactSegmentedButton({
    super.key,
    required this.values,
    required this.selected,
    required this.label,
    required this.enabled,
    required this.onSelected,
  });

  final List<T> values;
  final T selected;
  final String Function(T value) label;
  final bool enabled;
  final ValueChanged<T> onSelected;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      child: SegmentedButton<T>(
        showSelectedIcon: false,
        style: SegmentedButton.styleFrom(
          textStyle: const TextStyle(fontSize: 11.5),
          padding: const EdgeInsets.symmetric(horizontal: 6),
          selectedBackgroundColor: WebExampleDesign.primarySoft,
          selectedForegroundColor: WebExampleDesign.primary,
        ),
        segments: values
            .map((value) =>
                ButtonSegment<T>(value: value, label: Text(label(value))))
            .toList(growable: false),
        selected: <T>{selected},
        onSelectionChanged:
            enabled ? (selection) => onSelected(selection.first) : null,
      ),
    );
  }
}

class _PanelEmptyState extends StatelessWidget {
  const _PanelEmptyState({
    required this.icon,
    required this.title,
    required this.message,
  });

  final IconData icon;
  final String title;
  final String message;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Icon(icon, color: WebExampleDesign.textMuted, size: 26),
            const SizedBox(height: 8),
            Text(
              title,
              textAlign: TextAlign.center,
              style:
                  const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 4),
            Text(
              message,
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: WebExampleDesign.textMuted,
                fontSize: 11.5,
                height: 1.4,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SectionDivider extends StatelessWidget {
  const _SectionDivider();

  @override
  Widget build(BuildContext context) => const Padding(
        padding: EdgeInsets.symmetric(vertical: 18),
        child: Divider(height: 1, color: WebExampleDesign.border),
      );
}

String _fitLabel(CPDFWebFitMode mode) => switch (mode) {
      CPDFWebFitMode.page => 'Page',
      CPDFWebFitMode.width => 'Width',
      CPDFWebFitMode.actualSize => 'Actual size (100%)',
    };

String _spreadLabel(CPDFWebSpreadMode mode) => switch (mode) {
      CPDFWebSpreadMode.singlePage => 'Single',
      CPDFWebSpreadMode.doublePage => 'Double',
      CPDFWebSpreadMode.book => 'Book',
    };

String _scrollLabel(CPDFWebScrollMode mode) => switch (mode) {
      CPDFWebScrollMode.vertical => 'Vertical',
      CPDFWebScrollMode.horizontal => 'Horizontal',
    };

String _resultSummary(WebViewerSessionController session) {
  if (session.programmaticSearchResults.isNotEmpty) {
    final scope = session.programmaticSearchScope ==
            WebProgrammaticSearchScope.currentPage
        ? 'current page'
        : 'document';
    return '${session.programmaticSearchResults.length} result(s) for “${session.programmaticSearchQuery}” in $scope.';
  }
  return 'Context, page position, and PDF-coordinate quads are returned as typed data.';
}

List<InlineSpan> _highlightMatches(String text, String query) {
  if (query.isEmpty) {
    return <InlineSpan>[TextSpan(text: text)];
  }
  final spans = <InlineSpan>[];
  final matches =
      RegExp(RegExp.escape(query), caseSensitive: false).allMatches(text);
  var offset = 0;
  for (final match in matches) {
    if (match.start > offset) {
      spans.add(TextSpan(text: text.substring(offset, match.start)));
    }
    spans.add(TextSpan(
      text: text.substring(match.start, match.end),
      style: const TextStyle(
        color: WebExampleDesign.primary,
        backgroundColor: WebExampleDesign.primarySoft,
        fontWeight: FontWeight.w700,
      ),
    ));
    offset = match.end;
  }
  if (offset < text.length) {
    spans.add(TextSpan(text: text.substring(offset)));
  }
  return spans.isEmpty ? <InlineSpan>[TextSpan(text: text)] : spans;
}

String _formatQuad(CPDFWebTextQuad quad) =>
    'L ${quad.left.toStringAsFixed(1)}, T ${quad.top.toStringAsFixed(1)}, '
    'R ${quad.right.toStringAsFixed(1)}, B ${quad.bottom.toStringAsFixed(1)}';
