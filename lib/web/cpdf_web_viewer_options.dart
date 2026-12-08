// Copyright © 2014-2026 PDF Technologies, Inc. All Rights Reserved.
//
// THIS SOURCE CODE AND ANY ACCOMPANYING DOCUMENTATION ARE PROTECTED BY INTERNATIONAL COPYRIGHT LAW
// AND MAY NOT BE RESOLD OR REDISTRIBUTED. USAGE IS BOUND TO THE ComPDFKit LICENSE AGREEMENT.
// UNAUTHORIZED REPRODUCTION OR DISTRIBUTION IS SUBJECT TO CIVIL AND CRIMINAL PENALTIES.
// This notice may not be removed from this file.

/// Built-in locations that accept custom Viewer actions.
/// **Since:** 3.3.0
enum CPDFWebActionLocation {
  /// Main viewer header.
  header,

  /// Popup for a reading text selection.
  textPopup,

  /// Popup for a selected annotation.
  annotationPopup,

  /// Popup for Content Editor selections, when available.
  contentEditorPopup,

  /// Popup for the page cropping UI, when available.
  cropPagePopup,
}

/// Verified WebViewer `dataElement` identifiers for common built-in controls.
///
/// Use these values with the typed UI-element methods on
/// [CPDFWebReaderController]. The raw `openElement`, `closeElement`, and
/// `setElementsVisible` methods remain available for runtime-specific or
/// customized elements that are not listed here.
///
/// **Since:** 3.3.0
enum CPDFWebViewerElement {
  /// Main header toolbar.
  header,

  /// Main left and right panels.
  leftPanel,
  rightPanel,

  /// File, search, page-mode, download, print, theme, and settings controls.
  openFileButton,
  searchButton,
  pageModeButton,
  downloadButton,
  printButton,
  theme,
  settingButton,
  fullScreenButton,

  /// Navigation and selection controls.
  selectToolsButton,
  handToolButton,
  zoomOverlayButton,
  copyTextButton,

  /// Annotation creation controls.
  highlightButton,
  underlineButton,
  strikeoutButton,
  squigglyButton,
  textButton,
  inkButton,
  eraserButton,
  circleButton,
  arcButton,
  squareButton,
  polygonButton,
  cloudyButton,
  polylineButton,
  arrowButton,
  lineButton,
  freetextButton,
  calloutButton,
  stampButton,
  imageButton,
  linkButton,

  /// Form-field and measurement controls.
  textFieldButton,
  checkBoxButton,
  radioButton,
  listBox,
  comboBox,
  pushButton,
  lineMeasurement,
  polylineMeasurement,
  curveMeasurement,
  arcMeasurement,
  circleMeasurement,
  rectangleMeasurement,
  polygonMeasurement,

  /// Built-in panels and dialogs.
  pageModePanel,
  stampPanel,
  linkPanel,
  contentEditorPanel,
  searchPanel,
  measurePanel,
  freetextPanel,
  settingsDialog,
  printSettingDialog,
  customModal,
}

/// Built-in WebViewer panel identifiers accepted by `openElement` and
/// `closeElement`.
///
/// These values identify containers, not the active tab inside a panel. Use
/// [CPDFWebViewerTab] with `setViewerPanelTab` when a tab must be selected.
///
/// **Since:** 3.3.0
enum CPDFWebViewerPanel {
  leftPanel,
  rightPanel,
  pageModePanel,
  stampPanel,
  linkPanel,
  contentEditorPanel,
  colorSeparationPanel,
  redactionPanel,
  stylePanel,
  searchPanel,
  measurePanel,
  freetextPanel,
  reply,
}

/// Built-in WebViewer tab identifiers.
///
/// A tab is selected within a panel by calling `setViewerPanelTab`. The
/// runtime may hide a tab when its feature is unavailable or not licensed.
///
/// **Since:** 3.3.0
enum CPDFWebViewerTab {
  thumbnails,
  outline,
  annotations,
  layers,
  signature,
  search,
}

