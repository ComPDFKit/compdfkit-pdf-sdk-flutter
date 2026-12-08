/*
 * Copyright © 2014-2026 PDF Technologies, Inc. All Rights Reserved.
 *
 * THIS SOURCE CODE AND ANY ACCOMPANYING DOCUMENTATION ARE PROTECTED BY INTERNATIONAL COPYRIGHT LAW
 * AND MAY NOT BE RESOLD OR REDISTRIBUTED. USAGE IS BOUND TO THE ComPDFKit LICENSE AGREEMENT.
 * UNAUTHORIZED REPRODUCTION OR DISTRIBUTION IS SUBJECT TO CIVIL AND CRIMINAL PENALTIES.
 * This notice may not be removed from this file.
 *
 */

// GENERATED FILE - DO NOT EDIT. Source: tool/channel_contract/cpdf_channel_contract.json. Regenerate with: python3 tool/channel_contract/generate.py

package com.compdfkit.flutter.compdfkit_flutter.constants;

import com.compdfkit.flutter.compdfkit_flutter.bridge.CPDFMethodSpec;
import com.compdfkit.flutter.compdfkit_flutter.bridge.CPDFMethodSpec.ArgumentKind;
import java.util.Collections;
import java.util.LinkedHashMap;
import java.util.Map;

/** MethodChannel method names, argument keys and error codes. */
public final class CPDFChannelContract {

    private CPDFChannelContract() {
    }

    /** Argument keys shared by every MethodChannel call. */
    public static final class Keys {

        private Keys() {
        }

        public static final String ADD_SYS_FONT = "add_sys_font";
        public static final String ALLOW_PRINT = "allow_print";
        public static final String ALLOW_VIEW = "allow_view";
        public static final String ALLOWS_COPYING = "allows_copying";
        public static final String ALLOWS_PRINTING = "allows_printing";
        public static final String ANDROID_ONLINE_LICENSE = "androidOnlineLicense";
        public static final String ANIMATED = "animated";
        public static final String ANNOTATIONS = "annotations";
        public static final String ATTR = "attr";
        public static final String BACKGROUND_COLOR = "background_color";
        public static final String BOTTOM = "bottom";
        public static final String CHILD_DIRECTORY_NAME = "child_directory_name";
        public static final String COLOR = "color";
        public static final String COMPRESSION = "compression";
        public static final String CONFIG = "config";
        public static final String CONFIGURATION = "configuration";
        public static final String CONTENT = "content";
        public static final String CONTENTS_ONLY = "contents_only";
        public static final String DATA = "data";
        public static final String DATE = "date";
        public static final String DEFAULT_OPTIONS = "default_options";
        public static final String DIR_PATH = "dir_path";
        public static final String DIRECTORY_PATH = "directory_path";
        public static final String DISPLAY_MODE = "displayMode";
        public static final String DOCUMENT = "document";
        public static final String DRAW_ANNOT = "draw_annot";
        public static final String DRAW_FORM = "draw_form";
        public static final String ENCRYPT_ALGO = "encrypt_algo";
        public static final String EVENT = "event";
        public static final String EXPORT_DIRECTORY = "export_directory";
        public static final String EXPORT_IMAGE = "export_image";
        public static final String EXPORT_IMAGES = "export_images";
        public static final String FILE_NAME = "file_name";
        public static final String FILE_PATH = "file_path";
        public static final String FONT_SIZE = "font_size";
        public static final String FONT_SUB_SET = "font_sub_set";
        public static final String FONT_SUBSET = "font_subset";
        public static final String FROM_INDEX = "from_index";
        public static final String HEIGHT = "height";
        public static final String HORIZONTAL_ALIGNMENT = "horizontal_alignment";
        public static final String HORIZONTAL_OFFSET = "horizontal_offset";
        public static final String HORIZONTAL_SPACING = "horizontal_spacing";
        public static final String IMAGE_DATA = "image_data";
        public static final String IMAGE_PATH = "image_path";
        public static final String INDEX = "index";
        public static final String INSERT_INDEX = "insert_index";
        public static final String INSERT_POSITION = "insert_position";
        public static final String IOS_ONLINE_LICENSE = "iosOnlineLicense";
        public static final String IS_FRONT = "is_front";
        public static final String IS_TILE_PAGE = "is_tile_page";
        public static final String JPEG_QUALITY = "jpeg_quality";
        public static final String KEY = "key";
        public static final String KEYWORDS = "keywords";
        public static final String LEFT = "left";
        public static final String LENGTH = "length";
        public static final String LOCATION = "location";
        public static final String MARGIN = "margin";
        public static final String MARK_STATE = "mark_state";
        public static final String MAX_WIDTH = "max_width";
        public static final String MIME_TYPE = "mime_type";
        public static final String NATIVE_ID = "native_id";
        public static final String NEW_PARENT_UUID = "new_parent_uuid";
        public static final String NO_ZOOM = "noZoom";
        public static final String OPACITY = "opacity";
        public static final String OPEN_FILE_PATH = "filePath";
        public static final String OPTIONS = "options";
        public static final String OUTPUT_PATH = "output_path";
        public static final String OWNER_PASSWORD = "owner_password";
        public static final String PAGE = "page";
        public static final String PAGE_HEIGHT = "page_height";
        public static final String PAGE_INDEX = "page_index";
        public static final String PAGE_OFFSET = "page_offset";
        public static final String PAGE_WIDTH = "page_width";
        public static final String PAGES = "pages";
        public static final String PARENT_UUID = "parent_uuid";
        public static final String PASSWORD = "password";
        public static final String PATH = "path";
        public static final String PRESERVE_SOURCE = "preserve_source";
        public static final String RECT = "rect";
        public static final String RECT_LIST = "rectList";
        public static final String REMOVE_SECURITY = "remove_security";
        public static final String REPLY_KEY = "reply_key";
        public static final String REVIEW_STATE = "review_state";
        public static final String RIGHT = "right";
        public static final String ROTATION = "rotation";
        public static final String RULE = "rule";
        public static final String SAVE_INCREMENTAL = "save_incremental";
        public static final String SAVE_PATH = "save_path";
        public static final String SCALE = "scale";
        public static final String SEARCH_OPTIONS = "search_options";
        public static final String SHAPE = "shape";
        public static final String SIGNATURE_INDEX = "signature_index";
        public static final String SLOTS = "slots";
        public static final String STAMP_IMAGE_PATH = "imagePath";
        public static final String STANDARD_STAMP = "standardStamp";
        public static final String SUBJECT = "subject";
        public static final String SUBSCRIBE = "subscribe";
        public static final String TEXT_COLOR = "text_color";
        public static final String TEXT_CONTENT = "text_content";
        public static final String TEXT_RANGE_INDEX = "text_range_index";
        public static final String TITLE = "title";
        public static final String TO_INDEX = "to_index";
        public static final String TOP = "top";
        public static final String TRUSTED_DIRECTORY = "trusted_directory";
        public static final String TYPE = "type";
        public static final String USAGE = "usage";
        public static final String USER_PASSWORD = "user_password";
        public static final String UUID = "uuid";
        public static final String VALUE_ONLY = "value_only";
        public static final String VERTICAL_ALIGNMENT = "vertical_alignment";
        public static final String VERTICAL_OFFSET = "vertical_offset";
        public static final String VERTICAL_SPACING = "vertical_spacing";
        public static final String VIEWER_PAGE_INDEX = "pageIndex";
        public static final String WIDGETS = "widgets";
        public static final String WIDTH = "width";
        public static final String X = "x";
        public static final String Y = "y";
    }

    /** Error codes reported by the argument decoder. */
    public static final class Errors {

        private Errors() {
        }

        public static final String INVALID_ARGUMENT = "INVALID_ARGUMENT";
    }

    /** Method names of the com.compdfkit.flutter.plugin channel. */
    public static final class SdkMethods {

        private SdkMethods() {
        }

        public static final String INIT_SDK = "init_sdk";
        public static final String INIT_SDK_KEYS = "init_sdk_keys";
        public static final String INIT_SDK_WITH_PATH = "init_sdk_with_path";
        public static final String SDK_VERSION_CODE = "sdk_version_code";
        public static final String SDK_BUILD_TAG = "sdk_build_tag";
        public static final String OPEN_DOCUMENT = "open_document";
        public static final String GET_TEMPORARY_DIRECTORY = "get_temporary_directory";
        public static final String REMOVE_SIGN_FILE_LIST = "remove_sign_file_list";
        public static final String PICK_FILE = "pick_file";
        public static final String CREATE_URI = "create_uri";
        public static final String SET_IMPORT_FONT_DIRECTORY = "set_import_font_directory";
        public static final String UPDATE_IMPORT_FONT_DIRECTORY = "update_import_font_directory";
        public static final String CREATE_DOCUMENT_PLUGIN = "create_document_plugin";
        public static final String CREATE_DOCUMENT = "create_document";
        public static final String GENERATE_PKCS12_CERTIFICATE = "generate_pkcs12_certificate";
        public static final String CHECK_PKCS12_CERTIFICATE_PASSWORD = "check_pkcs12_certificate_password";
        public static final String LOAD_PKCS12_CERTIFICATE = "load_pkcs12_certificate";
        public static final String CONFIGURE_TRUSTED_CERTIFICATE_DIRECTORIES = "configure_trusted_certificate_directories";
        public static final String ADD_TRUSTED_CERTIFICATE = "add_trusted_certificate";
        public static final String GET_FONTS = "get_fonts";
    }

    /** Argument specs of the com.compdfkit.flutter.plugin channel. */
    public static final class SdkSpecs {

        private SdkSpecs() {
        }

        public static final CPDFMethodSpec INIT_SDK = new CPDFMethodSpec(
                SdkMethods.INIT_SDK, ArgumentKind.MAP,
                new String[]{Keys.KEY},
                new String[]{},
                new String[]{"android", "ios"});

        public static final CPDFMethodSpec INIT_SDK_KEYS = new CPDFMethodSpec(
                SdkMethods.INIT_SDK_KEYS, ArgumentKind.MAP,
                new String[]{Keys.ANDROID_ONLINE_LICENSE, Keys.IOS_ONLINE_LICENSE},
                new String[]{},
                new String[]{"android", "ios"});

        public static final CPDFMethodSpec INIT_SDK_WITH_PATH = new CPDFMethodSpec(
                SdkMethods.INIT_SDK_WITH_PATH, ArgumentKind.VALUE,
                new String[]{},
                new String[]{},
                new String[]{"android", "ios"});

        public static final CPDFMethodSpec SDK_VERSION_CODE = new CPDFMethodSpec(
                SdkMethods.SDK_VERSION_CODE, ArgumentKind.NONE,
                new String[]{},
                new String[]{},
                new String[]{"android", "ios"});

        public static final CPDFMethodSpec SDK_BUILD_TAG = new CPDFMethodSpec(
                SdkMethods.SDK_BUILD_TAG, ArgumentKind.NONE,
                new String[]{},
                new String[]{},
                new String[]{"android", "ios"});

        public static final CPDFMethodSpec OPEN_DOCUMENT = new CPDFMethodSpec(
                SdkMethods.OPEN_DOCUMENT, ArgumentKind.MAP,
                new String[]{Keys.DOCUMENT, Keys.PASSWORD, Keys.CONFIGURATION},
                new String[]{},
                new String[]{"android", "ios"});

        public static final CPDFMethodSpec GET_TEMPORARY_DIRECTORY = new CPDFMethodSpec(
                SdkMethods.GET_TEMPORARY_DIRECTORY, ArgumentKind.NONE,
                new String[]{},
                new String[]{},
                new String[]{"android", "ios"});

        public static final CPDFMethodSpec REMOVE_SIGN_FILE_LIST = new CPDFMethodSpec(
                SdkMethods.REMOVE_SIGN_FILE_LIST, ArgumentKind.NONE,
                new String[]{},
                new String[]{},
                new String[]{"android", "ios"});

        public static final CPDFMethodSpec PICK_FILE = new CPDFMethodSpec(
                SdkMethods.PICK_FILE, ArgumentKind.NONE,
                new String[]{},
                new String[]{},
                new String[]{"android", "ios"});

        public static final CPDFMethodSpec CREATE_URI = new CPDFMethodSpec(
                SdkMethods.CREATE_URI, ArgumentKind.MAP,
                new String[]{Keys.FILE_NAME, Keys.CHILD_DIRECTORY_NAME, Keys.MIME_TYPE},
                new String[]{},
                new String[]{"android", "ios"});

        public static final CPDFMethodSpec SET_IMPORT_FONT_DIRECTORY = new CPDFMethodSpec(
                SdkMethods.SET_IMPORT_FONT_DIRECTORY, ArgumentKind.MAP,
                new String[]{Keys.DIR_PATH, Keys.ADD_SYS_FONT},
                new String[]{},
                new String[]{"android", "ios"});

        public static final CPDFMethodSpec UPDATE_IMPORT_FONT_DIRECTORY = new CPDFMethodSpec(
                SdkMethods.UPDATE_IMPORT_FONT_DIRECTORY, ArgumentKind.MAP,
                new String[]{Keys.DIR_PATH, Keys.ADD_SYS_FONT},
                new String[]{},
                new String[]{"android", "ios"});

        public static final CPDFMethodSpec CREATE_DOCUMENT_PLUGIN = new CPDFMethodSpec(
                SdkMethods.CREATE_DOCUMENT_PLUGIN, ArgumentKind.VALUE,
                new String[]{},
                new String[]{},
                new String[]{"android", "ios"});

        public static final CPDFMethodSpec CREATE_DOCUMENT = new CPDFMethodSpec(
                SdkMethods.CREATE_DOCUMENT, ArgumentKind.VALUE,
                new String[]{},
                new String[]{},
                new String[]{"android", "ios"});

