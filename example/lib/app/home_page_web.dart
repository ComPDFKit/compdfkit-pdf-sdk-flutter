// Copyright © 2014-2026 PDF Technologies, Inc. All Rights Reserved.
//
// THIS SOURCE CODE AND ANY ACCOMPANYING DOCUMENTATION ARE PROTECTED BY INTERNATIONAL COPYRIGHT LAW
// AND MAY NOT BE RESOLD OR REDISTRIBUTED. USAGE IS BOUND TO THE ComPDFKit LICENSE AGREEMENT.
// UNAUTHORIZED REPRODUCTION OR DISTRIBUTION IS SUBJECT TO CIVIL AND CRIMINAL PENALTIES.
// This notice may not be removed from this file.

import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import 'package:compdfkit_flutter/web/compdfkit_web.dart';

import '../constants/app_constants.dart';
import 'web_example_catalog.dart';
import 'web_example_design.dart';
import 'web_example_routes.dart';
import 'widgets/web_brand_header.dart';

/// Web-only landing page for the runnable ComPDFKit browser examples.
class HomePage extends StatelessWidget {
  const HomePage({super.key});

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
                child: Column(
                  children: [
                    Center(
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(
                          maxWidth: WebExampleDesign.desktopContentWidth,
                        ),
                        child: const _HomeContent(),
                      ),
                    ),
                    const _WebFooter(),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _HomeContent extends StatefulWidget {
  const _HomeContent();

  @override
  State<_HomeContent> createState() => _HomeContentState();
}

class _HomeContentState extends State<_HomeContent> {
  String _query = '';

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final compact = constraints.maxWidth < 720;
        final padding = compact ? 20.0 : 32.0;
        return Padding(
          padding: EdgeInsets.fromLTRB(padding, 0, padding, 32),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const SizedBox(height: 48),
              const _Introduction(),
              const SizedBox(height: 32),
              const _DemoPanel(),
              const SizedBox(height: 32),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  const Text(
                    'Explore by task',
                    style: TextStyle(
                      color: WebExampleDesign.text,
                      fontSize: 22,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  if (!compact)
                    Text('${webAllExamples.length} runnable examples',
                        style: const TextStyle(
                            color: WebExampleDesign.textMuted, fontSize: 12)),
                ],
              ),
              const SizedBox(height: 12),
              TextField(
                key: const ValueKey('search-web-examples'),
                decoration: const InputDecoration(
                  hintText: 'Search examples or APIs',
                  prefixIcon: Icon(Icons.search_rounded, size: 22),
                  prefixIconColor: WebExampleDesign.textMuted,
                  prefixIconConstraints: BoxConstraints(minWidth: 52),
                  contentPadding: EdgeInsets.symmetric(
                    horizontal: 20,
                    vertical: 18,
                  ),
                  hintStyle: TextStyle(
                    color: WebExampleDesign.textMuted,
                    fontSize: 14,
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.all(Radius.circular(12)),
                    borderSide: BorderSide(color: WebExampleDesign.borderDark),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.all(Radius.circular(12)),
                    borderSide: BorderSide(
                      color: WebExampleDesign.primary,
                      width: 2,
                    ),
                  ),
                  hoverColor: WebExampleDesign.primarySoft,
                  filled: true,
                  fillColor: WebExampleDesign.surface,
                ),
                cursorColor: WebExampleDesign.primary,
                style: const TextStyle(
                  fontSize: 14,
                  color: WebExampleDesign.text,
                ),
                onChanged: (value) => setState(() => _query = value),
              ),
              const SizedBox(height: 16),
              if (_query.trim().isEmpty)
                const _CapabilityGrid()
              else
                _ExampleSearchResults(query: _query),
              const SizedBox(height: 32),
              const _IntegrationGuides(),
              const SizedBox(height: 24),
              const _EnvironmentBand(),
            ],
          ),
        );
      },
    );
  }
}

class _Introduction extends StatelessWidget {
  const _Introduction();

  @override
  Widget build(BuildContext context) {
    return const Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Wrap(
          spacing: 8,
          runSpacing: 4,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            Text(
              'Web Examples',
              style: TextStyle(
                color: WebExampleDesign.text,
                fontSize: 28,
                fontWeight: FontWeight.w600,
              ),
            ),
            _BetaBadge(),
          ],
        ),
        SizedBox(height: 10),
        Text(
          'Explore Flutter PDF capabilities directly in your browser.',
          style: TextStyle(color: WebExampleDesign.textMuted, fontSize: 14),
        ),
      ],
    );
  }
}

