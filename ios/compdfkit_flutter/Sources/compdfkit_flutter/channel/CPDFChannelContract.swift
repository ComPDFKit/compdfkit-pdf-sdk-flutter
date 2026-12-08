//
//  Copyright © 2014-2026 PDF Technologies, Inc. All Rights Reserved.
//
//  THIS SOURCE CODE AND ANY ACCOMPANYING DOCUMENTATION ARE PROTECTED BY INTERNATIONAL COPYRIGHT LAW
//  AND MAY NOT BE RESOLD OR REDISTRIBUTED. USAGE IS BOUND TO THE ComPDFKit LICENSE AGREEMENT.
//  UNAUTHORIZED REPRODUCTION OR DISTRIBUTION IS SUBJECT TO CIVIL AND CRIMINAL PENALTIES.
//  This notice may not be removed from this file.
//

// GENERATED FILE - DO NOT EDIT. Source: tool/channel_contract/cpdf_channel_contract.json. Regenerate with: python3 tool/channel_contract/generate.py

import Foundation

/// Argument keys shared by every MethodChannel call.
enum CPDFChannelKeys {
    static let addSysFont = "add_sys_font"
    static let allowPrint = "allow_print"
    static let allowView = "allow_view"
    static let allowsCopying = "allows_copying"
    static let allowsPrinting = "allows_printing"
    static let androidOnlineLicense = "androidOnlineLicense"
    static let animated = "animated"
    static let annotations = "annotations"
    static let attr = "attr"
    static let backgroundColor = "background_color"
    static let bottom = "bottom"
    static let childDirectoryName = "child_directory_name"
    static let color = "color"
    static let compression = "compression"
    static let config = "config"
    static let configuration = "configuration"
    static let content = "content"
    static let contentsOnly = "contents_only"
    static let data = "data"
    static let date = "date"
    static let defaultOptions = "default_options"
    static let dirPath = "dir_path"
    static let directoryPath = "directory_path"
    static let displayMode = "displayMode"
    static let document = "document"
    static let drawAnnot = "draw_annot"
    static let drawForm = "draw_form"
    static let encryptAlgo = "encrypt_algo"
    static let event = "event"
    static let exportDirectory = "export_directory"
    static let exportImage = "export_image"
    static let exportImages = "export_images"
    static let fileName = "file_name"
    static let filePath = "file_path"
    static let fontSize = "font_size"
    static let fontSubSet = "font_sub_set"
    static let fontSubset = "font_subset"
    static let fromIndex = "from_index"
    static let height = "height"
    static let horizontalAlignment = "horizontal_alignment"
    static let horizontalOffset = "horizontal_offset"
    static let horizontalSpacing = "horizontal_spacing"
    static let imageData = "image_data"
    static let imagePath = "image_path"
    static let index = "index"
    static let insertIndex = "insert_index"
    static let insertPosition = "insert_position"
    static let iosOnlineLicense = "iosOnlineLicense"
    static let isFront = "is_front"
    static let isTilePage = "is_tile_page"
    static let jpegQuality = "jpeg_quality"
    static let key = "key"
    static let keywords = "keywords"
    static let left = "left"
    static let length = "length"
    static let location = "location"
    static let margin = "margin"
    static let markState = "mark_state"
    static let maxWidth = "max_width"
    static let mimeType = "mime_type"
    static let nativeId = "native_id"
    static let newParentUuid = "new_parent_uuid"
    static let noZoom = "noZoom"
    static let opacity = "opacity"
    static let openFilePath = "filePath"
    static let options = "options"
    static let outputPath = "output_path"
    static let ownerPassword = "owner_password"
    static let page = "page"
    static let pageHeight = "page_height"
    static let pageIndex = "page_index"
    static let pageOffset = "page_offset"
    static let pageWidth = "page_width"
    static let pages = "pages"
    static let parentUuid = "parent_uuid"
    static let password = "password"
    static let path = "path"
    static let preserveSource = "preserve_source"
    static let rect = "rect"
    static let rectList = "rectList"
    static let removeSecurity = "remove_security"
    static let replyKey = "reply_key"
    static let reviewState = "review_state"
    static let right = "right"
    static let rotation = "rotation"
    static let rule = "rule"
    static let saveIncremental = "save_incremental"
    static let savePath = "save_path"
    static let scale = "scale"
    static let searchOptions = "search_options"
    static let shape = "shape"
    static let signatureIndex = "signature_index"
    static let slots = "slots"
    static let stampImagePath = "imagePath"
    static let standardStamp = "standardStamp"
    static let subject = "subject"
    static let subscribe = "subscribe"
    static let textColor = "text_color"
    static let textContent = "text_content"
    static let textRangeIndex = "text_range_index"
    static let title = "title"
    static let toIndex = "to_index"
    static let top = "top"
    static let trustedDirectory = "trusted_directory"
    static let type = "type"
    static let usage = "usage"
    static let userPassword = "user_password"
    static let uuid = "uuid"
    static let valueOnly = "value_only"
    static let verticalAlignment = "vertical_alignment"
    static let verticalOffset = "vertical_offset"
    static let verticalSpacing = "vertical_spacing"
    static let viewerPageIndex = "pageIndex"
    static let widgets = "widgets"
    static let width = "width"
    static let x = "x"
    static let y = "y"
}

/// Error codes reported by the argument decoder.
enum CPDFChannelErrors {
    static let invalidArgument = "INVALID_ARGUMENT"
}

