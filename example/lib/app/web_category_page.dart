// Copyright © 2014-2026 PDF Technologies, Inc. All Rights Reserved.
//
// THIS SOURCE CODE AND ANY ACCOMPANYING DOCUMENTATION ARE PROTECTED BY INTERNATIONAL COPYRIGHT LAW
// AND MAY NOT BE RESOLD OR REDISTRIBUTED. USAGE IS BOUND TO THE ComPDFKit LICENSE AGREEMENT.
// UNAUTHORIZED REPRODUCTION OR DISTRIBUTION IS SUBJECT TO CIVIL AND CRIMINAL PENALTIES.
// This notice may not be removed from this file.

import 'package:flutter/material.dart';

import 'web_example_catalog.dart';
import 'web_example_design.dart';
import 'widgets/web_brand_header.dart';

/// Browser-only category page for runnable and upcoming Web examples.
class WebCategoryPage extends StatelessWidget {
  final WebExampleCategory category;

  const WebCategoryPage({super.key, required this.category});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: WebExampleDesign.background,
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            const WebBrandHeader(),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(20, 40, 20, 48),
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(
                      maxWidth: WebExampleDesign.categoryContentWidth,
                    ),
                    child: _CategoryContent(category: category),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _CategoryContent extends StatelessWidget {
  final WebExampleCategory category;

  const _CategoryContent({required this.category});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        TextButton.icon(
          key: const ValueKey('back-to-examples'),
          onPressed: () => Navigator.pop(context),
          icon: const Icon(Icons.arrow_back, size: 16),
          label: const Text('Back to examples'),
          style: TextButton.styleFrom(
            foregroundColor: WebExampleDesign.textMuted,
            padding: const EdgeInsets.symmetric(horizontal: 0, vertical: 4),
            textStyle: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
        const SizedBox(height: 20),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: category.iconBackground,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(category.icon, color: WebExampleDesign.primary),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    category.title,
                    style: const TextStyle(
                      color: WebExampleDesign.text,
                      fontSize: 28,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    _categoryIntro(category),
                    style: const TextStyle(
                      color: WebExampleDesign.textMuted,
                      fontSize: 14,
                      height: 1.5,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 32),
        const Text(
          'Examples',
          style: TextStyle(
            color: WebExampleDesign.text,
            fontSize: 17,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 12),
        if (category.entries.isEmpty)
          const _EmptyCategoryState()
        else
          _ExampleList(entries: category.entries),
      ],
    );
  }
}

String _categoryIntro(WebExampleCategory category) {
  if (category.id == 'viewer-documents') {
    return 'Open PDFs from different sources and explore the core viewer workflow.';
  }
  return category.description;
}

class _ExampleList extends StatelessWidget {
  final List<WebExampleEntry> entries;

  const _ExampleList({required this.entries});

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: WebExampleDesign.surface,
        border: Border.all(color: WebExampleDesign.border),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        children: [
          for (var index = 0; index < entries.length; index++) ...[
            _ExampleRow(entry: entries[index]),
            if (index != entries.length - 1)
              const Divider(height: 1, color: WebExampleDesign.border),
          ],
        ],
      ),
    );
  }
}

class _ExampleRow extends StatelessWidget {
  final WebExampleEntry entry;

  const _ExampleRow({required this.entry});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      key: ValueKey('example-${entry.title}'),
      onTap: () => Navigator.pushNamed(context, entry.routeName),
      borderRadius: BorderRadius.circular(8),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
        child: Row(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: WebExampleDesign.primarySoft,
                borderRadius: BorderRadius.circular(6),
              ),
              child: Icon(
                entry.icon,
                size: 20,
                color: WebExampleDesign.primary,
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    entry.title,
                    style: const TextStyle(
                      color: WebExampleDesign.text,
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    entry.description,
                    style: const TextStyle(
                      color: WebExampleDesign.textMuted,
                      fontSize: 13,
                    ),
                  ),
                ],
              ),
            ),
            const Icon(Icons.chevron_right, color: WebExampleDesign.textMuted),
          ],
        ),
      ),
    );
  }
}

class _EmptyCategoryState extends StatelessWidget {
  const _EmptyCategoryState();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: WebExampleDesign.surface,
        border: Border.all(color: WebExampleDesign.border),
        borderRadius: BorderRadius.circular(8),
      ),
      child: const Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.hourglass_top_outlined, color: WebExampleDesign.textMuted),
          SizedBox(height: 12),
          Text(
            'No runnable Web examples yet.',
            style: TextStyle(
              color: WebExampleDesign.text,
              fontSize: 15,
              fontWeight: FontWeight.w600,
            ),
          ),
          SizedBox(height: 4),
          Text(
            'This capability will be available in a future Web example.',
            style: TextStyle(color: WebExampleDesign.textMuted, fontSize: 13),
          ),
        ],
      ),
    );
  }
}