class _BetaBadge extends StatelessWidget {
  const _BetaBadge();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: WebExampleDesign.background,
        border: Border.all(color: WebExampleDesign.border),
        borderRadius: BorderRadius.circular(8),
      ),
      child: const Text(
        'Beta',
        style: TextStyle(
          color: WebExampleDesign.textMuted,
          fontSize: 11,
          fontFamily: 'monospace',
          fontWeight: FontWeight.w500,
        ),
      ),
    );
  }
}

class _DemoPanel extends StatelessWidget {
  const _DemoPanel();

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final stacked = constraints.maxWidth < 760;
        const copy = _DemoCopy();
        return Container(
          clipBehavior: Clip.antiAlias,
          decoration: BoxDecoration(
            color: WebExampleDesign.surface,
            border: Border.all(color: WebExampleDesign.borderDark),
            borderRadius: BorderRadius.circular(12),
            boxShadow: const [
              BoxShadow(
                  color: Color(0x120F172A),
                  blurRadius: 20,
                  offset: Offset(0, 8))
            ],
          ),
          child: stacked
              ? const Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _DemoCopy(),
                    SizedBox(height: 280, child: _ViewerPreview()),
                  ],
                )
              : SizedBox(
                  height: 280,
                  child: Row(
                    children: [
                      SizedBox(width: 440, child: copy),
                      const Expanded(child: _ViewerPreview()),
                    ],
                  ),
                ),
        );
      },
    );
  }
}

class _DemoCopy extends StatelessWidget {
  const _DemoCopy();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(36, 24, 32, 24),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.play_circle_outline,
                size: 14,
                color: WebExampleDesign.textMuted,
              ),
              SizedBox(width: 6),
              Text(
                'QUICK START',
                style: TextStyle(
                  color: WebExampleDesign.textMuted,
                  fontSize: 11,
                  fontFamily: 'monospace',
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          const Text(
            'Start with the PDF Viewer',
            style: TextStyle(
              color: WebExampleDesign.text,
              fontSize: 24,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 6),
          const Text(
            'Open a sample PDF and try navigation, zoom, search, download, and print directly in the browser.',
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              color: WebExampleDesign.textMuted,
              fontSize: 13,
              height: 1.5,
            ),
          ),
          const SizedBox(height: 16),
          FilledButton.icon(
            key: const ValueKey('launch-webviewer-demo'),
            onPressed: () =>
                Navigator.pushNamed(context, webQuickStart.routeName),
            iconAlignment: IconAlignment.end,
            icon: const Icon(Icons.arrow_forward, size: 16),
            label: const Text('Launch demo'),
            style: FilledButton.styleFrom(
              backgroundColor: WebExampleDesign.primary,
              foregroundColor: Colors.white,
              fixedSize: const Size(156, 44),
              padding: const EdgeInsets.symmetric(horizontal: 16),
              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              textStyle: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
              ),
              shape: const RoundedRectangleBorder(
                borderRadius: BorderRadius.all(Radius.circular(8)),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ViewerPreview extends StatelessWidget {
  const _ViewerPreview();

  @override
  Widget build(BuildContext context) {
    return Container(
      color: const Color(0xFFDCE4EE),
      child: Column(
        children: [
          Container(
            height: 44,
            padding: const EdgeInsets.symmetric(horizontal: 12),
            decoration: const BoxDecoration(
              color: Color(0xFFF8FAFC),
              border: Border(
                bottom: BorderSide(color: WebExampleDesign.border),
              ),
            ),
            child: const Row(
              children: [
                _PreviewTool(Icons.view_sidebar_outlined),
                _PreviewTool(Icons.chevron_left),
                _PreviewTool(Icons.chevron_right),
                SizedBox(width: 6),
                _PreviewZoom(),
                _PreviewTool(Icons.search),
                _PreviewTool(Icons.download_outlined),
              ],
            ),
          ),
          const Expanded(
            child: Row(
              children: [
                _PreviewThumbnails(),
                Expanded(child: _PreviewDocumentStage()),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _PreviewTool extends StatelessWidget {
  final IconData icon;

  const _PreviewTool(this.icon);

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 34,
      child: Center(
        child: Icon(icon, size: 15, color: WebExampleDesign.textMuted),
      ),
    );
  }
}

class _PreviewZoom extends StatelessWidget {
  const _PreviewZoom();

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 28,
      width: 78,
      margin: const EdgeInsets.only(right: 6),
      decoration: BoxDecoration(
        color: WebExampleDesign.surface,
        border: Border.all(color: WebExampleDesign.border),
        borderRadius: BorderRadius.circular(4),
      ),
      child: const Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          Icon(Icons.remove, size: 13),
          Text('100%', style: TextStyle(fontSize: 10, fontFamily: 'monospace')),
          Icon(Icons.add, size: 13),
        ],
      ),
    );
  }
}

class _PreviewThumbnails extends StatelessWidget {
  const _PreviewThumbnails();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 68,
      color: const Color(0xFFEDF2F6),
      padding: const EdgeInsets.all(12),
      child: const Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _PreviewThumbnail(selected: true),
          SizedBox(height: 10),
          _PreviewThumbnail(),
        ],
      ),
    );
  }
}

class _PreviewThumbnail extends StatelessWidget {
  final bool selected;

  const _PreviewThumbnail({this.selected = false});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 60,
      decoration: BoxDecoration(
        color: WebExampleDesign.surface,
        border: Border.all(
          color: selected ? WebExampleDesign.primary : WebExampleDesign.border,
        ),
        borderRadius: BorderRadius.circular(2),
      ),
      padding: const EdgeInsets.all(6),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            height: 5,
            width: 32,
            color: selected
                ? WebExampleDesign.primary
                : WebExampleDesign.textMuted,
          ),
          const SizedBox(height: 5),
          Container(
            height: 18,
            width: 32,
            color: selected
                ? const Color(0xFFDCE7FF)
                : WebExampleDesign.background,
          ),
          const SizedBox(height: 5),
          Container(height: 3, width: 24, color: WebExampleDesign.border),
        ],
      ),
    );
  }
}