        public static final CPDFMethodSpec GENERATE_PKCS12_CERTIFICATE = new CPDFMethodSpec(
                SdkMethods.GENERATE_PKCS12_CERTIFICATE, ArgumentKind.JSON,
                new String[]{Keys.SUBJECT, Keys.PASSWORD, Keys.OUTPUT_PATH},
                new String[]{Keys.USAGE},
                new String[]{"android", "ios"});

        public static final CPDFMethodSpec CHECK_PKCS12_CERTIFICATE_PASSWORD = new CPDFMethodSpec(
                SdkMethods.CHECK_PKCS12_CERTIFICATE_PASSWORD, ArgumentKind.MAP,
                new String[]{Keys.PATH, Keys.PASSWORD},
                new String[]{},
                new String[]{"android", "ios"});

        public static final CPDFMethodSpec LOAD_PKCS12_CERTIFICATE = new CPDFMethodSpec(
                SdkMethods.LOAD_PKCS12_CERTIFICATE, ArgumentKind.MAP,
                new String[]{Keys.PATH, Keys.PASSWORD},
                new String[]{},
                new String[]{"android", "ios"});

        public static final CPDFMethodSpec CONFIGURE_TRUSTED_CERTIFICATE_DIRECTORIES = new CPDFMethodSpec(
                SdkMethods.CONFIGURE_TRUSTED_CERTIFICATE_DIRECTORIES, ArgumentKind.MAP,
                new String[]{Keys.TRUSTED_DIRECTORY, Keys.EXPORT_DIRECTORY},
                new String[]{},
                new String[]{"android", "ios"});

        public static final CPDFMethodSpec ADD_TRUSTED_CERTIFICATE = new CPDFMethodSpec(
                SdkMethods.ADD_TRUSTED_CERTIFICATE, ArgumentKind.MAP,
                new String[]{Keys.PATH, Keys.PASSWORD},
                new String[]{},
                new String[]{"android", "ios"});

        public static final CPDFMethodSpec GET_FONTS = new CPDFMethodSpec(
                SdkMethods.GET_FONTS, ArgumentKind.NONE,
                new String[]{},
                new String[]{},
                new String[]{"android", "ios"});

        private static final Map<String, CPDFMethodSpec> ALL;

        static {
            Map<String, CPDFMethodSpec> all = new LinkedHashMap<>();
            all.put(SdkMethods.INIT_SDK, INIT_SDK);
            all.put(SdkMethods.INIT_SDK_KEYS, INIT_SDK_KEYS);
            all.put(SdkMethods.INIT_SDK_WITH_PATH, INIT_SDK_WITH_PATH);
            all.put(SdkMethods.SDK_VERSION_CODE, SDK_VERSION_CODE);
            all.put(SdkMethods.SDK_BUILD_TAG, SDK_BUILD_TAG);
            all.put(SdkMethods.OPEN_DOCUMENT, OPEN_DOCUMENT);
            all.put(SdkMethods.GET_TEMPORARY_DIRECTORY, GET_TEMPORARY_DIRECTORY);
            all.put(SdkMethods.REMOVE_SIGN_FILE_LIST, REMOVE_SIGN_FILE_LIST);
            all.put(SdkMethods.PICK_FILE, PICK_FILE);
            all.put(SdkMethods.CREATE_URI, CREATE_URI);
            all.put(SdkMethods.SET_IMPORT_FONT_DIRECTORY, SET_IMPORT_FONT_DIRECTORY);
            all.put(SdkMethods.UPDATE_IMPORT_FONT_DIRECTORY, UPDATE_IMPORT_FONT_DIRECTORY);
            all.put(SdkMethods.CREATE_DOCUMENT_PLUGIN, CREATE_DOCUMENT_PLUGIN);
            all.put(SdkMethods.CREATE_DOCUMENT, CREATE_DOCUMENT);
            all.put(SdkMethods.GENERATE_PKCS12_CERTIFICATE, GENERATE_PKCS12_CERTIFICATE);
            all.put(SdkMethods.CHECK_PKCS12_CERTIFICATE_PASSWORD, CHECK_PKCS12_CERTIFICATE_PASSWORD);
            all.put(SdkMethods.LOAD_PKCS12_CERTIFICATE, LOAD_PKCS12_CERTIFICATE);
            all.put(SdkMethods.CONFIGURE_TRUSTED_CERTIFICATE_DIRECTORIES, CONFIGURE_TRUSTED_CERTIFICATE_DIRECTORIES);
            all.put(SdkMethods.ADD_TRUSTED_CERTIFICATE, ADD_TRUSTED_CERTIFICATE);
            all.put(SdkMethods.GET_FONTS, GET_FONTS);
            ALL = Collections.unmodifiableMap(all);
        }

        /** Every spec of this channel, keyed by method name. */
        public static Map<String, CPDFMethodSpec> all() {
            return ALL;
        }

        /** Returns the spec for {@code method}, or null when it is not in the contract. */
        public static CPDFMethodSpec find(String method) {
            return ALL.get(method);
        }
    }

    /** Method names of the com.compdfkit.flutter.document_<id> channel. */
    public static final class DocumentMethods {

        private DocumentMethods() {
        }

        public static final String OPEN_DOCUMENT = "open_document";
        public static final String GET_FILE_NAME = "get_file_name";
        public static final String IS_ENCRYPTED = "is_encrypted";
        public static final String IS_IMAGE_DOC = "is_image_doc";
        public static final String GET_PERMISSIONS = "get_permissions";
        public static final String CHECK_OWNER_UNLOCKED = "check_owner_unlocked";
        public static final String CHECK_OWNER_PASSWORD = "check_owner_password";
        public static final String HAS_CHANGE = "has_change";
        public static final String IMPORT_ANNOTATIONS = "import_annotations";
        public static final String EXPORT_ANNOTATIONS = "export_annotations";
        public static final String REMOVE_ALL_ANNOTATIONS = "remove_all_annotations";
        public static final String GET_PAGE_COUNT = "get_page_count";
        public static final String SAVE = "save";
        public static final String SAVE_AS = "save_as";
        public static final String PRINT = "print";
        public static final String REMOVE_PASSWORD = "remove_password";
        public static final String SET_PASSWORD = "set_password";
        public static final String GET_ENCRYPT_ALGORITHM = "get_encrypt_algorithm";
        public static final String GET_HEADER_FOOTER = "get_header_footer";
        public static final String UPDATE_HEADER_FOOTER = "update_header_footer";
        public static final String CLEAR_HEADER_FOOTER = "clear_header_footer";
        public static final String GET_PDF_STANDARD_TYPE = "get_pdf_standard_type";
        public static final String CONVERT_TO_PDF_STANDARD = "convert_to_pdf_standard";
        public static final String GET_OPTIMIZE_OPTIONS = "get_optimize_options";
        public static final String OPTIMIZE_DOCUMENT_TO_FILE = "optimize_document_to_file";
        public static final String CANCEL_OPTIMIZE = "cancel_optimize";
        public static final String GET_BATES = "get_bates";
        public static final String UPDATE_BATES = "update_bates";
        public static final String CLEAR_BATES = "clear_bates";
        public static final String GET_BACKGROUND = "get_background";
        public static final String UPDATE_BACKGROUND = "update_background";
        public static final String CLEAR_BACKGROUND = "clear_background";
        public static final String CREATE_WATERMARK = "create_watermark";
        public static final String GET_WATERMARK_COUNT = "get_watermark_count";
        public static final String GET_WATERMARK = "get_watermark";
        public static final String GET_WATERMARKS = "get_watermarks";
        public static final String UPDATE_WATERMARK = "update_watermark";
        public static final String REMOVE_WATERMARK = "remove_watermark";
        public static final String REMOVE_ALL_WATERMARKS = "remove_all_watermarks";
        public static final String CLOSE = "close";
        public static final String IMPORT_WIDGETS = "import_widgets";
        public static final String EXPORT_WIDGETS = "export_widgets";
        public static final String FLATTEN_ALL_PAGES = "flatten_all_pages";
        public static final String IMPORT_DOCUMENT = "import_document";
        public static final String INSERT_BLANK_PAGE = "insert_blank_page";
        public static final String INSERT_PAGE_WITH_IMAGE_PATH = "insert_page_with_image_path";
        public static final String COPY_PAGE = "copy_page";
        public static final String SPLIT_DOCUMENT_PAGES = "split_document_pages";
        public static final String EXTRACT_IMAGES = "extract_images";
        public static final String GET_DOCUMENT_PATH = "get_document_path";
        public static final String GET_ANNOTATIONS = "get_annotations";
        public static final String GET_WIDGETS = "get_widgets";
        public static final String REMOVE_ANNOTATION = "remove_annotation";
        public static final String REMOVE_WIDGET = "remove_widget";
        public static final String ADD_ANNOTATION_REPLY = "add_annotation_reply";
        public static final String GET_ANNOTATION_REPLIES = "get_annotation_replies";
        public static final String UPDATE_ANNOTATION_REPLY = "update_annotation_reply";
        public static final String REMOVE_ANNOTATION_REPLY = "remove_annotation_reply";
        public static final String REMOVE_ALL_ANNOTATION_REPLIES = "remove_all_annotation_replies";
        public static final String SET_ANNOTATION_MARK_STATE = "set_annotation_mark_state";
        public static final String GET_ANNOTATION_MARK_STATE = "get_annotation_mark_state";
        public static final String SET_ANNOTATION_REVIEW_STATE = "set_annotation_review_state";
        public static final String GET_ANNOTATION_REVIEW_STATE = "get_annotation_review_state";
        public static final String GET_OUTLINE_ROOT = "get_outline_root";
        public static final String NEW_OUTLINE_ROOT = "new_outline_root";
        public static final String ADD_OUTLINE = "add_outline";
        public static final String REMOVE_OUTLINE = "remove_outline";
        public static final String UPDATE_OUTLINE = "update_outline";
        public static final String MOVE_TO_OUTLINE = "move_to_outline";
        public static final String GET_BOOKMARKS = "get_bookmarks";
        public static final String REMOVE_BOOKMARK = "remove_bookmark";
        public static final String HAS_BOOKMARK = "has_bookmark";
        public static final String ADD_BOOKMARK = "add_bookmark";
        public static final String UPDATE_BOOKMARK = "update_bookmark";
        public static final String REMOVE_PAGES = "remove_pages";
        public static final String MOVE_PAGE = "move_page";
        public static final String GET_PAGE_ROTATION = "get_page_rotation";
        public static final String SET_PAGE_ROTATION = "set_page_rotation";
        public static final String GET_DOCUMENT_INFO = "get_document_info";
        public static final String GET_MAJOR_VERSION = "get_major_version";
        public static final String GET_MINOR_VERSION = "get_minor_version";
        public static final String GET_PERMISSIONS_INFO = "get_permissions_info";
        public static final String IS_LOCKED = "is_locked";
        public static final String RENDER_PAGE = "render_page";
        public static final String RENDER_ANNOTATION_APPEARANCE = "render_annotation_appearance";
        public static final String GET_PAGE_SIZE = "get_page_size";
        public static final String GET_PAGE_COORDINATE_SPACE = "get_page_coordinate_space";
        public static final String UPDATE_ANNOTATION = "update_annotation";
        public static final String APPLY_REDACTION = "apply_redaction";
        public static final String APPLY_REDACTIONS = "apply_redactions";
        public static final String GET_DIGITAL_SIGNATURES = "get_digital_signatures";
        public static final String VERIFY_DIGITAL_SIGNATURE = "verify_digital_signature";
        public static final String WRITE_SIGNATURE = "write_signature";
        public static final String GET_LTV_READINESS = "get_ltv_readiness";
        public static final String ADD_SIGNATURE_LTV = "add_signature_ltv";
        public static final String UPDATE_WIDGET = "update_widget";
        public static final String ADD_WIDGET_IMAGE_SIGNATURE = "add_widget_image_signature";
        public static final String REMOVE_EDIT_AREA = "remove_edit_area";
        public static final String ADD_ANNOTATIONS = "add_annotations";
        public static final String ADD_WIDGETS = "add_widgets";
        public static final String CREATE_NEW_TEXT_AREA = "create_new_text_area";
        public static final String CREATE_NEW_IMAGE_AREA = "create_new_image_area";
        public static final String SEARCH_TEXT = "search_text";
        public static final String SEARCH_TEXT_SELECTION = "search_text_selection";
        public static final String SEARCH_TEXT_CLEAR = "search_text_clear";
        public static final String GET_SEARCH_TEXT = "get_search_text";
        public static final String GET_PAGE_TEXT = "get_page_text";
        public static final String GET_PAGE_TEXT_IN_RECT = "get_page_text_in_rect";
        public static final String GET_PAGE_TEXT_LINES = "get_page_text_lines";
    }

    /** Argument specs of the com.compdfkit.flutter.document_<id> channel. */
    public static final class DocumentSpecs {

        private DocumentSpecs() {
        }

        public static final CPDFMethodSpec OPEN_DOCUMENT = new CPDFMethodSpec(
                DocumentMethods.OPEN_DOCUMENT, ArgumentKind.MAP,
                new String[]{Keys.OPEN_FILE_PATH, Keys.PASSWORD},
                new String[]{},
                new String[]{"android", "ios"});

        public static final CPDFMethodSpec GET_FILE_NAME = new CPDFMethodSpec(
                DocumentMethods.GET_FILE_NAME, ArgumentKind.NONE,
                new String[]{},
                new String[]{},
                new String[]{"android", "ios"});

        public static final CPDFMethodSpec IS_ENCRYPTED = new CPDFMethodSpec(
                DocumentMethods.IS_ENCRYPTED, ArgumentKind.NONE,
                new String[]{},
                new String[]{},
                new String[]{"android", "ios"});

        public static final CPDFMethodSpec IS_IMAGE_DOC = new CPDFMethodSpec(
                DocumentMethods.IS_IMAGE_DOC, ArgumentKind.NONE,
                new String[]{},
                new String[]{},
                new String[]{"android", "ios"});

