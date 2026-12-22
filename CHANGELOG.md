## 3.4.0

### New Features

1. Added support for ComPDF SDK for iOS V3.4.0.
2. Added support for ComPDF SDK for Android V3.4.0.
3. Migrated Android native SDK Maven repository to `https://maven.compdf.com/repository/maven-releases/` (scoped to `com.compdf`) and removed legacy Sonatype snapshot and `mavenLocal()` repository declarations.

## 3.3.0

### New Features

1. Added support for ComPDF SDK for iOS V3.3.0.
2. Added support for ComPDF SDK for Android V3.3.0.
3. Added Flutter Web support with ComPDF WebViewer 3.0.0, including PDF loading from URLs and in-memory data.
4. Added cross-platform unified reader entry points (`compdfkit_unified.dart`, `CPDFReaderWidget.unified`) and document session APIs (`CPDFDocumentSession`) to provide consistent reader control and document business abstractions across Android, iOS, and Web.
5. Added Web reader APIs for page navigation, zoom, rotation, page layout, text search, and outline navigation, along with configuration options for the toolbar, sidebar, interface language, and read-only mode.
6. Added Web annotation APIs for creating and updating annotations, adding plain-text replies, reading and updating review and mark states, importing and exporting annotations in XFDF format, and exporting annotated PDFs.
7. Added Web form APIs for reading form fields and read-only states, and updating the values of text fields, checkboxes, radio buttons, and single-choice list or combo boxes.
8. Added `CPDFWebViewerException` to distinguish Web reader errors such as document load failures, password requirements, and permission denials.
9. Added `CPDFAnnotationType.polygon`, fallback models for unrecognized annotations and form fields (`CPDFUnknownAnnotation`, `CPDFUnknownWidget`), and the `modifyDate` property on annotations and form widgets.
10. Added native document and reader enhancements, including `CPDFDocument.saveCopy`, `CPDFDocument.getPageCoordinateSpace`, `CPDFReaderWidget.onError`, and optional `updateAnnotation(contentsOnly: true)`, `updateWidget(valueOnly: true)`, and `getWidgets(strict: true)` modes.
11. Raised the minimum supported versions to Flutter 3.24.0 and Dart 3.4.0, and added `flutter_web_plugins` and `web: ^1.0.0` dependencies.
12. Migrated iOS native SDK integration to Swift Package Manager (SwiftPM) and removed CocoaPods support.

### Issues Addressed

1. Fixed timezone conversion inaccuracies when parsing annotation and reply dates on Android.
2. Fixed an issue on Android where an outline entry with an invalid target page could overwrite its original action.
3. Fixed an issue on iOS where supplying an owner password for an encrypted PDF with an empty user password did not verify editing permissions.
4. Fixed an issue on iOS where updating certain form field values did not synchronize the document modification state (`hasChange`).
5. Fixed an issue on iOS where the FreeText annotation font color key was inconsistent with the Dart layer.
6. Fixed potential channel identifier collisions when creating standalone document instances in rapid succession, as well as state desynchronization during concurrent document reopen, compression, or PDF standard conversion operations.
7. Removed Flutter 3.27-only `Color` API usage to ensure compilation compatibility with Flutter 3.24 and later.
8. Fixed a potential crash on Android when document image type detection and page rendering execute concurrently.
9. Fixed an issue on Android where the text searcher could continue accessing invalid text data after a page text object was closed or reloaded.
10. Fixed a potential infinite recursion crash on Android when reading PDF outlines containing circular references.
11. Fixed a crash on Android when signature verification reports contained Chinese signature field names.
12. Fixed image export failures, undo failures after text replacement, and several memory leaks during content editing on iOS.
13. Fixed issues on iOS with reading options and determining the selected index in combo box and list box form fields.
14. Fixed lost transparency in image watermarks and dark edges in semi-transparent document background images on iOS.
15. Fixed an issue on iOS where saving reported success without permission to change security settings, as well as potential crashes in some certificate operations and UI hangs during timestamp requests.

### Upgrade Notes (from 3.2.1)

1. **Minimum SDK requirements raised:** Dart SDK `>=3.4.0 <4.0.0` and Flutter `>=3.24.0` (previously Dart `>=3.0.5` and Flutter `>=3.3.0`).
2. **iOS now requires Swift Package Manager (Breaking Change):** CocoaPods support (`compdfkit_flutter.podspec`) has been removed. Ensure SwiftPM is enabled in Flutter (enabled by default in Flutter 3.44+, or run `flutter config --enable-swift-package-manager` on Flutter 3.24–3.43). Existing projects upgrading from 3.2.x must remove any manual `pod 'ComPDFKit'` and `pod 'ComPDFKit_Tools'` entries from `ios/Podfile` to avoid duplicate-link (`Multiple commands produce`) build errors.
3. **New Web plugin dependencies:** Added `flutter_web_plugins` and `web: ^1.0.0`. Projects with third-party packages pinned to `web: ^0.5.x` should upgrade those packages before upgrading.
4. **Exhaustive switch on `CPDFAnnotationType`:** Added `CPDFAnnotationType.polygon`; exhaustive `switch` statements without a default branch must handle the new enum value.
5. **Unrecognized annotation/widget fallback types:** `CPDFAnnotationRegistry.fromJson` and `CPDFWidgetRegistry.fromJson` now return `CPDFUnknownAnnotation` / `CPDFUnknownWidget` subclasses instead of base `CPDFAnnotation` / `CPDFWidget` for unrecognized types.

