/*
 * Copyright © 2014-2026 PDF Technologies, Inc. All Rights Reserved.
 *
 * THIS SOURCE CODE AND ANY ACCOMPANYING DOCUMENTATION ARE PROTECTED BY INTERNATIONAL COPYRIGHT LAW
 * AND MAY NOT BE RESOLD OR REDISTRIBUTED. USAGE IS BOUND TO THE ComPDFKit LICENSE AGREEMENT.
 * UNAUTHORIZED REPRODUCTION OR DISTRIBUTION IS SUBJECT TO CIVIL AND CRIMINAL PENALTIES.
 * This notice may not be removed from this file.
 *
 */

package com.compdfkit.flutter.compdfkit_flutter.constants;

public class CPDFConstants {

  public static class ChannelMethod {

    /**
     * Offline SDK authentication method.
     */
    public static final String INIT_SDK = "init_sdk";

    /**
     * Online SDK authentication method.
     */
    public static final String INIT_SDK_KEYS = "init_sdk_keys";

    public static final String INIT_SDK_WITH_PATH = "init_sdk_with_path";

    /**
     * Get ComPDFKit SDK Version Code
     * Example: 2.0.0
     */
    public static final String SDK_VERSION_CODE = "sdk_version_code";

    public static final String SDK_BUILD_TAG = "sdk_build_tag";

    public static final String OPEN_DOCUMENT = "open_document";
    public static final String GET_HEADER_FOOTER = "get_header_footer";
    public static final String UPDATE_HEADER_FOOTER = "update_header_footer";
    public static final String CLEAR_HEADER_FOOTER = "clear_header_footer";
    public static final String GET_PDF_STANDARD_TYPE = "get_pdf_standard_type";
    public static final String CONVERT_TO_PDF_STANDARD = "convert_to_pdf_standard";
    public static final String GET_OPTIMIZE_OPTIONS = "get_optimize_options";
    public static final String OPTIMIZE_DOCUMENT_TO_FILE = "optimize_document_to_file";
    public static final String CANCEL_OPTIMIZE = "cancel_optimize";
    /** Native to Dart callback carrying the index of the page being optimized. */
    public static final String ON_OPTIMIZE_PROGRESS = "on_optimize_progress";
    public static final String GET_BATES = "get_bates";
    public static final String UPDATE_BATES = "update_bates";
    public static final String CLEAR_BATES = "clear_bates";
    public static final String GET_BACKGROUND = "get_background";
    public static final String UPDATE_BACKGROUND = "update_background";
    public static final String CLEAR_BACKGROUND = "clear_background";

    public static final String GET_TEMP_DIRECTORY = "get_temporary_directory";
    public static final String REMOVE_SIGN_FILE_LIST = "remove_sign_file_list";

    public static final String PICK_FILE = "pick_file";

    public static final String SAVE = "save";

    public static final String SET_SCALE = "set_scale";

    public static final String GET_SCALE = "get_scale";

    public static final String SET_CAN_SCALE = "set_can_scale";

    public static final String SET_READ_BACKGROUND_COLOR = "set_read_background_color";
    public static final String GET_READ_BACKGROUND_COLOR = "get_read_background_color";

    public static final String SET_FORM_FIELD_HIGHLIGHT = "set_form_field_highlight";

    public static final String IS_FORM_FIELD_HIGHLIGHT = "is_form_field_highlight";

    public static final String SET_LINK_HIGHLIGHT = "set_link_highlight";
    public static final String IS_LINK_HIGHLIGHT = "is_link_highlight";

    public static final String SET_VERTICAL_MODE = "set_vertical_mode";

    public static final String IS_VERTICAL_MODE = "is_vertical_mode";

    public static final String SET_MARGIN = "set_margin";

    public static final String SET_PAGE_SPACING = "set_page_spacing";

    public static final String SET_CONTINUE_MODE = "set_continue_mode";

    public static final String IS_CONTINUE_MODE = "is_continue_mode";

    public static final String SET_DOUBLE_PAGE_MODE = "set_double_page_mode";

    public static final String IS_DOUBLE_PAGE_MODE = "is_double_page_mode";

    public static final String SET_CROP_MODE = "set_crop_mode";

    public static final String IS_CROP_MODE = "is_crop_mode";

    public static final String SET_DISPLAY_PAGE_INDEX = "set_display_page_index";

    public static final String GET_CURRENT_PAGE_INDEX = "get_current_page_index";

    public static final String SET_PAGE_SAME_WIDTH = "set_page_same_width";

    public static final String IS_PAGE_IN_SCREEN = "is_page_in_screen";

    public static final String SET_FIXED_SCROLL = "set_fixed_scroll";

