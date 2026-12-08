// Copyright © 2014-2026 PDF Technologies, Inc. All Rights Reserved.
//
// THIS SOURCE CODE AND ANY ACCOMPANYING DOCUMENTATION ARE PROTECTED BY INTERNATIONAL COPYRIGHT LAW
// AND MAY NOT BE RESOLD OR REDISTRIBUTED. USAGE IS BOUND TO THE ComPDFKit LICENSE AGREEMENT.
// UNAUTHORIZED REPRODUCTION OR DISTRIBUTION IS SUBJECT TO CIVIL AND CRIMINAL PENALTIES.
// This notice may not be removed from this file.

import 'package:compdfkit_flutter/annotation/cpdf_annotation.dart';
import 'package:compdfkit_flutter/annotation/form/cpdf_widget.dart';
import 'package:compdfkit_flutter/configuration/cpdf_options.dart';
import 'package:compdfkit_flutter/edit/cpdf_edit_area.dart';
import 'package:compdfkit_flutter/widgets/cpdf_reader_widget_controller.dart';

export 'package:compdfkit_flutter/widgets/cpdf_reader_events.dart'
    show
        CPDFAnnotationActionEvent,
        CPDFWidgetActionEvent,
        CPDFOnTypedInterceptAnnotationActionCallback,
        CPDFOnTypedInterceptWidgetActionCallback,
        CPDFInterceptionPolicy,
        CPDFReaderInterceptEventDispatcher,
        CPDFReaderEventNames,
        CPDFReaderEventKeys;

/// {@category viewer-ui}
/// Called when the [CPDFReaderWidgetController] is ready.
typedef CPDFReaderWidgetCreatedCallback = void Function(
  CPDFReaderWidgetController controller,
);

/// Called when the current visible page changes.
typedef CPDFPageChangedCallback = void Function(int pageIndex);

/// Called when the document is saved.
typedef CPDFDocumentSaveCallback = void Function();

/// Called when user presses back in page edit dialog.
typedef CPDFPageEditDialogBackPressCallback = void Function();

/// Called when fill-screen mode changes.
typedef CPDFFillScreenChangedCallback = void Function(bool isFillScreen);

/// Called when the iOS back button is pressed.
typedef CPDFIOSClickBackPressedCallback = void Function();

/// Called when the native document is ready.
typedef CPDFDocumentIsReadyCallback = void Function();

/// Called when the main document area is tapped.
typedef CPDFOnTapMainDocAreaCallback = void Function();

/// Called when native side emits a custom event payload.
typedef CPDFOnEventsCallback = void Function(Object? data);

/// Called when a custom toolbar item is tapped.
typedef CPDFOnCustomToolbarItemTappedCallback = void Function(
  String identifier,
);

/// Called when the search view back button is tapped.
typedef CPDFOnSearchBackButtonTappedCallback = void Function();

/// Called when the add watermark dialog is dismissed.
typedef CPDFOnAddWatermarkDialogDismissedCallback = void Function();

/// Called when the annotation style dialog is dismissed.
typedef CPDFOnAnnotationStyleDialogDismissedCallback = void Function(
  CPDFAnnotationType type,
);

/// Called when the form style dialog is dismissed.
typedef CPDFOnFormStyleDialogDismissedCallback = void Function(
  CPDFFormType type,
);

/// Called when the content editor style dialog is dismissed.
typedef CPDFOnContentEditorStyleDialogDismissedCallback = void Function(
  CPDFEditAreaType type,
);

/// Called when annotation creation is prepared on the native side.
///
/// - [type]: The annotation type to be created.
/// - [annotation]: A pre-filled annotation payload, if available.
typedef CPDFOnAnnotationCreationPreparedCallback = void Function(
  CPDFAnnotationType type,
  CPDFAnnotation? annotation,
);