/// Methods of the `com.compdfkit.flutter.plugin` channel.
enum CPDFSdkMethods {
    static let initSdk = CPDFMethodSpec(name: "init_sdk", arguments: .map, required: [CPDFChannelKeys.key], optional: [], platforms: [.android, .ios])
    static let initSdkKeys = CPDFMethodSpec(name: "init_sdk_keys", arguments: .map, required: [CPDFChannelKeys.androidOnlineLicense, CPDFChannelKeys.iosOnlineLicense], optional: [], platforms: [.android, .ios])
    static let initSdkWithPath = CPDFMethodSpec(name: "init_sdk_with_path", arguments: .value, required: [], optional: [], platforms: [.android, .ios])
    static let sdkVersionCode = CPDFMethodSpec(name: "sdk_version_code", arguments: .none, required: [], optional: [], platforms: [.android, .ios])
    static let sdkBuildTag = CPDFMethodSpec(name: "sdk_build_tag", arguments: .none, required: [], optional: [], platforms: [.android, .ios])
    static let openDocument = CPDFMethodSpec(name: "open_document", arguments: .map, required: [CPDFChannelKeys.document, CPDFChannelKeys.password, CPDFChannelKeys.configuration], optional: [], platforms: [.android, .ios])
    static let getTemporaryDirectory = CPDFMethodSpec(name: "get_temporary_directory", arguments: .none, required: [], optional: [], platforms: [.android, .ios])
    static let removeSignFileList = CPDFMethodSpec(name: "remove_sign_file_list", arguments: .none, required: [], optional: [], platforms: [.android, .ios])
    static let pickFile = CPDFMethodSpec(name: "pick_file", arguments: .none, required: [], optional: [], platforms: [.android, .ios])
    static let createUri = CPDFMethodSpec(name: "create_uri", arguments: .map, required: [CPDFChannelKeys.fileName, CPDFChannelKeys.childDirectoryName, CPDFChannelKeys.mimeType], optional: [], platforms: [.android, .ios])
    static let setImportFontDirectory = CPDFMethodSpec(name: "set_import_font_directory", arguments: .map, required: [CPDFChannelKeys.dirPath, CPDFChannelKeys.addSysFont], optional: [], platforms: [.android, .ios])
    static let updateImportFontDirectory = CPDFMethodSpec(name: "update_import_font_directory", arguments: .map, required: [CPDFChannelKeys.dirPath, CPDFChannelKeys.addSysFont], optional: [], platforms: [.android, .ios])
    static let createDocumentPlugin = CPDFMethodSpec(name: "create_document_plugin", arguments: .value, required: [], optional: [], platforms: [.android, .ios])
    static let createDocument = CPDFMethodSpec(name: "create_document", arguments: .value, required: [], optional: [], platforms: [.android, .ios])
    static let generatePkcs12Certificate = CPDFMethodSpec(name: "generate_pkcs12_certificate", arguments: .json, required: [CPDFChannelKeys.subject, CPDFChannelKeys.password, CPDFChannelKeys.outputPath], optional: [CPDFChannelKeys.usage], platforms: [.android, .ios])
    static let checkPkcs12CertificatePassword = CPDFMethodSpec(name: "check_pkcs12_certificate_password", arguments: .map, required: [CPDFChannelKeys.path, CPDFChannelKeys.password], optional: [], platforms: [.android, .ios])
    static let loadPkcs12Certificate = CPDFMethodSpec(name: "load_pkcs12_certificate", arguments: .map, required: [CPDFChannelKeys.path, CPDFChannelKeys.password], optional: [], platforms: [.android, .ios])
    static let configureTrustedCertificateDirectories = CPDFMethodSpec(name: "configure_trusted_certificate_directories", arguments: .map, required: [CPDFChannelKeys.trustedDirectory, CPDFChannelKeys.exportDirectory], optional: [], platforms: [.android, .ios])
    static let addTrustedCertificate = CPDFMethodSpec(name: "add_trusted_certificate", arguments: .map, required: [CPDFChannelKeys.path, CPDFChannelKeys.password], optional: [], platforms: [.android, .ios])
    static let getFonts = CPDFMethodSpec(name: "get_fonts", arguments: .none, required: [], optional: [], platforms: [.android, .ios])

    static let all: [CPDFMethodSpec] = [
        initSdk,
        initSdkKeys,
        initSdkWithPath,
        sdkVersionCode,
        sdkBuildTag,
        openDocument,
        getTemporaryDirectory,
        removeSignFileList,
        pickFile,
        createUri,
        setImportFontDirectory,
        updateImportFontDirectory,
        createDocumentPlugin,
        createDocument,
        generatePkcs12Certificate,
        checkPkcs12CertificatePassword,
        loadPkcs12Certificate,
        configureTrustedCertificateDirectories,
        addTrustedCertificate,
        getFonts,
    ]

    private static let byName: [String: CPDFMethodSpec] =
        Dictionary(uniqueKeysWithValues: all.map { ($0.name, $0) })

    /// Returns the spec for `method`, or nil when it is not in the contract.
    static func find(_ method: String) -> CPDFMethodSpec? {
        return byName[method]
    }
}