    public static final String SET_COVER_PAGE_MODE = "set_cover_page_mode";

    public static final String IS_COVER_PAGE_MODE = "is_cover_page_mode";

    public static final String GET_PAGE_SIZE = "get_page_size";
    public static final String GET_PAGE_COORDINATE_SPACE = "get_page_coordinate_space";

    public static final String GET_FILE_NAME = "get_file_name";

    public static final String IS_ENCRYPTED = "is_encrypted";

    public static final String IS_IMAGE_DOC = "is_image_doc";

    public static final String GET_PERMISSIONS = "get_permissions";

    public static final String CHECK_OWNER_UNLOCKED = "check_owner_unlocked";

    public static final String CHECK_OWNER_PASSWORD = "check_owner_password";

    public static final String CLOSE = "close";

    public static final String HAS_CHANGE = "has_change";

    public static final String IMPORT_ANNOTATIONS = "import_annotations";

    public static final String EXPORT_ANNOTATIONS = "export_annotations";

    public static final String REMOVE_ALL_ANNOTATIONS = "remove_all_annotations";

    public static final String GET_PAGE_COUNT = "get_page_count";

    public static final String SET_PREVIEW_MODE = "set_preview_mode";

    public static final String GET_PREVIEW_MODE = "get_preview_mode";

    public static final String SHOW_THUMBNAIL_VIEW = "show_thumbnail_view";

    public static final String SHOW_BOTA_VIEW = "show_bota_view";

    public static final String SHOW_ADD_WATERMARK_VIEW = "show_add_watermark_view";

    public static final String SHOW_SECURITY_VIEW = "show_security_view";

    public static final String SHOW_DISPLAY_SETTINGS_VIEW = "show_display_settings_view";

    public static final String SHOW_DOCUMENT_INFO_VIEW = "show_document_info_view";

    public static final String ENTER_SNIP_MODE = "enter_snip_mode";

    public static final String EXIT_SNIP_MODE = "exit_snip_mode";

    public static final String SET_SECURITY_INFO = "set_security_info";

    public static final String SAVE_AS = "save_as";

    public static final String PRINT = "print";

    public static final String CREATE_URI = "create_uri";
    public static final String SET_USER_PASSWORD = "set_user_password";
    public static final String REMOVE_PASSWORD = "remove_password";
    public static final String SET_PASSWORD = "set_password";
    public static final String CREATE_WATERMARK = "create_watermark";
    public static final String REMOVE_ALL_WATERMARKS = "remove_all_watermarks";
    public static final String GET_WATERMARK_COUNT = "get_watermark_count";
    public static final String GET_WATERMARK = "get_watermark";
    public static final String GET_WATERMARKS = "get_watermarks";
    public static final String UPDATE_WATERMARK = "update_watermark";
    public static final String REMOVE_WATERMARK = "remove_watermark";
    public static final String GET_ENCRYPT_ALGORITHM = "get_encrypt_algorithm";
    public static final String SET_IMPORT_FONT_DIRECTORY = "set_import_font_directory";
    public static final String UPDATE_IMPORT_FONT_DIRECTORY = "update_import_font_directory";
    public static final String CREATE_DOCUMENT_PLUGIN = "create_document_plugin";
    public static final String CREATE_DOCUMENT = "create_document";
    public static final String IMPORT_WIDGETS = "import_widgets";
    public static final String EXPORT_WIDGETS = "export_widgets";
    public static final String FLATTEN_ALL_PAGES = "flatten_all_pages";
    public static final String IMPORT_DOCUMENT = "import_document";
    public static final String INSERT_BLANK_PAGE = "insert_blank_page";
    public static final String SPLIT_DOCUMENT_PAGES = "split_document_pages";
    public static final String EXTRACT_IMAGES = "extract_images";
    public static final String GET_ANNOTATIONS = "get_annotations";
    public static final String ADD_ANNOTATION_REPLY = "add_annotation_reply";
    public static final String GET_ANNOTATION_REPLIES = "get_annotation_replies";
    public static final String UPDATE_ANNOTATION_REPLY = "update_annotation_reply";
    public static final String REMOVE_ANNOTATION_REPLY = "remove_annotation_reply";
    public static final String REMOVE_ALL_ANNOTATION_REPLIES = "remove_all_annotation_replies";
    public static final String SET_ANNOTATION_MARK_STATE = "set_annotation_mark_state";
    public static final String GET_ANNOTATION_MARK_STATE = "get_annotation_mark_state";
    public static final String SET_ANNOTATION_REVIEW_STATE = "set_annotation_review_state";
    public static final String GET_ANNOTATION_REVIEW_STATE = "get_annotation_review_state";
    public static final String RENDER_ANNOTATION_APPEARANCE = "render_annotation_appearance";
    public static final String GET_WIDGETS = "get_widgets";

