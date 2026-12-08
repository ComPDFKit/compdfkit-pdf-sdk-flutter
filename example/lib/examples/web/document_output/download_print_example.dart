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

/// Demonstrates browser download and print requests.
class WebDownloadPrintExample extends StatefulWidget {
  /// Creates the Download & Print example.
  const WebDownloadPrintExample({super.key});

  @override
  State<WebDownloadPrintExample> createState() =>
      _WebDownloadPrintExampleState();
}

class _WebDownloadPrintExampleState extends State<WebDownloadPrintExample> {
  CPDFWebReaderController? _controller;
  String _status = 'Use a button so the browser receives a direct user action.';
  String? _error;
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    unawaited(WebExampleEnvironment.initialize());
  }

  Future<void> _run(Future<void> Function() operation, String status) async {
    if (mounted) {
      setState(() {
        _busy = true;
        _error = null;
      });
    }
    try {
      await operation();
      if (mounted) {
        setState(() {
          _status = status;
          _error = null;
        });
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

  @override
  Widget build(BuildContext context) {
    final controller = _controller;
    final enabled = controller != null && !_busy;
    return WebExampleScaffold(
      title: 'Download & Print',
      subtitle:
          'Completion means the request reached WebViewer and the browser',
      controls: <Widget>[
        FilledButton.icon(
          onPressed: enabled
              ? () => _run(
                    controller.download,
                    'Download request handed to WebViewer. The browser does not '
                    'report whether the file was saved or cancelled.',
                  )
              : null,
          icon: const Icon(Icons.download),
          label: const Text('Download'),
        ),
        OutlinedButton.icon(
          onPressed: enabled
              ? () => _run(
                    controller.printDocument,
                    'Print request handed to the browser. The result of the '
                    'browser print dialog is not available to Dart.',
                  )
              : null,
          icon: const Icon(Icons.print),
          label: const Text('Print'),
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
              Text('Requesting browser action...'),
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
        onCreated: (value) => setState(() => _controller = value),
        onError: (error) => _run(() => Future<void>.error(error), 'Error'),
      ),
    );
  }
}
