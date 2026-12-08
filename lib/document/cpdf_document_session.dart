// Copyright © 2014-2026 PDF Technologies, Inc. All Rights Reserved.
//
// THIS SOURCE CODE AND ANY ACCOMPANYING DOCUMENTATION ARE PROTECTED BY INTERNATIONAL COPYRIGHT LAW
// AND MAY NOT BE RESOLD OR REDISTRIBUTED. USAGE IS BOUND TO THE ComPDFKit LICENSE AGREEMENT.
// UNAUTHORIZED REPRODUCTION OR DISTRIBUTION IS SUBJECT TO CIVIL AND CRIMINAL PENALTIES.
// This notice may not be removed from this file.

import 'dart:async';
import 'dart:typed_data';
import 'dart:ui';

import '../annotation/cpdf_annotation.dart';
import '../annotation/cpdf_annotation_state.dart';
import '../annotation/cpdf_annotation_registry.dart';
import '../annotation/cpdf_circle_annotation.dart';
import '../annotation/cpdf_line_annotation.dart';
import '../annotation/cpdf_ink_annotation.dart';
import '../annotation/cpdf_polygon_annotation.dart';
import '../annotation/cpdf_link_annotation.dart';
import '../annotation/cpdf_markup_annotation.dart';
import 'action/cpdf_uri_action.dart';
import 'action/cpdf_goto_action.dart';
import '../annotation/cpdf_freetext_annotation.dart';
import '../annotation/cpdf_note_annotation.dart';
import '../annotation/cpdf_square_annotation.dart';
import '../annotation/form/cpdf_widget.dart';
import '../annotation/form/cpdf_checkbox_widget.dart';
import '../annotation/form/cpdf_radiobutton_widget.dart';
import '../annotation/form/cpdf_text_widget.dart';
import '../annotation/form/cpdf_combobox_widget.dart';
import '../annotation/form/cpdf_listbox_widget.dart';
import '../platform/cpdf_reader_platform.dart';
import '../util/extension/cpdf_color_extension.dart';
import 'cpdf_outline.dart';

/// Individually queryable document operations introduced in 3.2.1.
/// **Since:** 3.3.0
enum CPDFDocumentOperation {
  /// Reads whether the current document has unsaved modifications.
  hasChanges,

  /// Exports the current PDF, including supported pending edits, as bytes.
  exportPdf,

  /// Saves the native source file; unavailable on Browser Web.
  save,

  /// Writes a native filesystem destination; unavailable on Browser Web.
  saveAs,

  /// Queries detached annotation snapshots on a zero-based page.
  readAnnotations,

  /// Creates a sticky note with an SDK-assigned identity.
  createNote,

  /// Creates a plain free-text annotation using validated font attributes.
  createFreeText,

  /// Creates a solid rectangle annotation.
  createSquare,

  /// Creates a solid ellipse annotation.
  createCircle,

  /// Creates a solid line without arrowheads or interior fill.
  createLine,

  /// Creates a solid line with supported unfilled endpoint decorations.
  createArrow,

  /// Creates an Ink annotation with ordered strokes.
  createInk,

  /// Creates a closed polygon with solid stroke and independent interior opacity.
  createPolygon,

  /// Creates an HTTP(S) URI link annotation.
  createUriLink,

  /// Creates a link to a zero-based page in the same document.
  createPageLink,

  /// Creates a highlight over rectangular regions.
  createHighlight,

  /// Creates an underline over rectangular regions.
  createUnderline,

  /// Creates a strikeout over rectangular regions.
  createStrikeout,

  /// Creates a squiggly annotation over rectangular regions.
  createSquiggly,

  /// Updates annotation contents while retaining identity.
  updateAnnotationContent,

  /// Updates supported solid rectangle/ellipse styles.
  updateShapeStyle,

  /// Updates solid line/arrow stroke without changing its endpoints.
  updateLineStyle,

  /// Updates Ink stroke RGB, width and opacity.
  updateInkStyle,

  /// Updates solid polygon stroke and interior without changing vertices.
  updatePolygonStyle,

  /// Updates text-markup RGB color and opacity.
  updateMarkupStyle,

  /// Deletes an annotation from the current document.
  deleteAnnotation,

  /// Exports annotation XFDF text.
  exportAnnotationXfdf,

  /// Imports annotation XFDF using the underlying SDK conflict rules.
  importAnnotationXfdf,

  /// Exports form XFDF text.
  exportFormXfdf,

  /// Imports form XFDF; runtime compatibility must be validated.
  importFormXfdf,

  /// Queries read-only outline trees and their destinations.
  readOutlines,

  /// Queries form fields and widgets on a zero-based page.
  readForms,

  /// Updates a supported field value and verifies it by querying again.
  updateFormValue,

  /// Queries direct plain comment replies.
  readReplies,

  /// Creates a plain comment attached to an annotation.
  createReply,

  /// Updates plain reply contents.
  updateReply,

  /// Deletes a plain reply while retaining its parent.
  deleteReply,

  /// Reads the current review state of an annotation.
  readAnnotationReviewState,

  /// Writes and verifies an annotation review state through a formal SDK API.
  updateAnnotationReviewState,

  /// Reads whether an annotation is marked in a review workflow.
  readAnnotationMarkState,

  /// Writes and verifies an annotation mark state through a formal SDK API.
  updateAnnotationMarkState,
}

/// Detached annotation data. [rawType] preserves unrecognized SDK types.
///
/// Use the returned object for updates/deletion within its original session.
/// IDs are not promised to survive export/reopen on every backend.
/// **Since:** 3.3.0
class CPDFDocumentAnnotation {
  /// Wraps detached data, its SDK subtype and optional verified state metadata.
  /// Omitted states remain unknown; legacy model defaults are not inferred.
  /// Constructing a wrapper does not issue a session handle; submit only objects
  /// returned by the current session when updating or deleting.
  CPDFDocumentAnnotation({
    required this.annotation,
    required this.rawType,
    this.markState,
    this.reviewState,
  });

  /// Detached SDK model; do not edit identity or page before submitting it.
  /// Web geometry is expressed in visible-page top-left coordinates. Bounds
  /// are SDK-serialized values, not a lossless representation of PDF `/Rect`.
  /// WebViewer 2.9.4 may round arrow bounds; polygon bounds can exclude the
  /// stroke expansion present in the exported PDF. Use ordered geometry points
  /// to reconstruct paths, and do not assume rect encloses every painted pixel.
  /// PDF export can recalculate bounds without moving those points.
  /// Web links expose URI or zero-based page-only GoTo actions when available.
  /// GoTo position, destination mode and zoom are unavailable; missing,
  /// conflicting or invalid targets retain the unknown annotation model.
  /// Native UUIDs are session-local handles, not persisted XFDF names. Web SDK
  /// names can repeat after import; use the queried wrapper as the handle,
  /// rather than reconstructing one from its UUID. Legacy state fields have
  /// non-null defaults; use [markState]/[reviewState] to distinguish unavailable
  /// shared snapshot metadata from an actual unmarked/none state.
  final CPDFAnnotation annotation;

  /// Mark state captured by a supported backend, or null when unavailable.
  /// Null must not be treated as [CPDFAnnotationMarkState.unmarked]. Native
  /// snapshots carry SDK values; Web 2.9.4 object getters omit imported states.
  /// This is detached data, not a live query.
  /// **Since:** 3.3.0
  final CPDFAnnotationMarkState? markState;

  /// Review state captured by a supported backend, or null when unavailable.
  /// Null must not be treated as [CPDFAnnotationReviewState.none]. Native
  /// snapshots carry SDK values; Web metadata remains unknown until a reliable
  /// snapshot contract is available. This does not enable state editing.
  /// **Since:** 3.3.0
  final CPDFAnnotationReviewState? reviewState;

  /// Original SDK subtype name, including unrecognized types.
  final String rawType;
}

/// Detached form Widget; unavailable permission flags remain null.
/// **Since:** 3.3.0
class CPDFDocumentForm {
  /// Wraps detached field data and optional SDK permission flags.
  /// Manual construction does not authorize writes; updateValue requires a
  /// field handle returned by the same current document session.
  CPDFDocumentForm(
      {required this.widget,
      required this.rawType,
      this.isRequired,
      this.isReadOnly});

  /// Detached field/widget data. Mutating it does not write to the PDF.
  final CPDFWidget widget;

  /// Original SDK subtype name, including unrecognized types.
  final String rawType;

  /// Whether the backend obtained a usable current value; null if unreported.
  /// This does not validate the value or prove saved-file persistence.
  /// **Since:** 3.3.0
  bool? get isValueKnown => widget.isValueKnown;

  /// Detached typed value when a usable field-value read is available.
  /// Null means unknown/unsupported, not an empty string, false or option zero.
  /// Choice values expose only the first selected index; captions and signatures
  /// are not editable field values. Browser text fields use the SDK's public
  /// getContents method; serialized annotation contents are not a field value.
  /// If that getter is unavailable, the text value remains unknown.
  /// **Since:** 3.3.0
  CPDFDocumentFormValue? get value {
    if (isValueKnown != true) {
      return null;
    }
    final choiceIndex = selectedIndex;
    return switch (widget) {
      CPDFTextWidget(text: final text) => CPDFDocumentFormValue.text(text),
      CPDFCheckBoxWidget(isChecked: final checked) ||
      CPDFRadioButtonWidget(isChecked: final checked) =>
        CPDFDocumentFormValue.checked(checked),
      CPDFComboBoxWidget() || CPDFListBoxWidget() => choiceIndex == null
          ? null
          : CPDFDocumentFormValue.selection(choiceIndex),
      _ => null,
    };
  }

  /// First known selected index for a combo/list field, otherwise null.
  /// Null also covers missing SDK availability data; it is never guessed as zero.
  /// Does not expose editable combo text or all values of a multi-select field.
  /// **Since:** 3.3.0
  int? get selectedIndex => switch (widget) {
        CPDFComboBoxWidget(selectedIndex: final index) => index,
        CPDFListBoxWidget(selectedIndex: final index) => index,
        _ => null,
      };

  /// Whether the SDK reports the required flag; null when unavailable.
  /// This is metadata, not proof that writes enforce a nonempty value.
  final bool? isRequired;

  /// Whether the field is read-only; null when unknown.
  final bool? isReadOnly;
}