        public static final CPDFMethodSpec GET_PERMISSIONS = new CPDFMethodSpec(
                DocumentMethods.GET_PERMISSIONS, ArgumentKind.NONE,
                new String[]{},
                new String[]{},
                new String[]{"android", "ios"});

        public static final CPDFMethodSpec CHECK_OWNER_UNLOCKED = new CPDFMethodSpec(
                DocumentMethods.CHECK_OWNER_UNLOCKED, ArgumentKind.NONE,
                new String[]{},
                new String[]{},
                new String[]{"android", "ios"});

        public static final CPDFMethodSpec CHECK_OWNER_PASSWORD = new CPDFMethodSpec(
                DocumentMethods.CHECK_OWNER_PASSWORD, ArgumentKind.MAP,
                new String[]{Keys.PASSWORD},
                new String[]{},
                new String[]{"android", "ios"});

        public static final CPDFMethodSpec HAS_CHANGE = new CPDFMethodSpec(
                DocumentMethods.HAS_CHANGE, ArgumentKind.NONE,
                new String[]{},
                new String[]{},
                new String[]{"android", "ios"});

        public static final CPDFMethodSpec IMPORT_ANNOTATIONS = new CPDFMethodSpec(
                DocumentMethods.IMPORT_ANNOTATIONS, ArgumentKind.VALUE,
                new String[]{},
                new String[]{},
                new String[]{"android", "ios"});

        public static final CPDFMethodSpec EXPORT_ANNOTATIONS = new CPDFMethodSpec(
                DocumentMethods.EXPORT_ANNOTATIONS, ArgumentKind.NONE,
                new String[]{},
                new String[]{},
                new String[]{"android", "ios"});

        public static final CPDFMethodSpec REMOVE_ALL_ANNOTATIONS = new CPDFMethodSpec(
                DocumentMethods.REMOVE_ALL_ANNOTATIONS, ArgumentKind.NONE,
                new String[]{},
                new String[]{},
                new String[]{"android", "ios"});

        public static final CPDFMethodSpec GET_PAGE_COUNT = new CPDFMethodSpec(
                DocumentMethods.GET_PAGE_COUNT, ArgumentKind.NONE,
                new String[]{},
                new String[]{},
                new String[]{"android", "ios"});

        public static final CPDFMethodSpec SAVE = new CPDFMethodSpec(
                DocumentMethods.SAVE, ArgumentKind.MAP,
                new String[]{Keys.SAVE_INCREMENTAL, Keys.FONT_SUB_SET},
                new String[]{},
                new String[]{"android", "ios"});

        public static final CPDFMethodSpec SAVE_AS = new CPDFMethodSpec(
                DocumentMethods.SAVE_AS, ArgumentKind.MAP,
                new String[]{Keys.SAVE_PATH, Keys.REMOVE_SECURITY, Keys.FONT_SUB_SET},
                new String[]{Keys.PRESERVE_SOURCE},
                new String[]{"android", "ios"});

        public static final CPDFMethodSpec PRINT = new CPDFMethodSpec(
                DocumentMethods.PRINT, ArgumentKind.NONE,
                new String[]{},
                new String[]{},
                new String[]{"android", "ios"});

        public static final CPDFMethodSpec REMOVE_PASSWORD = new CPDFMethodSpec(
                DocumentMethods.REMOVE_PASSWORD, ArgumentKind.NONE,
                new String[]{},
                new String[]{},
                new String[]{"android", "ios"});

        public static final CPDFMethodSpec SET_PASSWORD = new CPDFMethodSpec(
                DocumentMethods.SET_PASSWORD, ArgumentKind.MAP,
                new String[]{Keys.USER_PASSWORD, Keys.OWNER_PASSWORD, Keys.ALLOWS_PRINTING, Keys.ALLOWS_COPYING, Keys.ENCRYPT_ALGO},
                new String[]{},
                new String[]{"android", "ios"});

        public static final CPDFMethodSpec GET_ENCRYPT_ALGORITHM = new CPDFMethodSpec(
                DocumentMethods.GET_ENCRYPT_ALGORITHM, ArgumentKind.NONE,
                new String[]{},
                new String[]{},
                new String[]{"android", "ios"});

        public static final CPDFMethodSpec GET_HEADER_FOOTER = new CPDFMethodSpec(
                DocumentMethods.GET_HEADER_FOOTER, ArgumentKind.NONE,
                new String[]{},
                new String[]{},
                new String[]{"android", "ios"});

        public static final CPDFMethodSpec UPDATE_HEADER_FOOTER = new CPDFMethodSpec(
                DocumentMethods.UPDATE_HEADER_FOOTER, ArgumentKind.JSON,
                new String[]{},
                new String[]{Keys.MARGIN, Keys.PAGES, Keys.SLOTS},
                new String[]{"android", "ios"});

        public static final CPDFMethodSpec CLEAR_HEADER_FOOTER = new CPDFMethodSpec(
                DocumentMethods.CLEAR_HEADER_FOOTER, ArgumentKind.NONE,
                new String[]{},
                new String[]{},
                new String[]{"android", "ios"});

        public static final CPDFMethodSpec GET_PDF_STANDARD_TYPE = new CPDFMethodSpec(
                DocumentMethods.GET_PDF_STANDARD_TYPE, ArgumentKind.NONE,
                new String[]{},
                new String[]{},
                new String[]{"android", "ios"});

        public static final CPDFMethodSpec CONVERT_TO_PDF_STANDARD = new CPDFMethodSpec(
                DocumentMethods.CONVERT_TO_PDF_STANDARD, ArgumentKind.MAP,
                new String[]{Keys.OUTPUT_PATH, Keys.TYPE, Keys.FONT_SUBSET},
                new String[]{},
                new String[]{"android", "ios"});

        public static final CPDFMethodSpec GET_OPTIMIZE_OPTIONS = new CPDFMethodSpec(
                DocumentMethods.GET_OPTIMIZE_OPTIONS, ArgumentKind.NONE,
                new String[]{},
                new String[]{},
                new String[]{"android", "ios"});

        public static final CPDFMethodSpec OPTIMIZE_DOCUMENT_TO_FILE = new CPDFMethodSpec(
                DocumentMethods.OPTIMIZE_DOCUMENT_TO_FILE, ArgumentKind.MAP,
                new String[]{Keys.OUTPUT_PATH, Keys.FONT_SUBSET},
                new String[]{Keys.OPTIONS, Keys.DEFAULT_OPTIONS},
                new String[]{"android", "ios"});

        public static final CPDFMethodSpec CANCEL_OPTIMIZE = new CPDFMethodSpec(
                DocumentMethods.CANCEL_OPTIMIZE, ArgumentKind.NONE,
                new String[]{},
                new String[]{},
                new String[]{"android", "ios"});

        public static final CPDFMethodSpec GET_BATES = new CPDFMethodSpec(
                DocumentMethods.GET_BATES, ArgumentKind.NONE,
                new String[]{},
                new String[]{},
                new String[]{"android", "ios"});

        public static final CPDFMethodSpec UPDATE_BATES = new CPDFMethodSpec(
                DocumentMethods.UPDATE_BATES, ArgumentKind.JSON,
                new String[]{},
                new String[]{Keys.MARGIN, Keys.PAGE_OFFSET, Keys.PAGES, Keys.RULE, Keys.SLOTS},
                new String[]{"android", "ios"});

        public static final CPDFMethodSpec CLEAR_BATES = new CPDFMethodSpec(
                DocumentMethods.CLEAR_BATES, ArgumentKind.NONE,
                new String[]{},
                new String[]{},
                new String[]{"android", "ios"});

        public static final CPDFMethodSpec GET_BACKGROUND = new CPDFMethodSpec(
                DocumentMethods.GET_BACKGROUND, ArgumentKind.NONE,
                new String[]{},
                new String[]{},
                new String[]{"android", "ios"});

        public static final CPDFMethodSpec UPDATE_BACKGROUND = new CPDFMethodSpec(
                DocumentMethods.UPDATE_BACKGROUND, ArgumentKind.JSON,
                new String[]{},
                new String[]{Keys.ALLOW_PRINT, Keys.ALLOW_VIEW, Keys.COLOR, Keys.HORIZONTAL_ALIGNMENT, Keys.HORIZONTAL_OFFSET, Keys.IMAGE_PATH, Keys.OPACITY, Keys.PAGES, Keys.ROTATION, Keys.SCALE, Keys.TYPE, Keys.VERTICAL_ALIGNMENT, Keys.VERTICAL_OFFSET},
                new String[]{"android", "ios"});

        public static final CPDFMethodSpec CLEAR_BACKGROUND = new CPDFMethodSpec(
                DocumentMethods.CLEAR_BACKGROUND, ArgumentKind.NONE,
                new String[]{},
                new String[]{},
                new String[]{"android", "ios"});

        public static final CPDFMethodSpec CREATE_WATERMARK = new CPDFMethodSpec(
                DocumentMethods.CREATE_WATERMARK, ArgumentKind.JSON,
                new String[]{},
                new String[]{Keys.FONT_SIZE, Keys.HORIZONTAL_ALIGNMENT, Keys.HORIZONTAL_OFFSET, Keys.HORIZONTAL_SPACING, Keys.IMAGE_PATH, Keys.IS_FRONT, Keys.IS_TILE_PAGE, Keys.OPACITY, Keys.PAGES, Keys.ROTATION, Keys.SCALE, Keys.TEXT_COLOR, Keys.TEXT_CONTENT, Keys.TYPE, Keys.VERTICAL_ALIGNMENT, Keys.VERTICAL_OFFSET, Keys.VERTICAL_SPACING},
                new String[]{"android", "ios"});

        public static final CPDFMethodSpec GET_WATERMARK_COUNT = new CPDFMethodSpec(
                DocumentMethods.GET_WATERMARK_COUNT, ArgumentKind.NONE,
                new String[]{},
                new String[]{},
                new String[]{"android", "ios"});

        public static final CPDFMethodSpec GET_WATERMARK = new CPDFMethodSpec(
                DocumentMethods.GET_WATERMARK, ArgumentKind.MAP,
                new String[]{Keys.INDEX, Keys.EXPORT_IMAGE},
                new String[]{},
                new String[]{"android", "ios"});

        public static final CPDFMethodSpec GET_WATERMARKS = new CPDFMethodSpec(
                DocumentMethods.GET_WATERMARKS, ArgumentKind.MAP,
                new String[]{Keys.EXPORT_IMAGES},
                new String[]{},
                new String[]{"android", "ios"});

        public static final CPDFMethodSpec UPDATE_WATERMARK = new CPDFMethodSpec(
                DocumentMethods.UPDATE_WATERMARK, ArgumentKind.JSON,
                new String[]{Keys.INDEX},
                new String[]{Keys.FONT_SIZE, Keys.HORIZONTAL_ALIGNMENT, Keys.HORIZONTAL_OFFSET, Keys.HORIZONTAL_SPACING, Keys.IMAGE_PATH, Keys.IS_FRONT, Keys.IS_TILE_PAGE, Keys.OPACITY, Keys.PAGES, Keys.ROTATION, Keys.SCALE, Keys.TEXT_COLOR, Keys.TEXT_CONTENT, Keys.TYPE, Keys.VERTICAL_ALIGNMENT, Keys.VERTICAL_OFFSET, Keys.VERTICAL_SPACING},
                new String[]{"android", "ios"});

        public static final CPDFMethodSpec REMOVE_WATERMARK = new CPDFMethodSpec(
                DocumentMethods.REMOVE_WATERMARK, ArgumentKind.MAP,
                new String[]{Keys.INDEX},
                new String[]{},
                new String[]{"android", "ios"});

        public static final CPDFMethodSpec REMOVE_ALL_WATERMARKS = new CPDFMethodSpec(
                DocumentMethods.REMOVE_ALL_WATERMARKS, ArgumentKind.NONE,
                new String[]{},
                new String[]{},
                new String[]{"android", "ios"});

        public static final CPDFMethodSpec CLOSE = new CPDFMethodSpec(
                DocumentMethods.CLOSE, ArgumentKind.NONE,
                new String[]{},
                new String[]{},
                new String[]{"android", "ios"});

        public static final CPDFMethodSpec IMPORT_WIDGETS = new CPDFMethodSpec(
                DocumentMethods.IMPORT_WIDGETS, ArgumentKind.VALUE,
                new String[]{},
                new String[]{},
                new String[]{"android", "ios"});

        public static final CPDFMethodSpec EXPORT_WIDGETS = new CPDFMethodSpec(
                DocumentMethods.EXPORT_WIDGETS, ArgumentKind.NONE,
                new String[]{},
                new String[]{},
                new String[]{"android", "ios"});

        public static final CPDFMethodSpec FLATTEN_ALL_PAGES = new CPDFMethodSpec(
                DocumentMethods.FLATTEN_ALL_PAGES, ArgumentKind.MAP,
                new String[]{Keys.SAVE_PATH, Keys.FONT_SUBSET},
                new String[]{},
                new String[]{"android", "ios"});

        public static final CPDFMethodSpec IMPORT_DOCUMENT = new CPDFMethodSpec(
                DocumentMethods.IMPORT_DOCUMENT, ArgumentKind.MAP,
                new String[]{Keys.FILE_PATH, Keys.PAGES, Keys.INSERT_POSITION, Keys.PASSWORD},
                new String[]{},
                new String[]{"android", "ios"});

        public static final CPDFMethodSpec INSERT_BLANK_PAGE = new CPDFMethodSpec(
                DocumentMethods.INSERT_BLANK_PAGE, ArgumentKind.MAP,
                new String[]{Keys.PAGE_INDEX, Keys.PAGE_WIDTH, Keys.PAGE_HEIGHT},
                new String[]{},
                new String[]{"android", "ios"});

        public static final CPDFMethodSpec INSERT_PAGE_WITH_IMAGE_PATH = new CPDFMethodSpec(
                DocumentMethods.INSERT_PAGE_WITH_IMAGE_PATH, ArgumentKind.MAP,
                new String[]{Keys.PAGE_INDEX, Keys.IMAGE_PATH, Keys.PAGE_WIDTH, Keys.PAGE_HEIGHT},
                new String[]{},
                new String[]{"android", "ios"});