    public static final String RELOAD_PAGES = "reload_pages";
    public static final String RELOAD_PAGES_2 = "reload_pages_2";

    public static final String GET_DOCUMENT_PATH = "get_document_path";

    public static final String REMOVE_ANNOTATION = "remove_annotation";
    public static final String REMOVE_WIDGET = "remove_widget";

    public static final String SET_ANNOTATION_MODE = "set_annotation_mode";

    public static final String GET_ANNOTATION_MODE = "get_annotation_mode";
    public static final String ANNOTATION_CAN_UNDO = "annotation_can_undo";
    public static final String ANNOTATION_CAN_REDO = "annotation_can_redo";
    public static final String ANNOTATION_UNDO = "annotation_undo";
    public static final String ANNOTATION_REDO = "annotation_redo";
    public static final String GET_OUTLINE_ROOT = "get_outline_root";
    public static final String NEW_OUTLINE_ROOT = "new_outline_root";
    public static final String ADD_OUTLINE = "add_outline";
    public static final String REMOVE_OUTLINE = "remove_outline";
    public static final String UPDATE_OUTLINE = "update_outline";
    public static final String MOVE_TO_OUTLINE = "move_to_outline";
    public static final String HAS_BOOKMARK = "has_bookmark";
    public static final String GET_BOOKMARKS = "get_bookmarks";
    public static final String REMOVE_BOOKMARK = "remove_bookmark";
    public static final String ADD_BOOKMARK = "add_bookmark";
    public static final String UPDATE_BOOKMARK = "update_bookmark";
    public static final String RENDER_PAGE = "render_page";
    public static final String SET_WIDGET_BACKGROUND_COLOR = "set_widget_background_color";

    public static final String INSERT_IMAGE_WITH_PATH = "insert_page_with_image_path";
    public static final String COPY_PAGE = "copy_page";
    public static final String GET_PAGE_ROTATION = "get_page_rotation";
    public static final String SET_PAGE_ROTATION = "set_page_rotation";
    public static final String REMOVE_PAGES = "remove_pages";
    public static final String MOVE_PAGE = "move_page";
    public static final String GET_DOCUMENT_INFO = "get_document_info";
    public static final String GET_MAJOR_VERSION = "get_major_version";
    public static final String GET_MINOR_VERSION = "get_minor_version";
    public static final String GET_PERMISSIONS_INFO = "get_permissions_info";
    public static final String IS_LOCKED = "is_locked";
    public static final String SEARCH_TEXT = "search_text";
    public static final String SEARCH_TEXT_SELECTION = "search_text_selection";
    public static final String SEARCH_TEXT_CLEAR = "search_text_clear";
    public static final String GET_SEARCH_TEXT = "get_search_text";
    public static final String GET_PAGE_TEXT = "get_page_text";
    public static final String GET_PAGE_TEXT_IN_RECT = "get_page_text_in_rect";
    public static final String GET_PAGE_TEXT_LINES = "get_page_text_lines";
    public static final String GET_DEFAULT_ANNOTATION_ATTR = "get_default_annotation_attr";
    public static final String SET_DEFAULT_ANNOTATION_ATTR = "set_default_annotation_attr";
    public static final String GET_DEFAULT_WIDGET_ATTR = "get_default_widget_attr";
    public static final String SET_DEFAULT_WIDGET_ATTR = "set_default_widget_attr";
    public static final String CHANGE_EDIT_TYPE = "change_edit_type";
    public static final String CONTENT_EDITOR_CAN_REDO = "content_editor_can_redo";
    public static final String CONTENT_EDITOR_CAN_UNDO = "content_editor_can_undo";
    public static final String CONTENT_EDITOR_REDO = "content_editor_redo";
    public static final String CONTENT_EDITOR_UNDO = "content_editor_undo";
    public static final String SET_FORM_CREATION_MODE = "set_form_creation_mode";
    public static final String GET_FORM_CREATION_MODE = "get_form_creation_mode";
    public static final String VERIFY_DIGITAL_SIGNATURE_STATUS = "verify_digital_signature_status";
    public static final String HIDE_DIGITAL_SIGNATURE_STATUS_VIEW = "hide_digital_sign_status_view";

    public static final String CLEAR_DISPLAY_RECT = "clear_display_rect";
    public static final String DISMISS_CONTEXT_MENU = "dismiss_context_menu";
    public static final String SHOW_TEXT_SEARCH_VIEW = "show_text_search_view";
    public static final String HIDE_TEXT_SEARCH_VIEW = "hide_text_search_view";
    public static final String SAVE_CURRENT_INK = "save_current_ink";

