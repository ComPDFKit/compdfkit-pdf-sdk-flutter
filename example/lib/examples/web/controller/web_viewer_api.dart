// Copyright © 2014-2026 PDF Technologies, Inc. All Rights Reserved.
//
// THIS SOURCE CODE AND ANY ACCOMPANYING DOCUMENTATION ARE PROTECTED BY INTERNATIONAL COPYRIGHT LAW
// AND MAY NOT BE RESOLD OR REDISTRIBUTED. USAGE IS BOUND TO THE ComPDFKit LICENSE AGREEMENT.
// UNAUTHORIZED REPRODUCTION OR DISTRIBUTION IS SUBJECT TO CIVIL AND CRIMINAL PENALTIES.
// This notice may not be removed from this file.

import 'package:flutter/foundation.dart';

import 'package:compdfkit_flutter/compdfkit_web.dart';

/// Testable boundary around the public WebViewer controller API.
abstract interface class WebViewerApi {
  List<CPDFWebSearchResult> get searchResults;
  int? get activeSearchResultIndex;
  Future<void> setElementsVisible(List<String> elements,
      {required bool visible});
  Future<int> getPageCount();
  Future<int> getCurrentPageIndex();
  Future<void> setCurrentPageIndex(int pageIndex);
  Future<void> previousPage();
  Future<void> nextPage();
  Future<double> getScale();
  Future<void> setScale(double scale);
  Future<void> zoomIn();
  Future<void> zoomOut();
  Future<void> setFitMode(CPDFWebFitMode mode);
  Future<void> setSpreadMode(CPDFWebSpreadMode mode);
  Future<void> setScrollMode(CPDFWebScrollMode mode);
  Future<void> setViewRotation(int degrees);
  Future<int> getViewRotation();
  Future<List<CPDFWebOutline>> getOutlines();
  Future<String> getSelectedText();
  Future<List<CPDFWebSearchResult>> search(String text);
  Future<List<CPDFWebSearchResult>> searchText(String query, {int? pageIndex});
  Future<void> selectSearchResult(CPDFWebSearchResult result);
  Future<void> setActiveSearchResult(
    CPDFWebSearchResult result, {
    required int index,
  });
  Future<void> previousSearchResult();
  Future<void> nextSearchResult();
  Future<void> clearSearchResults();
  Future<Set<CPDFWebViewerTool>> getAvailableViewerTools();
  Future<void> setTool(String toolName);
  Future<void> setViewerTool(CPDFWebViewerTool tool);
  Future<void> clearViewerTool();
  Future<void> openElement(String dataElement);
  Future<void> closeElement(String dataElement);
  Future<void> setViewerElementsVisible(
    Iterable<CPDFWebViewerElement> elements, {
    required bool visible,
  });
  Future<void> openViewerElement(CPDFWebViewerElement element);
  Future<void> closeViewerElement(CPDFWebViewerElement element);
  Future<void> openViewerPanel(CPDFWebViewerPanel panel);
  Future<void> closeViewerPanel(CPDFWebViewerPanel panel);
  Future<void> setViewerPanelTab(
    CPDFWebViewerPanel panel,
    CPDFWebViewerTab tab,
  );
  Future<void> setLanguage(CPDFWebLanguage language);
  Future<void> setSearchHighlightColors(
      {required String searchResult, required String activeSearchResult});
  Future<void> setReadOnly(bool readOnly);
  Future<bool> isReadOnly();
  Future<void> setToolbarGroup(CPDFWebToolbarGroup group);
  Future<void> showSidebar(CPDFWebSidebar sidebar);
  Future<void> hideSidebar(CPDFWebSidebar sidebar);
  Future<bool> isSidebarOpen(CPDFWebSidebar sidebar);
  Future<void> setFontSizes(List<double> sizes);
  Future<void> setCustomFonts(List<CPDFWebFont> fonts);
  Future<void> setFormHighlight(bool enabled);
  Future<void> setCustomStamps(List<String> images);
  Future<void> setUiAction({
    required CPDFWebActionLocation location,
    required String id,
    required String title,
    required VoidCallback onPressed,
  });
  Future<void> removeUiAction(CPDFWebActionLocation location, String id);
  Future<void> setTextPanel({
    required String id,
    required String title,
    required String text,
    CPDFWebPanelSide side,
  });
  Future<void> removeTextPanel(String id);
  Future<bool> hasChange();
  Future<Uint8List> exportPdf({bool saveAs = false});
  Future<void> download();
  Future<void> printDocument();
  Future<void> loadDocument(CPDFWebDocumentSource source);
}

/// Thin adapter that keeps SDK calls out of the presentation widgets.
class CPDFWebViewerApi implements WebViewerApi {
  const CPDFWebViewerApi(this.controller);

  final CPDFWebReaderController controller;

  @override
  List<CPDFWebSearchResult> get searchResults => controller.searchResults;
  @override
  int? get activeSearchResultIndex => controller.activeSearchResultIndex;
  @override
  Future<void> setElementsVisible(List<String> elements,
          {required bool visible}) =>
      controller.setElementsVisible(elements, visible: visible);

  @override
  Future<void> clearSearchResults() => controller.clearSearchResults();

  @override
  Future<void> clearViewerTool() => controller.clearViewerTool();

  @override
  Future<void> closeElement(String dataElement) =>
      controller.closeElement(dataElement);

  @override
  Future<void> download() => controller.download();

  @override
  Future<Uint8List> exportPdf({bool saveAs = false}) =>
      controller.exportPdf(saveAs: saveAs);

  @override
  Future<int> getCurrentPageIndex() => controller.getCurrentPageIndex();

  @override
  Future<int> getPageCount() => controller.getPageCount();

  @override
  Future<double> getScale() => controller.getScale();