class _PreviewDocumentStage extends StatelessWidget {
  const _PreviewDocumentStage();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: SizedBox(
        width: 180,
        height: 174,
        child: Container(
          color: WebExampleDesign.surface,
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'ComPDF',
                    style: TextStyle(fontSize: 9, fontWeight: FontWeight.w700),
                  ),
                  Text(
                    '01',
                    style: TextStyle(
                      fontSize: 8,
                      fontFamily: 'monospace',
                      color: WebExampleDesign.textMuted,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              const Text(
                'Flutter Web SDK',
                style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 3),
              const Text(
                'Viewer example',
                style: TextStyle(
                  fontSize: 9,
                  color: Color(0xFF00A991),
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 10),
              Container(height: 3, width: 56, color: WebExampleDesign.primary),
              const SizedBox(height: 8),
              Container(height: 40, color: WebExampleDesign.primarySoft),
            ],
          ),
        ),
      ),
    );
  }
}

class _CapabilityGrid extends StatelessWidget {
  const _CapabilityGrid();

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        final itemWidth = width >= 1120
            ? (width - 48) / 4
            : width >= 640
                ? (width - 16) / 2
                : width;
        return Wrap(
          spacing: 16,
          runSpacing: 16,
          children: [
            for (final category in webExampleCategories)
              SizedBox(
                width: itemWidth,
                child: _CapabilityCard(category: category),
              ),
          ],
        );
      },
    );
  }
}

class _CapabilityCard extends StatelessWidget {
  final WebExampleCategory category;