/// Immutable text-markup appearance without changing its text region.
/// **Since:** 3.3.0
class CPDFDocumentMarkupStyle {
  /// Creates an appearance; Color alpha is ignored in favor of [alpha].
  const CPDFDocumentMarkupStyle({required this.color, this.alpha = 255});

  /// Markup RGB color; opacity is supplied separately.
  final Color color;

  /// Opacity in the inclusive range 0–255.
  final double alpha;
}

/// Immutable solid line/arrow stroke, independent of geometry and endpoint styles.
/// **Since:** 3.3.0
class CPDFDocumentLineStyle {
  /// Creates a stroke; Color alpha is ignored in favor of [alpha].
  const CPDFDocumentLineStyle(
      {required this.color, required this.width, this.alpha = 255});

  /// Stroke RGB color.
  final Color color;

  /// Positive stroke width in page units.
  final double width;

  /// Stroke opacity on the inclusive 0–255 scale.
  final double alpha;
}

/// Immutable Ink stroke appearance; geometry and contents remain unchanged.
/// **Since:** 3.3.0
class CPDFDocumentInkStyle {
  /// Creates an Ink stroke style. Color alpha is ignored; use [alpha].
  const CPDFDocumentInkStyle(
      {required this.color, required this.width, this.alpha = 255});

  /// Stroke RGB, independent of opacity.
  final Color color;

  /// Positive finite stroke width in page units.
  final double width;

  /// Finite opacity in 0–255. SDK 2.9.4 saves opacity to two decimal places.
  final double alpha;
}

/// Typed field values; signatures and push buttons are excluded.
/// **Since:** 3.3.0
sealed class CPDFDocumentFormValue {
  /// Base constructor for the supported typed field-value variants.
  /// Value objects do not read a field or validate SDK permissions.
  const CPDFDocumentFormValue();

  /// Text for a plain text field. This value object performs no validation.
  const factory CPDFDocumentFormValue.text(String text) = CPDFDocumentTextValue;

  /// Checked state for a checkbox/radio widget; radio group rules are SDK-owned.
  const factory CPDFDocumentFormValue.checked(bool checked) =
      CPDFDocumentCheckValue;

  /// Zero-based option index for a single-selection combo/list field.
  const factory CPDFDocumentFormValue.selection(int index) =
      CPDFDocumentChoiceValue;
}

/// Plain text value supplied to [CPDFDocumentFormManager.updateValue].
/// **Since:** 3.3.0
final class CPDFDocumentTextValue extends CPDFDocumentFormValue {
  /// Creates a plain-text update without changing font or geometry.
  const CPDFDocumentTextValue(this.text);

  /// Requested field text; an empty value is not assumed valid for required fields.
  final String text;
}

/// Checkbox/radio state supplied to [CPDFDocumentFormManager.updateValue].
/// **Since:** 3.3.0
final class CPDFDocumentCheckValue extends CPDFDocumentFormValue {
  /// Creates a checked-state update for a specific checkbox/radio widget.
  const CPDFDocumentCheckValue(this.checked);

  /// Requested checked state of this specific widget.
  final bool checked;
}

/// Single-choice index supplied to [CPDFDocumentFormManager.updateValue].
/// **Since:** 3.3.0
final class CPDFDocumentChoiceValue extends CPDFDocumentFormValue {
  /// Creates a single-option update using a zero-based option index.
  const CPDFDocumentChoiceValue(this.index);

  /// Zero-based index into the field's available options.
  /// Updates accept only nonnegative indices; bounds use fresh backend options.
  final int index;
}

/// A plain comment reply, with identity scoped to its document session.
/// Review-state records are not exposed as editable comments.
/// **Since:** 3.3.0
class CPDFDocumentReply {
  /// Creates a detached snapshot; only session-issued replies are writable.
  const CPDFDocumentReply(
      {required this.id,
      required this.parentId,
      required this.pageIndex,
      required this.content,
      required this.author});

  /// SDK reply identity scoped to the current document generation.
  final String id;

  /// Identity of the direct parent annotation.
  final String parentId;

  /// Zero-based page index inherited from the parent.
  final int pageIndex;

  /// Plain comment text.
  final String content;

  /// Display name supplied by the SDK; this is not verified authentication.
  final String author;
}

/// Complete solid rectangle/ellipse/polygon appearance, independent of geometry.
/// Colors use RGB; alpha is supplied separately as 0..255.
/// **Since:** 3.3.0
class CPDFDocumentShapeStyle {
  /// Creates an immutable style snapshot for a rectangle, ellipse or polygon.
  const CPDFDocumentShapeStyle(
      {required this.borderColor,
      required this.fillColor,
      required this.borderWidth,
      this.borderAlpha = 255,
      this.fillAlpha = 255});

  /// RGB border color. The Color alpha component is ignored.
  final Color borderColor;

  /// RGB fill color. Use [fillAlpha] equal to zero for no visible fill.
  final Color fillColor;

  /// Nonnegative border width in PDF page units.
  final double borderWidth;

  /// Border opacity in the inclusive range 0..255.
  final double borderAlpha;

  /// Fill opacity in the inclusive range 0..255.
  final double fillAlpha;
}

/// Platform document adapter. Unsupported operations throw explicit errors.
///
/// Adapters must check their document identity before and after async work.
/// Operation contracts are defined by [CPDFDocumentSession],
/// [CPDFDocumentAnnotationManager], [CPDFDocumentFormManager] and
/// [CPDFDocumentXfdfManager]. Returned wrappers contain detached SDK data; the
/// session registers their handles. Availability is distinct from permission:
/// a backend must enforce current document/field grants before mutation and
/// retain diagnostic causes when reporting partial or failed SDK work.
/// **Since:** 3.3.0
abstract class CPDFDocumentSessionBackend {
  /// Registers session ownership with a backend that coordinates source changes.
  /// The default needs no registration; Native uses this to drain in-flight work.
  void attachSession(CPDFDocumentSession session) {}

  /// Platform of the adapted document.
  CPDFReaderPlatform get platform;

  /// Whether the backend targets the open, ready reader document.
  bool get isCurrent;

  /// Supported APIs, independent of document permissions.
  Set<CPDFDocumentOperation> get operations;

  /// Throws a structured capability_unavailable error.
  Never unsupported(CPDFDocumentOperation operation) =>
      throw CPDFReaderException(
        code: 'capability_unavailable',
        message: '${operation.name} is not supported by this document backend.',
        stage: 'document',
        platform: platform,
      );

  /// Reads modification state without resetting it.
  Future<bool> hasChanges() async =>
      unsupported(CPDFDocumentOperation.hasChanges);

  /// Exports supported edits as bytes; the session returns a defensive copy.
  Future<Uint8List> exportPdf() async =>
      unsupported(CPDFDocumentOperation.exportPdf);

  /// Saves the native source; browsers cannot overwrite source URLs.
  Future<void> save() async => unsupported(CPDFDocumentOperation.save);

  /// Writes a native destination without removing security.
  Future<void> saveAs(String path) async =>
      unsupported(CPDFDocumentOperation.saveAs);

  /// Reads zero-based page annotations, excluding fields and replies.
  Future<List<CPDFDocumentAnnotation>> getAnnotations(int pageIndex) async =>
      unsupported(CPDFDocumentOperation.readAnnotations);

  /// Creates a note and returns its actual SDK-assigned identity.
  Future<CPDFDocumentAnnotation> createNote(CPDFNoteAnnotation note) async =>
      unsupported(CPDFDocumentOperation.createNote);

  /// Creates plain free text and returns its SDK-assigned identity.
  Future<CPDFDocumentAnnotation> createFreeText(
          CPDFFreeTextAnnotation text) async =>
      unsupported(CPDFDocumentOperation.createFreeText);

  /// Creates supported solid square/circle model data.
  Future<CPDFDocumentAnnotation> createShape(CPDFAnnotation shape) async =>
      unsupported(shape is CPDFSquareAnnotation
          ? CPDFDocumentOperation.createSquare
          : CPDFDocumentOperation.createCircle);

  /// Creates a validated plain line; unavailable backends reject explicitly.
  Future<CPDFDocumentAnnotation> createLine(CPDFLineAnnotation line) async =>
      unsupported(CPDFDocumentOperation.createLine);

  /// Creates a rectangular highlight; unavailable backends reject explicitly.
  Future<CPDFDocumentAnnotation> createHighlight(
          CPDFMarkupAnnotation highlight) async =>
      unsupported(CPDFDocumentOperation.createHighlight);

  /// Creates a rectangular underline; unavailable backends reject explicitly.
  Future<CPDFDocumentAnnotation> createUnderline(
          CPDFMarkupAnnotation underline) async =>
      unsupported(CPDFDocumentOperation.createUnderline);

  /// Creates a rectangular strikeout; unavailable backends reject explicitly.
  Future<CPDFDocumentAnnotation> createStrikeout(
          CPDFMarkupAnnotation strikeout) async =>
      unsupported(CPDFDocumentOperation.createStrikeout);

  /// Creates a rectangular squiggly; unavailable backends reject explicitly.
  Future<CPDFDocumentAnnotation> createSquiggly(
          CPDFMarkupAnnotation squiggly) async =>
      unsupported(CPDFDocumentOperation.createSquiggly);

  /// Updates polygon appearance; unavailable backends reject explicitly.
  /// **Since:** 3.3.0
  Future<CPDFDocumentAnnotation> updatePolygonStyle(
          CPDFDocumentAnnotation annotation,
          CPDFDocumentShapeStyle style) async =>
      unsupported(CPDFDocumentOperation.updatePolygonStyle);

  /// Updates Ink appearance; unavailable backends reject explicitly.
  Future<CPDFDocumentAnnotation> updateInkStyle(
          CPDFDocumentAnnotation annotation,
          CPDFDocumentInkStyle style) async =>
      unsupported(CPDFDocumentOperation.updateInkStyle);

  /// Creates a validated polygon; unavailable backends reject explicitly.
  /// **Since:** 3.3.0
  Future<CPDFDocumentAnnotation> createPolygon(
          CPDFPolygonAnnotation polygon) async =>
      unsupported(CPDFDocumentOperation.createPolygon);

  /// Creates validated Ink; unavailable backends reject explicitly.
  Future<CPDFDocumentAnnotation> createInk(CPDFInkAnnotation ink) async =>
      unsupported(CPDFDocumentOperation.createInk);

