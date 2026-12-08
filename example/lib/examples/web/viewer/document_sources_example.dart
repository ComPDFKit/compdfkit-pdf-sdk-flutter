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

/// Demonstrates URL and bytes sources with `loadDocument`.
class WebDocumentSourcesExample extends StatefulWidget {
  /// Creates the Document Sources & Reload example.
  const WebDocumentSourcesExample({super.key});

  @override
  State<WebDocumentSourcesExample> createState() =>
      _WebDocumentSourcesExampleState();
}

class _WebDocumentSourcesExampleState extends State<WebDocumentSourcesExample> {
  CPDFWebReaderController? _controller;
  _DocumentSourceKind _source = _DocumentSourceKind.url;
  String _status =
      'URL source · PDF_Document.pdf · WebViewer fetches the asset URL.';
  String? _error;
  bool _busy = false;
  int _reloadCount = 0;

  @override
  void initState() {
    super.initState();
    unawaited(WebExampleEnvironment.initialize());
  }

  Future<void> _loadUrl() async {
    final controller = _controller;
    if (controller == null) {
      return;
    }
    await _run(() async {
      await controller.loadDocument(
        CPDFWebDocumentSource.url(WebExampleEnvironment.sampleDocumentUrl),
      );
      _setLoadedSource(
        source: _DocumentSourceKind.url,
        status:
            'URL source · PDF_Document.pdf · WebViewer fetched the asset URL.',
      );
    });
  }

  Future<void> _loadBytes() async {
    final controller = _controller;
    if (controller == null) {
      return;
    }
    await _run(() async {
      final bytes = await WebExampleEnvironment.loadSampleDocumentBytes();
      await controller.loadDocument(
        CPDFWebDocumentSource.bytes(
          bytes,
          fileName: WebExampleEnvironment.bytesSampleDocumentFileName,
        ),
      );
      _setLoadedSource(
        source: _DocumentSourceKind.bytes,
        status:
            'Bytes source · ${WebExampleEnvironment.bytesSampleDocumentFileName} · '
            '${_formatByteCount(bytes.length)} held in Flutter memory.',
      );
    });
  }

  Future<void> _run(Future<void> Function() operation) async {
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await operation();
    } catch (error) {
      _showError(error);
    } finally {
      if (mounted) {
        setState(() => _busy = false);
      }
    }
  }

  void _setLoadedSource({
    required _DocumentSourceKind source,
    required String status,
  }) {
    if (mounted) {
      setState(() {
        _source = source;
        _reloadCount += 1;
        _status = status;
      });
    }
  }

  String _formatByteCount(int byteCount) {
    final megabytes = byteCount / (1024 * 1024);
    return '${megabytes.toStringAsFixed(1)} MB';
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
    final enabled = _controller != null && !_busy;
    return WebExampleScaffold(
      title: 'Document Sources & Reload',
      subtitle: 'Load two different PDFs into the same viewer instance',
      controls: <Widget>[
        Chip(
          avatar: Icon(
            _source == _DocumentSourceKind.url ? Icons.link : Icons.memory,
            size: 18,
          ),
          label: Text(
            _source == _DocumentSourceKind.url
                ? 'Current source: URL'
                : 'Current source: Bytes',
          ),
        ),
        OutlinedButton.icon(
          onPressed: enabled ? _loadUrl : null,
          icon: const Icon(Icons.link),
          label: const Text('Load URL document'),
        ),
        OutlinedButton.icon(
          onPressed: enabled ? _loadBytes : null,
          icon: const Icon(Icons.memory),
          label: const Text('Load bytes document'),
        ),
        if (_busy)
          const Row(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              SizedBox.square(
                dimension: 20,
                child: CircularProgressIndicator(strokeWidth: 2),
              ),
              SizedBox(width: 8),
              Text('Loading PDF...'),
            ],
          ),
      ],
      status: '$_status Reloads completed: $_reloadCount.',
      error: _error,
      viewer: CPDFReaderWidget(
        document: CPDFWebDocumentSource.url(
          WebExampleEnvironment.sampleDocumentUrl,
        ),
        configuration: WebExampleEnvironment.configuration(),
        onCreated: (controller) {
          setState(() => _controller = controller);
        },
        onError: _showError,
      ),
    );
  }
}

enum _DocumentSourceKind { url, bytes }