        public static final CPDFMethodSpec COPY_PAGE = new CPDFMethodSpec(
                DocumentMethods.COPY_PAGE, ArgumentKind.MAP,
                new String[]{Keys.PAGE_INDEX, Keys.INSERT_INDEX},
                new String[]{},
                new String[]{"android", "ios"});

        public static final CPDFMethodSpec SPLIT_DOCUMENT_PAGES = new CPDFMethodSpec(
                DocumentMethods.SPLIT_DOCUMENT_PAGES, ArgumentKind.MAP,
                new String[]{Keys.SAVE_PATH, Keys.PAGES},
                new String[]{},
                new String[]{"android", "ios"});

        public static final CPDFMethodSpec EXTRACT_IMAGES = new CPDFMethodSpec(
                DocumentMethods.EXTRACT_IMAGES, ArgumentKind.MAP,
                new String[]{Keys.DIRECTORY_PATH},
                new String[]{Keys.PAGES},
                new String[]{"android", "ios"});

        public static final CPDFMethodSpec GET_DOCUMENT_PATH = new CPDFMethodSpec(
                DocumentMethods.GET_DOCUMENT_PATH, ArgumentKind.NONE,
                new String[]{},
                new String[]{},
                new String[]{"android", "ios"});

        public static final CPDFMethodSpec GET_ANNOTATIONS = new CPDFMethodSpec(
                DocumentMethods.GET_ANNOTATIONS, ArgumentKind.VALUE,
                new String[]{},
                new String[]{},
                new String[]{"android", "ios"});

        public static final CPDFMethodSpec GET_WIDGETS = new CPDFMethodSpec(
                DocumentMethods.GET_WIDGETS, ArgumentKind.VALUE,
                new String[]{},
                new String[]{},
                new String[]{"android", "ios"});

        public static final CPDFMethodSpec REMOVE_ANNOTATION = new CPDFMethodSpec(
                DocumentMethods.REMOVE_ANNOTATION, ArgumentKind.MAP,
                new String[]{Keys.PAGE_INDEX, Keys.UUID},
                new String[]{},
                new String[]{"android", "ios"});

        public static final CPDFMethodSpec REMOVE_WIDGET = new CPDFMethodSpec(
                DocumentMethods.REMOVE_WIDGET, ArgumentKind.MAP,
                new String[]{Keys.PAGE_INDEX, Keys.UUID},
                new String[]{},
                new String[]{"android", "ios"});

        public static final CPDFMethodSpec ADD_ANNOTATION_REPLY = new CPDFMethodSpec(
                DocumentMethods.ADD_ANNOTATION_REPLY, ArgumentKind.MAP,
                new String[]{Keys.PAGE_INDEX, Keys.UUID, Keys.CONTENT, Keys.TITLE},
                new String[]{},
                new String[]{"android", "ios"});

        public static final CPDFMethodSpec GET_ANNOTATION_REPLIES = new CPDFMethodSpec(
                DocumentMethods.GET_ANNOTATION_REPLIES, ArgumentKind.MAP,
                new String[]{Keys.PAGE_INDEX, Keys.UUID},
                new String[]{},
                new String[]{"android", "ios"});

        public static final CPDFMethodSpec UPDATE_ANNOTATION_REPLY = new CPDFMethodSpec(
                DocumentMethods.UPDATE_ANNOTATION_REPLY, ArgumentKind.MAP,
                new String[]{Keys.PAGE_INDEX, Keys.UUID, Keys.CONTENT, Keys.TITLE},
                new String[]{Keys.NATIVE_ID, Keys.REPLY_KEY, Keys.PARENT_UUID},
                new String[]{"android", "ios"});

        public static final CPDFMethodSpec REMOVE_ANNOTATION_REPLY = new CPDFMethodSpec(
                DocumentMethods.REMOVE_ANNOTATION_REPLY, ArgumentKind.MAP,
                new String[]{Keys.PAGE_INDEX, Keys.UUID},
                new String[]{Keys.NATIVE_ID, Keys.REPLY_KEY, Keys.PARENT_UUID},
                new String[]{"android", "ios"});

        public static final CPDFMethodSpec REMOVE_ALL_ANNOTATION_REPLIES = new CPDFMethodSpec(
                DocumentMethods.REMOVE_ALL_ANNOTATION_REPLIES, ArgumentKind.MAP,
                new String[]{Keys.PAGE_INDEX, Keys.UUID},
                new String[]{},
                new String[]{"android", "ios"});

        public static final CPDFMethodSpec SET_ANNOTATION_MARK_STATE = new CPDFMethodSpec(
                DocumentMethods.SET_ANNOTATION_MARK_STATE, ArgumentKind.MAP,
                new String[]{Keys.PAGE_INDEX, Keys.UUID, Keys.MARK_STATE},
                new String[]{Keys.NATIVE_ID, Keys.REPLY_KEY, Keys.PARENT_UUID},
                new String[]{"android", "ios"});

        public static final CPDFMethodSpec GET_ANNOTATION_MARK_STATE = new CPDFMethodSpec(
                DocumentMethods.GET_ANNOTATION_MARK_STATE, ArgumentKind.MAP,
                new String[]{Keys.PAGE_INDEX, Keys.UUID},
                new String[]{Keys.NATIVE_ID, Keys.REPLY_KEY, Keys.PARENT_UUID},
                new String[]{"android", "ios"});

        public static final CPDFMethodSpec SET_ANNOTATION_REVIEW_STATE = new CPDFMethodSpec(
                DocumentMethods.SET_ANNOTATION_REVIEW_STATE, ArgumentKind.MAP,
                new String[]{Keys.PAGE_INDEX, Keys.UUID, Keys.REVIEW_STATE},
                new String[]{Keys.NATIVE_ID, Keys.REPLY_KEY, Keys.PARENT_UUID},
                new String[]{"android", "ios"});

        public static final CPDFMethodSpec GET_ANNOTATION_REVIEW_STATE = new CPDFMethodSpec(
                DocumentMethods.GET_ANNOTATION_REVIEW_STATE, ArgumentKind.MAP,
                new String[]{Keys.PAGE_INDEX, Keys.UUID},
                new String[]{Keys.NATIVE_ID, Keys.REPLY_KEY, Keys.PARENT_UUID},
                new String[]{"android", "ios"});

        public static final CPDFMethodSpec GET_OUTLINE_ROOT = new CPDFMethodSpec(
                DocumentMethods.GET_OUTLINE_ROOT, ArgumentKind.NONE,
                new String[]{},
                new String[]{},
                new String[]{"android", "ios"});

        public static final CPDFMethodSpec NEW_OUTLINE_ROOT = new CPDFMethodSpec(
                DocumentMethods.NEW_OUTLINE_ROOT, ArgumentKind.NONE,
                new String[]{},
                new String[]{},
                new String[]{"android", "ios"});

        public static final CPDFMethodSpec ADD_OUTLINE = new CPDFMethodSpec(
                DocumentMethods.ADD_OUTLINE, ArgumentKind.MAP,
                new String[]{Keys.PARENT_UUID, Keys.INSERT_INDEX, Keys.TITLE, Keys.PAGE_INDEX},
                new String[]{},
                new String[]{"android", "ios"});

        public static final CPDFMethodSpec REMOVE_OUTLINE = new CPDFMethodSpec(
                DocumentMethods.REMOVE_OUTLINE, ArgumentKind.VALUE,
                new String[]{},
                new String[]{},
                new String[]{"android", "ios"});

        public static final CPDFMethodSpec UPDATE_OUTLINE = new CPDFMethodSpec(
                DocumentMethods.UPDATE_OUTLINE, ArgumentKind.MAP,
                new String[]{Keys.UUID, Keys.TITLE, Keys.PAGE_INDEX},
                new String[]{},
                new String[]{"android", "ios"});

        public static final CPDFMethodSpec MOVE_TO_OUTLINE = new CPDFMethodSpec(
                DocumentMethods.MOVE_TO_OUTLINE, ArgumentKind.MAP,
                new String[]{Keys.NEW_PARENT_UUID, Keys.UUID, Keys.INSERT_INDEX},
                new String[]{},
                new String[]{"android", "ios"});

        public static final CPDFMethodSpec GET_BOOKMARKS = new CPDFMethodSpec(
                DocumentMethods.GET_BOOKMARKS, ArgumentKind.NONE,
                new String[]{},
                new String[]{},
                new String[]{"android", "ios"});

        public static final CPDFMethodSpec REMOVE_BOOKMARK = new CPDFMethodSpec(
                DocumentMethods.REMOVE_BOOKMARK, ArgumentKind.VALUE,
                new String[]{},
                new String[]{},
                new String[]{"android", "ios"});

        public static final CPDFMethodSpec HAS_BOOKMARK = new CPDFMethodSpec(
                DocumentMethods.HAS_BOOKMARK, ArgumentKind.VALUE,
                new String[]{},
                new String[]{},
                new String[]{"android", "ios"});

        public static final CPDFMethodSpec ADD_BOOKMARK = new CPDFMethodSpec(
                DocumentMethods.ADD_BOOKMARK, ArgumentKind.MAP,
                new String[]{Keys.TITLE, Keys.PAGE_INDEX},
                new String[]{},
                new String[]{"android", "ios"});

        public static final CPDFMethodSpec UPDATE_BOOKMARK = new CPDFMethodSpec(
                DocumentMethods.UPDATE_BOOKMARK, ArgumentKind.JSON,
                new String[]{Keys.TITLE, Keys.UUID},
                new String[]{},
                new String[]{"android", "ios"});

        public static final CPDFMethodSpec REMOVE_PAGES = new CPDFMethodSpec(
                DocumentMethods.REMOVE_PAGES, ArgumentKind.VALUE,
                new String[]{},
                new String[]{},
                new String[]{"android", "ios"});

        public static final CPDFMethodSpec MOVE_PAGE = new CPDFMethodSpec(
                DocumentMethods.MOVE_PAGE, ArgumentKind.MAP,
                new String[]{Keys.FROM_INDEX, Keys.TO_INDEX},
                new String[]{},
                new String[]{"android", "ios"});

        public static final CPDFMethodSpec GET_PAGE_ROTATION = new CPDFMethodSpec(
                DocumentMethods.GET_PAGE_ROTATION, ArgumentKind.VALUE,
                new String[]{},
                new String[]{},
                new String[]{"android", "ios"});

        public static final CPDFMethodSpec SET_PAGE_ROTATION = new CPDFMethodSpec(
                DocumentMethods.SET_PAGE_ROTATION, ArgumentKind.MAP,
                new String[]{Keys.PAGE_INDEX, Keys.ROTATION},
                new String[]{},
                new String[]{"android", "ios"});

        public static final CPDFMethodSpec GET_DOCUMENT_INFO = new CPDFMethodSpec(
                DocumentMethods.GET_DOCUMENT_INFO, ArgumentKind.NONE,
                new String[]{},
                new String[]{},
                new String[]{"android", "ios"});

        public static final CPDFMethodSpec GET_MAJOR_VERSION = new CPDFMethodSpec(
                DocumentMethods.GET_MAJOR_VERSION, ArgumentKind.NONE,
                new String[]{},
                new String[]{},
                new String[]{"android", "ios"});

        public static final CPDFMethodSpec GET_MINOR_VERSION = new CPDFMethodSpec(
                DocumentMethods.GET_MINOR_VERSION, ArgumentKind.NONE,
                new String[]{},
                new String[]{},
                new String[]{"android", "ios"});

        public static final CPDFMethodSpec GET_PERMISSIONS_INFO = new CPDFMethodSpec(
                DocumentMethods.GET_PERMISSIONS_INFO, ArgumentKind.NONE,
                new String[]{},
                new String[]{},
                new String[]{"android", "ios"});

        public static final CPDFMethodSpec IS_LOCKED = new CPDFMethodSpec(
                DocumentMethods.IS_LOCKED, ArgumentKind.NONE,
                new String[]{},
                new String[]{},
                new String[]{"android", "ios"});

        public static final CPDFMethodSpec RENDER_PAGE = new CPDFMethodSpec(
                DocumentMethods.RENDER_PAGE, ArgumentKind.MAP,
                new String[]{Keys.PAGE_INDEX, Keys.WIDTH, Keys.HEIGHT, Keys.BACKGROUND_COLOR, Keys.DRAW_ANNOT, Keys.DRAW_FORM, Keys.COMPRESSION},
                new String[]{Keys.JPEG_QUALITY},
                new String[]{"android", "ios"});

        public static final CPDFMethodSpec RENDER_ANNOTATION_APPEARANCE = new CPDFMethodSpec(
                DocumentMethods.RENDER_ANNOTATION_APPEARANCE, ArgumentKind.MAP,
                new String[]{Keys.PAGE_INDEX, Keys.UUID, Keys.OPTIONS},
                new String[]{},
                new String[]{"android", "ios"});

        public static final CPDFMethodSpec GET_PAGE_SIZE = new CPDFMethodSpec(
                DocumentMethods.GET_PAGE_SIZE, ArgumentKind.MAP,
                new String[]{Keys.PAGE_INDEX},
                new String[]{},
                new String[]{"android", "ios"});

        public static final CPDFMethodSpec GET_PAGE_COORDINATE_SPACE = new CPDFMethodSpec(
                DocumentMethods.GET_PAGE_COORDINATE_SPACE, ArgumentKind.VALUE,
                new String[]{},
                new String[]{},
                new String[]{"android", "ios"});

        public static final CPDFMethodSpec UPDATE_ANNOTATION = new CPDFMethodSpec(
                DocumentMethods.UPDATE_ANNOTATION, ArgumentKind.MAP,
                new String[]{Keys.PAGE_INDEX, Keys.UUID, Keys.DATA},
                new String[]{Keys.CONTENTS_ONLY},
                new String[]{"android", "ios"});

