// Copyright © 2014-2026 PDF Technologies, Inc. All Rights Reserved.
//
// THIS SOURCE CODE AND ANY ACCOMPANYING DOCUMENTATION ARE PROTECTED BY INTERNATIONAL COPYRIGHT LAW
// AND MAY NOT BE RESOLD OR REDISTRIBUTED. USAGE IS BOUND TO THE ComPDFKit LICENSE AGREEMENT.
// UNAUTHORIZED REPRODUCTION OR DISTRIBUTION IS SUBJECT TO CIVIL AND CRIMINAL PENALTIES.
// This notice may not be removed from this file.

import 'dart:async';
import 'dart:convert';

import 'package:compdfkit_flutter/compdfkit_web.dart';
import 'package:flutter/material.dart';

import '../shared/web_error_formatter.dart';
import '../shared/web_example_environment.dart';
import '../shared/web_example_scaffold.dart';

/// Demonstrates document modification state and byte export.
class WebDocumentStatusExportExample extends StatefulWidget {
  /// Creates the Document Status & Export example.
  const WebDocumentStatusExportExample({super.key});

  @override
  State<WebDocumentStatusExportExample> createState() =>
      _WebDocumentStatusExportExampleState();
}

class _WebDocumentStatusExportExampleState
    extends State<WebDocumentStatusExportExample> {
  CPDFWebReaderController? _controller;
  String _status = 'Read document status or export the current PDF.';
  String? _error;
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    unawaited(WebExampleEnvironment.initialize());
  }

  Future<void> _readStatus() async {
    final controller = _controller;
    if (controller == null) {
      return;
    }
    await _run(() async {
      final hasChange = await controller.hasChange();
      _setStatus('WebViewer reports document changes: $hasChange.');
    });
  }

  Future<void> _export() async {
    final controller = _controller;
    if (controller == null) {
      return;
    }
    await _run(() async {
      final bytes = await controller.exportPdf();
      final headerLength = bytes.length < 4 ? bytes.length : 4;
      final hasPdfHeader = headerLength == 4 &&
          ascii.decode(bytes.sublist(0, headerLength), allowInvalid: true) ==
              '%PDF';
      _setStatus(
        'Exported ${bytes.length} bytes. Valid %PDF header: $hasPdfHeader.',
      );
    });
  }

  Future<void> _run(Future<void> Function() operation) async {
    if (mounted) {
      setState(() {
        _busy = true;
        _error = null;
      });
      await Future<void>.delayed(Duration.zero);
    }
    try {
      await operation();
      if (mounted) {
        setState(() => _error = null);
      }
    } catch (error) {
      final message = formatWebExampleError(error);
      if (!mounted) {
        return;
      }
      setState(() => _error = message);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('WebViewer error: $message')),
      );
    } finally {
      if (mounted) {
        setState(() => _busy = false);
      }
    }
  }

  void _setStatus(String status) {
    if (mounted) {
      setState(() => _status = status);
    }
  }

  @override
  Widget build(BuildContext context) {
    final enabled = _controller != null && !_busy;
    return WebExampleScaffold(
      title: 'Document Status & Export',
      subtitle: 'Export returns bytes and does not start a browser download',
      controls: <Widget>[
        OutlinedButton.icon(
          onPressed: enabled ? _readStatus : null,
          icon: const Icon(Icons.change_circle_outlined),
          label: const Text('Check changes'),
        ),
        FilledButton.icon(
          onPressed: enabled ? _export : null,
          icon: const Icon(Icons.file_download_outlined),
          label: const Text('Export PDF bytes'),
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
              Text('Working...'),
            ],
          ),
      ],
      status: _status,
      error: _error,
      viewer: CPDFReaderWidget(
        document: CPDFWebDocumentSource.url(
          WebExampleEnvironment.sampleDocumentUrl,
        ),
        configuration: WebExampleEnvironment.configuration(),
        onCreated: (controller) => setState(() => _controller = controller),
        onError: (error) => _run(() => Future<void>.error(error)),
      ),
    );
  }
}