## 3.2.1

### New Features

1. Added support for ComPDF SDK for iOS V3.2.1.
2. Added support for ComPDF SDK for Android V3.2.1.
3. Raised the minimum supported iOS version to iOS 15.0.
4. Added the read-only `isRequired` property to `CPDFWidget` to indicate whether a form field is required. It defaults to `false` when the Required flag is absent.
5. Added configuration options to intercept default actions for Note and Link annotations while retaining support for the existing switches.

### Issues Addressed

1. Fixed an issue on Android where extracting selected text could return extra characters at the end.
2. Fixed an issue on Android where tapping a blank area in content editing mode could not create text or insert an image.
3. Improved Line annotation hit detection on Android to reduce accidental selection when tapping blank areas near a line.
4. Standardized the spacing between selection borders and the contents of selected annotations and form fields on Android.
5. Fixed an issue on iOS where annotations marked Hidden or NoView could still be drawn or selected by tapping.
6. Improved interactions with read-only and locked annotations on iOS. Notes with locked contents can still be opened for viewing, but their contents cannot be edited.
7. Improved the built-in iOS reader layout on foldable devices and in iPad Split View and windowed modes. The layout now adapts to the current window size and safe areas.
8. Fixed a potential crash when retrieving page text while the page was rendering on iOS.
9. Fixed potential crashes caused by threading issues in watermark, header and footer, and document background operations on iOS.
10. Fixed unexpected jumps on Android when scrolling, dragging objects, or using the page slider.

## 3.2.0
1. Added support for ComPDFKit PDF SDK for iOS V3.2.0.
2. Added support for ComPDFKit PDF SDK for Android V3.2.0.
3. Added APIs for reading, setting, updating, and clearing headers and footers.
4. Added Bates numbering APIs for reading, setting, updating, and clearing document numbering.
5. Added APIs for reading, setting, updating, and clearing document backgrounds.
6. Added PDF standard detection and conversion APIs for PDF/A, PDF/X, PDF/E, PDF/UA, and PDF/VT, with conversion targets depending on platform support.
7. Added document compression APIs with image compression settings, progress callbacks, cancellation, and saving as a copy, plus font subsetting on Android.
8. Added PKCS#12 certificate management APIs for generating certificates, validating passwords, reading certificate information, and adding trusted certificates.
9. Added digital signature APIs for listing signatures, reading signature and certificate information, verifying signatures, and signing signature fields with a certificate to create a signed copy.
10. Added signature field signing status and digital signature permission information, along with signature appearance configuration.
11. Added RFC 3161 signature timestamp support and document-level APIs for checking long-term validation (LTV) readiness, adding validation evidence, and applying long-term archival (LTA) timestamps.
12. Added annotation and form creation settings to control continuous creation and automatic selection of newly created objects.
13. Added redaction annotation APIs for creating, reading, updating, and deleting redaction annotations, with support for permanently removing content in the covered areas.
14. Added and improved examples for headers and footers, Bates numbering, document backgrounds, PDF standard conversion, document compression, certificate management, digital signatures, and redaction annotations.
15. Improved text editing on Android to preserve text box dimensions when changing the font size.
16. Fixed an issue where opening PDF files within the app sandbox on iOS copied them to another directory, preserving the original file paths so subsequent saves and edits apply to the original files.
17. Fixed incorrect search highlight positions after switching documents on Android.
18. Fixed an issue where creating an empty FreeText annotation marked the document as modified on Android.
19. Fixed issues where annotations could disappear or undo/redo could stop working after deleting annotations or replies, or changing annotation order on Android.
20. Fixed incorrect paste type detection after copying images in content editing mode on Android.
21. Fixed incorrect appearances of underline and strikeout annotations on rotated pages on Android.
22. Fixed Arabic text rendering issues in content editing and FreeText annotations on Android.
23. Fixed an issue where replacing all matching text in content editing mode did not complete in a single operation on Android.
24. Fixed a potential crash when undoing content edits on Android.
25. Improved lifecycle management of document background objects on Android for better stability.
26. Fixed an issue where the Android platform failed to initialize offline licenses from XML files through `ComPDFKit.initWithPath`.