        public static final CPDFMethodSpec APPLY_REDACTION = new CPDFMethodSpec(
                DocumentMethods.APPLY_REDACTION, ArgumentKind.MAP,
                new String[]{Keys.PAGE_INDEX, Keys.UUID},
                new String[]{},
                new String[]{"android", "ios"});

        public static final CPDFMethodSpec APPLY_REDACTIONS = new CPDFMethodSpec(
                DocumentMethods.APPLY_REDACTIONS, ArgumentKind.NONE,
                new String[]{},
                new String[]{},
                new String[]{"android", "ios"});

        public static final CPDFMethodSpec GET_DIGITAL_SIGNATURES = new CPDFMethodSpec(
                DocumentMethods.GET_DIGITAL_SIGNATURES, ArgumentKind.NONE,
                new String[]{},
                new String[]{},
                new String[]{"android", "ios"});

        public static final CPDFMethodSpec VERIFY_DIGITAL_SIGNATURE = new CPDFMethodSpec(
                DocumentMethods.VERIFY_DIGITAL_SIGNATURE, ArgumentKind.MAP,
                new String[]{Keys.SIGNATURE_INDEX},
                new String[]{},
                new String[]{"android", "ios"});

        public static final CPDFMethodSpec WRITE_SIGNATURE = new CPDFMethodSpec(
                DocumentMethods.WRITE_SIGNATURE, ArgumentKind.MAP,
                new String[]{Keys.PAGE_INDEX, Keys.UUID, Keys.OUTPUT_PATH, Keys.CONFIG},
                new String[]{},
                new String[]{"android", "ios"});

        public static final CPDFMethodSpec GET_LTV_READINESS = new CPDFMethodSpec(
                DocumentMethods.GET_LTV_READINESS, ArgumentKind.NONE,
                new String[]{},
                new String[]{},
                new String[]{"android", "ios"});

        public static final CPDFMethodSpec ADD_SIGNATURE_LTV = new CPDFMethodSpec(
                DocumentMethods.ADD_SIGNATURE_LTV, ArgumentKind.MAP,
                new String[]{Keys.OUTPUT_PATH, Keys.OPTIONS},
                new String[]{},
                new String[]{"android", "ios"});

        public static final CPDFMethodSpec UPDATE_WIDGET = new CPDFMethodSpec(
                DocumentMethods.UPDATE_WIDGET, ArgumentKind.MAP,
                new String[]{Keys.PAGE_INDEX, Keys.UUID, Keys.DATA},
                new String[]{Keys.VALUE_ONLY},
                new String[]{"android", "ios"});

        public static final CPDFMethodSpec ADD_WIDGET_IMAGE_SIGNATURE = new CPDFMethodSpec(
                DocumentMethods.ADD_WIDGET_IMAGE_SIGNATURE, ArgumentKind.MAP,
                new String[]{Keys.PAGE_INDEX, Keys.UUID, Keys.IMAGE_PATH},
                new String[]{},
                new String[]{"android", "ios"});

        public static final CPDFMethodSpec REMOVE_EDIT_AREA = new CPDFMethodSpec(
                DocumentMethods.REMOVE_EDIT_AREA, ArgumentKind.MAP,
                new String[]{Keys.PAGE_INDEX, Keys.UUID, Keys.TYPE},
                new String[]{},
                new String[]{"android", "ios"});

        public static final CPDFMethodSpec ADD_ANNOTATIONS = new CPDFMethodSpec(
                DocumentMethods.ADD_ANNOTATIONS, ArgumentKind.MAP,
                new String[]{Keys.ANNOTATIONS},
                new String[]{},
                new String[]{"android", "ios"});

        public static final CPDFMethodSpec ADD_WIDGETS = new CPDFMethodSpec(
                DocumentMethods.ADD_WIDGETS, ArgumentKind.MAP,
                new String[]{Keys.WIDGETS},
                new String[]{},
                new String[]{"android", "ios"});

        public static final CPDFMethodSpec CREATE_NEW_TEXT_AREA = new CPDFMethodSpec(
                DocumentMethods.CREATE_NEW_TEXT_AREA, ArgumentKind.MAP,
                new String[]{Keys.PAGE_INDEX, Keys.CONTENT, Keys.X, Keys.Y, Keys.MAX_WIDTH, Keys.ATTR},
                new String[]{},
                new String[]{"android"});

        public static final CPDFMethodSpec CREATE_NEW_IMAGE_AREA = new CPDFMethodSpec(
                DocumentMethods.CREATE_NEW_IMAGE_AREA, ArgumentKind.MAP,
                new String[]{Keys.PAGE_INDEX, Keys.IMAGE_DATA, Keys.X, Keys.Y, Keys.WIDTH},
                new String[]{},
                new String[]{"android"});

        public static final CPDFMethodSpec SEARCH_TEXT = new CPDFMethodSpec(
                DocumentMethods.SEARCH_TEXT, ArgumentKind.MAP,
                new String[]{Keys.KEYWORDS, Keys.SEARCH_OPTIONS},
                new String[]{},
                new String[]{"android", "ios"});

        public static final CPDFMethodSpec SEARCH_TEXT_SELECTION = new CPDFMethodSpec(
                DocumentMethods.SEARCH_TEXT_SELECTION, ArgumentKind.JSON,
                new String[]{Keys.PAGE_INDEX, Keys.LOCATION, Keys.LENGTH, Keys.TEXT_RANGE_INDEX},
                new String[]{},
                new String[]{"android", "ios"});

        public static final CPDFMethodSpec SEARCH_TEXT_CLEAR = new CPDFMethodSpec(
                DocumentMethods.SEARCH_TEXT_CLEAR, ArgumentKind.NONE,
                new String[]{},
                new String[]{},
                new String[]{"android", "ios"});

        public static final CPDFMethodSpec GET_SEARCH_TEXT = new CPDFMethodSpec(
                DocumentMethods.GET_SEARCH_TEXT, ArgumentKind.MAP,
                new String[]{Keys.PAGE_INDEX, Keys.LOCATION, Keys.LENGTH},
                new String[]{},
                new String[]{"android", "ios"});

        public static final CPDFMethodSpec GET_PAGE_TEXT = new CPDFMethodSpec(
                DocumentMethods.GET_PAGE_TEXT, ArgumentKind.MAP,
                new String[]{Keys.PAGE_INDEX},
                new String[]{},
                new String[]{"android", "ios"});

        public static final CPDFMethodSpec GET_PAGE_TEXT_IN_RECT = new CPDFMethodSpec(
                DocumentMethods.GET_PAGE_TEXT_IN_RECT, ArgumentKind.MAP,
                new String[]{Keys.PAGE_INDEX, Keys.RECT},
                new String[]{},
                new String[]{"android", "ios"});

        public static final CPDFMethodSpec GET_PAGE_TEXT_LINES = new CPDFMethodSpec(
                DocumentMethods.GET_PAGE_TEXT_LINES, ArgumentKind.MAP,
                new String[]{Keys.PAGE_INDEX},
                new String[]{},
                new String[]{"android", "ios"});

        private static final Map<String, CPDFMethodSpec> ALL;

        static {
            Map<String, CPDFMethodSpec> all = new LinkedHashMap<>();
            all.put(DocumentMethods.OPEN_DOCUMENT, OPEN_DOCUMENT);
            all.put(DocumentMethods.GET_FILE_NAME, GET_FILE_NAME);
            all.put(DocumentMethods.IS_ENCRYPTED, IS_ENCRYPTED);
            all.put(DocumentMethods.IS_IMAGE_DOC, IS_IMAGE_DOC);
            all.put(DocumentMethods.GET_PERMISSIONS, GET_PERMISSIONS);
            all.put(DocumentMethods.CHECK_OWNER_UNLOCKED, CHECK_OWNER_UNLOCKED);
            all.put(DocumentMethods.CHECK_OWNER_PASSWORD, CHECK_OWNER_PASSWORD);
            all.put(DocumentMethods.HAS_CHANGE, HAS_CHANGE);
            all.put(DocumentMethods.IMPORT_ANNOTATIONS, IMPORT_ANNOTATIONS);
            all.put(DocumentMethods.EXPORT_ANNOTATIONS, EXPORT_ANNOTATIONS);
            all.put(DocumentMethods.REMOVE_ALL_ANNOTATIONS, REMOVE_ALL_ANNOTATIONS);
            all.put(DocumentMethods.GET_PAGE_COUNT, GET_PAGE_COUNT);
            all.put(DocumentMethods.SAVE, SAVE);
            all.put(DocumentMethods.SAVE_AS, SAVE_AS);
            all.put(DocumentMethods.PRINT, PRINT);
            all.put(DocumentMethods.REMOVE_PASSWORD, REMOVE_PASSWORD);
            all.put(DocumentMethods.SET_PASSWORD, SET_PASSWORD);
            all.put(DocumentMethods.GET_ENCRYPT_ALGORITHM, GET_ENCRYPT_ALGORITHM);
            all.put(DocumentMethods.GET_HEADER_FOOTER, GET_HEADER_FOOTER);
            all.put(DocumentMethods.UPDATE_HEADER_FOOTER, UPDATE_HEADER_FOOTER);
            all.put(DocumentMethods.CLEAR_HEADER_FOOTER, CLEAR_HEADER_FOOTER);
            all.put(DocumentMethods.GET_PDF_STANDARD_TYPE, GET_PDF_STANDARD_TYPE);
            all.put(DocumentMethods.CONVERT_TO_PDF_STANDARD, CONVERT_TO_PDF_STANDARD);
            all.put(DocumentMethods.GET_OPTIMIZE_OPTIONS, GET_OPTIMIZE_OPTIONS);
            all.put(DocumentMethods.OPTIMIZE_DOCUMENT_TO_FILE, OPTIMIZE_DOCUMENT_TO_FILE);
            all.put(DocumentMethods.CANCEL_OPTIMIZE, CANCEL_OPTIMIZE);
            all.put(DocumentMethods.GET_BATES, GET_BATES);
            all.put(DocumentMethods.UPDATE_BATES, UPDATE_BATES);
            all.put(DocumentMethods.CLEAR_BATES, CLEAR_BATES);
            all.put(DocumentMethods.GET_BACKGROUND, GET_BACKGROUND);
            all.put(DocumentMethods.UPDATE_BACKGROUND, UPDATE_BACKGROUND);
            all.put(DocumentMethods.CLEAR_BACKGROUND, CLEAR_BACKGROUND);
            all.put(DocumentMethods.CREATE_WATERMARK, CREATE_WATERMARK);
            all.put(DocumentMethods.GET_WATERMARK_COUNT, GET_WATERMARK_COUNT);
            all.put(DocumentMethods.GET_WATERMARK, GET_WATERMARK);
            all.put(DocumentMethods.GET_WATERMARKS, GET_WATERMARKS);
            all.put(DocumentMethods.UPDATE_WATERMARK, UPDATE_WATERMARK);
            all.put(DocumentMethods.REMOVE_WATERMARK, REMOVE_WATERMARK);
            all.put(DocumentMethods.REMOVE_ALL_WATERMARKS, REMOVE_ALL_WATERMARKS);
            all.put(DocumentMethods.CLOSE, CLOSE);
            all.put(DocumentMethods.IMPORT_WIDGETS, IMPORT_WIDGETS);
            all.put(DocumentMethods.EXPORT_WIDGETS, EXPORT_WIDGETS);
            all.put(DocumentMethods.FLATTEN_ALL_PAGES, FLATTEN_ALL_PAGES);
            all.put(DocumentMethods.IMPORT_DOCUMENT, IMPORT_DOCUMENT);
            all.put(DocumentMethods.INSERT_BLANK_PAGE, INSERT_BLANK_PAGE);
            all.put(DocumentMethods.INSERT_PAGE_WITH_IMAGE_PATH, INSERT_PAGE_WITH_IMAGE_PATH);
            all.put(DocumentMethods.COPY_PAGE, COPY_PAGE);
            all.put(DocumentMethods.SPLIT_DOCUMENT_PAGES, SPLIT_DOCUMENT_PAGES);
            all.put(DocumentMethods.EXTRACT_IMAGES, EXTRACT_IMAGES);
            all.put(DocumentMethods.GET_DOCUMENT_PATH, GET_DOCUMENT_PATH);
            all.put(DocumentMethods.GET_ANNOTATIONS, GET_ANNOTATIONS);
            all.put(DocumentMethods.GET_WIDGETS, GET_WIDGETS);
            all.put(DocumentMethods.REMOVE_ANNOTATION, REMOVE_ANNOTATION);
            all.put(DocumentMethods.REMOVE_WIDGET, REMOVE_WIDGET);
            all.put(DocumentMethods.ADD_ANNOTATION_REPLY, ADD_ANNOTATION_REPLY);
            all.put(DocumentMethods.GET_ANNOTATION_REPLIES, GET_ANNOTATION_REPLIES);
            all.put(DocumentMethods.UPDATE_ANNOTATION_REPLY, UPDATE_ANNOTATION_REPLY);
            all.put(DocumentMethods.REMOVE_ANNOTATION_REPLY, REMOVE_ANNOTATION_REPLY);
            all.put(DocumentMethods.REMOVE_ALL_ANNOTATION_REPLIES, REMOVE_ALL_ANNOTATION_REPLIES);
            all.put(DocumentMethods.SET_ANNOTATION_MARK_STATE, SET_ANNOTATION_MARK_STATE);
            all.put(DocumentMethods.GET_ANNOTATION_MARK_STATE, GET_ANNOTATION_MARK_STATE);
            all.put(DocumentMethods.SET_ANNOTATION_REVIEW_STATE, SET_ANNOTATION_REVIEW_STATE);
            all.put(DocumentMethods.GET_ANNOTATION_REVIEW_STATE, GET_ANNOTATION_REVIEW_STATE);
            all.put(DocumentMethods.GET_OUTLINE_ROOT, GET_OUTLINE_ROOT);
            all.put(DocumentMethods.NEW_OUTLINE_ROOT, NEW_OUTLINE_ROOT);
            all.put(DocumentMethods.ADD_OUTLINE, ADD_OUTLINE);
            all.put(DocumentMethods.REMOVE_OUTLINE, REMOVE_OUTLINE);
            all.put(DocumentMethods.UPDATE_OUTLINE, UPDATE_OUTLINE);
            all.put(DocumentMethods.MOVE_TO_OUTLINE, MOVE_TO_OUTLINE);
            all.put(DocumentMethods.GET_BOOKMARKS, GET_BOOKMARKS);
            all.put(DocumentMethods.REMOVE_BOOKMARK, REMOVE_BOOKMARK);
            all.put(DocumentMethods.HAS_BOOKMARK, HAS_BOOKMARK);
            all.put(DocumentMethods.ADD_BOOKMARK, ADD_BOOKMARK);
            all.put(DocumentMethods.UPDATE_BOOKMARK, UPDATE_BOOKMARK);
            all.put(DocumentMethods.REMOVE_PAGES, REMOVE_PAGES);
            all.put(DocumentMethods.MOVE_PAGE, MOVE_PAGE);
            all.put(DocumentMethods.GET_PAGE_ROTATION, GET_PAGE_ROTATION);
            all.put(DocumentMethods.SET_PAGE_ROTATION, SET_PAGE_ROTATION);
            all.put(DocumentMethods.GET_DOCUMENT_INFO, GET_DOCUMENT_INFO);
            all.put(DocumentMethods.GET_MAJOR_VERSION, GET_MAJOR_VERSION);
            all.put(DocumentMethods.GET_MINOR_VERSION, GET_MINOR_VERSION);
            all.put(DocumentMethods.GET_PERMISSIONS_INFO, GET_PERMISSIONS_INFO);
            all.put(DocumentMethods.IS_LOCKED, IS_LOCKED);
            all.put(DocumentMethods.RENDER_PAGE, RENDER_PAGE);
            all.put(DocumentMethods.RENDER_ANNOTATION_APPEARANCE, RENDER_ANNOTATION_APPEARANCE);
            all.put(DocumentMethods.GET_PAGE_SIZE, GET_PAGE_SIZE);
            all.put(DocumentMethods.GET_PAGE_COORDINATE_SPACE, GET_PAGE_COORDINATE_SPACE);
            all.put(DocumentMethods.UPDATE_ANNOTATION, UPDATE_ANNOTATION);
            all.put(DocumentMethods.APPLY_REDACTION, APPLY_REDACTION);
            all.put(DocumentMethods.APPLY_REDACTIONS, APPLY_REDACTIONS);
            all.put(DocumentMethods.GET_DIGITAL_SIGNATURES, GET_DIGITAL_SIGNATURES);
            all.put(DocumentMethods.VERIFY_DIGITAL_SIGNATURE, VERIFY_DIGITAL_SIGNATURE);
            all.put(DocumentMethods.WRITE_SIGNATURE, WRITE_SIGNATURE);
            all.put(DocumentMethods.GET_LTV_READINESS, GET_LTV_READINESS);
            all.put(DocumentMethods.ADD_SIGNATURE_LTV, ADD_SIGNATURE_LTV);
            all.put(DocumentMethods.UPDATE_WIDGET, UPDATE_WIDGET);
            all.put(DocumentMethods.ADD_WIDGET_IMAGE_SIGNATURE, ADD_WIDGET_IMAGE_SIGNATURE);
            all.put(DocumentMethods.REMOVE_EDIT_AREA, REMOVE_EDIT_AREA);
            all.put(DocumentMethods.ADD_ANNOTATIONS, ADD_ANNOTATIONS);
            all.put(DocumentMethods.ADD_WIDGETS, ADD_WIDGETS);
            all.put(DocumentMethods.CREATE_NEW_TEXT_AREA, CREATE_NEW_TEXT_AREA);
            all.put(DocumentMethods.CREATE_NEW_IMAGE_AREA, CREATE_NEW_IMAGE_AREA);
            all.put(DocumentMethods.SEARCH_TEXT, SEARCH_TEXT);
            all.put(DocumentMethods.SEARCH_TEXT_SELECTION, SEARCH_TEXT_SELECTION);
            all.put(DocumentMethods.SEARCH_TEXT_CLEAR, SEARCH_TEXT_CLEAR);
            all.put(DocumentMethods.GET_SEARCH_TEXT, GET_SEARCH_TEXT);
            all.put(DocumentMethods.GET_PAGE_TEXT, GET_PAGE_TEXT);
            all.put(DocumentMethods.GET_PAGE_TEXT_IN_RECT, GET_PAGE_TEXT_IN_RECT);
            all.put(DocumentMethods.GET_PAGE_TEXT_LINES, GET_PAGE_TEXT_LINES);
            ALL = Collections.unmodifiableMap(all);
        }

