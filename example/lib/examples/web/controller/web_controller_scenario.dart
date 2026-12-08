// Copyright © 2014-2026 PDF Technologies, Inc. All Rights Reserved.
//
// THIS SOURCE CODE AND ANY ACCOMPANYING DOCUMENTATION ARE PROTECTED BY INTERNATIONAL COPYRIGHT LAW
// AND MAY NOT BE RESOLD OR REDISTRIBUTED. USAGE IS BOUND TO THE ComPDFKit LICENSE AGREEMENT.
// UNAUTHORIZED REPRODUCTION OR DISTRIBUTION IS SUBJECT TO CIVIL AND CRIMINAL PENALTIES.
// This notice may not be removed from this file.

/// Web-only controller API scenarios exposed by the browser example catalog.
enum WebControllerExampleKind {
  documentUrl,
  documentBytes,
  pageNavigation,
  zoom,
  readingOptions,
  documentOutline,
  textSelection,
  search,
  programmaticSearch,
  toolSelection,
  viewerPanels,
  viewerElements,
  customUiExtensions,
  exportPdf,
  downloadPrint,
  configuration,
  runtimeConfiguration,
  runtimeViewerSettings,
  lifecycle,
}

/// Immutable content used by the catalog, route registry, and scenario page.
class WebControllerScenario {
  const WebControllerScenario({
    required this.kind,
    required this.id,
    required this.title,
    required this.description,
    required this.dartClassName,
    required this.dartSourcePath,
    required this.apis,
    required this.codeExample,
  });

  final WebControllerExampleKind kind;
  final String id;
  final String title;
  final String description;
  final String dartClassName;
  final String dartSourcePath;
  final List<String> apis;
  final String codeExample;
}

