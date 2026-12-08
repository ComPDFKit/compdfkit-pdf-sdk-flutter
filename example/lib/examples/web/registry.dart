// Copyright © 2014-2026 PDF Technologies, Inc. All Rights Reserved.
//
// THIS SOURCE CODE AND ANY ACCOMPANYING DOCUMENTATION ARE PROTECTED BY INTERNATIONAL COPYRIGHT LAW
// AND MAY NOT BE RESOLD OR REDISTRIBUTED. USAGE IS BOUND TO THE ComPDFKit LICENSE AGREEMENT.
// UNAUTHORIZED REPRODUCTION OR DISTRIBUTION IS SUBJECT TO CIVIL AND CRIMINAL PENALTIES.
// This notice may not be removed from this file.

import '../shared/category_info.dart';
import 'display_ui/_registry.dart';
import 'document_output/_registry.dart';
import 'navigation_search/_registry.dart';
import 'viewer/_registry.dart';

export 'viewer/_registry.dart' show webBasicViewerExample;

/// All runnable Web categories in their fixed home-page display order.
final List<CategoryInfo> webCategories = <CategoryInfo>[
  webViewerCategory,
  webNavigationSearchCategory,
  webDisplayUiCategory,
  webDocumentOutputCategory,
];