        /** Every spec of this channel, keyed by method name. */
        public static Map<String, CPDFMethodSpec> all() {
            return ALL;
        }

        /** Returns the spec for {@code method}, or null when it is not in the contract. */
        public static CPDFMethodSpec find(String method) {
            return ALL.get(method);
        }
    }

    /** Method names of the com.compdfkit.flutter.ui.pdfviewer.<viewId> channel. */
    public static final class ViewerMethods {

        private ViewerMethods() {
        }

        public static final String SET_SCALE = "set_scale";
        public static final String GET_SCALE = "get_scale";
        public static final String SET_CAN_SCALE = "set_can_scale";
        public static final String SET_READ_BACKGROUND_COLOR = "set_read_background_color";
        public static final String SET_WIDGET_BACKGROUND_COLOR = "set_widget_background_color";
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
        public static final String SET_COVER_PAGE_MODE = "set_cover_page_mode";
        public static final String IS_COVER_PAGE_MODE = "is_cover_page_mode";
        public static final String SET_CROP_MODE = "set_crop_mode";
        public static final String IS_CROP_MODE = "is_crop_mode";
        public static final String SET_DISPLAY_PAGE_INDEX = "set_display_page_index";
        public static final String GET_CURRENT_PAGE_INDEX = "get_current_page_index";
        public static final String SET_PAGE_SAME_WIDTH = "set_page_same_width";
        public static final String IS_PAGE_IN_SCREEN = "is_page_in_screen";
        public static final String SET_FIXED_SCROLL = "set_fixed_scroll";
        public static final String GET_PAGE_SIZE = "get_page_size";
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
        public static final String RELOAD_PAGES = "reload_pages";
        public static final String RELOAD_PAGES_2 = "reload_pages_2";
        public static final String SET_ANNOTATION_MODE = "set_annotation_mode";
        public static final String GET_ANNOTATION_MODE = "get_annotation_mode";
        public static final String SET_FORM_CREATION_MODE = "set_form_creation_mode";
        public static final String GET_FORM_CREATION_MODE = "get_form_creation_mode";
        public static final String VERIFY_DIGITAL_SIGNATURE_STATUS = "verify_digital_signature_status";
        public static final String HIDE_DIGITAL_SIGN_STATUS_VIEW = "hide_digital_sign_status_view";
        public static final String CLEAR_DISPLAY_RECT = "clear_display_rect";
        public static final String DISMISS_CONTEXT_MENU = "dismiss_context_menu";
        public static final String SHOW_TEXT_SEARCH_VIEW = "show_text_search_view";
        public static final String HIDE_TEXT_SEARCH_VIEW = "hide_text_search_view";
        public static final String SAVE_CURRENT_INK = "save_current_ink";
        public static final String SAVE_CURRENT_PENCIL = "save_current_pencil";
        public static final String SHOW_DEFAULT_ANNOTATION_PROPERTIES_VIEW = "show_default_annotation_properties_view";
        public static final String SHOW_ANNOTATION_PROPERTIES_VIEW = "show_annotation_properties_view";
        public static final String SHOW_WIDGET_PROPERTIES_VIEW = "show_widget_properties_view";
        public static final String SHOW_EDIT_AREA_PROPERTIES_VIEW = "show_edit_area_properties_view";
        public static final String UPDATE_EVENT_SUBSCRIPTION = "update_event_subscription";
        public static final String ANNOTATIONS_VISIBLE = "annotations_visible";
        public static final String IS_ANNOTATIONS_VISIBLE = "is_annotations_visible";
        public static final String PREPARE_NEXT_SIGNATURE = "prepare_next_signature";
        public static final String PREPARE_NEXT_STAMP = "prepare_next_stamp";
        public static final String PREPARE_NEXT_IMAGE = "prepare_next_image";
        public static final String PREPARE_NEXT_LINK = "prepare_next_link";
        public static final String GET_DEFAULT_ANNOTATION_ATTR = "get_default_annotation_attr";
        public static final String SET_DEFAULT_ANNOTATION_ATTR = "set_default_annotation_attr";
        public static final String GET_DEFAULT_WIDGET_ATTR = "get_default_widget_attr";
        public static final String SET_DEFAULT_WIDGET_ATTR = "set_default_widget_attr";
        public static final String ANNOTATION_CAN_UNDO = "annotation_can_undo";
        public static final String ANNOTATION_CAN_REDO = "annotation_can_redo";
        public static final String ANNOTATION_UNDO = "annotation_undo";
        public static final String ANNOTATION_REDO = "annotation_redo";
        public static final String CHANGE_EDIT_TYPE = "change_edit_type";
        public static final String CONTENT_EDITOR_CAN_UNDO = "content_editor_can_undo";
        public static final String CONTENT_EDITOR_CAN_REDO = "content_editor_can_redo";
        public static final String CONTENT_EDITOR_UNDO = "content_editor_undo";
        public static final String CONTENT_EDITOR_REDO = "content_editor_redo";
    }

    /** Argument specs of the com.compdfkit.flutter.ui.pdfviewer.<viewId> channel. */
    public static final class ViewerSpecs {

        private ViewerSpecs() {
        }

        public static final CPDFMethodSpec SET_SCALE = new CPDFMethodSpec(
                ViewerMethods.SET_SCALE, ArgumentKind.VALUE,
                new String[]{},
                new String[]{},
                new String[]{"android", "ios"});

        public static final CPDFMethodSpec GET_SCALE = new CPDFMethodSpec(
                ViewerMethods.GET_SCALE, ArgumentKind.NONE,
                new String[]{},
                new String[]{},
                new String[]{"android", "ios"});

        public static final CPDFMethodSpec SET_CAN_SCALE = new CPDFMethodSpec(
                ViewerMethods.SET_CAN_SCALE, ArgumentKind.VALUE,
                new String[]{},
                new String[]{},
                new String[]{"android"});

        public static final CPDFMethodSpec SET_READ_BACKGROUND_COLOR = new CPDFMethodSpec(
                ViewerMethods.SET_READ_BACKGROUND_COLOR, ArgumentKind.MAP,
                new String[]{Keys.DISPLAY_MODE, Keys.COLOR},
                new String[]{},
                new String[]{"android", "ios"});

        public static final CPDFMethodSpec SET_WIDGET_BACKGROUND_COLOR = new CPDFMethodSpec(
                ViewerMethods.SET_WIDGET_BACKGROUND_COLOR, ArgumentKind.VALUE,
                new String[]{},
                new String[]{},
                new String[]{"android", "ios"});

        public static final CPDFMethodSpec GET_READ_BACKGROUND_COLOR = new CPDFMethodSpec(
                ViewerMethods.GET_READ_BACKGROUND_COLOR, ArgumentKind.NONE,
                new String[]{},
                new String[]{},
                new String[]{"android", "ios"});

        public static final CPDFMethodSpec SET_FORM_FIELD_HIGHLIGHT = new CPDFMethodSpec(
                ViewerMethods.SET_FORM_FIELD_HIGHLIGHT, ArgumentKind.VALUE,
                new String[]{},
                new String[]{},
                new String[]{"android", "ios"});

        public static final CPDFMethodSpec IS_FORM_FIELD_HIGHLIGHT = new CPDFMethodSpec(
                ViewerMethods.IS_FORM_FIELD_HIGHLIGHT, ArgumentKind.NONE,
                new String[]{},
                new String[]{},
                new String[]{"android", "ios"});

        public static final CPDFMethodSpec SET_LINK_HIGHLIGHT = new CPDFMethodSpec(
                ViewerMethods.SET_LINK_HIGHLIGHT, ArgumentKind.VALUE,
                new String[]{},
                new String[]{},
                new String[]{"android", "ios"});

        public static final CPDFMethodSpec IS_LINK_HIGHLIGHT = new CPDFMethodSpec(
                ViewerMethods.IS_LINK_HIGHLIGHT, ArgumentKind.NONE,
                new String[]{},
                new String[]{},
                new String[]{"android", "ios"});

        public static final CPDFMethodSpec SET_VERTICAL_MODE = new CPDFMethodSpec(
                ViewerMethods.SET_VERTICAL_MODE, ArgumentKind.VALUE,
                new String[]{},
                new String[]{},
                new String[]{"android", "ios"});

        public static final CPDFMethodSpec IS_VERTICAL_MODE = new CPDFMethodSpec(
                ViewerMethods.IS_VERTICAL_MODE, ArgumentKind.NONE,
                new String[]{},
                new String[]{},
                new String[]{"android", "ios"});

        public static final CPDFMethodSpec SET_MARGIN = new CPDFMethodSpec(
                ViewerMethods.SET_MARGIN, ArgumentKind.JSON,
                new String[]{Keys.LEFT, Keys.TOP, Keys.RIGHT, Keys.BOTTOM},
                new String[]{},
                new String[]{"android", "ios"});

        public static final CPDFMethodSpec SET_PAGE_SPACING = new CPDFMethodSpec(
                ViewerMethods.SET_PAGE_SPACING, ArgumentKind.VALUE,
                new String[]{},
                new String[]{},
                new String[]{"android", "ios"});

        public static final CPDFMethodSpec SET_CONTINUE_MODE = new CPDFMethodSpec(
                ViewerMethods.SET_CONTINUE_MODE, ArgumentKind.VALUE,
                new String[]{},
                new String[]{},
                new String[]{"android", "ios"});