/// Methods of the `com.compdfkit.flutter.document_<id>` channel.
enum CPDFDocumentMethods {
    static let openDocument = CPDFMethodSpec(name: "open_document", arguments: .map, required: [CPDFChannelKeys.openFilePath, CPDFChannelKeys.password], optional: [], platforms: [.android, .ios])
    static let getFileName = CPDFMethodSpec(name: "get_file_name", arguments: .none, required: [], optional: [], platforms: [.android, .ios])
    static let isEncrypted = CPDFMethodSpec(name: "is_encrypted", arguments: .none, required: [], optional: [], platforms: [.android, .ios])
    static let isImageDoc = CPDFMethodSpec(name: "is_image_doc", arguments: .none, required: [], optional: [], platforms: [.android, .ios])
    static let getPermissions = CPDFMethodSpec(name: "get_permissions", arguments: .none, required: [], optional: [], platforms: [.android, .ios])
    static let checkOwnerUnlocked = CPDFMethodSpec(name: "check_owner_unlocked", arguments: .none, required: [], optional: [], platforms: [.android, .ios])
    static let checkOwnerPassword = CPDFMethodSpec(name: "check_owner_password", arguments: .map, required: [CPDFChannelKeys.password], optional: [], platforms: [.android, .ios])
    static let hasChange = CPDFMethodSpec(name: "has_change", arguments: .none, required: [], optional: [], platforms: [.android, .ios])
    static let importAnnotations = CPDFMethodSpec(name: "import_annotations", arguments: .value, required: [], optional: [], platforms: [.android, .ios])
    static let exportAnnotations = CPDFMethodSpec(name: "export_annotations", arguments: .none, required: [], optional: [], platforms: [.android, .ios])
    static let removeAllAnnotations = CPDFMethodSpec(name: "remove_all_annotations", arguments: .none, required: [], optional: [], platforms: [.android, .ios])
    static let getPageCount = CPDFMethodSpec(name: "get_page_count", arguments: .none, required: [], optional: [], platforms: [.android, .ios])
    static let save = CPDFMethodSpec(name: "save", arguments: .map, required: [CPDFChannelKeys.saveIncremental, CPDFChannelKeys.fontSubSet], optional: [], platforms: [.android, .ios])
    static let saveAs = CPDFMethodSpec(name: "save_as", arguments: .map, required: [CPDFChannelKeys.savePath, CPDFChannelKeys.removeSecurity, CPDFChannelKeys.fontSubSet], optional: [CPDFChannelKeys.preserveSource], platforms: [.android, .ios])
    static let print = CPDFMethodSpec(name: "print", arguments: .none, required: [], optional: [], platforms: [.android, .ios])
    static let removePassword = CPDFMethodSpec(name: "remove_password", arguments: .none, required: [], optional: [], platforms: [.android, .ios])
    static let setPassword = CPDFMethodSpec(name: "set_password", arguments: .map, required: [CPDFChannelKeys.userPassword, CPDFChannelKeys.ownerPassword, CPDFChannelKeys.allowsPrinting, CPDFChannelKeys.allowsCopying, CPDFChannelKeys.encryptAlgo], optional: [], platforms: [.android, .ios])
    static let getEncryptAlgorithm = CPDFMethodSpec(name: "get_encrypt_algorithm", arguments: .none, required: [], optional: [], platforms: [.android, .ios])
    static let getHeaderFooter = CPDFMethodSpec(name: "get_header_footer", arguments: .none, required: [], optional: [], platforms: [.android, .ios])
    static let updateHeaderFooter = CPDFMethodSpec(name: "update_header_footer", arguments: .json, required: [], optional: [CPDFChannelKeys.margin, CPDFChannelKeys.pages, CPDFChannelKeys.slots], platforms: [.android, .ios])
    static let clearHeaderFooter = CPDFMethodSpec(name: "clear_header_footer", arguments: .none, required: [], optional: [], platforms: [.android, .ios])
    static let getPdfStandardType = CPDFMethodSpec(name: "get_pdf_standard_type", arguments: .none, required: [], optional: [], platforms: [.android, .ios])
    static let convertToPdfStandard = CPDFMethodSpec(name: "convert_to_pdf_standard", arguments: .map, required: [CPDFChannelKeys.outputPath, CPDFChannelKeys.type, CPDFChannelKeys.fontSubset], optional: [], platforms: [.android, .ios])
    static let getOptimizeOptions = CPDFMethodSpec(name: "get_optimize_options", arguments: .none, required: [], optional: [], platforms: [.android, .ios])
    static let optimizeDocumentToFile = CPDFMethodSpec(name: "optimize_document_to_file", arguments: .map, required: [CPDFChannelKeys.outputPath, CPDFChannelKeys.fontSubset], optional: [CPDFChannelKeys.options, CPDFChannelKeys.defaultOptions], platforms: [.android, .ios])
    static let cancelOptimize = CPDFMethodSpec(name: "cancel_optimize", arguments: .none, required: [], optional: [], platforms: [.android, .ios])
    static let getBates = CPDFMethodSpec(name: "get_bates", arguments: .none, required: [], optional: [], platforms: [.android, .ios])
    static let updateBates = CPDFMethodSpec(name: "update_bates", arguments: .json, required: [], optional: [CPDFChannelKeys.margin, CPDFChannelKeys.pageOffset, CPDFChannelKeys.pages, CPDFChannelKeys.rule, CPDFChannelKeys.slots], platforms: [.android, .ios])
    static let clearBates = CPDFMethodSpec(name: "clear_bates", arguments: .none, required: [], optional: [], platforms: [.android, .ios])
    static let getBackground = CPDFMethodSpec(name: "get_background", arguments: .none, required: [], optional: [], platforms: [.android, .ios])
    static let updateBackground = CPDFMethodSpec(name: "update_background", arguments: .json, required: [], optional: [CPDFChannelKeys.allowPrint, CPDFChannelKeys.allowView, CPDFChannelKeys.color, CPDFChannelKeys.horizontalAlignment, CPDFChannelKeys.horizontalOffset, CPDFChannelKeys.imagePath, CPDFChannelKeys.opacity, CPDFChannelKeys.pages, CPDFChannelKeys.rotation, CPDFChannelKeys.scale, CPDFChannelKeys.type, CPDFChannelKeys.verticalAlignment, CPDFChannelKeys.verticalOffset], platforms: [.android, .ios])
    static let clearBackground = CPDFMethodSpec(name: "clear_background", arguments: .none, required: [], optional: [], platforms: [.android, .ios])
    static let createWatermark = CPDFMethodSpec(name: "create_watermark", arguments: .json, required: [], optional: [CPDFChannelKeys.fontSize, CPDFChannelKeys.horizontalAlignment, CPDFChannelKeys.horizontalOffset, CPDFChannelKeys.horizontalSpacing, CPDFChannelKeys.imagePath, CPDFChannelKeys.isFront, CPDFChannelKeys.isTilePage, CPDFChannelKeys.opacity, CPDFChannelKeys.pages, CPDFChannelKeys.rotation, CPDFChannelKeys.scale, CPDFChannelKeys.textColor, CPDFChannelKeys.textContent, CPDFChannelKeys.type, CPDFChannelKeys.verticalAlignment, CPDFChannelKeys.verticalOffset, CPDFChannelKeys.verticalSpacing], platforms: [.android, .ios])
    static let getWatermarkCount = CPDFMethodSpec(name: "get_watermark_count", arguments: .none, required: [], optional: [], platforms: [.android, .ios])
    static let getWatermark = CPDFMethodSpec(name: "get_watermark", arguments: .map, required: [CPDFChannelKeys.index, CPDFChannelKeys.exportImage], optional: [], platforms: [.android, .ios])
    static let getWatermarks = CPDFMethodSpec(name: "get_watermarks", arguments: .map, required: [CPDFChannelKeys.exportImages], optional: [], platforms: [.android, .ios])
    static let updateWatermark = CPDFMethodSpec(name: "update_watermark", arguments: .json, required: [CPDFChannelKeys.index], optional: [CPDFChannelKeys.fontSize, CPDFChannelKeys.horizontalAlignment, CPDFChannelKeys.horizontalOffset, CPDFChannelKeys.horizontalSpacing, CPDFChannelKeys.imagePath, CPDFChannelKeys.isFront, CPDFChannelKeys.isTilePage, CPDFChannelKeys.opacity, CPDFChannelKeys.pages, CPDFChannelKeys.rotation, CPDFChannelKeys.scale, CPDFChannelKeys.textColor, CPDFChannelKeys.textContent, CPDFChannelKeys.type, CPDFChannelKeys.verticalAlignment, CPDFChannelKeys.verticalOffset, CPDFChannelKeys.verticalSpacing], platforms: [.android, .ios])
    static let removeWatermark = CPDFMethodSpec(name: "remove_watermark", arguments: .map, required: [CPDFChannelKeys.index], optional: [], platforms: [.android, .ios])
    static let removeAllWatermarks = CPDFMethodSpec(name: "remove_all_watermarks", arguments: .none, required: [], optional: [], platforms: [.android, .ios])
    static let close = CPDFMethodSpec(name: "close", arguments: .none, required: [], optional: [], platforms: [.android, .ios])
    static let importWidgets = CPDFMethodSpec(name: "import_widgets", arguments: .value, required: [], optional: [], platforms: [.android, .ios])
    static let exportWidgets = CPDFMethodSpec(name: "export_widgets", arguments: .none, required: [], optional: [], platforms: [.android, .ios])
    static let flattenAllPages = CPDFMethodSpec(name: "flatten_all_pages", arguments: .map, required: [CPDFChannelKeys.savePath, CPDFChannelKeys.fontSubset], optional: [], platforms: [.android, .ios])
    static let importDocument = CPDFMethodSpec(name: "import_document", arguments: .map, required: [CPDFChannelKeys.filePath, CPDFChannelKeys.pages, CPDFChannelKeys.insertPosition, CPDFChannelKeys.password], optional: [], platforms: [.android, .ios])
    static let insertBlankPage = CPDFMethodSpec(name: "insert_blank_page", arguments: .map, required: [CPDFChannelKeys.pageIndex, CPDFChannelKeys.pageWidth, CPDFChannelKeys.pageHeight], optional: [], platforms: [.android, .ios])
    static let insertPageWithImagePath = CPDFMethodSpec(name: "insert_page_with_image_path", arguments: .map, required: [CPDFChannelKeys.pageIndex, CPDFChannelKeys.imagePath, CPDFChannelKeys.pageWidth, CPDFChannelKeys.pageHeight], optional: [], platforms: [.android, .ios])
    static let copyPage = CPDFMethodSpec(name: "copy_page", arguments: .map, required: [CPDFChannelKeys.pageIndex, CPDFChannelKeys.insertIndex], optional: [], platforms: [.android, .ios])
    static let splitDocumentPages = CPDFMethodSpec(name: "split_document_pages", arguments: .map, required: [CPDFChannelKeys.savePath, CPDFChannelKeys.pages], optional: [], platforms: [.android, .ios])
    static let extractImages = CPDFMethodSpec(name: "extract_images", arguments: .map, required: [CPDFChannelKeys.directoryPath], optional: [CPDFChannelKeys.pages], platforms: [.android, .ios])
    static let getDocumentPath = CPDFMethodSpec(name: "get_document_path", arguments: .none, required: [], optional: [], platforms: [.android, .ios])
    static let getAnnotations = CPDFMethodSpec(name: "get_annotations", arguments: .value, required: [], optional: [], platforms: [.android, .ios])
    static let getWidgets = CPDFMethodSpec(name: "get_widgets", arguments: .value, required: [], optional: [], platforms: [.android, .ios])
    static let removeAnnotation = CPDFMethodSpec(name: "remove_annotation", arguments: .map, required: [CPDFChannelKeys.pageIndex, CPDFChannelKeys.uuid], optional: [], platforms: [.android, .ios])
    static let removeWidget = CPDFMethodSpec(name: "remove_widget", arguments: .map, required: [CPDFChannelKeys.pageIndex, CPDFChannelKeys.uuid], optional: [], platforms: [.android, .ios])
    static let addAnnotationReply = CPDFMethodSpec(name: "add_annotation_reply", arguments: .map, required: [CPDFChannelKeys.pageIndex, CPDFChannelKeys.uuid, CPDFChannelKeys.content, CPDFChannelKeys.title], optional: [], platforms: [.android, .ios])
    static let getAnnotationReplies = CPDFMethodSpec(name: "get_annotation_replies", arguments: .map, required: [CPDFChannelKeys.pageIndex, CPDFChannelKeys.uuid], optional: [], platforms: [.android, .ios])
    static let updateAnnotationReply = CPDFMethodSpec(name: "update_annotation_reply", arguments: .map, required: [CPDFChannelKeys.pageIndex, CPDFChannelKeys.uuid, CPDFChannelKeys.content, CPDFChannelKeys.title], optional: [CPDFChannelKeys.nativeId, CPDFChannelKeys.replyKey, CPDFChannelKeys.parentUuid], platforms: [.android, .ios])
    static let removeAnnotationReply = CPDFMethodSpec(name: "remove_annotation_reply", arguments: .map, required: [CPDFChannelKeys.pageIndex, CPDFChannelKeys.uuid], optional: [CPDFChannelKeys.nativeId, CPDFChannelKeys.replyKey, CPDFChannelKeys.parentUuid], platforms: [.android, .ios])
    static let removeAllAnnotationReplies = CPDFMethodSpec(name: "remove_all_annotation_replies", arguments: .map, required: [CPDFChannelKeys.pageIndex, CPDFChannelKeys.uuid], optional: [], platforms: [.android, .ios])
    static let setAnnotationMarkState = CPDFMethodSpec(name: "set_annotation_mark_state", arguments: .map, required: [CPDFChannelKeys.pageIndex, CPDFChannelKeys.uuid, CPDFChannelKeys.markState], optional: [CPDFChannelKeys.nativeId, CPDFChannelKeys.replyKey, CPDFChannelKeys.parentUuid], platforms: [.android, .ios])
    static let getAnnotationMarkState = CPDFMethodSpec(name: "get_annotation_mark_state", arguments: .map, required: [CPDFChannelKeys.pageIndex, CPDFChannelKeys.uuid], optional: [CPDFChannelKeys.nativeId, CPDFChannelKeys.replyKey, CPDFChannelKeys.parentUuid], platforms: [.android, .ios])
    static let setAnnotationReviewState = CPDFMethodSpec(name: "set_annotation_review_state", arguments: .map, required: [CPDFChannelKeys.pageIndex, CPDFChannelKeys.uuid, CPDFChannelKeys.reviewState], optional: [CPDFChannelKeys.nativeId, CPDFChannelKeys.replyKey, CPDFChannelKeys.parentUuid], platforms: [.android, .ios])
    static let getAnnotationReviewState = CPDFMethodSpec(name: "get_annotation_review_state", arguments: .map, required: [CPDFChannelKeys.pageIndex, CPDFChannelKeys.uuid], optional: [CPDFChannelKeys.nativeId, CPDFChannelKeys.replyKey, CPDFChannelKeys.parentUuid], platforms: [.android, .ios])
    static let getOutlineRoot = CPDFMethodSpec(name: "get_outline_root", arguments: .none, required: [], optional: [], platforms: [.android, .ios])
    static let newOutlineRoot = CPDFMethodSpec(name: "new_outline_root", arguments: .none, required: [], optional: [], platforms: [.android, .ios])
    static let addOutline = CPDFMethodSpec(name: "add_outline", arguments: .map, required: [CPDFChannelKeys.parentUuid, CPDFChannelKeys.insertIndex, CPDFChannelKeys.title, CPDFChannelKeys.pageIndex], optional: [], platforms: [.android, .ios])
    static let removeOutline = CPDFMethodSpec(name: "remove_outline", arguments: .value, required: [], optional: [], platforms: [.android, .ios])
    static let updateOutline = CPDFMethodSpec(name: "update_outline", arguments: .map, required: [CPDFChannelKeys.uuid, CPDFChannelKeys.title, CPDFChannelKeys.pageIndex], optional: [], platforms: [.android, .ios])
    static let moveToOutline = CPDFMethodSpec(name: "move_to_outline", arguments: .map, required: [CPDFChannelKeys.newParentUuid, CPDFChannelKeys.uuid, CPDFChannelKeys.insertIndex], optional: [], platforms: [.android, .ios])
    static let getBookmarks = CPDFMethodSpec(name: "get_bookmarks", arguments: .none, required: [], optional: [], platforms: [.android, .ios])
    static let removeBookmark = CPDFMethodSpec(name: "remove_bookmark", arguments: .value, required: [], optional: [], platforms: [.android, .ios])
    static let hasBookmark = CPDFMethodSpec(name: "has_bookmark", arguments: .value, required: [], optional: [], platforms: [.android, .ios])
    static let addBookmark = CPDFMethodSpec(name: "add_bookmark", arguments: .map, required: [CPDFChannelKeys.title, CPDFChannelKeys.pageIndex], optional: [], platforms: [.android, .ios])
    static let updateBookmark = CPDFMethodSpec(name: "update_bookmark", arguments: .json, required: [CPDFChannelKeys.title, CPDFChannelKeys.uuid], optional: [], platforms: [.android, .ios])
    static let removePages = CPDFMethodSpec(name: "remove_pages", arguments: .value, required: [], optional: [], platforms: [.android, .ios])
    static let movePage = CPDFMethodSpec(name: "move_page", arguments: .map, required: [CPDFChannelKeys.fromIndex, CPDFChannelKeys.toIndex], optional: [], platforms: [.android, .ios])
    static let getPageRotation = CPDFMethodSpec(name: "get_page_rotation", arguments: .value, required: [], optional: [], platforms: [.android, .ios])
    static let setPageRotation = CPDFMethodSpec(name: "set_page_rotation", arguments: .map, required: [CPDFChannelKeys.pageIndex, CPDFChannelKeys.rotation], optional: [], platforms: [.android, .ios])
    static let getDocumentInfo = CPDFMethodSpec(name: "get_document_info", arguments: .none, required: [], optional: [], platforms: [.android, .ios])
    static let getMajorVersion = CPDFMethodSpec(name: "get_major_version", arguments: .none, required: [], optional: [], platforms: [.android, .ios])
    static let getMinorVersion = CPDFMethodSpec(name: "get_minor_version", arguments: .none, required: [], optional: [], platforms: [.android, .ios])
    static let getPermissionsInfo = CPDFMethodSpec(name: "get_permissions_info", arguments: .none, required: [], optional: [], platforms: [.android, .ios])
    static let isLocked = CPDFMethodSpec(name: "is_locked", arguments: .none, required: [], optional: [], platforms: [.android, .ios])
    static let renderPage = CPDFMethodSpec(name: "render_page", arguments: .map, required: [CPDFChannelKeys.pageIndex, CPDFChannelKeys.width, CPDFChannelKeys.height, CPDFChannelKeys.backgroundColor, CPDFChannelKeys.drawAnnot, CPDFChannelKeys.drawForm, CPDFChannelKeys.compression], optional: [CPDFChannelKeys.jpegQuality], platforms: [.android, .ios])
    static let renderAnnotationAppearance = CPDFMethodSpec(name: "render_annotation_appearance", arguments: .map, required: [CPDFChannelKeys.pageIndex, CPDFChannelKeys.uuid, CPDFChannelKeys.options], optional: [], platforms: [.android, .ios])
    static let getPageSize = CPDFMethodSpec(name: "get_page_size", arguments: .map, required: [CPDFChannelKeys.pageIndex], optional: [], platforms: [.android, .ios])
    static let getPageCoordinateSpace = CPDFMethodSpec(name: "get_page_coordinate_space", arguments: .value, required: [], optional: [], platforms: [.android, .ios])
    static let updateAnnotation = CPDFMethodSpec(name: "update_annotation", arguments: .map, required: [CPDFChannelKeys.pageIndex, CPDFChannelKeys.uuid, CPDFChannelKeys.data], optional: [CPDFChannelKeys.contentsOnly], platforms: [.android, .ios])
    static let applyRedaction = CPDFMethodSpec(name: "apply_redaction", arguments: .map, required: [CPDFChannelKeys.pageIndex, CPDFChannelKeys.uuid], optional: [], platforms: [.android, .ios])
    static let applyRedactions = CPDFMethodSpec(name: "apply_redactions", arguments: .none, required: [], optional: [], platforms: [.android, .ios])
    static let getDigitalSignatures = CPDFMethodSpec(name: "get_digital_signatures", arguments: .none, required: [], optional: [], platforms: [.android, .ios])
    static let verifyDigitalSignature = CPDFMethodSpec(name: "verify_digital_signature", arguments: .map, required: [CPDFChannelKeys.signatureIndex], optional: [], platforms: [.android, .ios])
    static let writeSignature = CPDFMethodSpec(name: "write_signature", arguments: .map, required: [CPDFChannelKeys.pageIndex, CPDFChannelKeys.uuid, CPDFChannelKeys.outputPath, CPDFChannelKeys.config], optional: [], platforms: [.android, .ios])
    static let getLtvReadiness = CPDFMethodSpec(name: "get_ltv_readiness", arguments: .none, required: [], optional: [], platforms: [.android, .ios])
    static let addSignatureLtv = CPDFMethodSpec(name: "add_signature_ltv", arguments: .map, required: [CPDFChannelKeys.outputPath, CPDFChannelKeys.options], optional: [], platforms: [.android, .ios])
    static let updateWidget = CPDFMethodSpec(name: "update_widget", arguments: .map, required: [CPDFChannelKeys.pageIndex, CPDFChannelKeys.uuid, CPDFChannelKeys.data], optional: [CPDFChannelKeys.valueOnly], platforms: [.android, .ios])
    static let addWidgetImageSignature = CPDFMethodSpec(name: "add_widget_image_signature", arguments: .map, required: [CPDFChannelKeys.pageIndex, CPDFChannelKeys.uuid, CPDFChannelKeys.imagePath], optional: [], platforms: [.android, .ios])
    static let removeEditArea = CPDFMethodSpec(name: "remove_edit_area", arguments: .map, required: [CPDFChannelKeys.pageIndex, CPDFChannelKeys.uuid, CPDFChannelKeys.type], optional: [], platforms: [.android, .ios])
    static let addAnnotations = CPDFMethodSpec(name: "add_annotations", arguments: .map, required: [CPDFChannelKeys.annotations], optional: [], platforms: [.android, .ios])
    static let addWidgets = CPDFMethodSpec(name: "add_widgets", arguments: .map, required: [CPDFChannelKeys.widgets], optional: [], platforms: [.android, .ios])
    static let createNewTextArea = CPDFMethodSpec(name: "create_new_text_area", arguments: .map, required: [CPDFChannelKeys.pageIndex, CPDFChannelKeys.content, CPDFChannelKeys.x, CPDFChannelKeys.y, CPDFChannelKeys.maxWidth, CPDFChannelKeys.attr], optional: [], platforms: [.android])
    static let createNewImageArea = CPDFMethodSpec(name: "create_new_image_area", arguments: .map, required: [CPDFChannelKeys.pageIndex, CPDFChannelKeys.imageData, CPDFChannelKeys.x, CPDFChannelKeys.y, CPDFChannelKeys.width], optional: [], platforms: [.android])
    static let searchText = CPDFMethodSpec(name: "search_text", arguments: .map, required: [CPDFChannelKeys.keywords, CPDFChannelKeys.searchOptions], optional: [], platforms: [.android, .ios])
    static let searchTextSelection = CPDFMethodSpec(name: "search_text_selection", arguments: .json, required: [CPDFChannelKeys.pageIndex, CPDFChannelKeys.location, CPDFChannelKeys.length, CPDFChannelKeys.textRangeIndex], optional: [], platforms: [.android, .ios])
    static let searchTextClear = CPDFMethodSpec(name: "search_text_clear", arguments: .none, required: [], optional: [], platforms: [.android, .ios])
    static let getSearchText = CPDFMethodSpec(name: "get_search_text", arguments: .map, required: [CPDFChannelKeys.pageIndex, CPDFChannelKeys.location, CPDFChannelKeys.length], optional: [], platforms: [.android, .ios])
    static let getPageText = CPDFMethodSpec(name: "get_page_text", arguments: .map, required: [CPDFChannelKeys.pageIndex], optional: [], platforms: [.android, .ios])
    static let getPageTextInRect = CPDFMethodSpec(name: "get_page_text_in_rect", arguments: .map, required: [CPDFChannelKeys.pageIndex, CPDFChannelKeys.rect], optional: [], platforms: [.android, .ios])
    static let getPageTextLines = CPDFMethodSpec(name: "get_page_text_lines", arguments: .map, required: [CPDFChannelKeys.pageIndex], optional: [], platforms: [.android, .ios])

