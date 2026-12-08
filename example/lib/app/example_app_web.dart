// Copyright © 2014-2026 PDF Technologies, Inc. All Rights Reserved.
//
// THIS SOURCE CODE AND ANY ACCOMPANYING DOCUMENTATION ARE PROTECTED BY INTERNATIONAL COPYRIGHT LAW
// AND MAY NOT BE RESOLD OR REDISTRIBUTED. USAGE IS BOUND TO THE ComPDFKit LICENSE AGREEMENT.
// UNAUTHORIZED REPRODUCTION OR DISTRIBUTION IS SUBJECT TO CIVIL AND CRIMINAL PENALTIES.
// This notice may not be removed from this file.

import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';

import '../examples/web/web_controller_example.dart';
import '../examples/web/web_viewer_example.dart';
import '../examples/web/document_business_example.dart';
import '../theme/themes.dart';
import 'web_category_page.dart';
import 'web_example_catalog.dart';
import 'home_page_web.dart';
import 'web_example_routes.dart';
import 'web_example_design.dart';

/// Uses a restrained browser-style transition for top-level example pages.
class _WebPageTransitionsBuilder extends PageTransitionsBuilder {
  const _WebPageTransitionsBuilder();

  @override
  Widget buildTransitions<T>(
    PageRoute<T> route,
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) {
    final curvedAnimation = CurvedAnimation(
      parent: animation,
      curve: Curves.easeOutCubic,
      reverseCurve: Curves.easeInCubic,
    );
    final opacity = Tween<double>(begin: 0, end: 1).animate(curvedAnimation);
    final position = Tween<Offset>(
      begin: const Offset(0.025, 0),
      end: Offset.zero,
    ).animate(curvedAnimation);

    return FadeTransition(
      opacity: opacity,
      child: SlideTransition(position: position, child: child),
    );
  }
}

/// Web-only example application without Native routes or dependencies.
class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  late final SemanticsHandle _semantics;

  @override
  void initState() {
    super.initState();
    _semantics = SemanticsBinding.instance.ensureSemantics();
  }

  @override
  void dispose() {
    _semantics.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final openWebViewer = Uri.base.queryParameters['example'] == 'webviewer' ||
        Uri.base.path.endsWith(webViewerRouteName) ||
        Uri.base.fragment == webViewerRouteName;
    return MaterialApp(
      title: 'ComPDF SDK for Flutter Web',
      theme: lightTheme.copyWith(
        switchTheme: const SwitchThemeData(),
        pageTransitionsTheme: const PageTransitionsTheme(
          builders: <TargetPlatform, PageTransitionsBuilder>{
            TargetPlatform.android: _WebPageTransitionsBuilder(),
            TargetPlatform.fuchsia: _WebPageTransitionsBuilder(),
            TargetPlatform.iOS: _WebPageTransitionsBuilder(),
            TargetPlatform.linux: _WebPageTransitionsBuilder(),
            TargetPlatform.macOS: _WebPageTransitionsBuilder(),
            TargetPlatform.windows: _WebPageTransitionsBuilder(),
          },
        ),
        colorScheme: lightTheme.colorScheme.copyWith(
          primary: WebExampleDesign.primary,
          secondary: WebExampleDesign.primary,
          secondaryContainer: WebExampleDesign.primarySoft,
          onSecondaryContainer: WebExampleDesign.primary,
          onPrimaryContainer: WebExampleDesign.primary,
          primaryContainer: WebExampleDesign.primarySoft,
        ),
        filledButtonTheme: FilledButtonThemeData(
          style: FilledButton.styleFrom(
              minimumSize: const Size(0, 44),
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(6))),
        ),
        outlinedButtonTheme: OutlinedButtonThemeData(
          style: OutlinedButton.styleFrom(
            minimumSize: const Size(0, 44),
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            shape:
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
          ),
        ),
      ),
      themeMode: ThemeMode.light,
      locale: _getDeviceLocale(),
      initialRoute: openWebViewer ? webViewerRouteName : '/',
      routes: <String, WidgetBuilder>{
        '/': (_) => const HomePage(),
        webViewerRouteName: (_) => const WebViewerExample(),
        for (final kind in WebDocumentBusinessKind.values)
          webDocumentBusinessRouteName(kind.name): (_) =>
              WebDocumentBusinessExample(kind: kind),
        webUiOptionsRouteName: (_) => const WebControllerExample(
              kind: WebControllerExampleKind.customUiExtensions,
            ),
        for (final kind in WebControllerExampleKind.values)
          webControllerExampleRouteName(kind.id): (_) =>
              WebControllerExample(kind: kind),
        for (final entry in webCategoryRoutes.entries)
          webCategoryRouteName(entry.key): (_) =>
              WebCategoryPage(category: entry.value),
      },
    );
  }
}

Locale _getDeviceLocale() {
  final deviceLocale = PlatformDispatcher.instance.locale;
  if (deviceLocale.languageCode == 'zh') {
    return const Locale('zh', 'CN');
  }
  return const Locale('en', 'US');
}