  const _CapabilityCard({required this.category});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: WebExampleDesign.surface,
      borderRadius: BorderRadius.circular(8),
      child: InkWell(
        key: ValueKey('category-${category.id}'),
        onTap: () =>
            Navigator.pushNamed(context, webCategoryRouteName(category.id)),
        borderRadius: BorderRadius.circular(8),
        child: Container(
          height: 120,
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            border: Border.all(color: WebExampleDesign.border),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Row(
            children: [
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: category.iconBackground,
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Icon(
                  category.icon,
                  size: 18,
                  color: WebExampleDesign.primary,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      category.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: WebExampleDesign.text,
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      category.description,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: WebExampleDesign.textMuted,
                        fontSize: 12,
                        height: 1.4,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      '${category.entries.length} examples',
                      style: const TextStyle(
                        color: WebExampleDesign.primary,
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
              const Icon(
                Icons.arrow_forward,
                size: 16,
                color: WebExampleDesign.textMuted,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ExampleSearchResults extends StatelessWidget {
  const _ExampleSearchResults({required this.query});
  final String query;

  @override
  Widget build(BuildContext context) {
    final results = searchWebExamples(query);
    if (results.isEmpty) {
      return const Padding(
        padding: EdgeInsets.all(16),
        child: Text('No matching examples. Try a feature or API name.'),
      );
    }
    return Material(
      color: WebExampleDesign.surface,
      borderRadius: BorderRadius.circular(8),
      clipBehavior: Clip.antiAlias,
      child: Column(children: [
        for (final entry in results)
          ListTile(
            key: ValueKey('search-result-${entry.routeName}'),
            leading: Icon(entry.icon, color: WebExampleDesign.primary),
            title: Text(entry.title, style: const TextStyle(fontSize: 14)),
            subtitle:
                Text(entry.description, style: const TextStyle(fontSize: 12)),
            trailing: const Icon(Icons.chevron_right, size: 18),
            onTap: () => Navigator.pushNamed(context, entry.routeName),
          ),
      ]),
    );
  }
}

class _IntegrationGuides extends StatelessWidget {
  const _IntegrationGuides();

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          webIntegrationCategory.title,
          style: const TextStyle(
            color: WebExampleDesign.textMuted,
            fontSize: 16,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          webIntegrationCategory.description,
          style:
              const TextStyle(color: WebExampleDesign.textMuted, fontSize: 12),
        ),
        const SizedBox(height: 12),
        Material(
          color: WebExampleDesign.surfaceMuted,
          borderRadius: BorderRadius.circular(8),
          clipBehavior: Clip.antiAlias,
          child: Column(
            children: [
              for (final entry in webIntegrationCategory.entries)
                ListTile(
                  key: ValueKey('guide-${entry.routeName}'),
                  leading: Icon(entry.icon,
                      size: 20, color: WebExampleDesign.textMuted),
                  title: Text(entry.title,
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: WebExampleDesign.text,
                      )),
                  subtitle: Text(entry.description,
                      style: const TextStyle(
                        fontSize: 12,
                        color: WebExampleDesign.textMuted,
                      )),
                  trailing: const Icon(Icons.arrow_forward,
                      size: 16, color: WebExampleDesign.textMuted),
                  onTap: () => Navigator.pushNamed(context, entry.routeName),
                ),
            ],
          ),
        ),
      ],
    );
  }
}

class _EnvironmentBand extends StatelessWidget {
  const _EnvironmentBand();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: WebExampleDesign.surface,
        border: Border.all(color: WebExampleDesign.border),
        borderRadius: BorderRadius.circular(6),
      ),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final compact = constraints.maxWidth < 760;
          final details = const Wrap(
            spacing: 16,
            runSpacing: 8,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              _EnvironmentStatus(),
              _EnvironmentValue(
                valueKey: ValueKey<String>('flutter-sdk-version'),
                label: 'Flutter SDK',
                value: '3.2.1',
              ),
              _EnvironmentValue(
                valueKey: ValueKey<String>('webviewer-runtime-version'),
                label: 'WebViewer Baseline',
                value: ComPDFKitWeb.version,
              ),
              _EnvironmentValue(label: 'Platform:', value: 'Web'),
            ],
          );
          final mobileLink = TextButton.icon(
            onPressed: () => launchUrl(
              Uri.parse(webMobileExamplesUrl),
              mode: LaunchMode.externalApplication,
            ),
            iconAlignment: IconAlignment.end,
            icon: const Icon(Icons.open_in_new, size: 14),
            label: const Text('Mobile examples'),
            style: TextButton.styleFrom(
              foregroundColor: WebExampleDesign.primary,
              textStyle: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
              ),
            ),
          );
          if (compact) {
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [details, const SizedBox(height: 6), mobileLink],
            );
          }
          return Row(
            children: [
              Expanded(child: details),
              mobileLink,
            ],
          );
        },
      ),
    );
  }
}

