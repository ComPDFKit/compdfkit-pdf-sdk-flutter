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

/// Demonstrates Web SDK initialization and the reader lifecycle callbacks.
class BasicWebViewerExample extends StatefulWidget {
  /// Creates the Basic Viewer example.
  const BasicWebViewerExample({super.key});

  @override
  State<BasicWebViewerExample> createState() => _BasicWebViewerExampleState();
}

class _BasicWebViewerExampleState extends State<BasicWebViewerExample> {
  int _pageIndex = 0;
  String _status = 'Creating WebViewer...';
  String? _error;

  @override
  void initState() {
    super.initState();
    unawaited(WebExampleEnvironment.initialize());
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
    return WebExampleScaffold(
      title: 'Basic Viewer',
      subtitle: 'Initialization, URL loading, and lifecycle callbacks',
      status: '$_status Current page: ${_pageIndex + 1}.',
      error: _error,
      viewer: CPDFReaderWidget(
        document: CPDFWebDocumentSource.url(
          WebExampleEnvironment.sampleDocumentUrl,
        ),
        configuration: WebExampleEnvironment.configuration(),
        onCreated: (controller) {
          setState(() {
            _status = 'Viewer created.';
            _error = null;
          });
        },
        onDocumentLoaded: () {
          if (mounted) {
            setState(() => _status = 'Document loaded.');
          }
        },
        onPageChanged: (pageIndex) {
          if (mounted) {
            setState(() => _pageIndex = pageIndex);
          }
        },
        onError: _showError,
      ),
    );
  }
}