        public static final CPDFMethodSpec IS_CONTINUE_MODE = new CPDFMethodSpec(
                ViewerMethods.IS_CONTINUE_MODE, ArgumentKind.NONE,
                new String[]{},
                new String[]{},
                new String[]{"android", "ios"});

        public static final CPDFMethodSpec SET_DOUBLE_PAGE_MODE = new CPDFMethodSpec(
                ViewerMethods.SET_DOUBLE_PAGE_MODE, ArgumentKind.VALUE,
                new String[]{},
                new String[]{},
                new String[]{"android", "ios"});

        public static final CPDFMethodSpec IS_DOUBLE_PAGE_MODE = new CPDFMethodSpec(
                ViewerMethods.IS_DOUBLE_PAGE_MODE, ArgumentKind.NONE,
                new String[]{},
                new String[]{},
                new String[]{"android", "ios"});

        public static final CPDFMethodSpec SET_COVER_PAGE_MODE = new CPDFMethodSpec(
                ViewerMethods.SET_COVER_PAGE_MODE, ArgumentKind.VALUE,
                new String[]{},
                new String[]{},
                new String[]{"android", "ios"});

        public static final CPDFMethodSpec IS_COVER_PAGE_MODE = new CPDFMethodSpec(
                ViewerMethods.IS_COVER_PAGE_MODE, ArgumentKind.NONE,
                new String[]{},
                new String[]{},
                new String[]{"android", "ios"});

        public static final CPDFMethodSpec SET_CROP_MODE = new CPDFMethodSpec(
                ViewerMethods.SET_CROP_MODE, ArgumentKind.VALUE,
                new String[]{},
                new String[]{},
                new String[]{"android", "ios"});

        public static final CPDFMethodSpec IS_CROP_MODE = new CPDFMethodSpec(
                ViewerMethods.IS_CROP_MODE, ArgumentKind.NONE,
                new String[]{},
                new String[]{},
                new String[]{"android", "ios"});

        public static final CPDFMethodSpec SET_DISPLAY_PAGE_INDEX = new CPDFMethodSpec(
                ViewerMethods.SET_DISPLAY_PAGE_INDEX, ArgumentKind.MAP,
                new String[]{Keys.VIEWER_PAGE_INDEX, Keys.ANIMATED, Keys.RECT_LIST},
                new String[]{},
                new String[]{"android", "ios"});

        public static final CPDFMethodSpec GET_CURRENT_PAGE_INDEX = new CPDFMethodSpec(
                ViewerMethods.GET_CURRENT_PAGE_INDEX, ArgumentKind.NONE,
                new String[]{},
                new String[]{},
                new String[]{"android", "ios"});

        public static final CPDFMethodSpec SET_PAGE_SAME_WIDTH = new CPDFMethodSpec(
                ViewerMethods.SET_PAGE_SAME_WIDTH, ArgumentKind.VALUE,
                new String[]{},
                new String[]{},
                new String[]{"android"});

        public static final CPDFMethodSpec IS_PAGE_IN_SCREEN = new CPDFMethodSpec(
                ViewerMethods.IS_PAGE_IN_SCREEN, ArgumentKind.VALUE,
                new String[]{},
                new String[]{},
                new String[]{"android"});

        public static final CPDFMethodSpec SET_FIXED_SCROLL = new CPDFMethodSpec(
                ViewerMethods.SET_FIXED_SCROLL, ArgumentKind.VALUE,
                new String[]{},
                new String[]{},
                new String[]{"android"});

        public static final CPDFMethodSpec GET_PAGE_SIZE = new CPDFMethodSpec(
                ViewerMethods.GET_PAGE_SIZE, ArgumentKind.MAP,
                new String[]{},
                new String[]{Keys.NO_ZOOM, Keys.VIEWER_PAGE_INDEX},
                new String[]{"android"});

        public static final CPDFMethodSpec SET_PREVIEW_MODE = new CPDFMethodSpec(
                ViewerMethods.SET_PREVIEW_MODE, ArgumentKind.VALUE,
                new String[]{},
                new String[]{},
                new String[]{"android", "ios"});

        public static final CPDFMethodSpec GET_PREVIEW_MODE = new CPDFMethodSpec(
                ViewerMethods.GET_PREVIEW_MODE, ArgumentKind.NONE,
                new String[]{},
                new String[]{},
                new String[]{"android", "ios"});

        public static final CPDFMethodSpec SHOW_THUMBNAIL_VIEW = new CPDFMethodSpec(
                ViewerMethods.SHOW_THUMBNAIL_VIEW, ArgumentKind.VALUE,
                new String[]{},
                new String[]{},
                new String[]{"android", "ios"});

        public static final CPDFMethodSpec SHOW_BOTA_VIEW = new CPDFMethodSpec(
                ViewerMethods.SHOW_BOTA_VIEW, ArgumentKind.NONE,
                new String[]{},
                new String[]{},
                new String[]{"android", "ios"});

        public static final CPDFMethodSpec SHOW_ADD_WATERMARK_VIEW = new CPDFMethodSpec(
                ViewerMethods.SHOW_ADD_WATERMARK_VIEW, ArgumentKind.VALUE,
                new String[]{},
                new String[]{},
                new String[]{"android", "ios"});

        public static final CPDFMethodSpec SHOW_SECURITY_VIEW = new CPDFMethodSpec(
                ViewerMethods.SHOW_SECURITY_VIEW, ArgumentKind.NONE,
                new String[]{},
                new String[]{},
                new String[]{"android", "ios"});

        public static final CPDFMethodSpec SHOW_DISPLAY_SETTINGS_VIEW = new CPDFMethodSpec(
                ViewerMethods.SHOW_DISPLAY_SETTINGS_VIEW, ArgumentKind.NONE,
                new String[]{},
                new String[]{},
                new String[]{"android", "ios"});

        public static final CPDFMethodSpec SHOW_DOCUMENT_INFO_VIEW = new CPDFMethodSpec(
                ViewerMethods.SHOW_DOCUMENT_INFO_VIEW, ArgumentKind.NONE,
                new String[]{},
                new String[]{},
                new String[]{"android", "ios"});

        public static final CPDFMethodSpec ENTER_SNIP_MODE = new CPDFMethodSpec(
                ViewerMethods.ENTER_SNIP_MODE, ArgumentKind.NONE,
                new String[]{},
                new String[]{},
                new String[]{"android", "ios"});

        public static final CPDFMethodSpec EXIT_SNIP_MODE = new CPDFMethodSpec(
                ViewerMethods.EXIT_SNIP_MODE, ArgumentKind.NONE,
                new String[]{},
                new String[]{},
                new String[]{"android", "ios"});

        public static final CPDFMethodSpec RELOAD_PAGES = new CPDFMethodSpec(
                ViewerMethods.RELOAD_PAGES, ArgumentKind.NONE,
                new String[]{},
                new String[]{},
                new String[]{"android", "ios"});

        public static final CPDFMethodSpec RELOAD_PAGES_2 = new CPDFMethodSpec(
                ViewerMethods.RELOAD_PAGES_2, ArgumentKind.NONE,
                new String[]{},
                new String[]{},
                new String[]{"android"});

        public static final CPDFMethodSpec SET_ANNOTATION_MODE = new CPDFMethodSpec(
                ViewerMethods.SET_ANNOTATION_MODE, ArgumentKind.VALUE,
                new String[]{},
                new String[]{},
                new String[]{"android", "ios"});

        public static final CPDFMethodSpec GET_ANNOTATION_MODE = new CPDFMethodSpec(
                ViewerMethods.GET_ANNOTATION_MODE, ArgumentKind.NONE,
                new String[]{},
                new String[]{},
                new String[]{"android", "ios"});

        public static final CPDFMethodSpec SET_FORM_CREATION_MODE = new CPDFMethodSpec(
                ViewerMethods.SET_FORM_CREATION_MODE, ArgumentKind.VALUE,
                new String[]{},
                new String[]{},
                new String[]{"android", "ios"});

        public static final CPDFMethodSpec GET_FORM_CREATION_MODE = new CPDFMethodSpec(
                ViewerMethods.GET_FORM_CREATION_MODE, ArgumentKind.NONE,
                new String[]{},
                new String[]{},
                new String[]{"android", "ios"});

        public static final CPDFMethodSpec VERIFY_DIGITAL_SIGNATURE_STATUS = new CPDFMethodSpec(
                ViewerMethods.VERIFY_DIGITAL_SIGNATURE_STATUS, ArgumentKind.NONE,
                new String[]{},
                new String[]{},
                new String[]{"android", "ios"});

        public static final CPDFMethodSpec HIDE_DIGITAL_SIGN_STATUS_VIEW = new CPDFMethodSpec(
                ViewerMethods.HIDE_DIGITAL_SIGN_STATUS_VIEW, ArgumentKind.NONE,
                new String[]{},
                new String[]{},
                new String[]{"android", "ios"});

        public static final CPDFMethodSpec CLEAR_DISPLAY_RECT = new CPDFMethodSpec(
                ViewerMethods.CLEAR_DISPLAY_RECT, ArgumentKind.NONE,
                new String[]{},
                new String[]{},
                new String[]{"android", "ios"});

        public static final CPDFMethodSpec DISMISS_CONTEXT_MENU = new CPDFMethodSpec(
                ViewerMethods.DISMISS_CONTEXT_MENU, ArgumentKind.NONE,
                new String[]{},
                new String[]{},
                new String[]{"android", "ios"});

        public static final CPDFMethodSpec SHOW_TEXT_SEARCH_VIEW = new CPDFMethodSpec(
                ViewerMethods.SHOW_TEXT_SEARCH_VIEW, ArgumentKind.NONE,
                new String[]{},
                new String[]{},
                new String[]{"android", "ios"});

        public static final CPDFMethodSpec HIDE_TEXT_SEARCH_VIEW = new CPDFMethodSpec(
                ViewerMethods.HIDE_TEXT_SEARCH_VIEW, ArgumentKind.NONE,
                new String[]{},
                new String[]{},
                new String[]{"android", "ios"});

        public static final CPDFMethodSpec SAVE_CURRENT_INK = new CPDFMethodSpec(
                ViewerMethods.SAVE_CURRENT_INK, ArgumentKind.NONE,
                new String[]{},
                new String[]{},
                new String[]{"android", "ios"});

        public static final CPDFMethodSpec SAVE_CURRENT_PENCIL = new CPDFMethodSpec(
                ViewerMethods.SAVE_CURRENT_PENCIL, ArgumentKind.NONE,
                new String[]{},
                new String[]{},
                new String[]{"ios"});

        public static final CPDFMethodSpec SHOW_DEFAULT_ANNOTATION_PROPERTIES_VIEW = new CPDFMethodSpec(
                ViewerMethods.SHOW_DEFAULT_ANNOTATION_PROPERTIES_VIEW, ArgumentKind.VALUE,
                new String[]{},
                new String[]{},
                new String[]{"android", "ios"});

        public static final CPDFMethodSpec SHOW_ANNOTATION_PROPERTIES_VIEW = new CPDFMethodSpec(
                ViewerMethods.SHOW_ANNOTATION_PROPERTIES_VIEW, ArgumentKind.JSON,
                new String[]{Keys.PAGE, Keys.UUID},
                new String[]{},
                new String[]{"android", "ios"});

        public static final CPDFMethodSpec SHOW_WIDGET_PROPERTIES_VIEW = new CPDFMethodSpec(
                ViewerMethods.SHOW_WIDGET_PROPERTIES_VIEW, ArgumentKind.JSON,
                new String[]{Keys.PAGE, Keys.UUID},
                new String[]{},
                new String[]{"android", "ios"});

        public static final CPDFMethodSpec SHOW_EDIT_AREA_PROPERTIES_VIEW = new CPDFMethodSpec(
                ViewerMethods.SHOW_EDIT_AREA_PROPERTIES_VIEW, ArgumentKind.JSON,
                new String[]{Keys.PAGE, Keys.UUID, Keys.TYPE},
                new String[]{},
                new String[]{"android", "ios"});

        public static final CPDFMethodSpec UPDATE_EVENT_SUBSCRIPTION = new CPDFMethodSpec(
                ViewerMethods.UPDATE_EVENT_SUBSCRIPTION, ArgumentKind.MAP,
                new String[]{Keys.EVENT, Keys.SUBSCRIBE},
                new String[]{},
                new String[]{"android", "ios"});

        public static final CPDFMethodSpec ANNOTATIONS_VISIBLE = new CPDFMethodSpec(
                ViewerMethods.ANNOTATIONS_VISIBLE, ArgumentKind.VALUE,
                new String[]{},
                new String[]{},
                new String[]{"android", "ios"});

        public static final CPDFMethodSpec IS_ANNOTATIONS_VISIBLE = new CPDFMethodSpec(
                ViewerMethods.IS_ANNOTATIONS_VISIBLE, ArgumentKind.NONE,
                new String[]{},
                new String[]{},
                new String[]{"android", "ios"});

        public static final CPDFMethodSpec PREPARE_NEXT_SIGNATURE = new CPDFMethodSpec(
                ViewerMethods.PREPARE_NEXT_SIGNATURE, ArgumentKind.VALUE,
                new String[]{},
                new String[]{},
                new String[]{"android", "ios"});

        public static final CPDFMethodSpec PREPARE_NEXT_STAMP = new CPDFMethodSpec(
                ViewerMethods.PREPARE_NEXT_STAMP, ArgumentKind.MAP,
                new String[]{Keys.TYPE},
                new String[]{Keys.STAMP_IMAGE_PATH, Keys.STANDARD_STAMP, Keys.CONTENT, Keys.DATE, Keys.SHAPE, Keys.COLOR},
                new String[]{"android", "ios"});