extension CPDFWebViewerElementValue on CPDFWebViewerElement {
  /// The exact WebViewer `dataElement` string for this value.
  String get runtimeName => switch (this) {
        CPDFWebViewerElement.header => 'header',
        CPDFWebViewerElement.leftPanel => 'leftPanel',
        CPDFWebViewerElement.rightPanel => 'rightPanel',
        CPDFWebViewerElement.openFileButton => 'openFileButton',
        CPDFWebViewerElement.searchButton => 'searchButton',
        CPDFWebViewerElement.pageModeButton => 'pageModeButton',
        CPDFWebViewerElement.downloadButton => 'downloadButton',
        CPDFWebViewerElement.printButton => 'printButton',
        CPDFWebViewerElement.theme => 'theme',
        CPDFWebViewerElement.settingButton => 'settingButton',
        CPDFWebViewerElement.fullScreenButton => 'fullScreenButton',
        CPDFWebViewerElement.selectToolsButton => 'selectToolsButton',
        CPDFWebViewerElement.handToolButton => 'handToolButton',
        CPDFWebViewerElement.zoomOverlayButton => 'zoomOverlayButton',
        CPDFWebViewerElement.copyTextButton => 'copyTextButton',
        CPDFWebViewerElement.highlightButton => 'highlightButton',
        CPDFWebViewerElement.underlineButton => 'underlineButton',
        CPDFWebViewerElement.strikeoutButton => 'strikeoutButton',
        CPDFWebViewerElement.squigglyButton => 'squigglyButton',
        CPDFWebViewerElement.textButton => 'textButton',
        CPDFWebViewerElement.inkButton => 'inkButton',
        CPDFWebViewerElement.eraserButton => 'eraserButton',
        CPDFWebViewerElement.circleButton => 'circleButton',
        CPDFWebViewerElement.arcButton => 'arcButton',
        CPDFWebViewerElement.squareButton => 'squareButton',
        CPDFWebViewerElement.polygonButton => 'polygonButton',
        CPDFWebViewerElement.cloudyButton => 'cloudyButton',
        CPDFWebViewerElement.polylineButton => 'polylineButton',
        CPDFWebViewerElement.arrowButton => 'arrowButton',
        CPDFWebViewerElement.lineButton => 'lineButton',
        CPDFWebViewerElement.freetextButton => 'freetextButton',
        CPDFWebViewerElement.calloutButton => 'calloutButton',
        CPDFWebViewerElement.stampButton => 'stampButton',
        CPDFWebViewerElement.imageButton => 'imageButton',
        CPDFWebViewerElement.linkButton => 'linkButton',
        CPDFWebViewerElement.textFieldButton => 'textFieldButton',
        CPDFWebViewerElement.checkBoxButton => 'checkBoxButton',
        CPDFWebViewerElement.radioButton => 'radioButton',
        CPDFWebViewerElement.listBox => 'listBox',
        CPDFWebViewerElement.comboBox => 'comboBox',
        CPDFWebViewerElement.pushButton => 'pushButton',
        CPDFWebViewerElement.lineMeasurement => 'lineMeasurement',
        CPDFWebViewerElement.polylineMeasurement => 'polylineMeasurement',
        CPDFWebViewerElement.curveMeasurement => 'curveMeasurement',
        CPDFWebViewerElement.arcMeasurement => 'arcMeasurement',
        CPDFWebViewerElement.circleMeasurement => 'circleMeasurement',
        CPDFWebViewerElement.rectangleMeasurement => 'rectangleMeasurement',
        CPDFWebViewerElement.polygonMeasurement => 'polygonMeasurement',
        CPDFWebViewerElement.pageModePanel => 'pageModePanel',
        CPDFWebViewerElement.stampPanel => 'stampPanel',
        CPDFWebViewerElement.linkPanel => 'linkPanel',
        CPDFWebViewerElement.contentEditorPanel => 'contentEditorPanel',
        CPDFWebViewerElement.searchPanel => 'searchPanel',
        CPDFWebViewerElement.measurePanel => 'measurePanel',
        CPDFWebViewerElement.freetextPanel => 'freetextPanel',
        CPDFWebViewerElement.settingsDialog => 'settingsDialog',
        CPDFWebViewerElement.printSettingDialog => 'printSettingDialog',
        CPDFWebViewerElement.customModal => 'customModal',
      };
}

extension CPDFWebViewerPanelValue on CPDFWebViewerPanel {
  /// The exact WebViewer panel `dataElement` string.
  String get runtimeName => switch (this) {
        CPDFWebViewerPanel.leftPanel => 'tabPanel',
        CPDFWebViewerPanel.rightPanel => 'rightPanel',
        CPDFWebViewerPanel.pageModePanel => 'pageModePanel',
        CPDFWebViewerPanel.stampPanel => 'rubberStampPanel',
        CPDFWebViewerPanel.linkPanel => 'linkPanel',
        CPDFWebViewerPanel.contentEditorPanel => 'contentEditorPanel',
        CPDFWebViewerPanel.colorSeparationPanel => 'colorSeparationPanel',
        CPDFWebViewerPanel.redactionPanel => 'redactionPanel',
        CPDFWebViewerPanel.stylePanel => 'stylePanel',
        CPDFWebViewerPanel.searchPanel => 'searchPanel',
        CPDFWebViewerPanel.measurePanel => 'measurePanel',
        CPDFWebViewerPanel.freetextPanel => 'freetextPanel',
        CPDFWebViewerPanel.reply => 'replyPanel',
      };
}

