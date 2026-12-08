//
//  CPDFDocumentPlugin.swift
//  compdfkit_flutter
//  Copyright © 2014-2026 PDF Technologies, Inc. All Rights Reserved.
//
//  THIS SOURCE CODE AND ANY ACCOMPANYING DOCUMENTATION ARE PROTECTED BY INTERNATIONAL COPYRIGHT LAW
//  AND MAY NOT BE RESOLD OR REDISTRIBUTED. USAGE IS BOUND TO THE ComPDFKit LICENSE AGREEMENT.
//  UNAUTHORIZED REPRODUCTION OR DISTRIBUTION IS SUBJECT TO CIVIL AND CRIMINAL PENALTIES.
//  This notice may not be removed from this file.

import Foundation

class CPDFConstants {
    
    static let openDocument = "open_document"
    
    static let getFileName = "get_file_name"
    
    static let isEncrypted = "is_encrypted"
    
    static let isImageDoc = "is_image_doc"
    
    static let getPermissions = "get_permissions"
    
    static let checkOwnerUnlocked = "check_owner_unlocked"
    
    static let checkOwnerPassword = "check_owner_password"
    
    static let hasChange = "has_change"
    
    static let close = "close"

    static let importAnnotations = "import_annotations"
    
    static let exportAnnotations = "export_annotations"
    
    static let removeAllAnnotations = "remove_all_annotations"
    
    static let getPageCount = "get_page_count"
    
    static let save = "save"
    
    static let setScale = "set_scale"
    
    static let getScale = "get_scale"
    
    static let setReadBackgroundColor = "set_read_background_color"
    
    static let getReadBackgroundColor = "get_read_background_color"
    
    static let setFromFieldHighlight = "set_form_field_highlight"
    
    static let isFromFieldHighlight = "is_form_field_highlight"
    
    static let setLinkHighlight = "set_link_highlight"
    
    static let isLinkHighlight = "is_link_highlight"
    
    static let setVerticalMode = "set_vertical_mode"

    static let isVerticalMode = "is_vertical_mode"
    
    static let setPageSpacing = "set_page_spacing"
    
    static let setMargin = "set_margin"
    
    static let setContinueMode = "set_continue_mode"
    
    static let isContinueMode = "is_continue_mode"
    
    static let setDoublePageMode = "set_double_page_mode"
    
    static let isDoublePageMode = "is_double_page_mode"
    
    static let setCoverPageMode = "set_cover_page_mode"
    
    static let isCoverPageMode = "is_cover_page_mode"
    
    static let setCropMode = "set_crop_mode"
    
    static let isCropMode = "is_crop_mode"
    
    static let setDisplayPageIndex = "set_display_page_index"
    
    static let getCurrentPageIndex = "get_current_page_index"
    
    static let dismissContextMenu = "dismiss_context_menu"

    static let clearDisplayRect = "clear_display_rect"

    static let set_preview_mode = "set_preview_mode"
    
    static let get_preview_mode = "get_preview_mode"
    
    static let showThumbnailView = "show_thumbnail_view"
    
    static let showBotaView = "show_bota_view"
    
    static let showAddWatermarkView = "show_add_watermark_view"
    
    static let showSecurityView = "show_security_view"
    
    static let showDisplaySettingsView = "show_display_settings_view"

    static let showDocumentInfoView = "show_document_info_view"
    static let generatePkcs12Certificate = "generate_pkcs12_certificate"
    static let checkPkcs12CertificatePassword = "check_pkcs12_certificate_password"
    static let loadPkcs12Certificate = "load_pkcs12_certificate"
    static let configureTrustedCertificateDirectories = "configure_trusted_certificate_directories"
    static let addTrustedCertificate = "add_trusted_certificate"
    static let getDigitalSignatures = "get_digital_signatures"
    static let verifyDigitalSignatureDocument = "verify_digital_signature"
    static let writeSignature = "write_signature"
    static let getLtvReadiness = "get_ltv_readiness"
    static let addSignatureLtv = "add_signature_ltv"
    
    static let enterSnipMode = "enter_snip_mode"
    
    static let exitSnipMode = "exit_snip_mode"
    
    static let saveAs = "save_as"
    