class _WebFooter extends StatelessWidget {
  const _WebFooter();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(top: 8),
      decoration: const BoxDecoration(
        color: WebExampleDesign.surface,
        border: Border(top: BorderSide(color: WebExampleDesign.border)),
      ),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final compact = constraints.maxWidth < 720;
          final horizontalPadding = compact ? 20.0 : 32.0;
          return Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(
                maxWidth: WebExampleDesign.desktopContentWidth,
              ),
              child: Padding(
                padding: EdgeInsets.fromLTRB(
                  horizontalPadding,
                  32,
                  horizontalPadding,
                  24,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    if (compact)
                      const Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _FooterGroup(
                            title: 'ComPDF',
                            links: [
                              _FooterLinkData(
                                  'Website', AppConstants.websiteUrl),
                              _FooterLinkData(
                                  'About Us', AppConstants.aboutUsUrl),
                            ],
                          ),
                          SizedBox(height: 24),
                          _FooterGroup(
                            title: 'Support',
                            links: [
                              _FooterLinkData(
                                'Technical Support',
                                AppConstants.technicalSupportUrl,
                              ),
                              _FooterLinkData(
                                'Contact Sales',
                                AppConstants.contactSalesUrl,
                              ),
                              _FooterLinkData(
                                AppConstants.supportEmail,
                                AppConstants.supportEmailUrl,
                              ),
                            ],
                          ),
                          SizedBox(height: 24),
                          _FooterGroup(
                            title: 'Legal',
                            links: [
                              _FooterLinkData(
                                'Privacy Policy',
                                AppConstants.privacyPolicyUrl,
                              ),
                              _FooterLinkData(
                                'Terms of Service',
                                AppConstants.termsOfServiceUrl,
                              ),
                            ],
                          ),
                        ],
                      )
                    else
                      const Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: _FooterGroup(
                              title: 'ComPDF',
                              links: [
                                _FooterLinkData(
                                    'Website', AppConstants.websiteUrl),
                                _FooterLinkData(
                                    'About Us', AppConstants.aboutUsUrl),
                              ],
                            ),
                          ),
                          SizedBox(width: 48),
                          Expanded(
                            child: _FooterGroup(
                              title: 'Support',
                              links: [
                                _FooterLinkData(
                                  'Technical Support',
                                  AppConstants.technicalSupportUrl,
                                ),
                                _FooterLinkData(
                                  'Contact Sales',
                                  AppConstants.contactSalesUrl,
                                ),
                                _FooterLinkData(
                                  AppConstants.supportEmail,
                                  AppConstants.supportEmailUrl,
                                ),
                              ],
                            ),
                          ),
                          SizedBox(width: 48),
                          Expanded(
                            child: _FooterGroup(
                              title: 'Legal',
                              links: [
                                _FooterLinkData(
                                  'Privacy Policy',
                                  AppConstants.privacyPolicyUrl,
                                ),
                                _FooterLinkData(
                                  'Terms of Service',
                                  AppConstants.termsOfServiceUrl,
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    const SizedBox(height: 28),
                    const Divider(height: 1, color: WebExampleDesign.border),
                    const SizedBox(height: 18),
                    const Text(
                      AppConstants.copyrightNotice,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: WebExampleDesign.textMuted,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

class _FooterGroup extends StatelessWidget {
  const _FooterGroup({required this.title, required this.links});

  final String title;
  final List<_FooterLinkData> links;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(
            color: WebExampleDesign.text,
            fontSize: 13,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 12),
        for (var index = 0; index < links.length; index++) ...[
          _FooterLink(link: links[index]),
          if (index != links.length - 1) const SizedBox(height: 9),
        ],
      ],
    );
  }
}

class _FooterLinkData {
  const _FooterLinkData(this.label, this.url);

  final String label;
  final String url;
}

class _FooterLink extends StatelessWidget {
  const _FooterLink({required this.link});

  final _FooterLinkData link;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () => launchUrl(Uri.parse(link.url)),
      child: Text(
        link.label,
        overflow: TextOverflow.ellipsis,
        style: const TextStyle(
          color: WebExampleDesign.primary,
          fontSize: 13,
        ),
      ),
    );
  }
}

class _EnvironmentStatus extends StatelessWidget {
  const _EnvironmentStatus();

  @override
  Widget build(BuildContext context) {
    return const Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(Icons.circle, size: 8, color: Color(0xFF00A991)),
        SizedBox(width: 6),
        Text(
          'ENVIRONMENT',
          style: TextStyle(
            color: WebExampleDesign.textMuted,
            fontSize: 11,
            fontFamily: 'monospace',
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }
}

class _EnvironmentValue extends StatelessWidget {
  final String label;
  final String value;
  final Key? valueKey;

  const _EnvironmentValue({
    required this.label,
    required this.value,
    this.valueKey,
  });

  @override
  Widget build(BuildContext context) {
    return RichText(
      key: valueKey,
      text: TextSpan(
        style: const TextStyle(fontSize: 12),
        children: [
          TextSpan(
            text: '$label ',
            style: const TextStyle(color: WebExampleDesign.textMuted),
          ),
          TextSpan(
            text: value,
            style: const TextStyle(
              color: WebExampleDesign.text,
              fontFamily: 'monospace',
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}