        public static final CPDFMethodSpec PREPARE_NEXT_IMAGE = new CPDFMethodSpec(
                ViewerMethods.PREPARE_NEXT_IMAGE, ArgumentKind.VALUE,
                new String[]{},
                new String[]{},
                new String[]{"android", "ios"});

        public static final CPDFMethodSpec PREPARE_NEXT_LINK = new CPDFMethodSpec(
                ViewerMethods.PREPARE_NEXT_LINK, ArgumentKind.JSON,
                new String[]{Keys.PAGE, Keys.UUID},
                new String[]{},
                new String[]{"android"});

        public static final CPDFMethodSpec GET_DEFAULT_ANNOTATION_ATTR = new CPDFMethodSpec(
                ViewerMethods.GET_DEFAULT_ANNOTATION_ATTR, ArgumentKind.NONE,
                new String[]{},
                new String[]{},
                new String[]{"android", "ios"});

        public static final CPDFMethodSpec SET_DEFAULT_ANNOTATION_ATTR = new CPDFMethodSpec(
                ViewerMethods.SET_DEFAULT_ANNOTATION_ATTR, ArgumentKind.MAP,
                new String[]{Keys.TYPE, Keys.ATTR},
                new String[]{},
                new String[]{"android", "ios"});

        public static final CPDFMethodSpec GET_DEFAULT_WIDGET_ATTR = new CPDFMethodSpec(
                ViewerMethods.GET_DEFAULT_WIDGET_ATTR, ArgumentKind.NONE,
                new String[]{},
                new String[]{},
                new String[]{"android", "ios"});

        public static final CPDFMethodSpec SET_DEFAULT_WIDGET_ATTR = new CPDFMethodSpec(
                ViewerMethods.SET_DEFAULT_WIDGET_ATTR, ArgumentKind.MAP,
                new String[]{Keys.TYPE, Keys.ATTR},
                new String[]{},
                new String[]{"android", "ios"});

        public static final CPDFMethodSpec ANNOTATION_CAN_UNDO = new CPDFMethodSpec(
                ViewerMethods.ANNOTATION_CAN_UNDO, ArgumentKind.NONE,
                new String[]{},
                new String[]{},
                new String[]{"android", "ios"});

        public static final CPDFMethodSpec ANNOTATION_CAN_REDO = new CPDFMethodSpec(
                ViewerMethods.ANNOTATION_CAN_REDO, ArgumentKind.NONE,
                new String[]{},
                new String[]{},
                new String[]{"android", "ios"});

        public static final CPDFMethodSpec ANNOTATION_UNDO = new CPDFMethodSpec(
                ViewerMethods.ANNOTATION_UNDO, ArgumentKind.NONE,
                new String[]{},
                new String[]{},
                new String[]{"android", "ios"});

        public static final CPDFMethodSpec ANNOTATION_REDO = new CPDFMethodSpec(
                ViewerMethods.ANNOTATION_REDO, ArgumentKind.NONE,
                new String[]{},
                new String[]{},
                new String[]{"android", "ios"});

        public static final CPDFMethodSpec CHANGE_EDIT_TYPE = new CPDFMethodSpec(
                ViewerMethods.CHANGE_EDIT_TYPE, ArgumentKind.VALUE,
                new String[]{},
                new String[]{},
                new String[]{"android", "ios"});

        public static final CPDFMethodSpec CONTENT_EDITOR_CAN_UNDO = new CPDFMethodSpec(
                ViewerMethods.CONTENT_EDITOR_CAN_UNDO, ArgumentKind.NONE,
                new String[]{},
                new String[]{},
                new String[]{"android", "ios"});

        public static final CPDFMethodSpec CONTENT_EDITOR_CAN_REDO = new CPDFMethodSpec(
                ViewerMethods.CONTENT_EDITOR_CAN_REDO, ArgumentKind.NONE,
                new String[]{},
                new String[]{},
                new String[]{"android", "ios"});

        public static final CPDFMethodSpec CONTENT_EDITOR_UNDO = new CPDFMethodSpec(
                ViewerMethods.CONTENT_EDITOR_UNDO, ArgumentKind.NONE,
                new String[]{},
                new String[]{},
                new String[]{"android", "ios"});

        public static final CPDFMethodSpec CONTENT_EDITOR_REDO = new CPDFMethodSpec(
                ViewerMethods.CONTENT_EDITOR_REDO, ArgumentKind.NONE,
                new String[]{},
                new String[]{},
                new String[]{"android", "ios"});

        private static final Map<String, CPDFMethodSpec> ALL;

        static {
            Map<String, CPDFMethodSpec> all = new LinkedHashMap<>();
            all.put(ViewerMethods.SET_SCALE, SET_SCALE);
            all.put(ViewerMethods.GET_SCALE, GET_SCALE);
            all.put(ViewerMethods.SET_CAN_SCALE, SET_CAN_SCALE);
            all.put(ViewerMethods.SET_READ_BACKGROUND_COLOR, SET_READ_BACKGROUND_COLOR);
            all.put(ViewerMethods.SET_WIDGET_BACKGROUND_COLOR, SET_WIDGET_BACKGROUND_COLOR);
            all.put(ViewerMethods.GET_READ_BACKGROUND_COLOR, GET_READ_BACKGROUND_COLOR);
            all.put(ViewerMethods.SET_FORM_FIELD_HIGHLIGHT, SET_FORM_FIELD_HIGHLIGHT);
            all.put(ViewerMethods.IS_FORM_FIELD_HIGHLIGHT, IS_FORM_FIELD_HIGHLIGHT);
            all.put(ViewerMethods.SET_LINK_HIGHLIGHT, SET_LINK_HIGHLIGHT);
            all.put(ViewerMethods.IS_LINK_HIGHLIGHT, IS_LINK_HIGHLIGHT);
            all.put(ViewerMethods.SET_VERTICAL_MODE, SET_VERTICAL_MODE);
            all.put(ViewerMethods.IS_VERTICAL_MODE, IS_VERTICAL_MODE);
            all.put(ViewerMethods.SET_MARGIN, SET_MARGIN);
            all.put(ViewerMethods.SET_PAGE_SPACING, SET_PAGE_SPACING);
            all.put(ViewerMethods.SET_CONTINUE_MODE, SET_CONTINUE_MODE);
            all.put(ViewerMethods.IS_CONTINUE_MODE, IS_CONTINUE_MODE);
            all.put(ViewerMethods.SET_DOUBLE_PAGE_MODE, SET_DOUBLE_PAGE_MODE);
            all.put(ViewerMethods.IS_DOUBLE_PAGE_MODE, IS_DOUBLE_PAGE_MODE);
            all.put(ViewerMethods.SET_COVER_PAGE_MODE, SET_COVER_PAGE_MODE);
            all.put(ViewerMethods.IS_COVER_PAGE_MODE, IS_COVER_PAGE_MODE);
            all.put(ViewerMethods.SET_CROP_MODE, SET_CROP_MODE);
            all.put(ViewerMethods.IS_CROP_MODE, IS_CROP_MODE);
            all.put(ViewerMethods.SET_DISPLAY_PAGE_INDEX, SET_DISPLAY_PAGE_INDEX);
            all.put(ViewerMethods.GET_CURRENT_PAGE_INDEX, GET_CURRENT_PAGE_INDEX);
            all.put(ViewerMethods.SET_PAGE_SAME_WIDTH, SET_PAGE_SAME_WIDTH);
            all.put(ViewerMethods.IS_PAGE_IN_SCREEN, IS_PAGE_IN_SCREEN);
            all.put(ViewerMethods.SET_FIXED_SCROLL, SET_FIXED_SCROLL);
            all.put(ViewerMethods.GET_PAGE_SIZE, GET_PAGE_SIZE);
            all.put(ViewerMethods.SET_PREVIEW_MODE, SET_PREVIEW_MODE);
            all.put(ViewerMethods.GET_PREVIEW_MODE, GET_PREVIEW_MODE);
            all.put(ViewerMethods.SHOW_THUMBNAIL_VIEW, SHOW_THUMBNAIL_VIEW);
            all.put(ViewerMethods.SHOW_BOTA_VIEW, SHOW_BOTA_VIEW);
            all.put(ViewerMethods.SHOW_ADD_WATERMARK_VIEW, SHOW_ADD_WATERMARK_VIEW);
            all.put(ViewerMethods.SHOW_SECURITY_VIEW, SHOW_SECURITY_VIEW);
            all.put(ViewerMethods.SHOW_DISPLAY_SETTINGS_VIEW, SHOW_DISPLAY_SETTINGS_VIEW);
            all.put(ViewerMethods.SHOW_DOCUMENT_INFO_VIEW, SHOW_DOCUMENT_INFO_VIEW);
            all.put(ViewerMethods.ENTER_SNIP_MODE, ENTER_SNIP_MODE);
            all.put(ViewerMethods.EXIT_SNIP_MODE, EXIT_SNIP_MODE);
            all.put(ViewerMethods.RELOAD_PAGES, RELOAD_PAGES);
            all.put(ViewerMethods.RELOAD_PAGES_2, RELOAD_PAGES_2);
            all.put(ViewerMethods.SET_ANNOTATION_MODE, SET_ANNOTATION_MODE);
            all.put(ViewerMethods.GET_ANNOTATION_MODE, GET_ANNOTATION_MODE);
            all.put(ViewerMethods.SET_FORM_CREATION_MODE, SET_FORM_CREATION_MODE);
            all.put(ViewerMethods.GET_FORM_CREATION_MODE, GET_FORM_CREATION_MODE);
            all.put(ViewerMethods.VERIFY_DIGITAL_SIGNATURE_STATUS, VERIFY_DIGITAL_SIGNATURE_STATUS);
            all.put(ViewerMethods.HIDE_DIGITAL_SIGN_STATUS_VIEW, HIDE_DIGITAL_SIGN_STATUS_VIEW);
            all.put(ViewerMethods.CLEAR_DISPLAY_RECT, CLEAR_DISPLAY_RECT);
            all.put(ViewerMethods.DISMISS_CONTEXT_MENU, DISMISS_CONTEXT_MENU);
            all.put(ViewerMethods.SHOW_TEXT_SEARCH_VIEW, SHOW_TEXT_SEARCH_VIEW);
            all.put(ViewerMethods.HIDE_TEXT_SEARCH_VIEW, HIDE_TEXT_SEARCH_VIEW);
            all.put(ViewerMethods.SAVE_CURRENT_INK, SAVE_CURRENT_INK);
            all.put(ViewerMethods.SAVE_CURRENT_PENCIL, SAVE_CURRENT_PENCIL);
            all.put(ViewerMethods.SHOW_DEFAULT_ANNOTATION_PROPERTIES_VIEW, SHOW_DEFAULT_ANNOTATION_PROPERTIES_VIEW);
            all.put(ViewerMethods.SHOW_ANNOTATION_PROPERTIES_VIEW, SHOW_ANNOTATION_PROPERTIES_VIEW);
            all.put(ViewerMethods.SHOW_WIDGET_PROPERTIES_VIEW, SHOW_WIDGET_PROPERTIES_VIEW);
            all.put(ViewerMethods.SHOW_EDIT_AREA_PROPERTIES_VIEW, SHOW_EDIT_AREA_PROPERTIES_VIEW);
            all.put(ViewerMethods.UPDATE_EVENT_SUBSCRIPTION, UPDATE_EVENT_SUBSCRIPTION);
            all.put(ViewerMethods.ANNOTATIONS_VISIBLE, ANNOTATIONS_VISIBLE);
            all.put(ViewerMethods.IS_ANNOTATIONS_VISIBLE, IS_ANNOTATIONS_VISIBLE);
            all.put(ViewerMethods.PREPARE_NEXT_SIGNATURE, PREPARE_NEXT_SIGNATURE);
            all.put(ViewerMethods.PREPARE_NEXT_STAMP, PREPARE_NEXT_STAMP);
            all.put(ViewerMethods.PREPARE_NEXT_IMAGE, PREPARE_NEXT_IMAGE);
            all.put(ViewerMethods.PREPARE_NEXT_LINK, PREPARE_NEXT_LINK);
            all.put(ViewerMethods.GET_DEFAULT_ANNOTATION_ATTR, GET_DEFAULT_ANNOTATION_ATTR);
            all.put(ViewerMethods.SET_DEFAULT_ANNOTATION_ATTR, SET_DEFAULT_ANNOTATION_ATTR);
            all.put(ViewerMethods.GET_DEFAULT_WIDGET_ATTR, GET_DEFAULT_WIDGET_ATTR);
            all.put(ViewerMethods.SET_DEFAULT_WIDGET_ATTR, SET_DEFAULT_WIDGET_ATTR);
            all.put(ViewerMethods.ANNOTATION_CAN_UNDO, ANNOTATION_CAN_UNDO);
            all.put(ViewerMethods.ANNOTATION_CAN_REDO, ANNOTATION_CAN_REDO);
            all.put(ViewerMethods.ANNOTATION_UNDO, ANNOTATION_UNDO);
            all.put(ViewerMethods.ANNOTATION_REDO, ANNOTATION_REDO);
            all.put(ViewerMethods.CHANGE_EDIT_TYPE, CHANGE_EDIT_TYPE);
            all.put(ViewerMethods.CONTENT_EDITOR_CAN_UNDO, CONTENT_EDITOR_CAN_UNDO);
            all.put(ViewerMethods.CONTENT_EDITOR_CAN_REDO, CONTENT_EDITOR_CAN_REDO);
            all.put(ViewerMethods.CONTENT_EDITOR_UNDO, CONTENT_EDITOR_UNDO);
            all.put(ViewerMethods.CONTENT_EDITOR_REDO, CONTENT_EDITOR_REDO);
            ALL = Collections.unmodifiableMap(all);
        }

        /** Every spec of this channel, keyed by method name. */
        public static Map<String, CPDFMethodSpec> all() {
            return ALL;
        }

        /** Returns the spec for {@code method}, or null when it is not in the contract. */
        public static CPDFMethodSpec find(String method) {
            return ALL.get(method);
        }
    }
}