    static let print = "print"
    
    static let removePassword = "remove_password"
    
    static let setPassword = "set_password"
    
    static let getEncryptAlgorithm = "get_encrypt_algorithm"

    static let getHeaderFooter = "get_header_footer"
    static let updateHeaderFooter = "update_header_footer"
    static let clearHeaderFooter = "clear_header_footer"
    static let getPdfStandardType = "get_pdf_standard_type"
    static let convertToPdfStandard = "convert_to_pdf_standard"
    static let getOptimizeOptions = "get_optimize_options"
    static let optimizeDocumentToFile = "optimize_document_to_file"
    static let cancelOptimize = "cancel_optimize"
    /// Native to Dart callback carrying the index of the page being optimized.
    static let onOptimizeProgress = "on_optimize_progress"
    static let getBates = "get_bates"
    static let updateBates = "update_bates"
    static let clearBates = "clear_bates"
    static let getBackground = "get_background"
    static let updateBackground = "update_background"
    static let clearBackground = "clear_background"
    
    static let createWatermark = "create_watermark"
    
    static let removeAllWatermark = "remove_all_watermarks"
    static let getWatermarkCount = "get_watermark_count"
    static let getWatermark = "get_watermark"
    static let getWatermarks = "get_watermarks"
    static let updateWatermark = "update_watermark"
    static let removeWatermark = "remove_watermark"

    static let importWidgets = "import_widgets"
    
    static let exportWidgets = "export_widgets"
    
    static let flattenAllPages = "flatten_all_pages"
    
    static let importDocument = "import_document"
    
    static let insertBlankPage = "insert_blank_page"
    
    static let splitDocumentPages = "split_document_pages"

    static let extractImages = "extract_images"
    
    static let getDocumentPath = "get_document_path"
    
    static let removeAnnotation = "remove_annotation"
    
    static let removeWidget = "remove_widget"
    
    static let reloadPages = "reload_pages"
    
    static let getAnnotations = "get_annotations"
    static let addAnnotationReply = "add_annotation_reply"
    static let getAnnotationReplies = "get_annotation_replies"
    static let updateAnnotationReply = "update_annotation_reply"
    static let removeAnnotationReply = "remove_annotation_reply"
    static let removeAllAnnotationReplies = "remove_all_annotation_replies"
    static let setAnnotationMarkState = "set_annotation_mark_state"
    static let getAnnotationMarkState = "get_annotation_mark_state"
    static let setAnnotationReviewState = "set_annotation_review_state"
    static let getAnnotationReviewState = "get_annotation_review_state"
    
    static let getWidgets = "get_widgets"

    static let showTextSearchView = "show_text_search_view"

    static let hideTextSearchView = "hide_text_search_view"

    static let annotationRedo = "annotation_redo"
    static let annotationUndo = "annotation_undo"

    static let setAnnotationMode = "set_annotation_mode"
    static let getAnnotationMode = "get_annotation_mode"
    static let annotationCanRedo = "annotation_can_redo"
    static let annotationCanUndo = "annotation_can_undo"
    
    static let saveCurrentInk = "save_current_ink"
    static let saveCurrentPencil = "save_current_pencil"

    static let changeEditType = "change_edit_type";
    static let contentEditorCanRedo = "content_editor_can_redo";
    static let contentEditorCanUndo = "content_editor_can_undo";
    static let contentEditorRedo = "content_editor_redo";
    static let contentEditorUndo = "content_editor_undo";

    static let setFormMode = "set_form_creation_mode"
    static let getFormMode = "get_form_creation_mode"

    static let verifyDigitalSignature = "verify_digital_signature_status"
    static let hideDigitalSignature = "hide_digital_sign_status_view"

    static let setWidgetBackgroundColor = "set_widget_background_color"
    
    static let getDocumentInfo = "get_document_info"
    static let getMajorVersion = "get_major_version"
    static let getMinorVersion = "get_minor_version"
    static let getReVision = "get_re_version"
    static let getPermissionsInfo = "get_permissions_info"
    static let isLocked = "is_locked"
    