## 3.0.2
1. Added support for ComPDF PDF SDK for iOS V3.0.2.
2. Added support for ComPDF PDF SDK for Android V3.0.2.
3. Updated PDFium third-party dependencies and fixed known security vulnerabilities.
4. Fixed an issue where the rectangle bounds for text search during content editing were incorrect.


## 3.0.1
1. Added support for ComPDF PDF SDK for iOS V3.0.1.
2. Added support for ComPDF PDF SDK for Android V3.0.1.
3. Fixed an issue where text selection and highlight regions were calculated with incorrect heights and extended beyond the top of the text on some rotated pages with hidden OCR text layers.
4. Improved text selection calculations for rotated pages and scanned OCR documents, resulting in more accurate text selection, selection handle dragging, and Markup annotation placement.
5. Fixed an issue where `CPDFBackground#getOpacity()` returned an incorrect value for valid background objects on Android.
6. Fixed an issue on iOS where tapping the page to enter full-screen mode immediately exited full-screen mode.

## 3.0.0
1. Added support for ComPDF PDF SDK for iOS V3.0.0.
2. Added support for ComPDF PDF SDK for Android V3.0.0.
3. Added APIs for deleting, editing, and updating watermarks.
4. Added Android accessibility support for TalkBack and hardware keyboard navigation, configurable through `CPDFReaderViewConfig.accessibilityConfig`.
5. Raised the minimum Android version to Android 6.0 (API 23).
6. Added Japanese language support.
7. Added hybrid Undo/Redo history support for Ink annotations, allowing strokes and document annotation operations to be undone and redone in their actual operation order.
8. Added mutually exclusive selection support for RadioButton form fields within the same group on Android.
9. Added multithreaded PDF page rendering support on Android.
10. Added `pageSameWidth` preview mode and maximum zoom scale configuration for PDFView on iOS.
11. Fixed the UI layering of drag controls while zooming in content editing and annotation modes on iOS.
12. Improved text selection and page scrolling interactions on iOS.
13. Improved inconsistent appearance stream (AP) rendering for text annotations on iOS.
14. Fixed incorrect watermark rotation angles and watermark property updates not taking effect after repeated changes on iOS.
15. Fixed an issue that prevented opening web links on certain iOS versions.
16. Fixed page same-width display not taking effect in landscape continuous reading mode on Android.
17. Improved current page number callback behavior in Android two-page reading mode.
18. Improved Android reader gesture recognition to prevent swiping from unintentionally triggering page turns when pages are zoomed in.
19. Fixed incorrect page position and sizing when switching fullscreen mode on Android.
20. Fixed text and Markup selections being removed while scrolling or double-tap zooming on Android.

## 2.6.9
1. Added support for ComPDFKit PDF SDK for iOS V2.6.9.
2. Added support for ComPDFKit PDF SDK for Android V2.6.9.
3. Added `CPDFDocument.createDocument()` to create a new PDF document without opening an existing file or using `CPDFReaderWidget`.
4. Added a document API example for creating a PDF, inserting pages, adding annotations and form widgets, saving, and opening the generated file.
5. Added APIs for managing annotation replies and review states.
6. Added page text extraction APIs and image extraction APIs.
7. Added a PDF page thumbnail ImageProvider, thumbnail widget, cache options, and related examples.
8. Added an example for previewing thumbnails from multiple PDF documents.
9. Added a page copy API.
10. Added support for filling signature form fields with image signatures.
11. Added support for intercepting form widget click actions.
12. Added support for intercepting Note annotation creation and editing dialogs.
13. Added `mainToolbarTitleVisible` configuration to show or hide the main toolbar mode-switch title.
14. Added a callback event for discarded Pencil drawings on iOS.
15. Improved Android document APIs to support operations on documents created without a reader view.
16. Improved Android annotation click behavior configuration and annotation property panel interaction.
17. Improved Android external storage adaptation in ComPDFKit_Tools, including public directory saving and storage permission handling.
18. Fixed an Android crash when adding annotations or form widgets to a document created without `CPDFReaderWidget`.
19. Fixed several Android reader layout and fullscreen page-position issues.
20. Fixed several Android annotation, form, watermark, toolbar icon, file export, media scan, opacity, signature image, and font loading stability issues.
21. Fixed an issue on iOS where the bottom toolbar state could be incorrect after search ends.
22. Fixed Android form dialogs appearing after programmatic annotation or widget additions.