    public static final String UPDATE_ANNOTATION = "update_annotation";
    public static final String APPLY_REDACTION = "apply_redaction";
    public static final String APPLY_REDACTIONS = "apply_redactions";
    public static final String GET_FONTS = "get_fonts";
    public static final String GENERATE_PKCS12_CERTIFICATE = "generate_pkcs12_certificate";
    public static final String CHECK_PKCS12_CERTIFICATE_PASSWORD = "check_pkcs12_certificate_password";
    public static final String LOAD_PKCS12_CERTIFICATE = "load_pkcs12_certificate";
    public static final String CONFIGURE_TRUSTED_CERTIFICATE_DIRECTORIES = "configure_trusted_certificate_directories";
    public static final String ADD_TRUSTED_CERTIFICATE = "add_trusted_certificate";
    public static final String GET_DIGITAL_SIGNATURES = "get_digital_signatures";
    public static final String VERIFY_DIGITAL_SIGNATURE = "verify_digital_signature";
    public static final String WRITE_SIGNATURE = "write_signature";
    public static final String GET_LTV_READINESS = "get_ltv_readiness";
    public static final String ADD_SIGNATURE_LTV = "add_signature_ltv";
    public static final String ANNOTATIONS_VISIBLE = "annotations_visible";
    public static final String IS_ANNOTATIONS_VISIBLE = "is_annotations_visible";

    public static final String SHOW_DEFAULT_ANNOTATION_PROPERTIES_VIEW = "show_default_annotation_properties_view";
    public static final String SHOW_ANNOTATION_PROPERTIES_VIEW = "show_annotation_properties_view";
    public static final String SHOW_WIDGET_PROPERTIES_VIEW = "show_widget_properties_view";
    public static final String SHOW_EDIT_AREA_PROPERTIES_VIEW = "show_edit_area_properties_view";
    public static final String PREPARE_NEXT_SIGNATURE = "prepare_next_signature";
    public static final String PREPARE_NEXT_IMAGE = "prepare_next_image";
    public static final String PREPARE_NEXT_STAMP = "prepare_next_stamp";
    public static final String PREPARE_NEXT_LINK = "prepare_next_link";
    public static final String UPDATE_EVENT_SUBSCRIPTION = "update_event_subscription";
    public static final String UPDATE_WIDGET = "update_widget";
    public static final String ADD_WIDGET_IMAGE_SIGNATURE = "add_widget_image_signature";
    public static final String REMOVE_EDIT_AREA = "remove_edit_area";
    public static final String ADD_ANNOTATIONS = "add_annotations";
    public static final String ADD_WIDGETS = "add_widgets";
    public static final String CREATE_NEW_TEXT_AREA = "create_new_text_area";
    public static final String CREATE_NEW_IMAGE_AREA = "create_new_image_area";
  }

  /**
   * Reader event names emitted to Flutter. Must match
   * lib/widgets/cpdf_reader_events.dart (CPDFReaderEventNames).
   */
  public static class ViewerEvent {
    public static final String INTERCEPT_ANNOTATION_ACTION = "onInterceptAnnotationAction";
    public static final String INTERCEPT_WIDGET_ACTION = "onInterceptWidgetAction";
  }

  /**
   * Signature, certificate, timestamp and LTV error codes. Must match
   * lib/signature/cpdf_signature_rules.dart (CPDFSignatureErrorCode).
   */
  public static class SignatureErrorCode {
    public static final String INVALID_DOCUMENT = "invalid_document";
    public static final String OWNER_PERMISSION_REQUIRED = "owner_permission_required";
    public static final String CERTIFICATE_NOT_FOUND = "certificate_not_found";
    public static final String INVALID_CERTIFICATE_PASSWORD = "invalid_certificate_password";
    public static final String CERTIFICATE_NOT_TRUSTED = "certificate_not_trusted";
    public static final String SIGNATURE_WIDGET_NOT_FOUND = "signature_widget_not_found";
    public static final String SIGNATURE_VERIFICATION_FAILED = "signature_verification_failed";
    public static final String SIGNATURE_TIMESTAMP_FAILED = "signature_timestamp_failed";
    public static final String LTV_READINESS_FAILED = "ltv_readiness_failed";
    public static final String LTV_OUTPUT_INVALID = "ltv_output_invalid";
    public static final String INVALID_CERTIFICATE_REQUEST = "INVALID_CERTIFICATE_REQUEST";
    public static final String UNSUPPORTED_CERTIFICATE_DIRECTORY_CONFIGURATION =
        "UNSUPPORTED_CERTIFICATE_DIRECTORY_CONFIGURATION";
  }

}