    static let searchText = "search_text"
    static let searchTextSelection = "search_text_selection"
    static let searchTextClear = "search_text_clear"
    static let getSearchText = "get_search_text"
    static let getPageText = "get_page_text"
    static let getPageTextInRect = "get_page_text_in_rect"
    static let getPageTextLines = "get_page_text_lines"
    
    static let getOutlineRoot = "get_outline_root"
    static let newOutlineRoot = "new_outline_root"
    static let addOutline = "add_outline"
    static let removeOutline = "remove_outline"
    static let updateOutline = "update_outline"
    static let moveToOutline = "move_to_outline"
    
    static let hasBookmark = "has_bookmark"
    static let getBookmark = "get_bookmarks"
    static let addBookmark = "add_bookmark"
    static let removeBookmark = "remove_bookmark"
    static let updateBookmark = "update_bookmark"
    
    static let getPageSize = "get_page_size"
    static let getPageCoordinateSpace = "get_page_coordinate_space"
    static let renderPage = "render_page"
    static let renderAnnotationAppearance = "render_annotation_appearance"
    static let insertPageWithImagePath = "insert_page_with_image_path"
    static let copyPage = "copy_page"
    static let getPageRotaion = "get_page_rotation"
    static let setPageRotation = "set_page_rotation"
    static let removePages = "remove_pages"
    static let movePage = "move_page"
    
    static let getDefaultAnnotAttr = "get_default_annotation_attr"
    static let setDefaultAnnotAttr = "set_default_annotation_attr"
    static let getDefaultWidgetAttr = "get_default_widget_attr"
    static let setDefaultWidgetAttr = "set_default_widget_attr"
    
    static let showDefaultAnnotPropertiesView = "show_default_annotation_properties_view"
    static let showAnnotPropertiesView = "show_annotation_properties_view"
    static let showWidgetPropertiesView = "show_widget_properties_view"
    static let showEditAreaPropertiesView = "show_edit_area_properties_view"
    static let prepareNextSignature = "prepare_next_signature"
    static let prepareNextStamp = "prepare_next_stamp"
    static let prepareNextImage = "prepare_next_image"
    static let prepareNextLink = "prepare_next_link"
    static let updateEventSubscription = "update_event_subscription"
    
    static let updateAnnotation = "update_annotation"
    static let applyRedaction = "apply_redaction"
    static let applyRedactions = "apply_redactions"
    static let updateWidget = "update_widget"
    static let addWidgetImageSignature = "add_widget_image_signature"
    
    static let annotationsVisible = "annotations_visible"
    static let isAnnotationsVisible = "is_annotations_visible"
    
    static let removeEditArea = "remove_edit_area"
    
    static let addAnnotations = "add_annotations"
    static let addWidgets = "add_widgets"

    // Reader event names emitted to Flutter. Must match
    // lib/widgets/cpdf_reader_events.dart (CPDFReaderEventNames).
    static let eventInterceptAnnotationAction = "onInterceptAnnotationAction"
    static let eventInterceptWidgetAction = "onInterceptWidgetAction"

    // Signature, certificate, timestamp and LTV error codes. Must match
    // lib/signature/cpdf_signature_rules.dart (CPDFSignatureErrorCode).
    static let errorCodeInvalidDocument = "invalid_document"
    static let errorCodeOwnerPermissionRequired = "owner_permission_required"
    static let errorCodeCertificateNotFound = "certificate_not_found"
    static let errorCodeInvalidCertificatePassword = "invalid_certificate_password"
    static let errorCodeCertificateNotTrusted = "certificate_not_trusted"
    static let errorCodeSignatureWidgetNotFound = "signature_widget_not_found"
    static let errorCodeSignatureVerificationFailed = "signature_verification_failed"
    static let errorCodeSignatureTimestampFailed = "signature_timestamp_failed"
    static let errorCodeLtvReadinessFailed = "ltv_readiness_failed"
    static let errorCodeLtvOutputInvalid = "ltv_output_invalid"
    static let errorCodeInvalidCertificateRequest = "INVALID_CERTIFICATE_REQUEST"
    static let errorCodeUnsupportedCertificateDirectoryConfiguration = "UNSUPPORTED_CERTIFICATE_DIRECTORY_CONFIGURATION"

}