    static let all: [CPDFMethodSpec] = [
        openDocument,
        getFileName,
        isEncrypted,
        isImageDoc,
        getPermissions,
        checkOwnerUnlocked,
        checkOwnerPassword,
        hasChange,
        importAnnotations,
        exportAnnotations,
        removeAllAnnotations,
        getPageCount,
        save,
        saveAs,
        print,
        removePassword,
        setPassword,
        getEncryptAlgorithm,
        getHeaderFooter,
        updateHeaderFooter,
        clearHeaderFooter,
        getPdfStandardType,
        convertToPdfStandard,
        getOptimizeOptions,
        optimizeDocumentToFile,
        cancelOptimize,
        getBates,
        updateBates,
        clearBates,
        getBackground,
        updateBackground,
        clearBackground,
        createWatermark,
        getWatermarkCount,
        getWatermark,
        getWatermarks,
        updateWatermark,
        removeWatermark,
        removeAllWatermarks,
        close,
        importWidgets,
        exportWidgets,
        flattenAllPages,
        importDocument,
        insertBlankPage,
        insertPageWithImagePath,
        copyPage,
        splitDocumentPages,
        extractImages,
        getDocumentPath,
        getAnnotations,
        getWidgets,
        removeAnnotation,
        removeWidget,
        addAnnotationReply,
        getAnnotationReplies,
        updateAnnotationReply,
        removeAnnotationReply,
        removeAllAnnotationReplies,
        setAnnotationMarkState,
        getAnnotationMarkState,
        setAnnotationReviewState,
        getAnnotationReviewState,
        getOutlineRoot,
        newOutlineRoot,
        addOutline,
        removeOutline,
        updateOutline,
        moveToOutline,
        getBookmarks,
        removeBookmark,
        hasBookmark,
        addBookmark,
        updateBookmark,
        removePages,
        movePage,
        getPageRotation,
        setPageRotation,
        getDocumentInfo,
        getMajorVersion,
        getMinorVersion,
        getPermissionsInfo,
        isLocked,
        renderPage,
        renderAnnotationAppearance,
        getPageSize,
        getPageCoordinateSpace,
        updateAnnotation,
        applyRedaction,
        applyRedactions,
        getDigitalSignatures,
        verifyDigitalSignature,
        writeSignature,
        getLtvReadiness,
        addSignatureLtv,
        updateWidget,
        addWidgetImageSignature,
        removeEditArea,
        addAnnotations,
        addWidgets,
        createNewTextArea,
        createNewImageArea,
        searchText,
        searchTextSelection,
        searchTextClear,
        getSearchText,
        getPageText,
        getPageTextInRect,
        getPageTextLines,
    ]