extension CPDFWebViewerTabValue on CPDFWebViewerTab {
  /// The exact WebViewer tab string.
  String get runtimeName => switch (this) {
        CPDFWebViewerTab.thumbnails => 'thumbnailsPanel',
        CPDFWebViewerTab.outline => 'outlinesPanel',
        CPDFWebViewerTab.annotations => 'notesPanel',
        CPDFWebViewerTab.layers => 'layersPanel',
        CPDFWebViewerTab.signature => 'signaturePanel',
        CPDFWebViewerTab.search => 'searchPanel',
      };
}

/// Side used for a custom Viewer panel.
///
/// Used by `CPDFWebReaderController.setTextPanel`.
/// **Since:** 3.3.0
enum CPDFWebPanelSide {
  /// Left edge of the viewer.
  left,

  /// Right edge of the viewer (the default for custom panels).
  right,
}

/// Page fitting modes supported by ComPDFKit WebViewer 3.0.0
/// (`Core.FitMode`).
///
/// **Since:** 3.3.0
enum CPDFWebFitMode {
  /// Fits the entire page within the viewer.
  page,

  /// Fits the page width within the viewer.
  width,

  /// Uses the actual page size (100%).
  actualSize,
}

/// A font already available to the WebViewer runtime.
/// This configures the font picker; it does not download font files.
/// **Since:** 3.3.0
class CPDFWebFont {
  /// Describes an available font; validation occurs in [toJson].
  ///
  /// See `CPDFWebReaderController.setCustomFonts` for a complete usage example.
  /// **Since:** 3.3.0
  const CPDFWebFont({required this.fontFamily, required this.fontName});

  /// Runtime font family identifier; must contain non-whitespace characters.
  final String fontFamily;

  /// Font-picker display name; must contain non-whitespace characters.
  final String fontName;

  /// Returns a new map with unchanged `fontFamily` and `fontName` values.
  ///
  /// Throws [ArgumentError] if either value is blank. Does not check that the
  /// font is installed or downloadable, and does not load any font resources.
  /// **Since:** 3.3.0
  Map<String, dynamic> toJson() {
    if (fontFamily.trim().isEmpty || fontName.trim().isEmpty) {
      throw ArgumentError('Font family and font name must not be empty.');
    }
    return {'fontFamily': fontFamily, 'fontName': fontName};
  }
}

/// Page spread modes supported by ComPDFKit WebViewer.
///
/// **Since:** 3.3.0
enum CPDFWebSpreadMode {
  /// Displays one PDF page at a time (`UI.LayoutMode.Single`).
  singlePage,

  /// Displays two PDF pages side by side (`UI.LayoutMode.Facing`).
  doublePage,

  /// Displays two pages side by side while keeping the cover page separate
  /// (`UI.LayoutMode.CoverFacing`).
  book,
}

/// Document scrolling directions supported by ComPDFKit WebViewer 3.0.0
/// (`UI.ScrollMode`).
///
/// **Since:** 3.3.0
enum CPDFWebScrollMode {
  /// Scrolls through pages vertically (`'Vertical'`).
  vertical,

  /// Scrolls through pages horizontally (`'Horizontal'`).
  horizontal,
}

/// User-interface languages bundled with ComPDFKit WebViewer 3.0.0.
///
/// **Since:** 3.3.0
enum CPDFWebLanguage {
  /// English.
  en,

  /// Simplified Chinese.
  zhCN,

  /// Traditional Chinese.
  zhTW,

  /// Thai.
  th,

  /// French.
  fr,

  /// Japanese.
  ja,
}

extension CPDFWebLanguageLabel on CPDFWebLanguage {
  String get label => switch (this) {
        CPDFWebLanguage.en => 'English',
        CPDFWebLanguage.zhCN => '简体中文',
        CPDFWebLanguage.zhTW => '繁體中文',
        CPDFWebLanguage.th => 'ไทย',
        CPDFWebLanguage.fr => 'Français',
        CPDFWebLanguage.ja => '日本語',
      };
}

/// High-frequency toolbar groups exposed by ComPDFKit WebViewer.
///
/// **Since:** 3.3.0
enum CPDFWebToolbarGroup {
  /// Viewing and navigation tools.
  view,

  /// Annotation tools.
  annotations,

  /// PDF form-field tools.
  forms,

  /// Signing tools.
  signatures,
  measure,
  editText,
  redact,
  security,
  compare,
  document,
  separation,
}

