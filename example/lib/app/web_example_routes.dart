// Copyright © 2014-2026 PDF Technologies, Inc. All Rights Reserved.
//
// THIS SOURCE CODE AND ANY ACCOMPANYING DOCUMENTATION ARE PROTECTED BY INTERNATIONAL COPYRIGHT LAW
// AND MAY NOT BE RESOLD OR REDISTRIBUTED. USAGE IS BOUND TO THE ComPDFKit LICENSE AGREEMENT.
// UNAUTHORIZED REPRODUCTION OR DISTRIBUTION IS SUBJECT TO CIVIL AND CRIMINAL PENALTIES.
// This notice may not be removed from this file.

/// Named route used by the Web PDF Viewer example.
const String webViewerRouteName = '/webviewer';
const String webReadingOptionsRouteName = '/web-examples/reading-options';
const String webUiOptionsRouteName = '/web-examples/ui-options';
const String webTypedSearchRouteName = '/web-examples/typed-search';

/// Returns the named route for a document-business example identifier.
/// Registered identifiers are annotations, xfdf, forms and outlines; building
/// a route string for another identifier does not register a runnable page.
String webDocumentBusinessRouteName(String id) => '/web-document/$id';

/// Returns the named route for a runnable Web controller API example.
String webControllerExampleRouteName(String exampleId) =>
    '/web-examples/$exampleId';

/// Named route used by one browser example capability category.
String webCategoryRouteName(String categoryId) => '/categories/$categoryId';