    private static let byName: [String: CPDFMethodSpec] =
        Dictionary(uniqueKeysWithValues: all.map { ($0.name, $0) })

    /// Returns the spec for `method`, or nil when it is not in the contract.
    static func find(_ method: String) -> CPDFMethodSpec? {
        return byName[method]
    }
}

/// Methods of the `com.compdfkit.flutter.ui.pdfviewer.<viewId>` channel.
enum CPDFViewerMethods {
    static let setScale = CPDFMethodSpec(name: "set_scale", arguments: .value, required: [], optional: [], platforms: [.android, .ios])
    static let getScale = CPDFMethodSpec(name: "get_scale", arguments: .none, required: [], optional: [], platforms: [.android, .ios])
    static let setCanScale = CPDFMethodSpec(name: "set_can_scale", arguments: .value, required: [], optional: [], platforms: [.android])
    static let setReadBackgroundColor = CPDFMethodSpec(name: "set_read_background_color", arguments: .map, required: [CPDFChannelKeys.displayMode, CPDFChannelKeys.color], optional: [], platforms: [.android, .ios])
    static let setWidgetBackgroundColor = CPDFMethodSpec(name: "set_widget_background_color", arguments: .value, required: [], optional: [], platforms: [.android, .ios])
    static let getReadBackgroundColor = CPDFMethodSpec(name: "get_read_background_color", arguments: .none, required: [], optional: [], platforms: [.android, .ios])
    static let setFormFieldHighlight = CPDFMethodSpec(name: "set_form_field_highlight", arguments: .value, required: [], optional: [], platforms: [.android, .ios])
    static let isFormFieldHighlight = CPDFMethodSpec(name: "is_form_field_highlight", arguments: .none, required: [], optional: [], platforms: [.android, .ios])
    static let setLinkHighlight = CPDFMethodSpec(name: "set_link_highlight", arguments: .value, required: [], optional: [], platforms: [.android, .ios])
    static let isLinkHighlight = CPDFMethodSpec(name: "is_link_highlight", arguments: .none, required: [], optional: [], platforms: [.android, .ios])
    static let setVerticalMode = CPDFMethodSpec(name: "set_vertical_mode", arguments: .value, required: [], optional: [], platforms: [.android, .ios])
    static let isVerticalMode = CPDFMethodSpec(name: "is_vertical_mode", arguments: .none, required: [], optional: [], platforms: [.android, .ios])
    static let setMargin = CPDFMethodSpec(name: "set_margin", arguments: .json, required: [CPDFChannelKeys.left, CPDFChannelKeys.top, CPDFChannelKeys.right, CPDFChannelKeys.bottom], optional: [], platforms: [.android, .ios])
    static let setPageSpacing = CPDFMethodSpec(name: "set_page_spacing", arguments: .value, required: [], optional: [], platforms: [.android, .ios])
    static let setContinueMode = CPDFMethodSpec(name: "set_continue_mode", arguments: .value, required: [], optional: [], platforms: [.android, .ios])
    static let isContinueMode = CPDFMethodSpec(name: "is_continue_mode", arguments: .none, required: [], optional: [], platforms: [.android, .ios])
    static let setDoublePageMode = CPDFMethodSpec(name: "set_double_page_mode", arguments: .value, required: [], optional: [], platforms: [.android, .ios])
    static let isDoublePageMode = CPDFMethodSpec(name: "is_double_page_mode", arguments: .none, required: [], optional: [], platforms: [.android, .ios])
    static let setCoverPageMode = CPDFMethodSpec(name: "set_cover_page_mode", arguments: .value, required: [], optional: [], platforms: [.android, .ios])
    static let isCoverPageMode = CPDFMethodSpec(name: "is_cover_page_mode", arguments: .none, required: [], optional: [], platforms: [.android, .ios])
    static let setCropMode = CPDFMethodSpec(name: "set_crop_mode", arguments: .value, required: [], optional: [], platforms: [.android, .ios])
    static let isCropMode = CPDFMethodSpec(name: "is_crop_mode", arguments: .none, required: [], optional: [], platforms: [.android, .ios])
    static let setDisplayPageIndex = CPDFMethodSpec(name: "set_display_page_index", arguments: .map, required: [CPDFChannelKeys.viewerPageIndex, CPDFChannelKeys.animated, CPDFChannelKeys.rectList], optional: [], platforms: [.android, .ios])
    static let getCurrentPageIndex = CPDFMethodSpec(name: "get_current_page_index", arguments: .none, required: [], optional: [], platforms: [.android, .ios])
    static let setPageSameWidth = CPDFMethodSpec(name: "set_page_same_width", arguments: .value, required: [], optional: [], platforms: [.android])
    static let isPageInScreen = CPDFMethodSpec(name: "is_page_in_screen", arguments: .value, required: [], optional: [], platforms: [.android])
    static let setFixedScroll = CPDFMethodSpec(name: "set_fixed_scroll", arguments: .value, required: [], optional: [], platforms: [.android])
    static let getPageSize = CPDFMethodSpec(name: "get_page_size", arguments: .map, required: [], optional: [CPDFChannelKeys.noZoom, CPDFChannelKeys.viewerPageIndex], platforms: [.android])
    static let setPreviewMode = CPDFMethodSpec(name: "set_preview_mode", arguments: .value, required: [], optional: [], platforms: [.android, .ios])
    static let getPreviewMode = CPDFMethodSpec(name: "get_preview_mode", arguments: .none, required: [], optional: [], platforms: [.android, .ios])
    static let showThumbnailView = CPDFMethodSpec(name: "show_thumbnail_view", arguments: .value, required: [], optional: [], platforms: [.android, .ios])
    static let showBotaView = CPDFMethodSpec(name: "show_bota_view", arguments: .none, required: [], optional: [], platforms: [.android, .ios])
    static let showAddWatermarkView = CPDFMethodSpec(name: "show_add_watermark_view", arguments: .value, required: [], optional: [], platforms: [.android, .ios])
    static let showSecurityView = CPDFMethodSpec(name: "show_security_view", arguments: .none, required: [], optional: [], platforms: [.android, .ios])
    static let showDisplaySettingsView = CPDFMethodSpec(name: "show_display_settings_view", arguments: .none, required: [], optional: [], platforms: [.android, .ios])
    static let showDocumentInfoView = CPDFMethodSpec(name: "show_document_info_view", arguments: .none, required: [], optional: [], platforms: [.android, .ios])
    static let enterSnipMode = CPDFMethodSpec(name: "enter_snip_mode", arguments: .none, required: [], optional: [], platforms: [.android, .ios])
    static let exitSnipMode = CPDFMethodSpec(name: "exit_snip_mode", arguments: .none, required: [], optional: [], platforms: [.android, .ios])
    static let reloadPages = CPDFMethodSpec(name: "reload_pages", arguments: .none, required: [], optional: [], platforms: [.android, .ios])
    static let reloadPages2 = CPDFMethodSpec(name: "reload_pages_2", arguments: .none, required: [], optional: [], platforms: [.android])
    static let setAnnotationMode = CPDFMethodSpec(name: "set_annotation_mode", arguments: .value, required: [], optional: [], platforms: [.android, .ios])
    static let getAnnotationMode = CPDFMethodSpec(name: "get_annotation_mode", arguments: .none, required: [], optional: [], platforms: [.android, .ios])
    static let setFormCreationMode = CPDFMethodSpec(name: "set_form_creation_mode", arguments: .value, required: [], optional: [], platforms: [.android, .ios])
    static let getFormCreationMode = CPDFMethodSpec(name: "get_form_creation_mode", arguments: .none, required: [], optional: [], platforms: [.android, .ios])
    static let verifyDigitalSignatureStatus = CPDFMethodSpec(name: "verify_digital_signature_status", arguments: .none, required: [], optional: [], platforms: [.android, .ios])
    static let hideDigitalSignStatusView = CPDFMethodSpec(name: "hide_digital_sign_status_view", arguments: .none, required: [], optional: [], platforms: [.android, .ios])
    static let clearDisplayRect = CPDFMethodSpec(name: "clear_display_rect", arguments: .none, required: [], optional: [], platforms: [.android, .ios])
    static let dismissContextMenu = CPDFMethodSpec(name: "dismiss_context_menu", arguments: .none, required: [], optional: [], platforms: [.android, .ios])
    static let showTextSearchView = CPDFMethodSpec(name: "show_text_search_view", arguments: .none, required: [], optional: [], platforms: [.android, .ios])
    static let hideTextSearchView = CPDFMethodSpec(name: "hide_text_search_view", arguments: .none, required: [], optional: [], platforms: [.android, .ios])
    static let saveCurrentInk = CPDFMethodSpec(name: "save_current_ink", arguments: .none, required: [], optional: [], platforms: [.android, .ios])
    static let saveCurrentPencil = CPDFMethodSpec(name: "save_current_pencil", arguments: .none, required: [], optional: [], platforms: [.ios])
    static let showDefaultAnnotationPropertiesView = CPDFMethodSpec(name: "show_default_annotation_properties_view", arguments: .value, required: [], optional: [], platforms: [.android, .ios])
    static let showAnnotationPropertiesView = CPDFMethodSpec(name: "show_annotation_properties_view", arguments: .json, required: [CPDFChannelKeys.page, CPDFChannelKeys.uuid], optional: [], platforms: [.android, .ios])
    static let showWidgetPropertiesView = CPDFMethodSpec(name: "show_widget_properties_view", arguments: .json, required: [CPDFChannelKeys.page, CPDFChannelKeys.uuid], optional: [], platforms: [.android, .ios])
    static let showEditAreaPropertiesView = CPDFMethodSpec(name: "show_edit_area_properties_view", arguments: .json, required: [CPDFChannelKeys.page, CPDFChannelKeys.uuid, CPDFChannelKeys.type], optional: [], platforms: [.android, .ios])
    static let updateEventSubscription = CPDFMethodSpec(name: "update_event_subscription", arguments: .map, required: [CPDFChannelKeys.event, CPDFChannelKeys.subscribe], optional: [], platforms: [.android, .ios])
    static let annotationsVisible = CPDFMethodSpec(name: "annotations_visible", arguments: .value, required: [], optional: [], platforms: [.android, .ios])
    static let isAnnotationsVisible = CPDFMethodSpec(name: "is_annotations_visible", arguments: .none, required: [], optional: [], platforms: [.android, .ios])
    static let prepareNextSignature = CPDFMethodSpec(name: "prepare_next_signature", arguments: .value, required: [], optional: [], platforms: [.android, .ios])
    static let prepareNextStamp = CPDFMethodSpec(name: "prepare_next_stamp", arguments: .map, required: [CPDFChannelKeys.type], optional: [CPDFChannelKeys.stampImagePath, CPDFChannelKeys.standardStamp, CPDFChannelKeys.content, CPDFChannelKeys.date, CPDFChannelKeys.shape, CPDFChannelKeys.color], platforms: [.android, .ios])
    static let prepareNextImage = CPDFMethodSpec(name: "prepare_next_image", arguments: .value, required: [], optional: [], platforms: [.android, .ios])
    static let prepareNextLink = CPDFMethodSpec(name: "prepare_next_link", arguments: .json, required: [CPDFChannelKeys.page, CPDFChannelKeys.uuid], optional: [], platforms: [.android])
    static let getDefaultAnnotationAttr = CPDFMethodSpec(name: "get_default_annotation_attr", arguments: .none, required: [], optional: [], platforms: [.android, .ios])
    static let setDefaultAnnotationAttr = CPDFMethodSpec(name: "set_default_annotation_attr", arguments: .map, required: [CPDFChannelKeys.type, CPDFChannelKeys.attr], optional: [], platforms: [.android, .ios])
    static let getDefaultWidgetAttr = CPDFMethodSpec(name: "get_default_widget_attr", arguments: .none, required: [], optional: [], platforms: [.android, .ios])
    static let setDefaultWidgetAttr = CPDFMethodSpec(name: "set_default_widget_attr", arguments: .map, required: [CPDFChannelKeys.type, CPDFChannelKeys.attr], optional: [], platforms: [.android, .ios])
    static let annotationCanUndo = CPDFMethodSpec(name: "annotation_can_undo", arguments: .none, required: [], optional: [], platforms: [.android, .ios])
    static let annotationCanRedo = CPDFMethodSpec(name: "annotation_can_redo", arguments: .none, required: [], optional: [], platforms: [.android, .ios])
    static let annotationUndo = CPDFMethodSpec(name: "annotation_undo", arguments: .none, required: [], optional: [], platforms: [.android, .ios])
    static let annotationRedo = CPDFMethodSpec(name: "annotation_redo", arguments: .none, required: [], optional: [], platforms: [.android, .ios])
    static let changeEditType = CPDFMethodSpec(name: "change_edit_type", arguments: .value, required: [], optional: [], platforms: [.android, .ios])
    static let contentEditorCanUndo = CPDFMethodSpec(name: "content_editor_can_undo", arguments: .none, required: [], optional: [], platforms: [.android, .ios])
    static let contentEditorCanRedo = CPDFMethodSpec(name: "content_editor_can_redo", arguments: .none, required: [], optional: [], platforms: [.android, .ios])
    static let contentEditorUndo = CPDFMethodSpec(name: "content_editor_undo", arguments: .none, required: [], optional: [], platforms: [.android, .ios])
    static let contentEditorRedo = CPDFMethodSpec(name: "content_editor_redo", arguments: .none, required: [], optional: [], platforms: [.android, .ios])