  /// Creates a URI link; unavailable backends reject explicitly.
  Future<CPDFDocumentAnnotation> createUriLink(CPDFLinkAnnotation link) async =>
      unsupported(CPDFDocumentOperation.createUriLink);

  /// Creates a page link; unavailable backends reject explicitly.
  /// **Since:** 3.3.0
  Future<CPDFDocumentAnnotation> createPageLink(
          CPDFLinkAnnotation link) async =>
      unsupported(CPDFDocumentOperation.createPageLink);

  /// Updates markup appearance; unavailable backends reject explicitly.
  Future<CPDFDocumentAnnotation> updateMarkupStyle(
          CPDFDocumentAnnotation annotation,
          CPDFDocumentMarkupStyle style) async =>
      unsupported(CPDFDocumentOperation.updateMarkupStyle);

  /// Updates only a solid line stroke; unavailable backends reject explicitly.
  Future<CPDFDocumentAnnotation> updateLineStyle(
          CPDFDocumentAnnotation annotation,
          CPDFDocumentLineStyle style) async =>
      unsupported(CPDFDocumentOperation.updateLineStyle);

  /// Updates solid shape appearance and returns a refreshed verified snapshot.
  Future<CPDFDocumentAnnotation> updateShapeStyle(
          CPDFDocumentAnnotation annotation,
          CPDFDocumentShapeStyle style) async =>
      unsupported(CPDFDocumentOperation.updateShapeStyle);

  /// Updates content and verifies it without replacing identity.
  Future<CPDFDocumentAnnotation> updateContent(
          CPDFDocumentAnnotation annotation, String content) async =>
      unsupported(CPDFDocumentOperation.updateAnnotationContent);

  /// Deletes the selected annotation and verifies that its SDK object is absent.
  Future<void> deleteAnnotation(CPDFDocumentAnnotation annotation) async =>
      unsupported(CPDFDocumentOperation.deleteAnnotation);

  /// Reads the SDK's current annotation mark state without editing it.
  Future<CPDFAnnotationMarkState> getMarkState(
          CPDFDocumentAnnotation annotation) async =>
      unsupported(CPDFDocumentOperation.readAnnotationMarkState);

  /// Writes a mark state and returns its verified current value.
  Future<CPDFAnnotationMarkState> setMarkState(
          CPDFDocumentAnnotation annotation,
          CPDFAnnotationMarkState state) async =>
      unsupported(CPDFDocumentOperation.updateAnnotationMarkState);

  /// Reads the SDK's current annotation review state without editing it.
  Future<CPDFAnnotationReviewState> getReviewState(
          CPDFDocumentAnnotation annotation) async =>
      unsupported(CPDFDocumentOperation.readAnnotationReviewState);

  /// Writes a review state and returns its verified current value.
  Future<CPDFAnnotationReviewState> setReviewState(
          CPDFDocumentAnnotation annotation,
          CPDFAnnotationReviewState state) async =>
      unsupported(CPDFDocumentOperation.updateAnnotationReviewState);

  /// Reads direct plain comments, excluding review-state records.
  Future<List<CPDFDocumentReply>> getReplies(
          CPDFDocumentAnnotation parent) async =>
      unsupported(CPDFDocumentOperation.readReplies);

  /// Creates a direct plain reply with a display-name author.
  Future<CPDFDocumentReply> addReply(
          CPDFDocumentAnnotation parent, String content, String author) async =>
      unsupported(CPDFDocumentOperation.createReply);

  /// Updates reply text while retaining author and parent identity.
  Future<CPDFDocumentReply> updateReply(
          CPDFDocumentReply reply, String content) async =>
      unsupported(CPDFDocumentOperation.updateReply);

  /// Deletes a plain reply and verifies removal from its parent.
  Future<void> deleteReply(CPDFDocumentReply reply) async =>
      unsupported(CPDFDocumentOperation.deleteReply);

  /// Exports annotation or form XFDF text selected by forms.
  Future<String> exportXfdf({required bool forms}) async => unsupported(forms
      ? CPDFDocumentOperation.exportFormXfdf
      : CPDFDocumentOperation.exportAnnotationXfdf);

  /// Checks input/permissions before an import that may mutate SDK objects.
  /// Must not mutate the document. Default backends defer validation to the SDK.
  /// Errors here keep issued handles usable; errors during import expire them.
  /// **Since:** 3.3.0
  Future<void> prepareXfdfImport(String text, {required bool forms}) async {}

  /// Imports XFDF using SDK conflict rules; the import need not be atomic.
  Future<void> importXfdf(String text, {required bool forms}) async =>
      unsupported(forms
          ? CPDFDocumentOperation.importFormXfdf
          : CPDFDocumentOperation.importAnnotationXfdf);

  /// Reads detached outline trees using SDK destination units.
  Future<List<CPDFOutline>> getOutlines() async =>
      unsupported(CPDFDocumentOperation.readOutlines);

  /// Writes one supported field value and returns refreshed field data.
  Future<CPDFDocumentForm> updateFormValue(
          CPDFDocumentForm field, CPDFDocumentFormValue value) async =>
      unsupported(CPDFDocumentOperation.updateFormValue);

  /// Reads fields on a zero-based page; omitted flags remain null.
  Future<List<CPDFDocumentForm>> getForms(int pageIndex) async =>
      unsupported(CPDFDocumentOperation.readForms);
}

/// Optional extension implemented by adapters that expose a document session.
/// **Since:** 3.3.0
abstract interface class CPDFDocumentSessionProvider
    implements CPDFReaderExtension {
  /// Active document session; reacquire after switching documents.
  CPDFDocumentSession get documentSession;
}

/// Exposes the active document-session extension on a common reader.
/// Access requires an adapter implementing [CPDFDocumentSessionProvider];
/// unsupported adapters throw [CPDFReaderException]. Reacquire [document]
/// after a document replacement rather than reusing an obsolete session.
/// **Since:** 3.3.0
extension CPDFReaderDocumentAccess on CPDFReaderController {
  /// Current document business API, separate from reading/UI controls.
  ///
  /// **Since:** 3.3.0
  CPDFDocumentSession get document =>
      requireExtension<CPDFDocumentSessionProvider>().documentSession;
}

/// Serializes document business operations and rejects obsolete sessions.
///
/// A session is owned by its reader. Reacquire it after switching documents;
/// close the reader through its existing lifecycle API. Exporting produces a
/// defensive byte copy, and does not overwrite a source URL or start a download.
/// **Since:** 3.3.0
class CPDFDocumentSession {
  /// Creates a session owned by [backend]; readers normally create it for you.
  CPDFDocumentSession(CPDFDocumentSessionBackend backend) : _backend = backend {
    backend.attachSession(this);
  }

  final CPDFDocumentSessionBackend _backend;
  Future<void> _tail = Future<void>.value();
  final Expando<int> _issued = Expando<int>('document annotation identity');
  final Expando<int> _replies = Expando<int>('document reply identity');
  final Expando<int> _fields = Expando<int>('document field identity');
  int _annotationEpoch = 0;

  /// Revision of the issued annotation/reply/field handle namespace.
  /// Advances after XFDF dispatch finishes or fails, including partial failure.
  /// Preflight rejection leaves it unchanged. Compare only within the same
  /// session; document replacement invalidates [isCurrent] independently.
  /// This does not check whether an individual SDK object was deleted.
  /// **Since:** 3.3.0
  int get handleRevision => _annotationEpoch;

  /// Annotation and plain reply operations owned by this document session.
  late final CPDFDocumentAnnotationManager annotations =
      CPDFDocumentAnnotationManager._(this);

  /// Annotation and form XFDF exchange for this session.
  late final CPDFDocumentXfdfManager xfdf = CPDFDocumentXfdfManager._(this);

  /// Field queries and capability-gated value updates for this session.
  /// Check [CPDFDocumentOperation.updateFormValue] before writing. Browser Web
  /// uses public field getters/setters; individual field types may still reject
  /// a write when their runtime accessor is unavailable.
  late final CPDFDocumentFormManager forms = CPDFDocumentFormManager._(this);

  /// Whether this session still belongs to an open, ready document.
  bool get isCurrent => _backend.isCurrent;

  /// Completes when submitted operations have settled, including failed work.
  /// Reader adapters await this before closing the underlying document.
  Future<void> get whenIdle => _tail;

  /// Immutable API availability, independent of current document permissions.
  Set<CPDFDocumentOperation> get operations =>
      Set.unmodifiable(_backend.operations);

  /// Checks API availability and current session validity, not write permission.
  bool supports(CPDFDocumentOperation operation) =>
      isCurrent && _backend.operations.contains(operation);

  void _ensureCurrent() {
    if (!isCurrent) {
      throw CPDFReaderException(
        code: 'stale_document',
        message: 'This document session has been replaced or closed.',
        stage: 'document',
        platform: _backend.platform,
      );
    }
  }

  Future<T> _run<T>(
      CPDFDocumentOperation operation, Future<T> Function() action) {
    final result = Completer<T>();
    _tail = _tail.then((_) async {
      try {
        _ensureCurrent();
        if (!_backend.operations.contains(operation)) {
          _backend.unsupported(operation);
        }
        final value = await action();
        _ensureCurrent();
        result.complete(value);
      } catch (error, stack) {
        result.completeError(
          error is CPDFReaderException
              ? error
              : CPDFReaderException(
                  code: error is ArgumentError
                      ? 'invalid_argument'
                      : error is FormatException
                          ? 'invalid_result'
                          : 'operation_failed',
                  message: '${operation.name} failed.',
                  stage: 'document',
                  platform: _backend.platform,
                  cause: error,
                ),
          stack,
        );
      }
    });
    return result.future;
  }

  CPDFDocumentAnnotation _issue(CPDFDocumentAnnotation value) {
    _issued[value] = _annotationEpoch;
    return value;
  }

  void _requireIssued(CPDFDocumentAnnotation value) {
    if (_issued[value] != _annotationEpoch || value.annotation.uuid.isEmpty) {
      throw ArgumentError('Use an annotation returned by this session.');
    }
  }

  CPDFDocumentReply _issueReply(CPDFDocumentReply reply) {
    if (reply.id.isEmpty || reply.parentId.isEmpty || reply.pageIndex < 0) {
      throw const FormatException('Invalid reply identity.');
    }
    _replies[reply] = _annotationEpoch;
    return reply;
  }

