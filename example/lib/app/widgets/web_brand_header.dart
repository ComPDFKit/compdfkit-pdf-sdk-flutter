// Copyright © 2014-2026 PDF Technologies, Inc. All Rights Reserved.
//
// THIS SOURCE CODE AND ANY ACCOMPANYING DOCUMENTATION ARE PROTECTED BY INTERNATIONAL COPYRIGHT LAW
// AND MAY NOT BE RESOLD OR REDISTRIBUTED. USAGE IS BOUND TO THE ComPDFKit LICENSE AGREEMENT.
// UNAUTHORIZED REPRODUCTION OR DISTRIBUTION IS SUBJECT TO CIVIL AND CRIMINAL PENALTIES.
// This notice may not be removed from this file.

import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../constants/asset_paths.dart';
import '../web_example_design.dart';

const String webDocumentationUrl =
    'https://www.compdf.com/guides/pdf-sdk/flutter/overview';
const String webRepositoryUrl =
    'https://github.com/ComPDFKit/compdfkit-pdf-sdk-flutter';
const String webMobileExamplesUrl =
    'https://github.com/ComPDFKit/compdfkit-pdf-sdk-flutter/tree/main/example';

/// Shared desktop-style brand header for browser-only pages.
class WebBrandHeader extends StatelessWidget {
  const WebBrandHeader({super.key});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: WebExampleDesign.surface,
      child: Container(
        height: 72,
        decoration: const BoxDecoration(
          border: Border(bottom: BorderSide(color: WebExampleDesign.border)),
        ),
        child: LayoutBuilder(
          builder: (context, constraints) {
            final compact = constraints.maxWidth < 620;
            return Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(
                  maxWidth: WebExampleDesign.desktopContentWidth,
                ),
                child: Padding(
                  padding: EdgeInsets.symmetric(
                    horizontal: compact
                        ? 16
                        : constraints.maxWidth <=
                                WebExampleDesign.desktopContentWidth
                            ? 24
                            : 0,
                  ),
                  child: Row(
                    children: [
                      Image.asset(
                        AppAssets.icLogoWeb,
                        width: 20,
                        height: 20,
                        fit: BoxFit.contain,
                      ),
                      const SizedBox(width: 12),
                      const Text(
                        'ComPDF',
                        style: TextStyle(
                          color: WebExampleDesign.text,
                          fontSize: 18,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      if (!compact) ...[
                        const Padding(
                          padding: EdgeInsets.symmetric(horizontal: 12),
                          child: SizedBox(
                            height: 24,
                            child: VerticalDivider(
                              color: WebExampleDesign.border,
                            ),
                          ),
                        ),
                        const FlutterLogo(size: 20),
                        const SizedBox(width: 8),
                        const Text(
                          'Flutter Web Example',
                          style: TextStyle(
                            color: WebExampleDesign.textMuted,
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                      const Spacer(),
                      _HeaderAction(
                        tooltip: 'Documentation',
                        icon: const Icon(Icons.description_outlined, size: 16),
                        label: compact ? null : 'Docs',
                        onPressed: () => _openExternal(webDocumentationUrl),
                      ),
                      const SizedBox(width: 8),
                      _HeaderAction(
                        tooltip: 'GitHub repository',
                        icon: SvgPicture.asset(
                          AppAssets.githubMark,
                          width: 16,
                          height: 16,
                        ),
                        onPressed: () => _openExternal(webRepositoryUrl),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

class _HeaderAction extends StatelessWidget {
  final String tooltip;
  final Widget icon;
  final String? label;
  final VoidCallback onPressed;

  const _HeaderAction({
    required this.tooltip,
    required this.icon,
    required this.onPressed,
    this.label,
  });

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: label == null
          ? OutlinedButton(
              onPressed: onPressed,
              style: _buttonStyle,
              child: icon,
            )
          : OutlinedButton.icon(
              onPressed: onPressed,
              icon: icon,
              label: Text(label!),
              style: _buttonStyle.copyWith(
                padding: const WidgetStatePropertyAll(
                  EdgeInsets.symmetric(horizontal: 10),
                ),
              ),
            ),
    );
  }

  static final ButtonStyle _buttonStyle = OutlinedButton.styleFrom(
    foregroundColor: WebExampleDesign.text,
    minimumSize: const Size(36, 36),
    padding: EdgeInsets.zero,
    side: const BorderSide(color: WebExampleDesign.border),
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.all(Radius.circular(6)),
    ),
  );
}

Future<void> _openExternal(String url) async {
  await launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication);
}