## 2.6.8
1. Added support for ComPDFKit PDF SDK for iOS V2.6.8.
2. Added support for ComPDFKit PDF SDK for Android V2.6.8.
3. Added a callback event for Pencil drawing completion on iOS.
4. Optimized the scrollbar layout logic. In horizontal scrolling mode, the scrollbar will now be displayed at the bottom.
5. Optimized the progress synchronization of the side slider on Android to ensure it follows the page progress in real time.
6. Optimized the selection state detection logic for image annotations on Android.
7. Reverted the related changes for exception handling during native library loading on Android.
8. Fixed an issue where HTML rich text content in text fields was displayed incorrectly on Android.
9. Fixed a potential crash issue when switching content editing modes on Android.
10. Fixed an issue on Android where image annotations could not be added via the camera on some devices in the Tools module.
11. Fixed an issue where highlighted areas of text search results were inaccurate in some documents on Android.
12. Fixed an issue on iOS where the watermark and security share system dialog would immediately close after being opened.
13. Fixed an issue on iOS where the system drawing panel was not closed in time when switching between `ink` and `pencil` using `controller.setAnnotationMode()`.
14. Fixed an issue on iOS where the back and settings buttons in the search toolbar were not displayed after setting `mainToolbarVisible=false`.

## 2.6.6+1
1. updated the Android ComPDFKit PDF SDK to V2.6.6.

## 2.6.6
1. Added the features support for ComPDFKit PDF SDK for iOS V2.6.6.
2. Added the features support for ComPDFKit PDF SDK for Android V2.6.6.
3. Added the reader controller API to open the document information view.
4. Added event callbacks for closing annotation, form, and content editing property panels.
5. Added event callback for the search back button click.
6. Removed the default storage permission request logic when opening CPDFReaderWidget on Android.
7. Fixed a crash when clicking the rotate icon on a stamp annotation on Android.
8. Fixed an issue on iOS where setting the default border width for content editing had no effect.
9. Fixed an issue on iOS where the top toolbar was displayed after clicking Share in the snapshot feature.


## 2.6.5
1. Added the features support for ComPDFKit PDF SDK for iOS V2.6.5.
2. Added the features support for ComPDFKit PDF SDK for Android V2.6.5.
3. Added annotation appearance rendering API
4. Added support for multiple image annotation creation methods
5. Optimized preloading in iOS non-continuous page mode to reduce blank time during page transitions
6. Updated the More menu UI on iOS
7. Adapted to minimum device requirements for newer Xcode versions on iOS
8. Optimized Android online license verification for improved concurrency safety and stability
9. Improved touch handling logic in Android editing mode to reduce crash risks
10. Fixed a potential crash in CPDFPageView on Android caused by invalid page state during touch events
11. Fixed an issue on Android where images might not be visible when dragged on rotated pages
12. Fixed an issue on Android where editing text could cause incorrect text layering
13. Fixed an issue on iOS where page position could be lost after device rotation
14. Fixed abnormal zoom rendering in iOS non-continuous mode
15. Fixed an issue where COPY menu content appeared empty on iOS


## 2.6.4
1. Optimize URI navigation logic to support custom schemes
2. Fixed an issue on iOS where controller.addEventListener(CPDFEvent.editorSelectionDeselected, (event) {}) was not working properly.

## 2.6.2
1. Added feature support for ComPDFKit PDF SDK for iOS V2.6.2.
2. Added feature support for ComPDFKit PDF SDK for Android V2.6.2.
3. Added support for customizing click actions for note and hyperlink annotations.
4. Fixed an issue on Android where `CPDFPageView.onDetachedFromWindow()` could cause crashes and ANR under specific scenarios.
5. Optimized Android obfuscation configuration by enabling ProGuard optimization options to improve build stability and code security.

## 2.6.1+1
1. Fixed the `selectItemAtIndex` parsing error in `CPDFComboBoxWidget`.
2. Fixed the `renderPage()` method error on the iOS platform.

## 2.6.1
1. Fixed a crash issue when editing text in some document contents.

## 2.6.0
1. Added the features support for ComPDFKit PDF SDK for iOS V2.6.0.
2. Added the features support for ComPDFKit PDF SDK for Android V2.6.0.
3. Added a dynamic font loading API.
4. Added double-tap zoom support for pages.
5. Added APIs for outlines and bookmarks.
6. Added APIs for creating annotations and forms.
7. Added APIs for creating text and images in content editing mode.
8. Added APIs for modifying annotation and form properties.
9. Added callbacks for annotation, form, and content editing selection and creation.
10. Added support for custom top toolbar menus.
11. Added support for custom context menus.
12. Added support for creating custom content for signature and stamp annotations.
13. Added APIs to retrieve document information and permission details.
14. Added an API to retrieve available font lists.
15. Added support for customizing selected annotation and form borders and selected text styles.
16. Added APIs for inserting, deleting, and moving pages.
17. Added support for opening documents at a specified initial page.
18. Fixed an input abnormality issue on Android when using certain input methods in content editing mode.
19. Fixed a zoom jitter issue on Android in documents with a large number of pages.

