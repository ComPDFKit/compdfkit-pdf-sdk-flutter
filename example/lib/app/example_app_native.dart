// Copyright © 2014-2026 PDF Technologies, Inc. All Rights Reserved.
//
// THIS SOURCE CODE AND ANY ACCOMPANYING DOCUMENTATION ARE PROTECTED BY INTERNATIONAL COPYRIGHT LAW
// AND MAY NOT BE RESOLD OR REDISTRIBUTED. USAGE IS BOUND TO THE ComPDFKit LICENSE AGREEMENT.
// UNAUTHORIZED REPRODUCTION OR DISTRIBUTION IS SUBJECT TO CIVIL AND CRIMINAL PENALTIES.
// This notice may not be removed from this file.

import 'dart:ui';

import 'package:compdf_viewer/compdf_viewer.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../theme/themes.dart';
import 'home_page_native.dart';

/// Android/iOS example application.
class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
      title: 'ComPDFKit SDK for Flutter',
      theme: lightTheme,
      darkTheme: darkTheme,
      themeMode: ThemeMode.system,
      translations: _AppTranslations(),
      locale: _getDeviceLocale(),
      fallbackLocale: const Locale('en', 'US'),
      getPages: PdfViewerPages.routes,
      home: const HomePage(),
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

class _AppTranslations extends Translations {
  @override
  Map<String, Map<String, String>> get keys => PdfViewerTranslations.keys;
}
