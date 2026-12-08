// Copyright © 2014-2026 PDF Technologies, Inc. All Rights Reserved.
//
// THIS SOURCE CODE AND ANY ACCOMPANYING DOCUMENTATION ARE PROTECTED BY INTERNATIONAL COPYRIGHT LAW
// AND MAY NOT BE RESOLD OR REDISTRIBUTED. USAGE IS BOUND TO THE ComPDFKit LICENSE AGREEMENT.
// UNAUTHORIZED REPRODUCTION OR DISTRIBUTION IS SUBJECT TO CIVIL AND CRIMINAL PENALTIES.
// This notice may not be removed from this file.

import 'package:flutter/material.dart';

import '../../../../app/web_example_design.dart';
import '../web_viewer_session_controller.dart';
import '../widgets/web_control_components.dart';

class PageNavigationControls extends StatefulWidget {
  const PageNavigationControls({super.key, required this.session});

  final WebViewerSessionController session;

  @override
  State<PageNavigationControls> createState() => _PageNavigationControlsState();
}

class _PageNavigationControlsState extends State<PageNavigationControls> {
  final TextEditingController _pageController =
      TextEditingController(text: '1');
  final FocusNode _pageFocusNode = FocusNode();

  @override
  void dispose() {
    _pageController.dispose();
    _pageFocusNode.dispose();
    super.dispose();
  }

  void _go() {
    final page = int.tryParse(_pageController.text);
    if (page == null) {
      widget.session.reportLocalError('Invalid page', 'Enter a page number.');
      return;
    }
    widget.session.goToPage(page);
  }

  @override
  Widget build(BuildContext context) {
    final current = widget.session.pageIndex + 1;
    final count = widget.session.pageCount;
    if (!_pageFocusNode.hasFocus && _pageController.text != '$current') {
      _pageController.text = '$current';
    }
    final canPrevious = widget.session.canRun && current > 1;
    final canNext = widget.session.canRun && (count == null || current < count);
    return WebControlSection(
      title: 'Page controls',
      description: 'Page values shown here are read from the live Viewer.',
      child: Column(
        children: <Widget>[
          Row(
            children: <Widget>[
              IconButton.outlined(
                tooltip: 'Previous page',
                onPressed: canPrevious ? widget.session.previousPage : null,
                icon: const Icon(Icons.chevron_left),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: TextField(
                  controller: _pageController,
                  focusNode: _pageFocusNode,
                  enabled: widget.session.canRun,
                  keyboardType: TextInputType.number,
                  textAlign: TextAlign.center,
                  decoration: webControlInputDecoration(label: 'Page'),
                  onSubmitted: (_) => _go(),
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 10),
                child: Text(
                  'of ${count ?? '—'}',
                  style: const TextStyle(fontSize: 13),
                ),
              ),
              IconButton.outlined(
                tooltip: 'Next page',
                onPressed: canNext ? widget.session.nextPage : null,
                icon: const Icon(Icons.chevron_right),
              ),
            ],
          ),
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            child: FilledButton(
              onPressed: widget.session.canRun ? _go : null,
              child: const Text('Go to page'),
            ),
          ),
          const SizedBox(height: 8),
          TextButton.icon(
            onPressed: widget.session.canRun
                ? () => widget.session.refreshSnapshot()
                : null,
            icon: const Icon(Icons.sync, size: 17),
            label: const Text('Refresh page state'),
          ),
        ],
      ),
    );
  }
}

class ZoomControls extends StatelessWidget {
  const ZoomControls({super.key, required this.session});

  final WebViewerSessionController session;

  @override
  Widget build(BuildContext context) {
    final scale = session.scale ?? 1;
    final presets = <double>[0.75, 1, 1.25, 1.5];
    final selected = presets.contains(scale) ? scale : null;
    return WebControlSection(
      title: 'Zoom level',
      description: 'Use WebViewer steps or select a verified scale preset.',
      child: Column(
        children: <Widget>[
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: <Widget>[
              IconButton.outlined(
                tooltip: 'Zoom out',
                onPressed: session.canRun ? session.zoomOut : null,
                icon: const Icon(Icons.remove),
              ),
              SizedBox(
                width: 96,
                child: Text(
                  '${(scale * 100).round()}%',
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              IconButton.outlined(
                tooltip: 'Zoom in',
                onPressed: session.canRun ? session.zoomIn : null,
                icon: const Icon(Icons.add),
              ),
            ],
          ),
          const SizedBox(height: 16),
          _ZoomPresetSelector(
            presets: presets,
            selected: selected,
            enabled: session.canRun,
            onSelected: session.setScale,
          ),
        ],
      ),
    );
  }
}

class _ZoomPresetSelector extends StatelessWidget {
  const _ZoomPresetSelector({
    required this.presets,
    required this.selected,
    required this.enabled,
    required this.onSelected,
  });

  final List<double> presets;
  final double? selected;
  final bool enabled;
  final ValueChanged<double> onSelected;

  @override
  Widget build(BuildContext context) {
    return Material(
      key: const ValueKey<String>('zoom-preset-selector'),
      color: Colors.transparent,
      shape: RoundedRectangleBorder(
        side: const BorderSide(color: WebExampleDesign.borderDark),
        borderRadius: BorderRadius.circular(6),
      ),
      clipBehavior: Clip.antiAlias,
      child: SizedBox(
        height: 38,
        child: Row(
          children: List<Widget>.generate(presets.length, (index) {
            final value = presets[index];
            final isSelected = selected == value;
            final label = '${(value * 100).round()}%';
            return Expanded(
              child: Semantics(
                button: true,
                selected: isSelected,
                child: InkWell(
                  key: ValueKey<String>('zoom-preset-$label'),
                  onTap: enabled ? () => onSelected(value) : null,
                  child: Ink(
                    decoration: BoxDecoration(
                      color: isSelected
                          ? WebExampleDesign.primarySoft
                          : Colors.transparent,
                      border: index == 0
                          ? null
                          : const Border(
                              left: BorderSide(
                                color: WebExampleDesign.borderDark,
                              ),
                            ),
                    ),
                    child: Center(
                      child: Text(
                        label,
                        maxLines: 1,
                        softWrap: false,
                        style: TextStyle(
                          color: enabled
                              ? isSelected
                                  ? WebExampleDesign.primary
                                  : WebExampleDesign.textMuted
                              : const Color(0xFF9AA6B5),
                          fontSize: 11.5,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            );
          }),
        ),
      ),
    );
  }
}