## 2.5.3
1. Added the features support for ComPDFKit PDF SDK for iOS V2.5.3.
2. Added the features support for ComPDFKit PDF SDK for Android V2.5.3.
3. Added support for displaying 3D annotations.
4. Fixed a null pointer exception when calling CPDFPage.getEditPage() on Android.
5. bFixed inconsistent color retrieval between FreeText annotations and content editing text on Android.
6. Fixed a memory leak issue in CPDFPageView on Android.
7. Fixed an italic text display issue in content editing mode on Android.
8. Fixed an issue where the font size became smaller after changing the text color in content editing mode on Android.
9. Fixed an appearance refresh issue when initializing Push Button widgets on iOS.
10. Fixed an issue where ink annotations were not saved when exiting directly on iOS.
11. Fixed an issue where cross-page search highlights were not displayed on iOS.
12. Fixed an issue where setting the mainToolbarVisible property caused the bottom toolbar to be hidden on iOS.


## 2.5.1+1
1. Fixed the issue where adding a signature could not be saved.

## 2.5.1
1. Added the features support for ComPDFKit PDF SDK for iOS V2.5.1.
2. Added the features support for ComPDFKit PDF SDK for Android V2.5.1.
3. Adapted to Androidx Material version 1.13.0.
4. Android: Fixed crash issue when searching text containing special characters.


## 2.5.0
1. Upgraded iOS ComPDFKit PDF SDK to 2.5.0-snapshot.
2. Upgraded Android ComPDFKit PDF SDK to 2.5.0.
3. Modify the SDK initialization interface to return the initialization result.
4. Added Spanish language support.
5. Added API to render PDF pages as images.
6. Added API for creating forms.
7. Added watermark configuration options.
8. Added configurable border color for search results.
9. Added configurable highlight color for search results.
10. Added rectangle drawing when jumping to a page.
11. Added API to set content editing types.
12. Added configuration for page editing menu options.
13. Added UI mode configuration.
14. Added bottom toolbar UI configuration.
15. Added BOTA interface configuration.
16. Added control for showing and hiding the search view.
17. Added API to save ongoing Ink annotations.
18. Added API to hide the context menu.
19. Added theme mode configuration on iOS.
20. Added signature method configuration on iOS.
21. Added Pencil annotation toolbar configuration on iOS Issues Addressed.
22. Fixed crash on Android caused by empty arrays in shape annotation properties.
23. Fixed issue where FreeText input was not properly centered on Android.
24. Fixed inconsistency between FreeText font size and the configured value on Android.
25. Fixed issue where imported FreeText annotations might not display on iOS.
26. Fixed issue where the watermark toolbar would not appear when the top toolbar was hidden on iOS.


## 2.5.0-dev.1
1. Upgraded iOS ComPDFKit PDF SDK to 2.5.0-snapshot.
2. Upgraded Android ComPDFKit PDF SDK to 2.5.0.
3. Modify the SDK initialization interface to return the initialization result.
4. Added API to render PDF pages as images.
5. Added API for creating forms.
6. Added watermark configuration options.
7. Added configurable border color for search results.
8. Added configurable highlight color for search results.
9. Added rectangle drawing when jumping to a page.
10. Added API to set content editing types.
11. Added configuration for page editing menu options.
12. Added UI mode configuration.
13. Added bottom toolbar UI configuration.
14. Added BOTA interface configuration.
15. Added control for showing and hiding the search view.
16. Added API to save ongoing Ink annotations.
17. Added API to hide the context menu.
18. Added theme mode configuration on iOS.
19. Added signature method configuration on iOS.
20. Added Pencil annotation toolbar configuration on iOS Issues Addressed.
21. Fixed crash on Android caused by empty arrays in shape annotation properties.
22. Fixed issue where FreeText input was not properly centered on Android.
23. Fixed inconsistency between FreeText font size and the configured value on Android.
24. Fixed issue where imported FreeText annotations might not display on iOS.
25. Fixed issue where the watermark toolbar would not appear when the top toolbar was hidden on iOS.


## 2.4.7
1. Added the features support for ComPDFKit PDF SDK for iOS V2.4.7.
2. Added the features support for ComPDFKit PDF SDK for Android V2.4.7.
3. Automatically hide the quick scroll bar when the document contains only one page
4. Fixed an OOM crash issue caused by importing fonts on the Android platform
5. Fixed a display issue with circle annotations when opacity was set to 0 on the Android platform
6. Fixed a potential crash when modifying properties of circle and line annotations on the Android platform
7. Fixed an issue where some documents failed to correctly trigger callbacks for the first or last page