  CPDFDocumentReply _issueReplyForParent(
      CPDFDocumentReply reply, CPDFDocumentAnnotation parent) {
    if (reply.parentId != parent.annotation.uuid ||
        reply.pageIndex != parent.annotation.page) {
      throw const FormatException('Reply belongs to a different parent.');
    }
    return _issueReply(reply);
  }

  void _requireReply(CPDFDocumentReply reply) {
    if (_replies[reply] != _annotationEpoch) {
      throw ArgumentError('Use a reply returned by this document session.');
    }
  }

  CPDFDocumentForm _issueField(CPDFDocumentForm field) {
    _fields[field] = _annotationEpoch;
    return field;
  }

  /// Reads modification state without clearing it.
  /// iOS SDK 2.6.9 can report modified immediately after password unlock,
  /// before application edits. This SDK flag is preserved to avoid hiding edits.
  /// Throws [CPDFReaderException] if the session is stale or the SDK fails.
  /// **Since:** 3.3.0
  Future<bool> hasChanges() =>
      _run(CPDFDocumentOperation.hasChanges, _backend.hasChanges);

  /// Exports pending supported edits as a defensive, nonempty byte copy.
  /// Does not download, overwrite a URL, or reset modification state.
  /// Calls are serialized with writes; stale results are rejected.
  /// Throws [CPDFReaderException] on unsupported, stale or invalid results.
  /// **Since:** 3.3.0
  Future<Uint8List> exportPdf() =>
      _run(CPDFDocumentOperation.exportPdf, () async {
        final bytes = await _backend.exportPdf();
        if (bytes.isEmpty) {
          throw const FormatException('The exported PDF is empty.');
        }
        return Uint8List.fromList(bytes);
      });

  /// Saves the native source file. Unsupported for Browser Web sources.
  /// Throws [CPDFReaderException] for stale, unsupported or rejected writes.
  /// **Since:** 3.3.0
  Future<void> save() => _run(CPDFDocumentOperation.save, _backend.save);

  /// Writes a separate native filesystem copy without removing security,
  /// switching the current source or clearing its modification state.
  /// [path] must be an absolute file path distinct from the open source.
  /// Content URIs are unsupported; existing destination files may be overwritten.
  /// Browser Web rejects filesystem destinations.
  /// Throws [CPDFReaderException] for invalid paths or rejected copies.
  /// **Since:** 3.3.0
  Future<void> saveAs(String path) =>
      _run(CPDFDocumentOperation.saveAs, () async {
        if (path.trim().isEmpty) {
          throw ArgumentError.value(path, 'path', 'Must not be empty.');
        }
        await _backend.saveAs(path);
      });

  /// Returns detached outline trees; coordinates retain SDK destination units.
  /// Returns an unmodifiable root list; no bookmark editing is implied.
  /// Top-level entries have level 0; child levels reflect their tree depth.
  /// Native synthetic roots are excluded. The legacy getOutlineRoot API
  /// retains its original native level values.
  /// Web SDK 2.9.4 omits destination mode and XYZ zoom. A Web destination
  /// therefore uses legacy zoom 0 (unspecified), not the stored PDF zoom.
  /// **Since:** 3.3.0
  Future<List<CPDFOutline>> getOutlines() =>
      _run(CPDFDocumentOperation.readOutlines, () async {
        return List.unmodifiable(await _backend.getOutlines());
      });
}

/// Annotation operations for one document generation.
///
/// Methods throw [CPDFReaderException]: `capability_unavailable` for missing
/// APIs, `stale_document` after replacement/close, `invalid_argument` for invalid
/// input or foreign handles, `invalid_result` for malformed SDK output, and
/// `permission_denied` for explicit read-only or document permission refusal,
/// and `operation_failed` for other SDK rejection. Native writes preflight the
/// current document grant; user grants require the relevant permission flags.
/// On Web runtimes without permission APIs, legacy SDK write delegation remains;
/// permission is not preflighted.
/// Web mirrors SDK predicates: creation/import checks allowsCommenting;
/// modification/deletion checks allowsDocumentChanges; form import checks
/// allowsFormFieldEntry when that operation is supported. These are independent
/// grants; form-filling permission does not authorize annotation modification.
/// Web prefers the non-interactive getPermission getter. Older runtimes without
/// it use manager predicates, which may open the SDK owner-password dialog.
/// Preserve [CPDFReaderException.cause]
/// for diagnostics. Writes are serialized with queries and PDF export.
/// **Since:** 3.3.0
class CPDFDocumentAnnotationManager {
  CPDFDocumentAnnotationManager._(this._session);
  final CPDFDocumentSession _session;

  /// Reads annotations on [pageIndex] (zero-based), excluding forms and replies.
  /// Unknown subtypes retain [CPDFDocumentAnnotation.rawType] and basic data.
  /// Web solid lines use public XFDF to resolve fill and line endings omitted by
  /// serialize(). Only unique page/name matches with supported endings are typed;
  /// dashed, ambiguous or incomplete lines retain the unknown model.
  /// Returned handles may only be submitted to their original session.
  /// **Since:** 3.3.0
  Future<List<CPDFDocumentAnnotation>> getPage(int pageIndex) =>
      _session._run(CPDFDocumentOperation.readAnnotations, () async {
        if (pageIndex < 0) {
          throw ArgumentError.value(pageIndex, 'pageIndex');
        }
        return List.unmodifiable(
            (await _session._backend.getAnnotations(pageIndex))
                .map(_session._issue));
      });

  /// Creates a sticky note and returns the SDK-assigned identity.
  /// [note] is copied at submission; coordinates use the page's top-left origin.
  /// Supports content, RGB color, alpha 0..255 and a positive rectangle.
  /// Preassigned ID, title, dates and nondefault review states are rejected.
  /// **Since:** 3.3.0
  Future<CPDFDocumentAnnotation> createNote(CPDFNoteAnnotation note) {
    // Snapshot mutable input at submission time, before queued work starts.
    final copy = CPDFNoteAnnotation.fromJson(note.toJson());
    return _session._run(CPDFDocumentOperation.createNote, () async {
      final rect = copy.rect;
      if (copy.page < 0 ||
          ![rect.left, rect.top, rect.right, rect.bottom, copy.alpha]
              .every((value) => value.isFinite) ||
          rect.right <= rect.left ||
          rect.bottom <= rect.top ||
          copy.alpha < 0 ||
          copy.alpha > 255 ||
          copy.title.isNotEmpty ||
          copy.createDate != null ||
          copy.modifyDate != null ||
          copy.markState.name != 'unmarked' ||
          copy.reviewState.name != 'none' ||
          copy.uuid.isNotEmpty) {
        throw ArgumentError('Invalid note bounds, page, opacity or identity.');
      }
      return _session._issue(await _session._backend.createNote(copy));
    });
  }

  /// Creates plain free text using top-left page coordinates.
  /// [text] is copied before queueing. Requires a positive finite rectangle,
  /// positive font size, nonempty font family, alpha 0..255 and Regular style.
  /// Supports left/center/right alignment. Font availability remains the host’s
  /// responsibility. On Web SDK 2.9.4, mixed CJK/Latin text with Helvetica can
  /// leave creation or PDF export pending. A font covering the entire text is
  /// required and must be loaded through the Web configuration’s `webFontUrl`
  /// manifest. The sample registers the `DroidSansFallbackFull` family alias.
  /// The bridge never silently replaces the requested family. Rich text,
  /// custom title/date/status and preassigned IDs
  /// are rejected rather than silently discarded.
  /// Returns a refreshed identity; writes can fail for license/PDF permissions.
  /// Throws [CPDFReaderException] using this manager’s documented error codes.
  /// **Since:** 3.3.0
  Future<CPDFDocumentAnnotation> createFreeText(CPDFFreeTextAnnotation text) {
    final copy = CPDFFreeTextAnnotation.fromJson(text.toJson());
    return _session._run(CPDFDocumentOperation.createFreeText, () async {
      final rect = copy.rect;
      if (copy.page < 0 ||
          ![
            rect.left,
            rect.top,
            rect.right,
            rect.bottom,
            copy.alpha,
            copy.textAttribute.fontSize
          ].every((v) => v.isFinite) ||
          rect.right <= rect.left ||
          rect.bottom <= rect.top ||
          copy.alpha < 0 ||
          copy.alpha > 255 ||
          copy.textAttribute.fontSize <= 0 ||
          copy.textAttribute.familyName.trim().isEmpty ||
          copy.textAttribute.styleName != 'Regular' ||
          copy.uuid.isNotEmpty ||
          copy.title.isNotEmpty ||
          copy.createDate != null ||
          copy.modifyDate != null ||
          copy.markState.name != 'unmarked' ||
          copy.reviewState.name != 'none') {
        throw ArgumentError('Invalid free text geometry, style or identity.');
      }
      return _session._issue(await _session._backend.createFreeText(copy));
    });
  }

  /// Creates a solid rectangle using page coordinates and opacity 0..255.
  /// Title, identity, dates, review states and dashed borders are unsupported.
  /// **Since:** 3.3.0
  Future<CPDFDocumentAnnotation> createSquare(CPDFSquareAnnotation shape) =>
      _createShape(shape, CPDFDocumentOperation.createSquare);

  /// Creates a solid ellipse inside [shape]'s page rectangle.
  /// Uses the same field restrictions as [createSquare].
  /// **Since:** 3.3.0
  Future<CPDFDocumentAnnotation> createCircle(CPDFCircleAnnotation shape) =>
      _createShape(shape, CPDFDocumentOperation.createCircle);