/// Callback triggered when a custom context menu item is tapped.
///
/// **Signature:**
/// `void Function(String identifier, dynamic event)`
///
/// - `identifier`: Unique identifier of the tapped custom menu item,
///   defined in `CPDFContextMenuItem`.
/// - `event`: Event payload containing detailed information related to
///   the tap action. The structure varies depending on the context menu type.
///
/// ---
///
/// **Example Usage:**
/// ```dart
/// onCustomContextMenuItemTappedCallback: (String identifier, dynamic event) {
///   debugPrint('Custom menu tapped: $identifier, event: $event');
/// }
/// ```
///
/// ---
///
/// # **Event Payload Structure**
///
/// ## **1. global**
///
/// ### screenshot
/// ```dart
/// event = {
///   "identifier": String,
///   "image": Uint8List,
/// };
/// ```
///
/// ---
///
/// ## **2. viewMode**
///
/// ### textSelect
/// ```dart
/// event = {
///   "identifier": String,
///   "text": String,
///   "rect": CPDFRectF,
///   "pageIndex": int,
/// };
/// ```
///
/// ---
///
/// ## **3. annotationMode**
///
/// ### textSelect
/// ```dart
/// event = {
///   "identifier": String,
///   "text": String,
///   "rect": CPDFRectF,
///   "pageIndex": int,
/// };
/// ```
///
/// ### longPressContent
/// ```dart
/// event = {
///   "identifier": String,
///   "point": CPDFPointF,
///   "pageIndex": int,
/// };
/// ```
///
/// ### markupContent / soundContent / inkContent
/// ### shapeContent / freeTextContent / signStampContent
/// ### stampContent / linkContent
/// ```dart
/// event = {
///   "annotation": CPDFAnnotation,
/// };
/// ```
///
/// ---
///
/// ## **4. contentEditorMode**
///
/// ### editTextAreaContent / editSelectTextContent
/// ```dart
/// event = {
///   "editArea": CPDFEditTextArea,
/// };
/// ```
///
/// ### imageAreaContent
/// ```dart
/// event = {
///   "imageArea": CPDFEditImageArea,
/// };
/// ```
///
/// ### editPathContent
/// ```dart
/// event = {
///   "editArea": CPDFEditPathArea,
/// };
/// ```
///
/// ### longPressWithEditTextMode / longPressWithEditImageMode / longPressWithAllMode
/// ```dart
/// event = {
///   "point": Offset,
///   "pageIndex": int,
/// };
/// ```
///
/// ---
///
/// ## **5. formMode**
///
/// ### textField / checkBox / radioButton
/// ### listBox / comboBox / signatureField / pushButton
/// ```dart
/// event = {
///   "widget": CPDFWidget,
/// };
/// ```
///
/// ---
///
typedef CPDFOnCustomContextMenuItemTappedCallback = void Function(
  String identifier,
  dynamic event,
);

/// Callback for intercepting default actions of note and hyperlink annotations.
///
/// Other annotation taps remain SDK selection or editing gestures. In viewer
/// mode, note annotations have no default edit action and are not intercepted.
/// Use [CPDFAnnotationsConfig.interceptAnnotationActions] or
/// [CPDFAnnotationsConfig.interceptAllAnnotationActions] to configure this
/// callback.
///
/// **Configuration Example:**
/// ```dart
/// CPDFConfiguration config = CPDFConfiguration(
///   annotationsConfig: CPDFAnnotationsConfig(
///     annotationAuthor: PreferencesService.documentAuthor,
///     interceptAnnotationActions: [
///       CPDFAnnotationType.note,
///       CPDFAnnotationType.link,
///     ]
///   ),
/// );
///
/// CPDFReaderWidget(
///   document: widget.documentPath,
///   configuration: config,
///   onInterceptAnnotationActionCallback: (CPDFAnnotation annotation) {
///     // Handle annotation tap event
///   }
/// );
/// ```
///
/// For a typed payload with page and UUID, use
/// [CPDFOnTypedInterceptAnnotationActionCallback] instead.
typedef CPDFOnInterceptAnnotationActionCallback = void Function(
    CPDFAnnotation annotation);

/// Callback for intercepting widget actions (text field, check box, list box, etc.).
/// Used to configure interception of form field widget actions in CPDFConfiguration, and dispatch the events to the Flutter side for handling.
///
/// **Configuration Example:**
/// ```dart
/// CPDFConfiguration config = CPDFConfiguration(
///         formsConfig: CPDFFormsConfig(
///          interceptFormWidgetActions: [
///            CPDFFormType.listBox,
///            CPDFFormType.comboBox,
///            CPDFFormType.signaturesFields,
///          ],
///       );
///
/// CPDFReaderWidget(
///   document: widget.documentPath,
///   configuration: config,
///   onInterceptWidgetActionCallback: (CPDFWidget widget) {
///     // Handle widget action event
///   }
/// );
typedef CPDFOnInterceptWidgetActionCallback = void Function(CPDFWidget widget);