## 2.4.6
1. Added the features support for ComPDFKit PDF SDK for iOS V2.4.6.
2. Added the features support for ComPDFKit PDF SDK for Android V2.4.6.
3. Added compatibility for Android 15 and Android 16.
4. Optimized page layout and zoom logic for an improved reading experience.
5. Added pinch-to-zoom and page dragging while drawing annotations.
6. Added support for filling out forms in annotation mode on Android.
7. Introduced a new API for text search.
8. Optimized the bottom toolbar UI in signature mode on iOS.
9. Added JSON configuration to enable/disable error prompts and adjusted the display logic for scan document prompts on iOS.
10. Added JSON configuration to enable/disable Ink drawing drag and mode-switch buttons.
11. Fixed a crash caused by entering Emoji characters on Android.
12. Resolved crashes when verifying digital signatures in certain documents on Android.
13. Fixed an issue where adding digital signatures failed in some documents on Android.
14. Fixed an issue where pages always aligned to the left after setting horizontal margins on Android.
15. Fixed page jumping issues in vertical scrolling mode when horizontal margins were set on Android.
16. Fixed an issue where FreeText annotations did not fully display after being saved on Android.
17. Resolved a crash caused by `InitOutFont` during SDK initialization on Android.
18. Fixed an issue where `save()` did not save ongoing Ink and Pencil annotations on iOS.
19. Fixed an issue where the top text was not vertically centered on iOS.
20. Fixed flickering when opening a document multiple times on iOS.
21. Fixed lagging when scrolling in content editing mode on iOS.

## 2.4.5+2
1. Added support for filling out forms in annotation mode on Android.
2. Fixed an issue where the toolbar would reappear after setting mainToolbarVisible=false on Android.
3. Fixed an issue where FreeText annotations were not fully displayed after text input was completed.


## 2.4.5+1
1. Fixed the issue that calling the save() function did not save the text field form being edited.

## 2.4.5
1. Added the features support for ComPDFKit PDF SDK for iOS V2.4.5.
2. Added the features support for ComPDFKit PDF SDK for Android V2.4.5.
3. Fixed the issue where the PDF page was not rendered in some scenarios after calling the save() method.
4. Unified setting of background color of blank area in theme.
5. Added API for setting component background color.

## 2.4.4
1. Added the features support for ComPDFKit PDF SDK for iOS V2.4.4.
2. Added the features support for ComPDFKit PDF SDK for Android V2.4.4.
3. Added configuration option to disable page editing in the thumbnail list.
4. Added support for customizing the background color of the thumbnail list.
5. Added iOS configuration to disable the save prompt on exit.
6. Fixed incorrect default color value for global annotation properties.


## 2.4.3
1. Added the features support for ComPDFKit PDF SDK for iOS V2.4.3.
2. Added the features support for ComPDFKit PDF SDK for Android V2.4.3.
3. Fixed a crash issue when exporting annotation files in certain documents
4. Fixed an issue where selecting an annotation would unexpectedly switch the current drawing annotation type
5. Fixed an issue where deleted text content in some documents was not saved properly
6. Optimized the flickering issue when jumping to a specific page
7. Improved the page navigation logic during annotation undo and redo operations


## 2.4.1

1. Added the features support for ComPDFKit PDF SDK for iOS V2.4.1.  
2. Added the features support for ComPDFKit PDF SDK for Android V2.4.1.
3. Added API to switch between different annotation types in annotation mode.
4. Added Undo and Redo APIs for annotation actions.
5. Added configuration option to hide the bottom annotation toolbar in annotation mode.
6. Added support for context menu configuration.
7. Introduced `CPDFReaderSliderBar`, a sidebar component for fast scrolling.
8. Added callback for tapping on the PDF page area.
9. Adapted Android platform to support 16KB page sizes.
10. Optimized document saving logic on iOS.
11. Fixed an issue where some APIs became unresponsive, causing blocking behavior.
12. Fixed a bug where `CPDFDocument` was not immediately available after creating `CPDFReaderWidgetController`.
13. Fixed an issue where the read-only (`readOnly`) setting had no effect on Android.
14. Fixed a bug where the `page.removeAnnotation()` API could not delete annotations on Android.
15. Fixed an issue where `getReadBackgroundColor()` returned the wrong color on iOS.



## 2.4.0+1
1. Fixed the issue of `flattenAllPages()` not working.
## 2.4.0

1. Added the features support for ComPDFKit PDF SDK for iOS V2.4.0.  
2. Added the features support for ComPDFKit PDF SDK for Android V2.4.0.
3. Added configuration options for signature methods in signature form fields on Android.
4. Added a document save reminder when exiting the interface on Android.  
5. Added functionality to erase existing Ink annotations on Android.  
6. Added APIs to retrieve annotation and form field data.  
7. Added APIs to delete annotations and form fields.  
8. Added an API to insert blank pages.  
9. Added an API to split documents.  
10. Added APIs to import and export XFDF form files.  
11. Added an API to insert PDF documents.  
12. Added an API to flatten documents.  
13. Added configuration option for watermark dialog background color.  
14. Added callback notification when exiting the page editing dialog.  
15. Added callback notification when entering full-screen mode by tapping a page.  
16. Added callback notification for tapping the 'back' button on the toolbar on iOS.
17. Fixed OOM crash issues on some devices during SDK initialization.
18. Fixed an issue where signature appearance was not correctly displayed after digital signing.
19. Fixed an issue where images failed to display after adding a watermark to certain documents.
20. Fixed an issue that prevented inserting PNG images when inserting pages.
21. Fixed incorrect handling of `ActionType_GoToR` and `ActionType_Launch` in hyperlink annotations.
22. Fixed an issue where long input in electronic signatures within `ComPDFKit_Tools` caused incomplete display after saving.
23. Fixed blurry display issue after zooming in on text annotations.
24. Fixed jump behavior of `CPDFReaderView.setScale() `scaling method.
25. Fixed a font inconsistency issue during content editing when adding text to already selected text with an existing device font.



