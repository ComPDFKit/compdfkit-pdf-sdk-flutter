// Copyright © 2014-2026 PDF Technologies, Inc. All Rights Reserved.
//
// THIS SOURCE CODE AND ANY ACCOMPANYING DOCUMENTATION ARE PROTECTED BY INTERNATIONAL COPYRIGHT LAW
// AND MAY NOT BE RESOLD OR REDISTRIBUTED. USAGE IS BOUND TO THE ComPDFKit LICENSE AGREEMENT.
// UNAUTHORIZED REPRODUCTION OR DISTRIBUTION IS SUBJECT TO CIVIL AND CRIMINAL PENALTIES.
// This notice may not be removed from this file.

import 'dart:async';

import 'package:compdfkit_flutter/compdfkit_web.dart';
import 'package:flutter/material.dart';

import '../shared/web_error_formatter.dart';
import '../shared/web_example_environment.dart';
import '../shared/web_example_scaffold.dart';

/// Demonstrates page navigation and zoom APIs on a loaded document.
class WebPageZoomExample extends StatefulWidget {
  /// Creates the Page & Zoom example.
  const WebPageZoomExample({super.key});

  @override
  State<WebPageZoomExample> createState() => _WebPageZoomExampleState();
}

class _WebPageZoomExampleState extends State<WebPageZoomExample> {
  final TextEditingController _pageController =
      TextEditingController(text: '1');
  CPDFWebReaderController? _controller;
  int _pageIndex = 0;
  int _pageCount = 0;
  double _scale = 1;
  String? _error;

  @override
  void initState() {
    super.initState();
    unawaited(WebExampleEnvironment.initialize());
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  Future<void> _refreshState() async {
    final controller = _controller;
    if (controller == null) {
      return;
    }
    await _run(() async {
      final pageCount = await controller.getPageCount();
      final pageIndex = await controller.getCurrentPageIndex();
      final scale = await controller.getScale();
      if (mounted) {
        setState(() {
          _pageCount = pageCount;
          _pageIndex = pageIndex;
          _scale = scale;
          _pageController.text = '${pageIndex + 1}';
        });
      }
    });
  }

  Future<void> _goToPage() async {
    final controller = _controller;
    final pageNumber = int.tryParse(_pageController.text.trim());
    if (controller == null || pageNumber == null) {
      _showError(const FormatException('Enter a valid page number.'));
      return;
    }
    await _run(() async {
      await controller.setCurrentPageIndex(pageNumber - 1);
      await _refreshState();
    });
  }

  Future<void> _setScale(double scale) async {
    final controller = _controller;
    if (controller == null) {
      return;
    }
    await _run(() async {
      await controller.setScale(scale);
      await _refreshState();
    });
  }

  Future<void> _run(Future<void> Function() operation) async {
    try {
      await operation();
      if (mounted) {
        setState(() => _error = null);
      }
    } catch (error) {
      _showError(error);
    }
  }

  void _showError(Object error) {
    final message = formatWebExampleError(error);
    if (!mounted) {
      return;
    }
    setState(() => _error = message);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('WebViewer error: $message')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final controller = _controller;
    final enabled = controller != null;
    return WebExampleScaffold(
      title: 'Page & Zoom',
      subtitle: 'Page indexes are zero-based in the API and one-based in UI',
      controls: <Widget>[
        OutlinedButton.icon(
          onPressed: enabled
              ? () => _run(() async {
                    await controller.previousPage();
                    await _refreshState();
                  })
              : null,
          icon: const Icon(Icons.navigate_before),
          label: const Text('Previous'),
        ),
        SizedBox(
          width: 92,
          child: TextField(
            controller: _pageController,
            enabled: enabled,
            keyboardType: TextInputType.number,
            textInputAction: TextInputAction.go,
            decoration: const InputDecoration(
              labelText: 'Page',
              isDense: true,
              border: OutlineInputBorder(),
            ),
            onSubmitted: (_) => _goToPage(),
          ),
        ),
        FilledButton(
            onPressed: enabled ? _goToPage : null, child: const Text('Go')),
        OutlinedButton.icon(
          onPressed: enabled
              ? () => _run(() async {
                    await controller.nextPage();
                    await _refreshState();
                  })
              : null,
          icon: const Icon(Icons.navigate_next),
          label: const Text('Next'),
        ),
        OutlinedButton(
          onPressed: enabled ? () => _setScale(1) : null,
          child: const Text('100%'),
        ),
        IconButton.outlined(
          tooltip: 'Zoom out',
          onPressed: enabled
              ? () => _run(() async {
                    await controller.zoomOut();
                    await _refreshState();
                  })
              : null,
          icon: const Icon(Icons.zoom_out),
        ),
        IconButton.outlined(
          tooltip: 'Zoom in',
          onPressed: enabled
              ? () => _run(() async {
                    await controller.zoomIn();
                    await _refreshState();
                  })
              : null,
          icon: const Icon(Icons.zoom_in),
        ),
      ],
      status: 'Page ${_pageIndex + 1} of $_pageCount · '
          'Scale ${(_scale * 100).toStringAsFixed(0)}%',
      error: _error,
      viewer: CPDFReaderWidget(
        document: CPDFWebDocumentSource.url(
          WebExampleEnvironment.sampleDocumentUrl,
        ),
        configuration: WebExampleEnvironment.configuration(),
        onCreated: (value) {
          setState(() => _controller = value);
          unawaited(_refreshState());
        },
        onPageChanged: (pageIndex) {
          if (mounted) {
            setState(() {
              _pageIndex = pageIndex;
              _pageController.text = '${pageIndex + 1}';
            });
          }
        },
        onError: _showError,
      ),
    );
  }
}
