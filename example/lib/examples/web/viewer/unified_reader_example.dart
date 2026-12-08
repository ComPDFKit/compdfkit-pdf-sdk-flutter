// Copyright © 2014-2026 PDF Technologies, Inc. All Rights Reserved.
//
// THIS SOURCE CODE AND ANY ACCOMPANYING DOCUMENTATION ARE PROTECTED BY INTERNATIONAL COPYRIGHT LAW
// AND MAY NOT BE RESOLD OR REDISTRIBUTED. USAGE IS BOUND TO THE ComPDFKit LICENSE AGREEMENT.
// UNAUTHORIZED REPRODUCTION OR DISTRIBUTION IS SUBJECT TO CIVIL AND CRIMINAL PENALTIES.
// This notice may not be removed from this file.

import 'dart:async';

import 'package:compdfkit_flutter/compdfkit_web.dart';
import 'package:flutter/material.dart';

import '../shared/web_example_environment.dart';
import '../shared/web_example_scaffold.dart';

/// Demonstrates the platform-neutral reader entry point.
class UnifiedWebReaderExample extends StatefulWidget {
  /// Creates the unified reader example.
  const UnifiedWebReaderExample({super.key});

  @override
  State<UnifiedWebReaderExample> createState() =>
      _UnifiedWebReaderExampleState();
}

class _UnifiedWebReaderExampleState extends State<UnifiedWebReaderExample> {
  String _status = 'Creating unified reader...';
  CPDFReaderController? _controller;

  @override
  void initState() {
    super.initState();
    unawaited(WebExampleEnvironment.initialize());
  }

  @override
  Widget build(BuildContext context) {
    return WebExampleScaffold(
      title: 'Unified Reader',
      subtitle: 'Common controller and capability-based platform boundary',
      status: _status,
      viewer: CPDFReaderWidget.unified(
        document: CPDFReaderDocumentSource.url(
          WebExampleEnvironment.sampleDocumentUrl,
        ),
        onCreated: (controller) async {
          _controller = controller;
          final pageCount = await controller.getPageCount();
          if (mounted) {
            setState(() => _status = 'Ready: $pageCount pages.');
          }
        },
        onError: (error) {
          if (mounted) {
            setState(() => _status = 'Reader failed: $error');
          }
        },
      ),
    );
  }

  @override
  void dispose() {
    unawaited(_controller?.close());
    super.dispose();
  }
}