## 2.3.0

* Added the features support for ComPDFKit PDF SDK for iOS iOS V2.3.0.
* Added the features support for ComPDFKit PDF SDK for Android Android V2.3.0.
* Added the ability to create text input fields and insert images by clicking on a page area in content editing mode. 
* Fixed a crash issue when editing or deleting text in certain documents. 
* Fixed the border display issue after completing a free text annotation. 
* Fixed an issue where the LaBan Key input method could not delete the last character while editing text. 
* Fixed text garbling issues in content editing mode. 
* Fixed an issue where form field content was not displayed in some documents. 
* Fixed the issue that the zoomed-in page area did not follow the zooming when jumping to draw a rectangular area. 
* Fixed the issue of Chinese garbled characters in the form name.
* Fixed the issue where the prompt did not appear for scanned PDF documents on iOS.

## 2.2.3
* Fixed the issue where `R.color.tools_pdf_view_ctrl_background_color` resource could not be found during Android build.

## 2.2.2
* Added the features support for ComPDFKit PDF SDK for iOS iOS V2.2.2.
* Added the features support for ComPDFKit PDF SDK for Android Android V2.2.2.
* `CPDFDocument()` can now be used independently, without relying on `CPDFReaderWidget`, enhancing flexibility and ease of use.
* Added the ability to save a watermark to the current PDF when adding it.
* Fixed the inaccurate judgment issue in the `hasChange()` method.
* Fixed an issue where some document text fields in forms were not displaying content.
* Fixed an issue on the Android platform where Ink annotations became smaller after drawing.
* Fixed an issue on the Android platform where the pen size shrank when drawing Ink annotations after zooming in on a page.
* Fixed an input issue with the **LaBan Key** input method on the Android platform.
* Fixed a potential crash issue on the Android platform when enabling the rotate function. 
* Fixed a crash issue on the Android platform when importing XFDF annotations. 
* Fixed an issue on the Android platform where annotations did not appear when printing with `document.printDocument()`. 
* Fixed an issue on Android where the `saveAs()` method resulted in a “document cannot be edited” prompt after saving.