const List<WebControllerScenario> webControllerScenarios =
    <WebControllerScenario>[
  WebControllerScenario(
    kind: WebControllerExampleKind.runtimeViewerSettings,
    id: 'runtime-viewer-settings',
    title: 'Runtime Viewer Settings',
    description:
        'Change language, toolbar, read-only mode and sidebar without recreation.',
    dartClassName: 'RuntimeViewerSettingsControls',
    dartSourcePath:
        'lib/examples/web/controller/scenarios/runtime_viewer_settings_controls.dart',
    apis: [
      'setLanguage',
      'setToolbarGroup',
      'setReadOnly',
      'isReadOnly',
      'showSidebar',
      'hideSidebar',
      'isSidebarOpen'
    ],
    codeExample:
        'await controller.setLanguage(CPDFWebLanguage.en);\nawait controller.setToolbarGroup(CPDFWebToolbarGroup.view);\nawait controller.setReadOnly(true);\nfinal readOnly = await controller.isReadOnly();\nawait controller.showSidebar(CPDFWebSidebar.thumbnails);\nfinal open = await controller.isSidebarOpen(CPDFWebSidebar.thumbnails);\nawait controller.hideSidebar(CPDFWebSidebar.thumbnails);',
  ),
  WebControllerScenario(
    kind: WebControllerExampleKind.documentUrl,
    id: 'url-document',
    title: 'Load from URL',
    description: 'Load a same-origin or CORS-enabled public PDF URL.',
    dartClassName: 'UrlDocumentControls',
    dartSourcePath:
        'lib/examples/web/controller/scenarios/document_source_controls.dart',
    apis: <String>['CPDFWebDocumentSource.url', 'loadDocument'],
    codeExample:
        "await controller.loadDocument(\n  CPDFWebDocumentSource.url('/documents/sample.pdf'),\n);",
  ),
  WebControllerScenario(
    kind: WebControllerExampleKind.documentBytes,
    id: 'bytes-document',
    title: 'Load from Bytes',
    description: 'Load a PDF held in memory without a temporary file.',
    dartClassName: 'BytesDocumentControls',
    dartSourcePath:
        'lib/examples/web/controller/scenarios/document_source_controls.dart',
    apis: <String>['CPDFWebDocumentSource.bytes', 'loadDocument'],
    codeExample:
        "await controller.loadDocument(\n  CPDFWebDocumentSource.bytes(pdfBytes, fileName: 'sample.pdf'),\n);",
  ),
  WebControllerScenario(
    kind: WebControllerExampleKind.pageNavigation,
    id: 'page-navigation',
    title: 'Page Navigation',
    description: 'Read page state and move through the document.',
    dartClassName: 'PageNavigationControls',
    dartSourcePath:
        'lib/examples/web/controller/scenarios/navigation_zoom_controls.dart',
    apis: <String>[
      'getPageCount',
      'getCurrentPageIndex',
      'setCurrentPageIndex',
      'previousPage',
      'nextPage',
    ],
    codeExample:
        'final count = await controller.getPageCount();\nfinal page = await controller.getCurrentPageIndex();\nawait controller.setCurrentPageIndex(page + 1);',
  ),
  WebControllerScenario(
    kind: WebControllerExampleKind.zoom,
    id: 'zoom',
    title: 'Zoom Controls',
    description: 'Read, set, and step through the WebViewer zoom scale.',
    dartClassName: 'ZoomControls',
    dartSourcePath:
        'lib/examples/web/controller/scenarios/navigation_zoom_controls.dart',
    apis: <String>['getScale', 'setScale', 'zoomIn', 'zoomOut'],
    codeExample:
        'await controller.setScale(1.25);\nawait controller.zoomIn();\nfinal scale = await controller.getScale();',
  ),
  WebControllerScenario(
    kind: WebControllerExampleKind.readingOptions,
    id: 'reading-options',
    title: 'Reading Options',
    description: 'Change page fit, spread, scrolling, and view rotation.',
    dartClassName: 'ReadingOptionsControls',
    dartSourcePath:
        'lib/examples/web/controller/scenarios/reading_search_controls.dart',
    apis: <String>[
      'setFitMode',
      'setSpreadMode',
      'setScrollMode',
      'setViewRotation',
      'getViewRotation',
      'onScaleChanged',
    ],
    codeExample:
        'await controller.setFitMode(CPDFWebFitMode.width);\nawait controller.setSpreadMode(CPDFWebSpreadMode.doublePage);\nawait controller.setScrollMode(CPDFWebScrollMode.vertical);\nawait controller.setViewRotation(90);',
  ),
  WebControllerScenario(
    kind: WebControllerExampleKind.documentOutline,
    id: 'document-outline',
    title: 'Document Outline',
    description: 'Read the outline tree and navigate page destinations.',
    dartClassName: 'DocumentOutlineControls',
    dartSourcePath:
        'lib/examples/web/controller/scenarios/reading_search_controls.dart',
    apis: <String>['getOutlines', 'setCurrentPageIndex'],
    codeExample:
        'final outline = await controller.getOutlines();\nif (outline.isNotEmpty && outline.first.pageIndex != null) {\n  await controller.setCurrentPageIndex(outline.first.pageIndex!);\n}',
  ),
  WebControllerScenario(
    kind: WebControllerExampleKind.textSelection,
    id: 'text-selection',
    title: 'Text Selection',
    description: 'Read selected PDF text after the selection event.',
    dartClassName: 'PdfTextSelectionControls',
    dartSourcePath:
        'lib/examples/web/controller/scenarios/reading_search_controls.dart',
    apis: <String>['getSelectedText', 'onTextSelected'],
    codeExample:
        'CPDFReaderWidget(\n  onCreated: (controller) {},\n  onTextSelected: () async {\n    final text = await controller.getSelectedText();\n  },\n);',
  ),
  WebControllerScenario(
    kind: WebControllerExampleKind.search,
    id: 'search',
    title: 'Built-in Search',
    description: 'Search and navigate highlights managed by WebViewer.',
    dartClassName: 'SearchControls',
    dartSourcePath:
        'lib/examples/web/controller/scenarios/search_tools_controls.dart',
    apis: <String>[
      'search',
      'previousSearchResult',
      'nextSearchResult',
      'setActiveSearchResult',
      'clearSearchResults',
      'searchResults',
      'activeSearchResultIndex',
    ],
    codeExample:
        "await controller.search('ComPDFKit');\nfinal results = controller.searchResults;\nif (results.isNotEmpty) {\n  await controller.nextSearchResult();\n  await controller.previousSearchResult();\n}\nfinal activeIndex = controller.activeSearchResultIndex;",
  ),
  WebControllerScenario(
    kind: WebControllerExampleKind.programmaticSearch,
    id: 'typed-search',
    title: 'Programmatic Search Results',
    description: 'Inspect typed match context, page indexes, and PDF geometry.',
    dartClassName: 'ProgrammaticSearchControls',
    dartSourcePath:
        'lib/examples/web/controller/scenarios/reading_search_controls.dart',
    apis: <String>[
      'search',
      'setActiveSearchResult',
      'searchText',
      'selectSearchResult',
    ],
    codeExample:
        "final results = await controller.search('ComPDFKit');\nif (results.isNotEmpty) {\n  await controller.selectSearchResult(results.first);\n}\n// searchText() returns data-only matches; use search() results for selection.",
  ),
  WebControllerScenario(
    kind: WebControllerExampleKind.toolSelection,
    id: 'tool-selection',
    title: 'Viewer Tool Modes',
    description:
        'Discover and activate typed Viewer tools, with a runtime-name compatibility path.',
    dartClassName: 'ToolSelectionControls',
    dartSourcePath:
        'lib/examples/web/controller/scenarios/search_tools_controls.dart',
    apis: <String>[
      'getAvailableViewerTools',
      'setViewerTool',
      'clearViewerTool',
      'setTool',
    ],
    codeExample:
        'final available = await controller.getAvailableViewerTools();\nif (available.contains(CPDFWebViewerTool.textSelection)) {\n  await controller.setViewerTool(CPDFWebViewerTool.textSelection);\n}\nawait controller.clearViewerTool();\n// Advanced runtime compatibility:\nawait controller.setTool(\'vendorToolName\');',
  ),
  WebControllerScenario(
    kind: WebControllerExampleKind.viewerPanels,
    id: 'viewer-panels',
    title: 'Panels & Tabs',
    description: 'Open panels and select their tabs.',
    dartClassName: 'ViewerPanelControls',
    dartSourcePath:
        'lib/examples/web/controller/scenarios/search_tools_controls.dart',
    apis: ['openViewerPanel', 'closeViewerPanel', 'setViewerPanelTab'],
    codeExample:
        'await controller.openViewerPanel(CPDFWebViewerPanel.leftPanel);\nawait controller.setViewerPanelTab(CPDFWebViewerPanel.leftPanel, CPDFWebViewerTab.outline);\nawait controller.closeViewerPanel(CPDFWebViewerPanel.leftPanel);',
  ),
  WebControllerScenario(
    kind: WebControllerExampleKind.viewerElements,
    id: 'viewer-elements',
    title: 'Viewer Elements',
    description: 'Open containers and show or hide Viewer elements.',
    dartClassName: 'ViewerElementControls',
    dartSourcePath:
        'lib/examples/web/controller/scenarios/runtime_viewer_settings_controls.dart',
    apis: [
      'openViewerElement',
      'closeViewerElement',
      'setViewerElementsVisible',
      'setElementsVisible'
    ],
    codeExample:
        'await controller.openViewerElement(CPDFWebViewerElement.pageModePanel);\nawait controller.closeViewerElement(CPDFWebViewerElement.pageModePanel);\nawait controller.setViewerElementsVisible([CPDFWebViewerElement.header], visible: false);\nawait controller.setElementsVisible([\'header\'], visible: true);',
  ),
  WebControllerScenario(
    kind: WebControllerExampleKind.customUiExtensions,
    id: 'custom-ui-extensions',
    title: 'Custom UI Extensions',
    description: 'Add, observe, and remove custom Viewer actions and panels.',
    dartClassName: 'CustomUiExtensionsControls',
    dartSourcePath:
        'lib/examples/web/controller/scenarios/custom_ui_extensions_controls.dart',
    apis: <String>[
      'setUiAction',
      'removeUiAction',
      'setTextPanel',
      'removeTextPanel',
      'setCustomStamps',
      'setCustomFonts',
      'setFontSizes',
      'setFormHighlight',
    ],
    codeExample:
        "await controller.setUiAction(\n  location: CPDFWebActionLocation.header,\n  id: 'demo-action',\n  title: 'Demo action',\n  onPressed: () {},\n);\nawait controller.setTextPanel(\n  id: 'help',\n  title: 'Reading help',\n  text: 'Select text to inspect it.',\n);",
  ),
  WebControllerScenario(
    kind: WebControllerExampleKind.exportPdf,
    id: 'export-pdf',
    title: 'Export PDF',
    description: 'Export the current document and inspect unsaved changes.',
    dartClassName: 'ExportPdfControls',
    dartSourcePath:
        'lib/examples/web/controller/scenarios/output_controls.dart',
    apis: <String>['hasChange', 'exportPdf(saveAs:)'],
    codeExample:
        'final changed = await controller.hasChange();\nfinal bytes = await controller.exportPdf(saveAs: true);',
  ),
  WebControllerScenario(
    kind: WebControllerExampleKind.downloadPrint,
    id: 'download-print',
    title: 'Download & Print',
    description: 'Trigger browser download and print from user actions.',
    dartClassName: 'DownloadPrintControls',
    dartSourcePath:
        'lib/examples/web/controller/scenarios/output_controls.dart',
    apis: <String>['download', 'printDocument'],
    codeExample:
        'await controller.download();\nawait controller.printDocument();',
  ),
  WebControllerScenario(
    kind: WebControllerExampleKind.configuration,
    id: 'viewer-configuration',
    title: 'Viewer Startup Configuration',
    description: 'Configure initial Viewer state before creating the PDF view.',
    dartClassName: 'ViewerConfigurationControls',
    dartSourcePath:
        'lib/examples/web/controller/scenarios/runtime_controls.dart',
    apis: <String>[
      'showToolbar',
      'theme',
      'initialSpreadMode',
      'initialScrollMode',
      'initialLanguage',
      'initialReadOnly',
      'initialToolbarGroup',
      'initialSidebar',
      'initialViewerTool',
    ],
    codeExample:
        "const configuration = CPDFWebViewerConfiguration(\n  showToolbar: true,\n  theme: CPDFWebViewerTheme.dark,\n  defaultLanguage: 'zh-CN',\n);",
  ),
  WebControllerScenario(
    kind: WebControllerExampleKind.runtimeConfiguration,
    id: 'runtime-configuration',
    title: 'Runtime Setup',
    description:
        'Configure the same-origin SDK path, loading timeout, and worker reuse.',
    dartClassName: 'RuntimeConfigurationControls',
    dartSourcePath:
        'lib/examples/web/controller/scenarios/runtime_controls.dart',
    apis: [
      'assetBaseUrl',
      'loadTimeout',
      'keepWorkerOnDispose',
      'CPDFReaderWidget.license'
    ],
    codeExample:
        "CPDFReaderWidget(\n  document: const CPDFWebDocumentSource.url('/documents/sample.pdf'),\n  license: const String.fromEnvironment('COMPDFKIT_WEB_WIDGET_LICENSE'),\n  configuration: const CPDFWebViewerConfiguration(\n    assetBaseUrl: 'compdfkit-webviewer',\n    loadTimeout: Duration(seconds: 45),\n    keepWorkerOnDispose: true,\n  ),\n  onCreated: (controller) {},\n);",
  ),
  WebControllerScenario(
    kind: WebControllerExampleKind.lifecycle,
    id: 'lifecycle-events',
    title: 'Lifecycle & Events',
    description: 'Observe creation, loading, page, error, and recreation.',
    dartClassName: 'LifecycleControls',
    dartSourcePath:
        'lib/examples/web/controller/scenarios/runtime_controls.dart',
    apis: <String>[
      'onCreated',
      'onDocumentLoaded',
      'onPageChanged',
      'onError',
    ],
    codeExample:
        'CPDFReaderWidget(\n  onCreated: (controller) {},\n  onDocumentLoaded: () {},\n  onPageChanged: (pageIndex) {},\n  onError: (error) {},\n);',
  ),
];

extension WebControllerExampleKindDetails on WebControllerExampleKind {
  WebControllerScenario get scenario => webControllerScenarios.firstWhere(
        (candidate) => candidate.kind == this,
      );

  String get id => scenario.id;
  String get title => scenario.title;
  String get description => scenario.description;
  List<String> get apis => scenario.apis;
  String get codeExample => scenario.codeExample;
}