  @override
  Future<Set<CPDFWebViewerTool>> getAvailableViewerTools() =>
      controller.getAvailableViewerTools();

  @override
  Future<List<CPDFWebOutline>> getOutlines() => controller.getOutlines();

  @override
  Future<String> getSelectedText() => controller.getSelectedText();

  @override
  Future<int> getViewRotation() => controller.getViewRotation();

  @override
  Future<bool> hasChange() => controller.hasChange();

  @override
  Future<void> loadDocument(CPDFWebDocumentSource source) =>
      controller.loadDocument(source);

  @override
  Future<void> nextPage() => controller.nextPage();

  @override
  Future<void> openElement(String dataElement) =>
      controller.openElement(dataElement);

  @override
  Future<void> setViewerElementsVisible(
    Iterable<CPDFWebViewerElement> elements, {
    required bool visible,
  }) =>
      controller.setViewerElementsVisible(elements, visible: visible);

  @override
  Future<void> openViewerElement(CPDFWebViewerElement element) =>
      controller.openViewerElement(element);

  @override
  Future<void> closeViewerElement(CPDFWebViewerElement element) =>
      controller.closeViewerElement(element);

  @override
  Future<void> openViewerPanel(CPDFWebViewerPanel panel) =>
      controller.openViewerPanel(panel);

  @override
  Future<void> closeViewerPanel(CPDFWebViewerPanel panel) =>
      controller.closeViewerPanel(panel);

  @override
  Future<void> setViewerPanelTab(
    CPDFWebViewerPanel panel,
    CPDFWebViewerTab tab,
  ) =>
      controller.setViewerPanelTab(panel, tab);

  @override
  Future<void> setLanguage(CPDFWebLanguage language) =>
      controller.setLanguage(language);

  @override
  Future<void> setSearchHighlightColors(
          {required String searchResult, required String activeSearchResult}) =>
      controller.setSearchHighlightColors(
          searchResult: searchResult, activeSearchResult: activeSearchResult);

  @override
  Future<void> setReadOnly(bool readOnly) => controller.setReadOnly(readOnly);

  @override
  Future<bool> isReadOnly() => controller.isReadOnly();

  @override
  Future<void> setToolbarGroup(CPDFWebToolbarGroup group) =>
      controller.setToolbarGroup(group);

  @override
  Future<void> showSidebar(CPDFWebSidebar sidebar) =>
      controller.showSidebar(sidebar);

  @override
  Future<void> hideSidebar(CPDFWebSidebar sidebar) =>
      controller.hideSidebar(sidebar);

  @override
  Future<bool> isSidebarOpen(CPDFWebSidebar sidebar) =>
      controller.isSidebarOpen(sidebar);

  @override
  Future<void> setFontSizes(List<double> sizes) =>
      controller.setFontSizes(sizes);

  @override
  Future<void> setCustomFonts(List<CPDFWebFont> fonts) =>
      controller.setCustomFonts(fonts);

  @override
  Future<void> setFormHighlight(bool enabled) =>
      controller.setFormHighlight(enabled);

  @override
  Future<void> setCustomStamps(List<String> images) =>
      controller.setCustomStamps(images);

  @override
  Future<void> setUiAction({
    required CPDFWebActionLocation location,
    required String id,
    required String title,
    required VoidCallback onPressed,
  }) =>
      controller.setUiAction(
        location: location,
        id: id,
        title: title,
        onPressed: onPressed,
      );

  @override
  Future<void> removeUiAction(CPDFWebActionLocation location, String id) =>
      controller.removeUiAction(location, id);

  @override
  Future<void> setTextPanel({
    required String id,
    required String title,
    required String text,
    CPDFWebPanelSide side = CPDFWebPanelSide.right,
  }) =>
      controller.setTextPanel(id: id, title: title, text: text, side: side);

  @override
  Future<void> removeTextPanel(String id) => controller.removeTextPanel(id);

  @override
  Future<void> previousPage() => controller.previousPage();

  @override
  Future<void> printDocument() => controller.printDocument();

  @override
  Future<List<CPDFWebSearchResult>> search(String text) =>
      controller.search(text);

  @override
  Future<List<CPDFWebSearchResult>> searchText(
    String query, {
    int? pageIndex,
  }) =>
      controller.searchText(query, pageIndex: pageIndex);

  @override
  Future<void> selectSearchResult(CPDFWebSearchResult result) =>
      controller.selectSearchResult(result);

  @override
  Future<void> setActiveSearchResult(
    CPDFWebSearchResult result, {
    required int index,
  }) =>
      controller.setActiveSearchResult(result, index: index);

  @override
  Future<void> previousSearchResult() => controller.previousSearchResult();

  @override
  Future<void> nextSearchResult() => controller.nextSearchResult();

  @override
  Future<void> setCurrentPageIndex(int pageIndex) =>
      controller.setCurrentPageIndex(pageIndex);

  @override
  Future<void> setFitMode(CPDFWebFitMode mode) => controller.setFitMode(mode);

  @override
  Future<void> setScrollMode(CPDFWebScrollMode mode) =>
      controller.setScrollMode(mode);

  @override
  Future<void> setScale(double scale) => controller.setScale(scale);

  @override
  Future<void> setSpreadMode(CPDFWebSpreadMode mode) =>
      controller.setSpreadMode(mode);

  @override
  Future<void> setTool(String toolName) => controller.setTool(toolName);

  @override
  Future<void> setViewerTool(CPDFWebViewerTool tool) =>
      controller.setViewerTool(tool);

  @override
  Future<void> setViewRotation(int degrees) =>
      controller.setViewRotation(degrees);

  @override
  Future<void> zoomIn() => controller.zoomIn();

  @override
  Future<void> zoomOut() => controller.zoomOut();
}