## 2.2.1
* Added the features support for ComPDFKit PDF SDK for iOS [iOS V2.2.1](https://www.compdf.com/pdf-sdk/changelog-ios#v2-2-1).
* Added the features support for ComPDFKit PDF SDK for Android [Android V2.2.1](https://www.compdf.com/pdf-sdk/changelog-android#v2-2-1).
* Added API for importing fonts.
* Added API for adding watermarks.
* Added API for security settings.
* Added view-related APIs, including opening thumbnail lists, preview settings, watermark editing, and security settings.
* Fixed an issue where certain documents could crash when importing XFDF annotations.
* Fixed an issue on iOS where the author information for Ink annotations was not displayed.
* Fixed a crash in iOS 18 when editing content in the context menu.
* Fixed a crash on certain Android devices when initializing the SDK.
* Fixed a crash on Android related to screenshot functionality.
* Optimize the screenshot function of the Android platform to improve the quality of image capture
* Fixed an issue on Android with the LaBan Key input method.
* Fixed an issue on Android where the modified date was not updated when saving a modified document.
* Fixed a crash on Android related to the undo operation in content editing.
* Fixed an issue on Android where form background color was transparent when highlighting forms was not enabled.
* Fixed an issue on Android where annotation text would display incorrectly when editing text in highlighted comment areas.
* Fixed an issue on Android where cloud comment borders were displayed incorrectly in graphic annotations. 
For detailed information about the new interfaces, please refer to `cpdf_reader_widget_controller.dart` and `cpdf_document.dart`.


## 2.2.0
* Added the features support for ComPDFKit PDF SDK for iOS [iOS V2.2.0](https://www.compdf.com/pdf-sdk/changelog-ios#v2-2-0).
* Added the features support for ComPDFKit PDF SDK for Android  [Android V2.2.0](https://www.compdf.com/pdf-sdk/changelog-android#v2-2-0).
* Added import and export annotation interfaces.
* Added delete all annotations interface.
* Added get page number interface and page number listener callback.
* Added save document callback.
* For more details on the newly added APIs, please refer to `cpdf_reader_widget_controller.dart` and `cpdf_document.dart`.

## 2.1.3
* Added the features support for ComPDFKit PDF SDK for iOS V2.1.3.
* Added the features support for ComPDFKit PDF SDK for Android V2.1.3.
* Android:
  * Fixed crash issue when opening certain documents.
  * Fixed crash issue when adding mark annotations to some documents.
  * Fixed potential crash during SDK initialization.
  * Fixed incomplete display of underline annotations.
  * Fixed abnormal annotation display after rotating the page.
  * Fixed crash when releasing watermarks.
  * Fixed memory leak in the property window of the ComPDFKit_Tools module.
* iOS:
  * iOS annotation toolbar image button adaptation for iPad.
  * RN iOS sandbox structure modification.

## 2.1.2

* Added the features support for ComPDFKit PDF SDK for iOS V2.1.2.
* Added the features support for ComPDFKit PDF SDK for Android V2.1.2.
* Optimize document opening speed.

## 2.1.1

* Added the features support for ComPDFKit PDF SDK for iOS V2.1.1.
* Added the features support for ComPDFKit PDF SDK for Android V2.1.1.
* Optimized the logic for selecting text by long press.
* Fixed low text contrast issue in dark mode for some documents.
* Fixed crash issues with some documents.

## 2.1.0

* Added the features support for ComPDFKit PDF SDK for iOS V2.1.0.
* Added the features support for ComPDFKit PDF SDK for Android V2.1.0.
* Added annotation reply functionality.
* Optimized text aggregation logic for content editing.
* Added font subsetting.
* Added screenshot feature.
* Android platform adaptation for **Laban Key Keyboard**.
* Fixed an issue with the Ink annotation color display on Android.
* `CPDFReaderWidgetController.dart` adds widget control methods.


## 2.0.2
* Added `CPDFReaderWidget` widget.
```dart
Scaffold(
  resizeToAvoidBottomInset: false,
  appBar: AppBar(),
  body: CPDFReaderWidget(
    document: documentPath,
    configuration: CPDFConfiguration(),
    onCreated: (controller) {},
  ));
```

## 2.0.1

* Added the features support for ComPDFKit PDF SDK for iOS V2.0.1.
* Added the features support for ComPDFKit PDF SDK for Android V2.0.1.
* Fix the issue of continuous memory growth.


## 2.0.0
* Added the features support for ComPDFKit PDF SDK for iOS V2.0.0.
* Added the features support for ComPDFKit PDF SDK for Android V2.0.0.

## 1.13.0

* Added the features support for ComPDFKit PDF SDK for iOS V1.13.0.
* Added the features support for ComPDFKit PDF SDK for Android V1.13.0.
* Added support for online license verification function.
* Added `ComPDFKit.initialize(androidOnlineLicense : String, iosOnlineLicense : String)` method.
* Added Android platform support for back button configuration in the configuration function
```dart
var configuration = CPDFConfiguration(
        toolbarConfig: const ToolbarConfig(androidAvailableActions: [
          ToolbarAction.back
        ]),);
```

* Added setting page equal width configuration in the configuration function
```dart
var configuration = CPDFConfiguration(
        readerViewConfig: const ReaderViewConfig(pageSameWidth: true));
```


## 1.13.0-dev.2

* Added Android platform support for back button configuration in the configuration function

```dart
var configuration = CPDFConfiguration(
        toolbarConfig: const ToolbarConfig(androidAvailableActions: [
          ToolbarAction.back
        ]),);
```

* Added setting page equal width configuration in the configuration function

```dart
var configuration = CPDFConfiguration(
        readerViewConfig: const ReaderViewConfig(pageSameWidth: true));
```

## 1.13.0-dev.1

* Added the features support for ComPDFKit PDF SDK for iOS V1.13.0-beta.
* Added the features support for ComPDFKit PDF SDK for Android V1.13.0-SNAPSHOT.
* Deprecated ~~`ComPDFKit.init`~~ method, please use `ComPDFKit.initialize(String key, {bool offline})` method.

## 1.12.0

* Added the features support for ComPDFKit PDF SDK for iOS V1.12.0.
* Added the features support for ComPDFKit PDF SDK for Android V1.12.0.
* Added support for finding and replacing text in content editor mode, allowing to set ignore case, whole words only, and replace all.
* Added UI configuration functionality.
* Added support for setting text properties when adding text in content editor mode.
* Added Flatten functionality.

## 1.11.1-dev.1

* Added mode list configuration options.
* Added `CPreviewMode.viewer` mode to view note annotation content

## 1.11.0

* Added the features support for ComPDFKit PDF SDK for Android V1.11.0.
* Added the features support for ComPDFKit PDF SDK for iOS V1.11.0.
* Added the features of adding and deleting watermarks from one or a batch of PDF files.
* Added support for encryption, decryption, and permission settings.
* Added support for digital signatures: Create, sign with, and verify digital certificates and digital signatures.
* Added the feature configuration options.

## 1.0.0

* Added `openDocument` method
* ComPDFKit SDK for Android V1.9.1
* ComPDFKit SDK for IOS V1.9.1