extension CPDFWebToolbarGroupLabel on CPDFWebToolbarGroup {
  String get label => switch (this) {
        CPDFWebToolbarGroup.view => 'View',
        CPDFWebToolbarGroup.annotations => 'Annotate',
        CPDFWebToolbarGroup.forms => 'Forms',
        CPDFWebToolbarGroup.signatures => 'Fill and Sign',
        CPDFWebToolbarGroup.measure => 'Measure',
        CPDFWebToolbarGroup.editText => 'Edit Text',
        CPDFWebToolbarGroup.redact => 'Redact',
        CPDFWebToolbarGroup.security => 'Security',
        CPDFWebToolbarGroup.compare => 'Compare',
        CPDFWebToolbarGroup.document => 'Document',
        CPDFWebToolbarGroup.separation => 'Separation',
      };
}

/// Built-in left-sidebar tabs exposed by ComPDFKit WebViewer.
///
/// **Since:** 3.3.0
enum CPDFWebSidebar {
  /// Page thumbnails.
  thumbnails,

  /// PDF document outline.
  outline,

  /// PDF annotation list.
  annotations,

  /// Document search results.
  search,
}

extension CPDFWebSidebarLabel on CPDFWebSidebar {
  /// A readable label for WebViewer's built-in sidebar.
  String get label => switch (this) {
        CPDFWebSidebar.thumbnails => 'Page thumbnails',
        CPDFWebSidebar.outline => 'Document outline',
        CPDFWebSidebar.annotations => 'Comments and annotations',
        CPDFWebSidebar.search => 'Search results',
      };
}

/// Built-in document interaction tools exposed by WebViewer.
///
/// Use these values with `CPDFWebReaderController.setViewerTool`. Availability
/// can vary with the WebViewer runtime, license, document permissions, and
/// read-only state. Call `CPDFWebReaderController.getAvailableViewerTools`
/// before building a tool picker for the current Viewer.
///
/// Use `CPDFWebReaderController.clearViewerTool` to leave the active tool and
/// return to viewing mode. Runtime-specific tools that are not represented here
/// can still be activated with the low-level `setTool(String)` API.
///
/// **Since:** 3.3.0
enum CPDFWebViewerTool {
  /// Selects existing text in the PDF (`text`).
  textSelection,

  /// Adds highlight markup (`highlight`).
  highlight,

  /// Adds underline markup (`underline`).
  underline,

  /// Adds squiggly-underline markup (`squiggly`).
  squiggly,

  /// Adds strikeout markup (`strikeout`).
  strikeout,

  /// Draws freehand ink annotations (`ink`).
  ink,

  /// Draws ellipse annotations (`circle`).
  ellipse,

  /// Draws arc annotations (`arc`).
  arc,

  /// Draws rectangle annotations (`square`).
  rectangle,

  /// Draws polygon annotations (`polygon`).
  polygon,

  /// Draws cloud annotations (`cloudy`).
  cloud,

  /// Draws polyline annotations (`polyline`).
  polyline,

  /// Draws arrow annotations (`arrow`).
  arrow,

  /// Draws line annotations (`line`).
  line,

  /// Adds free-text annotations.
  freeText,

  /// Adds callout annotations (`callout`).
  callout,

  /// Adds image annotations (`image`).
  image,

  /// Adds link annotations (`link`).
  link,

  /// Measures a straight-line distance (`lineMeasurement`).
  lineMeasurement,

  /// Measures a polyline distance (`polylineMeasurement`).
  polylineMeasurement,

  /// Measures a curved distance (`curveMeasurement`).
  curveMeasurement,

  /// Measures an arc distance (`arcMeasurement`).
  arcMeasurement,

  /// Measures an ellipse (`circleMeasurement`).
  ellipseMeasurement,

  /// Measures a rectangle (`rectangleMeasurement`).
  rectangleMeasurement,

  /// Measures a polygon (`polygonMeasurement`).
  polygonMeasurement,

  /// Erases supported annotations (`eraser`).
  eraser,

  /// Adds a text form field (`textfield`).
  textField,

  /// Adds a checkbox form field (`checkbox`).
  checkbox,

  /// Adds a radio-button form field (`radiobutton`).
  radioButton,

  /// Adds a list-box form field (`listbox`).
  listBox,

  /// Adds a combo-box form field (`combobox`).
  comboBox,

  /// Adds a push-button form field (`pushbutton`).
  pushButton,

  /// Adds a signature form field (`signatureFields`).
  signatureField,

  /// Starts the digital-signature workflow (`addDigitalSign`).
  digitalSignature,

  /// Starts the electronic-signature workflow (`addElectronicSign`).
  electronicSignature,
}