    static let all: [CPDFMethodSpec] = [
        setScale,
        getScale,
        setCanScale,
        setReadBackgroundColor,
        setWidgetBackgroundColor,
        getReadBackgroundColor,
        setFormFieldHighlight,
        isFormFieldHighlight,
        setLinkHighlight,
        isLinkHighlight,
        setVerticalMode,
        isVerticalMode,
        setMargin,
        setPageSpacing,
        setContinueMode,
        isContinueMode,
        setDoublePageMode,
        isDoublePageMode,
        setCoverPageMode,
        isCoverPageMode,
        setCropMode,
        isCropMode,
        setDisplayPageIndex,
        getCurrentPageIndex,
        setPageSameWidth,
        isPageInScreen,
        setFixedScroll,
        getPageSize,
        setPreviewMode,
        getPreviewMode,
        showThumbnailView,
        showBotaView,
        showAddWatermarkView,
        showSecurityView,
        showDisplaySettingsView,
        showDocumentInfoView,
        enterSnipMode,
        exitSnipMode,
        reloadPages,
        reloadPages2,
        setAnnotationMode,
        getAnnotationMode,
        setFormCreationMode,
        getFormCreationMode,
        verifyDigitalSignatureStatus,
        hideDigitalSignStatusView,
        clearDisplayRect,
        dismissContextMenu,
        showTextSearchView,
        hideTextSearchView,
        saveCurrentInk,
        saveCurrentPencil,
        showDefaultAnnotationPropertiesView,
        showAnnotationPropertiesView,
        showWidgetPropertiesView,
        showEditAreaPropertiesView,
        updateEventSubscription,
        annotationsVisible,
        isAnnotationsVisible,
        prepareNextSignature,
        prepareNextStamp,
        prepareNextImage,
        prepareNextLink,
        getDefaultAnnotationAttr,
        setDefaultAnnotationAttr,
        getDefaultWidgetAttr,
        setDefaultWidgetAttr,
        annotationCanUndo,
        annotationCanRedo,
        annotationUndo,
        annotationRedo,
        changeEditType,
        contentEditorCanUndo,
        contentEditorCanRedo,
        contentEditorUndo,
        contentEditorRedo,
    ]

    private static let byName: [String: CPDFMethodSpec] =
        Dictionary(uniqueKeysWithValues: all.map { ($0.name, $0) })

    /// Returns the spec for `method`, or nil when it is not in the contract.
    static func find(_ method: String) -> CPDFMethodSpec? {
        return byName[method]
    }
}