  /// Creates Ink from ordered strokes in visible-page top-left coordinates.
  /// Browser Web only; check [CPDFDocumentOperation.createInk] first.
  /// [CPDFInkAnnotation.inkPath] must contain nonempty strokes of at least two
  /// finite `[x, y]` points inside rect. Rect must have positive width/height.
  /// Use opaque RGB, a positive finite borderWidth and separate alpha in 0–255.
  /// Identity, author, dates and review/mark state are unsupported inputs.
  /// Inputs are copied before queuing. Returns actual SDK geometry and style;
  /// failed verification may follow a write and does not promise rollback.
  /// PDF saving can expand rect by half the stroke width while retaining points.
  /// SDK 2.9.4 rounds saved opacity to two decimal places (e.g. alpha 128
  /// becomes 127.5 on reopen); the returned snapshot describes current memory.
  /// Rotated/cropped-page creation and gesture smoothing are not verified.
  /// **Since:** 3.3.0
  Future<CPDFDocumentAnnotation> createInk(CPDFInkAnnotation ink) {
    final json = ink.toJson();
    final paths = ink.inkPath
        ?.map((s) => s.map((p) => List<double>.of(p)).toList())
        .toList();
    json['inkPath'] =
        paths?.map((s) => s.map((p) => List<double>.of(p)).toList()).toList();
    final input = CPDFInkAnnotation.fromJson(json);
    return _session._run(CPDFDocumentOperation.createInk, () async {
      final ink = input;
      final r = ink.rect;
      if (ink.page < 0 ||
          ![r.left, r.top, r.right, r.bottom, ink.alpha, ink.borderWidth]
              .every((v) => v.isFinite) ||
          r.left >= r.right ||
          r.top >= r.bottom ||
          ink.borderWidth <= 0 ||
          ink.alpha < 0 ||
          ink.alpha > 255 ||
          ink.color.toCompatArgb32() >> 24 != 255 ||
          ink.uuid.isNotEmpty ||
          ink.title.isNotEmpty ||
          ink.createDate != null ||
          ink.modifyDate != null ||
          ink.markState != CPDFAnnotationMarkState.unmarked ||
          ink.reviewState != CPDFAnnotationReviewState.none ||
          paths == null ||
          paths.isEmpty ||
          paths.any((s) =>
              s.length < 2 ||
              s.any((p) =>
                  p.length != 2 ||
                  p.any((v) => !v.isFinite) ||
                  p[0] < r.left ||
                  p[0] > r.right ||
                  p[1] < r.top ||
                  p[1] > r.bottom))) {
        throw ArgumentError(
            'Ink requires finite strokes inside positive bounds and valid style.');
      }
      return _session._issue(
          await _session._backend.createInk(CPDFInkAnnotation.fromJson(json)));
    });
  }

  /// Creates a closed polygon on Browser Web; check createPolygon capability first.
  /// Supply at least three finite vertices inside positive rect bounds, with
  /// nonzero signed area. Coordinates use the visible page's top-left origin.
  /// Use opaque RGB colors, positive finite borderWidth and separate alpha
  /// values in 0–255. Zero fillAlpha creates an unfilled interior; its RGB may
  /// be normalized by the SDK. Identity, author, dates and states are unsupported.
  /// Inputs are copied before queuing. The returned handle contains verified
  /// SDK geometry/style; verification failure after a write cannot undo it.
  /// Saving may expand rect by the stroke width and quantize RGB channels by
  /// one level in SDK 2.9.4. Rotated/cropped pages and
  /// self-intersecting geometry have not been verified.
  /// **Since:** 3.3.0
  Future<CPDFDocumentAnnotation> createPolygon(CPDFPolygonAnnotation polygon) {
    final json = polygon.toJson();
    final points = polygon.vertices.map((p) => List<double>.of(p)).toList();
    return _session._run(CPDFDocumentOperation.createPolygon, () async {
      // Validate caller geometry before decoding it as an SDK snapshot, so
      // malformed input is invalid_argument rather than invalid_result.
      if (points.any((p) => p.length != 2 || p.any((v) => !v.isFinite))) {
        throw ArgumentError(
            'Polygon vertices must be finite coordinate pairs.');
      }
      final polygon = CPDFPolygonAnnotation.fromJson(json);
      final r = polygon.rect;
      if (polygon.page < 0 ||
          ![
            r.left,
            r.top,
            r.right,
            r.bottom,
            polygon.borderWidth,
            polygon.borderAlpha,
            polygon.fillAlpha
          ].every((v) => v.isFinite) ||
          r.left >= r.right ||
          r.top >= r.bottom ||
          polygon.borderWidth <= 0 ||
          polygon.borderAlpha < 0 ||
          polygon.borderAlpha > 255 ||
          polygon.fillAlpha < 0 ||
          polygon.fillAlpha > 255 ||
          polygon.borderColor.toCompatArgb32() >> 24 != 255 ||
          polygon.fillColor.toCompatArgb32() >> 24 != 255 ||
          polygon.uuid.isNotEmpty ||
          polygon.title.isNotEmpty ||
          polygon.createDate != null ||
          polygon.modifyDate != null ||
          polygon.markState != CPDFAnnotationMarkState.unmarked ||
          polygon.reviewState != CPDFAnnotationReviewState.none ||
          points.length < 3 ||
          points.any((p) =>
              p[0] < r.left ||
              p[0] > r.right ||
              p[1] < r.top ||
              p[1] > r.bottom)) {
        throw ArgumentError(
            'Polygon requires finite vertices inside positive bounds and valid style.');
      }
      var area = 0.0;
      for (var i = 0; i < points.length; i++) {
        final a = points[i];
        final b = points[(i + 1) % points.length];
        area += a[0] * b[1] - b[0] * a[1];
      }
      if (!area.isFinite || area == 0) {
        throw ArgumentError('Polygon must enclose a nonzero signed area.');
      }
      return _session._issue(await _session._backend
          .createPolygon(CPDFPolygonAnnotation.fromJson(json)));
    });
  }

  /// Creates a highlight over one or more axis-aligned text regions.
  /// Browser Web only; check [CPDFDocumentOperation.createHighlight] first.
  /// Coordinates use the visible page's top-left origin. Null [CPDFMarkupAnnotation.quadPoints]
  /// constructs one region from rect. Otherwise supply nonempty groups of four
  /// points ordered top-left, top-right, bottom-left, bottom-right; every group
  /// must have positive width/height and fit within rect. Point order is retained.
  /// Marked text, identity, author, dates and review state are unsupported.
  /// RGB must be opaque; [CPDFMarkupAnnotation.alpha] independently sets opacity.
  /// Returns actual geometry and opacity read from the SDK. No rollback is
  /// promised if verification fails after creation. This does not select PDF text.
  /// Skewed/rotated quadrilaterals and rotated/cropped-page creation are not verified.
  /// **Since:** 3.3.0
  Future<CPDFDocumentAnnotation> createHighlight(
          CPDFMarkupAnnotation highlight) =>
      _createRectangularMarkup(
          highlight, CPDFDocumentOperation.createHighlight, 'highlight');

  /// Creates an underline over rectangular regions using the input restrictions
  /// of [createHighlight], with type `underline`. No text selection is performed.
  /// Browser Web only; check [CPDFDocumentOperation.createUnderline] first.
  /// Returns actual SDK quadrilateral/opacity data; verification failure does not
  /// promise rollback. Skewed or rotated text regions remain unsupported.
  /// **Since:** 3.3.0
  Future<CPDFDocumentAnnotation> createUnderline(
          CPDFMarkupAnnotation underline) =>
      _createRectangularMarkup(
          underline, CPDFDocumentOperation.createUnderline, 'underline');

  /// Creates a strikeout over rectangular regions with type `strikeout`.
  /// Uses [createHighlight]'s coordinate, input and verification restrictions.
  /// Browser Web only; check [CPDFDocumentOperation.createStrikeout] first.
  /// No text selection is performed; a failed verification
  /// may follow an applied write and does not imply rollback.
  /// **Since:** 3.3.0
  Future<CPDFDocumentAnnotation> createStrikeout(
          CPDFMarkupAnnotation strikeout) =>
      _createRectangularMarkup(
          strikeout, CPDFDocumentOperation.createStrikeout, 'strikeout');

  /// Creates a squiggly annotation over rectangular regions with type `squiggly`.
  /// Uses [createHighlight]'s coordinate, input and verification restrictions.
  /// Browser Web only; check [CPDFDocumentOperation.createSquiggly] first.
  /// No text selection is performed. Verification failure
  /// may follow an applied write and does not imply rollback.
  /// **Since:** 3.3.0
  Future<CPDFDocumentAnnotation> createSquiggly(
          CPDFMarkupAnnotation squiggly) =>
      _createRectangularMarkup(
          squiggly, CPDFDocumentOperation.createSquiggly, 'squiggly');

  Future<CPDFDocumentAnnotation> _createRectangularMarkup(
      CPDFMarkupAnnotation markup,
      CPDFDocumentOperation operation,
      String type) {
    final copy = CPDFMarkupAnnotation.fromJson(markup.toJson());
    return _session._run(operation, () async {
      final r = copy.rect;
      final points = copy.quadPoints;
      bool validRegions() {
        if (points == null) {
          return true;
        }
        if (points.isEmpty ||
            points.length % 4 != 0 ||
            points.any((p) => p.length != 2 || p.any((v) => !v.isFinite))) {
          return false;
        }
        for (var i = 0; i < points.length; i += 4) {
          final a = points[i],
              b = points[i + 1],
              c = points[i + 2],
              d = points[i + 3];
          if (a[0] >= b[0] ||
              a[1] >= c[1] ||
              a[1] != b[1] ||
              c[1] != d[1] ||
              a[0] != c[0] ||
              b[0] != d[0]) {
            return false;
          }
          for (final p in [a, b, c, d]) {
            if (p[0] < r.left ||
                p[0] > r.right ||
                p[1] < r.top ||
                p[1] > r.bottom) {
              return false;
            }
          }
        }
        return true;
      }

      if (copy.type.name != type ||
          copy.page < 0 ||
          ![r.left, r.top, r.right, r.bottom, copy.alpha]
              .every((v) => v.isFinite) ||
          r.right <= r.left ||
          r.bottom <= r.top ||
          copy.alpha < 0 ||
          copy.alpha > 255 ||
          (copy.color.toCompatArgb32() >> 24) != 255 ||
          !validRegions() ||
          copy.markedText.isNotEmpty ||
          copy.uuid.isNotEmpty ||
          copy.title.isNotEmpty ||
          copy.createDate != null ||
          copy.modifyDate != null ||
          copy.markState.name != 'unmarked' ||
          copy.reviewState.name != 'none') {
        throw ArgumentError(
            'Invalid rectangular markup geometry, style or identity.');
      }
      return _session._issue(await switch (type) {
        'highlight' => _session._backend.createHighlight(copy),
        'underline' => _session._backend.createUnderline(copy),
        'strikeout' => _session._backend.createStrikeout(copy),
        'squiggly' => _session._backend.createSquiggly(copy),
        _ => throw StateError('Unsupported rectangular markup type.'),
      });
    });
  }

  /// Creates an HTTP(S) link in a positive-area top-left page rectangle.
  /// Only [CPDFUriAction] with an absolute URI and host is accepted; credentials
  /// and whitespace are rejected. Creating it does not open the destination.
  /// Identity, title, contents, dates and review state must be empty/default.
  /// Browser Web only; check [CPDFDocumentOperation.createUriLink] first.
  /// Copies input before queuing and returns verified SDK data. Read-back failure
  /// can follow an applied write; no rollback or cross-reopen ID stability is promised.
  /// **Since:** 3.3.0
  Future<CPDFDocumentAnnotation> createUriLink(CPDFLinkAnnotation link) {
    final copy = CPDFLinkAnnotation.fromJson(link.toJson());
    return _session._run(CPDFDocumentOperation.createUriLink, () async {
      final action = copy.action;
      final uri = action is CPDFUriAction ? Uri.tryParse(action.uri) : null;
      final rect = copy.rect;
      if (uri == null ||
          !['http', 'https'].contains(uri.scheme) ||
          uri.host.isEmpty ||
          uri.userInfo.isNotEmpty ||
          RegExp(r'\s').hasMatch((action as CPDFUriAction).uri) ||
          copy.page < 0 ||
          ![rect.left, rect.top, rect.right, rect.bottom]
              .every((v) => v.isFinite) ||
          rect.right <= rect.left ||
          rect.bottom <= rect.top ||
          copy.uuid.isNotEmpty ||
          copy.title.isNotEmpty ||
          copy.content.isNotEmpty ||
          copy.createDate != null ||
          copy.modifyDate != null ||
          copy.markState.name != 'unmarked' ||
          copy.reviewState.name != 'none') {
        throw ArgumentError(
            'Invalid HTTP(S) link geometry, action or identity.');
      }
      return _session._issue(await _session._backend.createUriLink(copy));
    });
  }

  /// Creates a link to a page in the current document without navigating.
  ///
  /// Requires [CPDFGoToAction] with a zero-based target page. Both source and
  /// target must exist. The rectangle uses top-left page coordinates and must
  /// have finite coordinates and positive area. Identity, title, contents,
  /// dates and review state must retain their empty/default values.
  /// Only the target page is represented; destination position, zoom and fit
  /// modes are not supported. Input is copied before queuing, and the returned
  /// handle contains verified SDK data. A read-back failure may follow an
  /// applied write; no rollback or cross-reopen ID stability is promised.
  /// Browser Web only; check [CPDFDocumentOperation.createPageLink] first.
  /// WebViewer 2.9.4 preserves this target in PDF export, but its XFDF import
  /// loses page destinations. Use PDF export/reopen for persistence.
  ///
  /// **Since:** 3.3.0
  Future<CPDFDocumentAnnotation> createPageLink(CPDFLinkAnnotation link) {
    final copy = CPDFLinkAnnotation.fromJson(link.toJson());
    return _session._run(CPDFDocumentOperation.createPageLink, () async {
      final action = copy.action;
      final rect = copy.rect;
      if (action is! CPDFGoToAction ||
          action.pageIndex < 0 ||
          copy.page < 0 ||
          ![rect.left, rect.top, rect.right, rect.bottom]
              .every((value) => value.isFinite) ||
          rect.right <= rect.left ||
          rect.bottom <= rect.top ||
          copy.uuid.isNotEmpty ||
          copy.title.isNotEmpty ||
          copy.content.isNotEmpty ||
          copy.createDate != null ||
          copy.modifyDate != null ||
          copy.markState.name != 'unmarked' ||
          copy.reviewState.name != 'none') {
        throw ArgumentError('Invalid page link geometry, action or identity.');
      }
      return _session._issue(await _session._backend.createPageLink(copy));
    });
  }

  /// Creates a plain solid line using two ordered top-left page endpoints.
  /// The positive-area rectangle must contain both distinct endpoints. Only
  /// type `line`, no line endings, zero dash gap and zero fill opacity are supported.
  /// Stroke color must be opaque RGB; [CPDFLineAnnotation.borderAlpha] controls
  /// opacity separately. The SDK may expand the saved appearance bounds without
  /// moving either endpoint.
  /// Identity, author, dates and review state must retain their empty defaults.
  /// Input is copied before queuing; returns a freshly queried SDK snapshot.
  /// Browser Web currently supports this operation; check the capability before
  /// calling on other backends. Read-back failure can follow an applied write;
  /// no transactional rollback is promised.
  /// **Since:** 3.3.0
  Future<CPDFDocumentAnnotation> createLine(CPDFLineAnnotation line) =>
      _createLine(line, arrow: false);

  /// Creates a solid arrow with no interior fill.
  /// Endpoints may use none or closedArrow, with at least one arrow.
  /// Uses the geometry, identity and opacity restrictions of [createLine].
  /// Browser Web only; check [CPDFDocumentOperation.createArrow] first.
  /// **Since:** 3.3.0
  Future<CPDFDocumentAnnotation> createArrow(CPDFLineAnnotation line) =>
      _createLine(line, arrow: true);

  Future<CPDFDocumentAnnotation> _createLine(CPDFLineAnnotation line,
      {required bool arrow}) {
    final copy = CPDFLineAnnotation.fromJson(line.toJson());
    return _session._run(
        arrow
            ? CPDFDocumentOperation.createArrow
            : CPDFDocumentOperation.createLine, () async {
      final rect = copy.rect;
      final points = copy.points;
      final endings = [copy.lineHeadType.name, copy.lineTailType.name];
      final validEndings = arrow
          ? endings.every(['none', 'closedArrow'].contains) &&
              endings.any((v) => v != 'none')
          : endings.every((v) => v == 'none');
      if (copy.type.name != (arrow ? 'arrow' : 'line') ||
          copy.page < 0 ||
          points == null ||
          points.length != 2 ||
          points.any((p) => p.length != 2 || p.any((v) => !v.isFinite)) ||
          (points[0][0] == points[1][0] && points[0][1] == points[1][1]) ||
          ![
            rect.left,
            rect.top,
            rect.right,
            rect.bottom,
            copy.borderWidth,
            copy.borderAlpha
          ].every((v) => v.isFinite) ||
          rect.right <= rect.left ||
          rect.bottom <= rect.top ||
          points.any((p) =>
              p[0] < rect.left ||
              p[0] > rect.right ||
              p[1] < rect.top ||
              p[1] > rect.bottom) ||
          copy.borderWidth <= 0 ||
          (copy.borderColor.toCompatArgb32() >> 24) != 255 ||
          copy.borderAlpha < 0 ||
          copy.borderAlpha > 255 ||
          copy.fillAlpha != 0 ||
          copy.dashGap != 0 ||
          !validEndings ||
          copy.uuid.isNotEmpty ||
          copy.title.isNotEmpty ||
          copy.createDate != null ||
          copy.modifyDate != null ||
          copy.markState.name != 'unmarked' ||
          copy.reviewState.name != 'none') {
        throw ArgumentError('Invalid line geometry, style or identity.');
      }
      return _session._issue(await _session._backend.createLine(copy));
    });
  }

  Future<CPDFDocumentAnnotation> _createShape(
      CPDFAnnotation shape, CPDFDocumentOperation operation) {
    final copy = CPDFAnnotationRegistry.fromJson(shape.toJson());
    final json = copy.toJson();
    return _session._run(operation, () async {
      final rect = copy.rect;
      final width = json['borderWidth'] as num;
      final borderAlpha = json['borderAlpha'] as num;
      final fillAlpha = json['fillAlpha'] as num;
      if (copy.page < 0 ||
          ![
            rect.left,
            rect.top,
            rect.right,
            rect.bottom,
            width,
            borderAlpha,
            fillAlpha
          ].every((value) => value.isFinite) ||
          rect.right <= rect.left ||
          rect.bottom <= rect.top ||
          width < 0 ||
          borderAlpha < 0 ||
          borderAlpha > 255 ||
          fillAlpha < 0 ||
          fillAlpha > 255 ||
          json['bordEffectType'] != 'solid' ||
          json['dashGap'] != 0 ||
          copy.title.isNotEmpty ||
          copy.createDate != null ||
          copy.modifyDate != null ||
          copy.uuid.isNotEmpty ||
          copy.markState.name != 'unmarked' ||
          copy.reviewState.name != 'none') {
        throw ArgumentError('Invalid shape geometry, style or identity.');
      }
      return _session._issue(await _session._backend.createShape(copy));
    });
  }

  /// Lists plain comment replies attached directly to [parent].
  /// Review/mark state records are excluded, including a review state of None.
  /// Web may use public XFDF export to recover state metadata omitted by SDK
  /// object getters. Export/parse failures are reported rather than silently
  /// exposing state records as editable comments; missing export capability
  /// makes reply operations unavailable. Empty plain comments remain comments.
  /// **Since:** 3.3.0
  Future<List<CPDFDocumentReply>> getReplies(CPDFDocumentAnnotation parent) =>
      _session._run(CPDFDocumentOperation.readReplies, () async {
        _session._requireIssued(parent);
        return List.unmodifiable((await _session._backend.getReplies(parent))
            .map((reply) => _session._issueReplyForParent(reply, parent)));
      });

  /// Adds a plain reply. [author] is a display name, not authentication.
  /// **Since:** 3.3.0
  Future<CPDFDocumentReply> addReply(
          CPDFDocumentAnnotation parent, String content,
          {String author = ''}) =>
      _session._run(CPDFDocumentOperation.createReply, () async {
        _session._requireIssued(parent);
        return _session._issueReplyForParent(
            await _session._backend.addReply(parent, content, author), parent);
      });

  /// Updates reply content, preserving its parent and author.
  /// **Since:** 3.3.0
  Future<CPDFDocumentReply> updateReply(
          CPDFDocumentReply reply, String content) =>
      _session._run(CPDFDocumentOperation.updateReply, () async {
        _session._requireReply(reply);
        final updated = await _session._backend.updateReply(reply, content);
        if (updated.id != reply.id ||
            updated.parentId != reply.parentId ||
            updated.pageIndex != reply.pageIndex) {
          throw const FormatException('Updated reply identity changed.');
        }
        return _session._issueReply(updated);
      });

  /// Deletes one plain reply, retaining its parent annotation.
  /// **Since:** 3.3.0
  Future<void> deleteReply(CPDFDocumentReply reply) =>
      _session._run(CPDFDocumentOperation.deleteReply, () async {
        _session._requireReply(reply);
        await _session._backend.deleteReply(reply);
        _session._replies[reply] = -1;
      });

  /// Updates a session-issued solid polygon's stroke and interior appearance.
  /// Browser Web only; check [CPDFDocumentOperation.updatePolygonStyle] first.
  /// Requires known vertices, positive finite borderWidth and finite alpha
  /// values in 0–255. Color alpha is ignored; use borderAlpha/fillAlpha.
  /// Zero fillAlpha removes the visible interior; its RGB may be normalized.
  /// Web requires public XFDF export to verify no-fill persistence when the
  /// SDK omits fill color but retains an older interior opacity.
  /// Re-queries before writing, verifies appearance and preserves vertex order,
  /// identity, page and contents. Returns an issued, refreshed handle.
  /// SDK 2.9.4 may quantize saved RGB by one channel level and expand bounds by
  /// stroke width. Rotated/cropped pages remain unverified. A failed readback
  /// may follow an applied write; no rollback is promised.
  /// **Since:** 3.3.0
  Future<CPDFDocumentAnnotation> updatePolygonStyle(
          CPDFDocumentAnnotation annotation, CPDFDocumentShapeStyle style) =>
      _session._run(CPDFDocumentOperation.updatePolygonStyle, () async {
        _session._requireIssued(annotation);
        if (annotation.annotation is! CPDFPolygonAnnotation ||
            ![style.borderWidth, style.borderAlpha, style.fillAlpha]
                .every((v) => v.isFinite) ||
            style.borderWidth <= 0 ||
            style.borderAlpha < 0 ||
            style.borderAlpha > 255 ||
            style.fillAlpha < 0 ||
            style.fillAlpha > 255) {
          throw ArgumentError(
              'A known solid polygon and valid appearance are required.');
        }
        return _session._issue(
            await _session._backend.updatePolygonStyle(annotation, style));
      });

  /// Updates an issued Ink handle's RGB, width and opacity, retaining strokes.
  /// Browser Web only; check [CPDFDocumentOperation.updateInkStyle] first.
  /// Re-queries before writing and verifies actual style, point order and contents.
  /// Rejects foreign/stale handles, unknown geometry and invalid style values.
  /// Returns the current SDK snapshot; SDK 2.9.4 rounds saved opacity to two
  /// decimal places and can expand bounds by half the new width on PDF reopen.
  /// A failed verification may follow an applied write; re-query before retrying.
  /// **Since:** 3.3.0
  Future<CPDFDocumentAnnotation> updateInkStyle(
          CPDFDocumentAnnotation annotation, CPDFDocumentInkStyle style) =>
      _session._run(CPDFDocumentOperation.updateInkStyle, () async {
        _session._requireIssued(annotation);
        if (annotation.annotation is! CPDFInkAnnotation ||
            (annotation.annotation as CPDFInkAnnotation).inkPath == null ||
            !style.width.isFinite ||
            style.width <= 0 ||
            !style.alpha.isFinite ||
            style.alpha < 0 ||
            style.alpha > 255) {
          throw ArgumentError(
              'Known Ink strokes and valid width/opacity are required.');
        }
        return _session
            ._issue(await _session._backend.updateInkStyle(annotation, style));
      });

  /// Updates a queried highlight, underline, strikeout or squiggly appearance.
  /// Browser Web only; check [CPDFDocumentOperation.updateMarkupStyle] first.
  /// Requires known quadrilateral geometry and a finite opacity in 0–255.
  /// Re-queries before writing, then verifies RGB/opacity and unchanged type,
  /// quadrilaterals and contents. It does not select text or change geometry.
  /// A failed verification may follow a partial SDK write; re-query before retrying.
  /// **Since:** 3.3.0
  Future<CPDFDocumentAnnotation> updateMarkupStyle(
          CPDFDocumentAnnotation annotation, CPDFDocumentMarkupStyle style) =>
      _session._run(CPDFDocumentOperation.updateMarkupStyle, () async {
        _session._requireIssued(annotation);
        if (annotation.annotation is! CPDFMarkupAnnotation ||
            (annotation.annotation as CPDFMarkupAnnotation).quadPoints ==
                null ||
            !style.alpha.isFinite ||
            style.alpha < 0 ||
            style.alpha > 255) {
          throw ArgumentError(
              'Known markup geometry and valid opacity are required.');
        }
        return _session._issue(
            await _session._backend.updateMarkupStyle(annotation, style));
      });

  /// Updates a queried unfilled solid line/arrow stroke and returns verified data.
  /// Browser Web only; check [CPDFDocumentOperation.updateLineStyle] first.
  /// Preserves endpoints, line endings, identity and contents; the SDK may expand
  /// appearance bounds. Does not change fill, dash pattern or geometry.
  /// Rejects foreign/stale handles, invalid width/opacity and unsupported models.
  /// A verification failure can follow an applied write; re-query before retrying.
  /// **Since:** 3.3.0
  Future<CPDFDocumentAnnotation> updateLineStyle(
          CPDFDocumentAnnotation annotation, CPDFDocumentLineStyle style) =>
      _session._run(CPDFDocumentOperation.updateLineStyle, () async {
        _session._requireIssued(annotation);
        final line = annotation.annotation;
        if (line is! CPDFLineAnnotation ||
            line.fillAlpha != 0 ||
            line.dashGap != 0 ||
            !style.width.isFinite ||
            style.width <= 0 ||
            !style.alpha.isFinite ||
            style.alpha < 0 ||
            style.alpha > 255) {
          throw ArgumentError(
              'Only solid lines and valid stroke values are supported.');
        }
        return _session
            ._issue(await _session._backend.updateLineStyle(annotation, style));
      });

  /// Updates solid rectangle/ellipse appearance while retaining identity/content.
  /// [annotation] must originate from this session. Other types and non-solid
  /// borders are rejected. Geometry and rotation are not changed.
  /// Returns refreshed SDK data; RGB may be quantized during PDF serialization.
  /// Throws [CPDFReaderException] for invalid styles, stale/foreign handles,
  /// missing APIs or permission failures.
  /// **Since:** 3.3.0
  Future<CPDFDocumentAnnotation> updateShapeStyle(
          CPDFDocumentAnnotation annotation, CPDFDocumentShapeStyle style) =>
      _session._run(CPDFDocumentOperation.updateShapeStyle, () async {
        _session._requireIssued(annotation);
        final json = annotation.annotation.toJson();
        if (!(annotation.annotation is CPDFSquareAnnotation ||
                annotation.annotation is CPDFCircleAnnotation) ||
            json['bordEffectType'] != 'solid' ||
            json['dashGap'] != 0 ||
            ![style.borderWidth, style.borderAlpha, style.fillAlpha]
                .every((v) => v.isFinite) ||
            style.borderWidth < 0 ||
            style.borderAlpha < 0 ||
            style.borderAlpha > 255 ||
            style.fillAlpha < 0 ||
            style.fillAlpha > 255) {
          throw ArgumentError(
              'Only solid shapes and valid appearance values are supported.');
        }
        return _session._issue(
            await _session._backend.updateShapeStyle(annotation, style));
      });

  /// Reads the current mark state for an annotation issued by this session.
  /// Android/iOS use the native state API; Web reads explicit XFDF state records.
  /// Web rejects absent, malformed or multiple same-model records rather than
  /// guessing a default or selecting an arbitrary author’s state.
  /// Marking is separate from review acceptance; this read does not request
  /// selection in the reader UI. State records are not plain comment replies.
  /// Throws [CPDFReaderException] for stale/foreign/deleted handles or missing
  /// backend capability.
  /// **Since:** 3.3.0
  Future<CPDFAnnotationMarkState> getMarkState(
          CPDFDocumentAnnotation annotation) =>
      _session._run(CPDFDocumentOperation.readAnnotationMarkState, () async {
        _session._requireIssued(annotation);
        return _session._backend.getMarkState(annotation);
      });

  /// Sets and reads back the annotation's current mark state.
  /// Requires annotation-write permission and a handle issued by this session.
  /// Returns the verified SDK state, not an echo of the requested value. A failed
  /// SDK write is not rolled back; query the current state before retrying.
  /// SDKs may create/update a mark-state reply, which is not a plain comment.
  /// This operation keeps the annotation's session handle valid and does not
  /// request a change to its review state. Web creates or updates an explicit
  /// state reply through public SDK methods and verifies its XFDF representation.
  /// The detached annotation snapshot is not rewritten; query fresh state/data.
  /// **Since:** 3.3.0
  Future<CPDFAnnotationMarkState> setMarkState(
          CPDFDocumentAnnotation annotation, CPDFAnnotationMarkState state) =>
      _session._run(CPDFDocumentOperation.updateAnnotationMarkState, () async {
        _session._requireIssued(annotation);
        return _session._backend.setMarkState(annotation, state);
      });

  /// Reads the current review state for an annotation issued by this session.
  /// Android/iOS use the native state API. Web reads explicit XFDF state records
  /// and rejects absent or ambiguous same-model records. State records are excluded
  /// from [getReplies], which returns editable plain comments only.
  /// Throws [CPDFReaderException] for stale/foreign/deleted handles or missing
  /// backend capability. This does not execute a review action in the UI.
  /// **Since:** 3.3.0
  Future<CPDFAnnotationReviewState> getReviewState(
          CPDFDocumentAnnotation annotation) =>
      _session._run(CPDFDocumentOperation.readAnnotationReviewState, () async {
        _session._requireIssued(annotation);
        return _session._backend.getReviewState(annotation);
      });

  /// Sets and reads back the annotation's current review state.
  /// Requires annotation-write permission and a handle issued by this session.
  /// [CPDFAnnotationReviewState.error] is a result sentinel, not a writable state;
  /// passing it fails with `invalid_argument` before dispatch. SDKs may create
  /// or update a review-state reply; those records are not plain comments.
  /// Returns actual verified state; a mismatch is reported as an operation
  /// failure rather than echoing the requested value. Web uses public state-reply
  /// methods and verifies XFDF; existing multiple review records are rejected.
  /// A failed SDK write is not rolled back; query the current state before retrying.
  /// This operation does not invalidate the annotation's session handle.
  /// The detached annotation snapshot is not rewritten; query fresh state/data.
  /// **Since:** 3.3.0
  Future<CPDFAnnotationReviewState> setReviewState(
          CPDFDocumentAnnotation annotation, CPDFAnnotationReviewState state) =>
      _session._run(CPDFDocumentOperation.updateAnnotationReviewState,
          () async {
        _session._requireIssued(annotation);
        if (state == CPDFAnnotationReviewState.error) {
          throw ArgumentError(
              'The error sentinel is not a writable review state.');
        }
        return _session._backend.setReviewState(annotation, state);
      });

  /// Updates [annotation]'s plain contents and returns a refreshed handle.
  /// [annotation] must be queried/created by this session and still exist.
  /// Only [content] is supplied as the caller's requested edit.
  /// Native adapters use contents-only updates instead of replaying snapshot
  /// styles. SDKs may still recalculate appearance bounds; the returned snapshot
  /// reports actual SDK values.
  /// **Since:** 3.3.0
  Future<CPDFDocumentAnnotation> updateContent(
          CPDFDocumentAnnotation annotation, String content) =>
      _session._run(CPDFDocumentOperation.updateAnnotationContent, () async {
        _session._requireIssued(annotation);
        return _session
            ._issue(await _session._backend.updateContent(annotation, content));
      });

  /// Deletes the SDK object selected by [annotation] and verifies its removal.
  /// On Web, imported names can repeat: another object with the same UUID may
  /// remain. The issued wrapper, not its UUID alone, selects the object.
  /// Reusing the deleted handle is rejected. Attached replies follow SDK rules.
  /// **Since:** 3.3.0
  Future<void> delete(CPDFDocumentAnnotation annotation) =>
      _session._run(CPDFDocumentOperation.deleteAnnotation, () async {
        _session._requireIssued(annotation);
        await _session._backend.deleteAnnotation(annotation);
        _session._issued[annotation] = -1;
      });
}

/// Field queries and validated value updates for one document generation.
/// Mutation support is backend-specific; editing a detached widget is not a write.
/// **Since:** 3.3.0
class CPDFDocumentFormManager {
  CPDFDocumentFormManager._(this._session);
  final CPDFDocumentSession _session;

  /// Reads detached field/widget data on [pageIndex] (zero-based).
  /// Rectangles use top-left page coordinates, normalized by the backend.
  /// Permission flags are nullable when unknown. This API does not write values.
  /// Throws [CPDFReaderException] for stale, unsupported or invalid operations.
  /// **Since:** 3.3.0
  Future<List<CPDFDocumentForm>> getPage(int pageIndex) =>
      _session._run(CPDFDocumentOperation.readForms, () async {
        if (pageIndex < 0) {
          throw ArgumentError.value(pageIndex, 'pageIndex');
        }
        return List.unmodifiable((await _session._backend.getForms(pageIndex))
            .map(_session._issueField));
      });

  /// Updates [field] using a value matching its widget type and returns refreshed data.
  /// The field must originate from this session; imports invalidate old handles.
  /// Current Native backends support text, checkbox/radio and single-choice values.
  /// Browser Web supports text, check/radio and single-choice public setters.
  /// Each field must provide its corresponding runtime accessor. Choice writes
  /// match both export and display values; duplicate identical options are
  /// ambiguous and rejected. A verified choice write can return a known value
  /// even when later source reads conservatively report unknown selections.
  /// SDK field read-only metadata may be unavailable; document permissions and
  /// reported field flags are checked, but unknown flags are not inferred.
  /// Signatures, push buttons and unknown types are not editable through this method.
  /// Re-queries before and after mutation; does not replace geometry or appearance.
  /// A verification failure may occur after the SDK changed data; re-query before
  /// retrying. No transactional rollback is promised.
  /// Read-only fields reported by the SDK are rejected, including a fresh Native
  /// permission check before mutation. This method does not enforce required or
  /// maximum-length rules: Native SDK 2.6.9 programmatic text writes can accept
  /// empty required values and text beyond the PDF's maximum length.
  /// A verified write means the requested value was read back, not that the field
  /// or document is valid for submission. Apply application validation separately.
  /// Multi-select and radio-group validation are not provided by this method.
  /// Negative choice indices fail before backend dispatch. Upper bounds are
  /// checked against freshly queried options, not the detached snapshot list.
  /// Throws [CPDFReaderException] for unsupported APIs/types, stale/foreign fields,
  /// invalid option indices, permissions or a value that the SDK did not apply.
  /// **Since:** 3.3.0
  Future<CPDFDocumentForm> updateValue(
          CPDFDocumentForm field, CPDFDocumentFormValue value) =>
      _session._run(CPDFDocumentOperation.updateFormValue, () async {
        if (_session._fields[field] != _session._annotationEpoch ||
            field.widget.uuid.isEmpty) {
          throw ArgumentError('Use a field returned by this session.');
        }
        if (field.isReadOnly == true) {
          throw CPDFReaderException(
              code: 'permission_denied',
              message: 'The field is read-only.',
              stage: 'document',
              platform: _session._backend.platform);
        }
        final type = field.widget.type.name;
        if (!['textField', 'checkBox', 'radioButton', 'listBox', 'comboBox']
            .contains(type)) {
          throw CPDFReaderException(
              code: 'capability_unavailable',
              message: 'Value updates are unavailable for this field type.',
              stage: 'document',
              platform: _session._backend.platform);
        }
        final matches = switch (value) {
          CPDFDocumentTextValue() => type == 'textField',
          CPDFDocumentCheckValue() =>
            type == 'checkBox' || type == 'radioButton',
          CPDFDocumentChoiceValue() => type == 'listBox' || type == 'comboBox',
        };
        if (!matches) {
          throw ArgumentError('Value does not match this editable field type.');
        }
        if (value is CPDFDocumentChoiceValue && value.index < 0) {
          throw ArgumentError('Selection index must be nonnegative.');
        }
        final updated = await _session._backend.updateFormValue(field, value);
        if (updated.widget.uuid != field.widget.uuid ||
            updated.widget.page != field.widget.page ||
            updated.rawType != field.rawType) {
          throw const FormatException(
              'Field identity changed during value update.');
        }
        return _session._issueField(updated);
      });
}

/// UTF-8 XFDF exchange, distinct for annotations and forms.
///
/// Merge/overwrite and duplicate-ID semantics are owned by the SDK. This API
/// does not invent a conflict policy or guarantee all platform-specific fields.
/// **Since:** 3.3.0
class CPDFDocumentXfdfManager {
  CPDFDocumentXfdfManager._(this._session);
  final CPDFDocumentSession _session;

  /// Exports nonempty XFDF text: annotations by default, forms if [forms] is true.
  /// Nonempty output is not proof of complete field-value preservation.
  /// Native SDK 2.6.9 exports an empty value for the verified multi-select list
  /// fixture, despite retaining its selections in PDF export. Multi-select form
  /// XFDF exchange is therefore not validated; verify PDF output separately.
  /// The SDK controls included elements; no page/object filtering is implied.
  /// Browser Web requires well-formed XML with an xfdf root in the standard
  /// XFDF namespace (or no namespace). This is not full schema/value validation;
  /// malformed SDK text fails with invalid_result and does not expire handles.
  /// Throws [CPDFReaderException] on missing APIs or malformed output.
  /// **Since:** 3.3.0
  Future<String> export({bool forms = false}) => _session._run(
        forms
            ? CPDFDocumentOperation.exportFormXfdf
            : CPDFDocumentOperation.exportAnnotationXfdf,
        () async {
          final text = await _session._backend.exportXfdf(forms: forms);
          if (text.trim().isEmpty) {
            throw const FormatException('The exported XFDF is empty.');
          }
          return text;
        },
      );

  /// Imports [text] into annotations, or into fields when [forms] is true.
  /// Web form import is currently unavailable: the verified 2.9.4 runtime
  /// exposes the method but does not reliably complete either XFDF dialect.
  /// It fails with `capability_unavailable` before dispatch and retains handles.
  /// Merge/overwrite and duplicate IDs follow SDK rules; this is not atomic.
  /// Once backend import execution starts, old annotation, reply and field
  /// handles expire on success or failure: partial mutation cannot be ruled out.
  /// Web requires public XFDF export and verifies imported annotation records
  /// by exported type/page and nonempty supplied name. An explicit unique, same-namespace
  /// plain-text contents element is also compared, including XML entities.
  /// Exported omission of all contents elements represents empty plain text;
  /// rich/structured contents are never inferred as empty.
  /// Missing/mismatched records fail with operation_failed after dispatch;
  /// cause is an immutable list of maps with type, pageIndex, name (null for
  /// unnamed input), and hasPlainContents=true when text comparison was requested.
  /// These mismatch diagnostics omit the document text. Each exported record satisfies at most
  /// one requested record; overlapping constraints may reassign prior matches.
  /// Partial writes are not rolled back. This does not verify rich/ambiguous
  /// contents, other attributes, or whether an already matching record changed.
  /// An SDK that renames a supplied identity can fail verification even if it
  /// applied data; query fresh data before retrying. No type allowlist is imposed.
  /// Web data containers (annots/widgets/fields) must be direct root children;
  /// misplaced containers fail preflight without calling the import API.
  /// Empty input and backend preflight failures detected before dispatch retain
  /// handles. [CPDFDocumentSession.handleRevision] lets callers distinguish
  /// preflight rejection from completed/failed dispatch. Native SDK parse
  /// failures can occur after dispatch.
  /// Empty input fails with `invalid_argument`; permission/parse failures are
  /// reported as [CPDFReaderException] with the underlying cause when available.
  /// **Since:** 3.3.0
  Future<void> import(String text, {bool forms = false}) => _session._run(
        forms
            ? CPDFDocumentOperation.importFormXfdf
            : CPDFDocumentOperation.importAnnotationXfdf,
        () async {
          if (text.trim().isEmpty) {
            throw ArgumentError('XFDF must not be empty.');
          }
          await _session._backend.prepareXfdfImport(text, forms: forms);
          try {
            await _session._backend.importXfdf(text, forms: forms);
          } finally {
            // SDK failures may happen after partial mutation or ID replacement.
            _session._annotationEpoch++;
          }
        },
      );
}
