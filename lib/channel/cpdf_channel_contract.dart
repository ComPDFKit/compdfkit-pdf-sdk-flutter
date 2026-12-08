// Copyright © 2014-2026 PDF Technologies, Inc. All Rights Reserved.
//
// THIS SOURCE CODE AND ANY ACCOMPANYING DOCUMENTATION ARE PROTECTED BY INTERNATIONAL COPYRIGHT LAW
// AND MAY NOT BE RESOLD OR REDISTRIBUTED. USAGE IS BOUND TO THE ComPDFKit LICENSE AGREEMENT.
// UNAUTHORIZED REPRODUCTION OR DISTRIBUTION IS SUBJECT TO CIVIL AND CRIMINAL PENALTIES.
// This notice may not be removed from this file.

// GENERATED FILE - DO NOT EDIT. Source: tool/channel_contract/cpdf_channel_contract.json. Regenerate with: python3 tool/channel_contract/generate.py

import 'cpdf_method_spec.dart';

/// Argument keys shared by every MethodChannel call.
///
/// Each key value is defined only here and in the generated Android and
/// iOS contract files.
class CPDFChannelKeys {
  CPDFChannelKeys._();

  static const String addSysFont = 'add_sys_font';
  static const String allowPrint = 'allow_print';
  static const String allowView = 'allow_view';
  static const String allowsCopying = 'allows_copying';
  static const String allowsPrinting = 'allows_printing';
  static const String androidOnlineLicense = 'androidOnlineLicense';
  static const String animated = 'animated';
  static const String annotations = 'annotations';
  static const String attr = 'attr';
  static const String backgroundColor = 'background_color';
  static const String bottom = 'bottom';
  static const String childDirectoryName = 'child_directory_name';
  static const String color = 'color';
  static const String compression = 'compression';
  static const String config = 'config';
  static const String configuration = 'configuration';
  static const String content = 'content';
  static const String contentsOnly = 'contents_only';
  static const String data = 'data';
  static const String date = 'date';
  static const String defaultOptions = 'default_options';
  static const String dirPath = 'dir_path';
  static const String directoryPath = 'directory_path';
  static const String displayMode = 'displayMode';
  static const String document = 'document';
  static const String drawAnnot = 'draw_annot';
  static const String drawForm = 'draw_form';
  static const String encryptAlgo = 'encrypt_algo';
  static const String event = 'event';
  static const String exportDirectory = 'export_directory';
  static const String exportImage = 'export_image';
  static const String exportImages = 'export_images';
  static const String fileName = 'file_name';
  static const String filePath = 'file_path';
  static const String fontSize = 'font_size';
  static const String fontSubSet = 'font_sub_set';
  static const String fontSubset = 'font_subset';
  static const String fromIndex = 'from_index';
  static const String height = 'height';
  static const String horizontalAlignment = 'horizontal_alignment';
  static const String horizontalOffset = 'horizontal_offset';
  static const String horizontalSpacing = 'horizontal_spacing';
  static const String imageData = 'image_data';
  static const String imagePath = 'image_path';
  static const String index = 'index';
  static const String insertIndex = 'insert_index';
  static const String insertPosition = 'insert_position';
  static const String iosOnlineLicense = 'iosOnlineLicense';
  static const String isFront = 'is_front';
  static const String isTilePage = 'is_tile_page';
  static const String jpegQuality = 'jpeg_quality';
  static const String key = 'key';
  static const String keywords = 'keywords';
  static const String left = 'left';
  static const String length = 'length';
  static const String location = 'location';
  static const String margin = 'margin';
  static const String markState = 'mark_state';
  static const String maxWidth = 'max_width';
  static const String mimeType = 'mime_type';
  static const String nativeId = 'native_id';
  static const String newParentUuid = 'new_parent_uuid';
  static const String noZoom = 'noZoom';
  static const String opacity = 'opacity';
  static const String openFilePath = 'filePath';
  static const String options = 'options';
  static const String outputPath = 'output_path';
  static const String ownerPassword = 'owner_password';
  static const String page = 'page';
  static const String pageHeight = 'page_height';
  static const String pageIndex = 'page_index';
  static const String pageOffset = 'page_offset';
  static const String pageWidth = 'page_width';
  static const String pages = 'pages';
  static const String parentUuid = 'parent_uuid';
  static const String password = 'password';
  static const String path = 'path';
  static const String preserveSource = 'preserve_source';
  static const String rect = 'rect';
  static const String rectList = 'rectList';
  static const String removeSecurity = 'remove_security';
  static const String replyKey = 'reply_key';
  static const String reviewState = 'review_state';
  static const String right = 'right';
  static const String rotation = 'rotation';
  static const String rule = 'rule';
  static const String saveIncremental = 'save_incremental';
  static const String savePath = 'save_path';
  static const String scale = 'scale';
  static const String searchOptions = 'search_options';
  static const String shape = 'shape';
  static const String signatureIndex = 'signature_index';
  static const String slots = 'slots';
  static const String stampImagePath = 'imagePath';
  static const String standardStamp = 'standardStamp';
  static const String subject = 'subject';
  static const String subscribe = 'subscribe';
  static const String textColor = 'text_color';
  static const String textContent = 'text_content';
  static const String textRangeIndex = 'text_range_index';
  static const String title = 'title';
  static const String toIndex = 'to_index';
  static const String top = 'top';
  static const String trustedDirectory = 'trusted_directory';
  static const String type = 'type';
  static const String usage = 'usage';
  static const String userPassword = 'user_password';
  static const String uuid = 'uuid';
  static const String valueOnly = 'value_only';
  static const String verticalAlignment = 'vertical_alignment';
  static const String verticalOffset = 'vertical_offset';
  static const String verticalSpacing = 'vertical_spacing';
  static const String viewerPageIndex = 'pageIndex';
  static const String widgets = 'widgets';
  static const String width = 'width';
  static const String x = 'x';
  static const String y = 'y';
}

/// Error codes reported by the native argument decoders.
class CPDFChannelErrors {
  CPDFChannelErrors._();

  static const String invalidArgument = 'INVALID_ARGUMENT';
}

/// Methods of the `com.compdfkit.flutter.plugin` channel.
class CPDFSdkMethods {
  CPDFSdkMethods._();

  static const CPDFMethodSpec initSdk = CPDFMethodSpec(
    'init_sdk',
    arguments: CPDFArgumentKind.map,
    required: <String>[CPDFChannelKeys.key],
  );

  static const CPDFMethodSpec initSdkKeys = CPDFMethodSpec(
    'init_sdk_keys',
    arguments: CPDFArgumentKind.map,
    required: <String>[
      CPDFChannelKeys.androidOnlineLicense,
      CPDFChannelKeys.iosOnlineLicense
    ],
  );

  static const CPDFMethodSpec initSdkWithPath = CPDFMethodSpec(
    'init_sdk_with_path',
    arguments: CPDFArgumentKind.value,
  );

  static const CPDFMethodSpec sdkVersionCode = CPDFMethodSpec(
    'sdk_version_code',
    arguments: CPDFArgumentKind.none,
  );

  static const CPDFMethodSpec sdkBuildTag = CPDFMethodSpec(
    'sdk_build_tag',
    arguments: CPDFArgumentKind.none,
  );

  static const CPDFMethodSpec openDocument = CPDFMethodSpec(
    'open_document',
    arguments: CPDFArgumentKind.map,
    required: <String>[
      CPDFChannelKeys.document,
      CPDFChannelKeys.password,
      CPDFChannelKeys.configuration
    ],
  );

  static const CPDFMethodSpec getTemporaryDirectory = CPDFMethodSpec(
    'get_temporary_directory',
    arguments: CPDFArgumentKind.none,
  );

  static const CPDFMethodSpec removeSignFileList = CPDFMethodSpec(
    'remove_sign_file_list',
    arguments: CPDFArgumentKind.none,
  );

  static const CPDFMethodSpec pickFile = CPDFMethodSpec(
    'pick_file',
    arguments: CPDFArgumentKind.none,
  );

  static const CPDFMethodSpec createUri = CPDFMethodSpec(
    'create_uri',
    arguments: CPDFArgumentKind.map,
    required: <String>[
      CPDFChannelKeys.fileName,
      CPDFChannelKeys.childDirectoryName,
      CPDFChannelKeys.mimeType
    ],
  );

  static const CPDFMethodSpec setImportFontDirectory = CPDFMethodSpec(
    'set_import_font_directory',
    arguments: CPDFArgumentKind.map,
    required: <String>[CPDFChannelKeys.dirPath, CPDFChannelKeys.addSysFont],
  );

  static const CPDFMethodSpec updateImportFontDirectory = CPDFMethodSpec(
    'update_import_font_directory',
    arguments: CPDFArgumentKind.map,
    required: <String>[CPDFChannelKeys.dirPath, CPDFChannelKeys.addSysFont],
  );

  static const CPDFMethodSpec createDocumentPlugin = CPDFMethodSpec(
    'create_document_plugin',
    arguments: CPDFArgumentKind.value,
  );

  static const CPDFMethodSpec createDocument = CPDFMethodSpec(
    'create_document',
    arguments: CPDFArgumentKind.value,
  );

  static const CPDFMethodSpec generatePkcs12Certificate = CPDFMethodSpec(
    'generate_pkcs12_certificate',
    arguments: CPDFArgumentKind.json,
    required: <String>[
      CPDFChannelKeys.subject,
      CPDFChannelKeys.password,
      CPDFChannelKeys.outputPath
    ],
    optional: <String>[CPDFChannelKeys.usage],
  );

  static const CPDFMethodSpec checkPkcs12CertificatePassword = CPDFMethodSpec(
    'check_pkcs12_certificate_password',
    arguments: CPDFArgumentKind.map,
    required: <String>[CPDFChannelKeys.path, CPDFChannelKeys.password],
  );

  static const CPDFMethodSpec loadPkcs12Certificate = CPDFMethodSpec(
    'load_pkcs12_certificate',
    arguments: CPDFArgumentKind.map,
    required: <String>[CPDFChannelKeys.path, CPDFChannelKeys.password],
  );

  static const CPDFMethodSpec configureTrustedCertificateDirectories =
      CPDFMethodSpec(
    'configure_trusted_certificate_directories',
    arguments: CPDFArgumentKind.map,
    required: <String>[
      CPDFChannelKeys.trustedDirectory,
      CPDFChannelKeys.exportDirectory
    ],
  );

  static const CPDFMethodSpec addTrustedCertificate = CPDFMethodSpec(
    'add_trusted_certificate',
    arguments: CPDFArgumentKind.map,
    required: <String>[CPDFChannelKeys.path, CPDFChannelKeys.password],
  );

  static const CPDFMethodSpec getFonts = CPDFMethodSpec(
    'get_fonts',
    arguments: CPDFArgumentKind.none,
  );

  static const List<CPDFMethodSpec> all = <CPDFMethodSpec>[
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
  ];
}

/// Methods of the `com.compdfkit.flutter.document_<id>` channel.
class CPDFDocumentMethods {
  CPDFDocumentMethods._();

  static const CPDFMethodSpec openDocument = CPDFMethodSpec(
    'open_document',
    arguments: CPDFArgumentKind.map,
    required: <String>[CPDFChannelKeys.openFilePath, CPDFChannelKeys.password],
  );

  static const CPDFMethodSpec getFileName = CPDFMethodSpec(
    'get_file_name',
    arguments: CPDFArgumentKind.none,
  );

  static const CPDFMethodSpec isEncrypted = CPDFMethodSpec(
    'is_encrypted',
    arguments: CPDFArgumentKind.none,
  );

  static const CPDFMethodSpec isImageDoc = CPDFMethodSpec(
    'is_image_doc',
    arguments: CPDFArgumentKind.none,
  );

  static const CPDFMethodSpec getPermissions = CPDFMethodSpec(
    'get_permissions',
    arguments: CPDFArgumentKind.none,
  );

  static const CPDFMethodSpec checkOwnerUnlocked = CPDFMethodSpec(
    'check_owner_unlocked',
    arguments: CPDFArgumentKind.none,
  );

  static const CPDFMethodSpec checkOwnerPassword = CPDFMethodSpec(
    'check_owner_password',
    arguments: CPDFArgumentKind.map,
    required: <String>[CPDFChannelKeys.password],
  );

  static const CPDFMethodSpec hasChange = CPDFMethodSpec(
    'has_change',
    arguments: CPDFArgumentKind.none,
  );

  static const CPDFMethodSpec importAnnotations = CPDFMethodSpec(
    'import_annotations',
    arguments: CPDFArgumentKind.value,
  );

  static const CPDFMethodSpec exportAnnotations = CPDFMethodSpec(
    'export_annotations',
    arguments: CPDFArgumentKind.none,
  );

  static const CPDFMethodSpec removeAllAnnotations = CPDFMethodSpec(
    'remove_all_annotations',
    arguments: CPDFArgumentKind.none,
  );

  static const CPDFMethodSpec getPageCount = CPDFMethodSpec(
    'get_page_count',
    arguments: CPDFArgumentKind.none,
  );

  static const CPDFMethodSpec save = CPDFMethodSpec(
    'save',
    arguments: CPDFArgumentKind.map,
    required: <String>[
      CPDFChannelKeys.saveIncremental,
      CPDFChannelKeys.fontSubSet
    ],
  );

  static const CPDFMethodSpec saveAs = CPDFMethodSpec(
    'save_as',
    arguments: CPDFArgumentKind.map,
    required: <String>[
      CPDFChannelKeys.savePath,
      CPDFChannelKeys.removeSecurity,
      CPDFChannelKeys.fontSubSet
    ],
    optional: <String>[CPDFChannelKeys.preserveSource],
  );

  static const CPDFMethodSpec print = CPDFMethodSpec(
    'print',
    arguments: CPDFArgumentKind.none,
  );

  static const CPDFMethodSpec removePassword = CPDFMethodSpec(
    'remove_password',
    arguments: CPDFArgumentKind.none,
  );

  static const CPDFMethodSpec setPassword = CPDFMethodSpec(
    'set_password',
    arguments: CPDFArgumentKind.map,
    required: <String>[
      CPDFChannelKeys.userPassword,
      CPDFChannelKeys.ownerPassword,
      CPDFChannelKeys.allowsPrinting,
      CPDFChannelKeys.allowsCopying,
      CPDFChannelKeys.encryptAlgo
    ],
  );

  static const CPDFMethodSpec getEncryptAlgorithm = CPDFMethodSpec(
    'get_encrypt_algorithm',
    arguments: CPDFArgumentKind.none,
  );

  static const CPDFMethodSpec getHeaderFooter = CPDFMethodSpec(
    'get_header_footer',
    arguments: CPDFArgumentKind.none,
  );

  static const CPDFMethodSpec updateHeaderFooter = CPDFMethodSpec(
    'update_header_footer',
    arguments: CPDFArgumentKind.json,
    optional: <String>[
      CPDFChannelKeys.margin,
      CPDFChannelKeys.pages,
      CPDFChannelKeys.slots
    ],
  );

  static const CPDFMethodSpec clearHeaderFooter = CPDFMethodSpec(
    'clear_header_footer',
    arguments: CPDFArgumentKind.none,
  );

  static const CPDFMethodSpec getPdfStandardType = CPDFMethodSpec(
    'get_pdf_standard_type',
    arguments: CPDFArgumentKind.none,
  );

  static const CPDFMethodSpec convertToPdfStandard = CPDFMethodSpec(
    'convert_to_pdf_standard',
    arguments: CPDFArgumentKind.map,
    required: <String>[
      CPDFChannelKeys.outputPath,
      CPDFChannelKeys.type,
      CPDFChannelKeys.fontSubset
    ],
  );

  static const CPDFMethodSpec getOptimizeOptions = CPDFMethodSpec(
    'get_optimize_options',
    arguments: CPDFArgumentKind.none,
  );

  static const CPDFMethodSpec optimizeDocumentToFile = CPDFMethodSpec(
    'optimize_document_to_file',
    arguments: CPDFArgumentKind.map,
    required: <String>[CPDFChannelKeys.outputPath, CPDFChannelKeys.fontSubset],
    optional: <String>[CPDFChannelKeys.options, CPDFChannelKeys.defaultOptions],
  );

  static const CPDFMethodSpec cancelOptimize = CPDFMethodSpec(
    'cancel_optimize',
    arguments: CPDFArgumentKind.none,
  );

  static const CPDFMethodSpec getBates = CPDFMethodSpec(
    'get_bates',
    arguments: CPDFArgumentKind.none,
  );

  static const CPDFMethodSpec updateBates = CPDFMethodSpec(
    'update_bates',
    arguments: CPDFArgumentKind.json,
    optional: <String>[
      CPDFChannelKeys.margin,
      CPDFChannelKeys.pageOffset,
      CPDFChannelKeys.pages,
      CPDFChannelKeys.rule,
      CPDFChannelKeys.slots
    ],
  );

  static const CPDFMethodSpec clearBates = CPDFMethodSpec(
    'clear_bates',
    arguments: CPDFArgumentKind.none,
  );

  static const CPDFMethodSpec getBackground = CPDFMethodSpec(
    'get_background',
    arguments: CPDFArgumentKind.none,
  );

  static const CPDFMethodSpec updateBackground = CPDFMethodSpec(
    'update_background',
    arguments: CPDFArgumentKind.json,
    optional: <String>[
      CPDFChannelKeys.allowPrint,
      CPDFChannelKeys.allowView,
      CPDFChannelKeys.color,
      CPDFChannelKeys.horizontalAlignment,
      CPDFChannelKeys.horizontalOffset,
      CPDFChannelKeys.imagePath,
      CPDFChannelKeys.opacity,
      CPDFChannelKeys.pages,
      CPDFChannelKeys.rotation,
      CPDFChannelKeys.scale,
      CPDFChannelKeys.type,
      CPDFChannelKeys.verticalAlignment,
      CPDFChannelKeys.verticalOffset
    ],
  );

  static const CPDFMethodSpec clearBackground = CPDFMethodSpec(
    'clear_background',
    arguments: CPDFArgumentKind.none,
  );

  static const CPDFMethodSpec createWatermark = CPDFMethodSpec(
    'create_watermark',
    arguments: CPDFArgumentKind.json,
    optional: <String>[
      CPDFChannelKeys.fontSize,
      CPDFChannelKeys.horizontalAlignment,
      CPDFChannelKeys.horizontalOffset,
      CPDFChannelKeys.horizontalSpacing,
      CPDFChannelKeys.imagePath,
      CPDFChannelKeys.isFront,
      CPDFChannelKeys.isTilePage,
      CPDFChannelKeys.opacity,
      CPDFChannelKeys.pages,
      CPDFChannelKeys.rotation,
      CPDFChannelKeys.scale,
      CPDFChannelKeys.textColor,
      CPDFChannelKeys.textContent,
      CPDFChannelKeys.type,
      CPDFChannelKeys.verticalAlignment,
      CPDFChannelKeys.verticalOffset,
      CPDFChannelKeys.verticalSpacing
    ],
  );

  static const CPDFMethodSpec getWatermarkCount = CPDFMethodSpec(
    'get_watermark_count',
    arguments: CPDFArgumentKind.none,
  );

  static const CPDFMethodSpec getWatermark = CPDFMethodSpec(
    'get_watermark',
    arguments: CPDFArgumentKind.map,
    required: <String>[CPDFChannelKeys.index, CPDFChannelKeys.exportImage],
  );

  static const CPDFMethodSpec getWatermarks = CPDFMethodSpec(
    'get_watermarks',
    arguments: CPDFArgumentKind.map,
    required: <String>[CPDFChannelKeys.exportImages],
  );

  static const CPDFMethodSpec updateWatermark = CPDFMethodSpec(
    'update_watermark',
    arguments: CPDFArgumentKind.json,
    required: <String>[CPDFChannelKeys.index],
    optional: <String>[
      CPDFChannelKeys.fontSize,
      CPDFChannelKeys.horizontalAlignment,
      CPDFChannelKeys.horizontalOffset,
      CPDFChannelKeys.horizontalSpacing,
      CPDFChannelKeys.imagePath,
      CPDFChannelKeys.isFront,
      CPDFChannelKeys.isTilePage,
      CPDFChannelKeys.opacity,
      CPDFChannelKeys.pages,
      CPDFChannelKeys.rotation,
      CPDFChannelKeys.scale,
      CPDFChannelKeys.textColor,
      CPDFChannelKeys.textContent,
      CPDFChannelKeys.type,
      CPDFChannelKeys.verticalAlignment,
      CPDFChannelKeys.verticalOffset,
      CPDFChannelKeys.verticalSpacing
    ],
  );

  static const CPDFMethodSpec removeWatermark = CPDFMethodSpec(
    'remove_watermark',
    arguments: CPDFArgumentKind.map,
    required: <String>[CPDFChannelKeys.index],
  );

  static const CPDFMethodSpec removeAllWatermarks = CPDFMethodSpec(
    'remove_all_watermarks',
    arguments: CPDFArgumentKind.none,
  );

  static const CPDFMethodSpec close = CPDFMethodSpec(
    'close',
    arguments: CPDFArgumentKind.none,
  );

  static const CPDFMethodSpec importWidgets = CPDFMethodSpec(
    'import_widgets',
    arguments: CPDFArgumentKind.value,
  );

  static const CPDFMethodSpec exportWidgets = CPDFMethodSpec(
    'export_widgets',
    arguments: CPDFArgumentKind.none,
  );

  static const CPDFMethodSpec flattenAllPages = CPDFMethodSpec(
    'flatten_all_pages',
    arguments: CPDFArgumentKind.map,
    required: <String>[CPDFChannelKeys.savePath, CPDFChannelKeys.fontSubset],
  );

  static const CPDFMethodSpec importDocument = CPDFMethodSpec(
    'import_document',
    arguments: CPDFArgumentKind.map,
    required: <String>[
      CPDFChannelKeys.filePath,
      CPDFChannelKeys.pages,
      CPDFChannelKeys.insertPosition,
      CPDFChannelKeys.password
    ],
  );

  static const CPDFMethodSpec insertBlankPage = CPDFMethodSpec(
    'insert_blank_page',
    arguments: CPDFArgumentKind.map,
    required: <String>[
      CPDFChannelKeys.pageIndex,
      CPDFChannelKeys.pageWidth,
      CPDFChannelKeys.pageHeight
    ],
  );

  static const CPDFMethodSpec insertPageWithImagePath = CPDFMethodSpec(
    'insert_page_with_image_path',
    arguments: CPDFArgumentKind.map,
    required: <String>[
      CPDFChannelKeys.pageIndex,
      CPDFChannelKeys.imagePath,
      CPDFChannelKeys.pageWidth,
      CPDFChannelKeys.pageHeight
    ],
  );

  static const CPDFMethodSpec copyPage = CPDFMethodSpec(
    'copy_page',
    arguments: CPDFArgumentKind.map,
    required: <String>[CPDFChannelKeys.pageIndex, CPDFChannelKeys.insertIndex],
  );

  static const CPDFMethodSpec splitDocumentPages = CPDFMethodSpec(
    'split_document_pages',
    arguments: CPDFArgumentKind.map,
    required: <String>[CPDFChannelKeys.savePath, CPDFChannelKeys.pages],
  );

  static const CPDFMethodSpec extractImages = CPDFMethodSpec(
    'extract_images',
    arguments: CPDFArgumentKind.map,
    required: <String>[CPDFChannelKeys.directoryPath],
    optional: <String>[CPDFChannelKeys.pages],
  );

  static const CPDFMethodSpec getDocumentPath = CPDFMethodSpec(
    'get_document_path',
    arguments: CPDFArgumentKind.none,
  );

  static const CPDFMethodSpec getAnnotations = CPDFMethodSpec(
    'get_annotations',
    arguments: CPDFArgumentKind.value,
  );

  static const CPDFMethodSpec getWidgets = CPDFMethodSpec(
    'get_widgets',
    arguments: CPDFArgumentKind.value,
  );

  static const CPDFMethodSpec removeAnnotation = CPDFMethodSpec(
    'remove_annotation',
    arguments: CPDFArgumentKind.map,
    required: <String>[CPDFChannelKeys.pageIndex, CPDFChannelKeys.uuid],
  );

  static const CPDFMethodSpec removeWidget = CPDFMethodSpec(
    'remove_widget',
    arguments: CPDFArgumentKind.map,
    required: <String>[CPDFChannelKeys.pageIndex, CPDFChannelKeys.uuid],
  );

  static const CPDFMethodSpec addAnnotationReply = CPDFMethodSpec(
    'add_annotation_reply',
    arguments: CPDFArgumentKind.map,
    required: <String>[
      CPDFChannelKeys.pageIndex,
      CPDFChannelKeys.uuid,
      CPDFChannelKeys.content,
      CPDFChannelKeys.title
    ],
  );

  static const CPDFMethodSpec getAnnotationReplies = CPDFMethodSpec(
    'get_annotation_replies',
    arguments: CPDFArgumentKind.map,
    required: <String>[CPDFChannelKeys.pageIndex, CPDFChannelKeys.uuid],
  );

  static const CPDFMethodSpec updateAnnotationReply = CPDFMethodSpec(
    'update_annotation_reply',
    arguments: CPDFArgumentKind.map,
    required: <String>[
      CPDFChannelKeys.pageIndex,
      CPDFChannelKeys.uuid,
      CPDFChannelKeys.content,
      CPDFChannelKeys.title
    ],
    optional: <String>[
      CPDFChannelKeys.nativeId,
      CPDFChannelKeys.replyKey,
      CPDFChannelKeys.parentUuid
    ],
  );

  static const CPDFMethodSpec removeAnnotationReply = CPDFMethodSpec(
    'remove_annotation_reply',
    arguments: CPDFArgumentKind.map,
    required: <String>[CPDFChannelKeys.pageIndex, CPDFChannelKeys.uuid],
    optional: <String>[
      CPDFChannelKeys.nativeId,
      CPDFChannelKeys.replyKey,
      CPDFChannelKeys.parentUuid
    ],
  );

  static const CPDFMethodSpec removeAllAnnotationReplies = CPDFMethodSpec(
    'remove_all_annotation_replies',
    arguments: CPDFArgumentKind.map,
    required: <String>[CPDFChannelKeys.pageIndex, CPDFChannelKeys.uuid],
  );

  static const CPDFMethodSpec setAnnotationMarkState = CPDFMethodSpec(
    'set_annotation_mark_state',
    arguments: CPDFArgumentKind.map,
    required: <String>[
      CPDFChannelKeys.pageIndex,
      CPDFChannelKeys.uuid,
      CPDFChannelKeys.markState
    ],
    optional: <String>[
      CPDFChannelKeys.nativeId,
      CPDFChannelKeys.replyKey,
      CPDFChannelKeys.parentUuid
    ],
  );

  static const CPDFMethodSpec getAnnotationMarkState = CPDFMethodSpec(
    'get_annotation_mark_state',
    arguments: CPDFArgumentKind.map,
    required: <String>[CPDFChannelKeys.pageIndex, CPDFChannelKeys.uuid],
    optional: <String>[
      CPDFChannelKeys.nativeId,
      CPDFChannelKeys.replyKey,
      CPDFChannelKeys.parentUuid
    ],
  );

  static const CPDFMethodSpec setAnnotationReviewState = CPDFMethodSpec(
    'set_annotation_review_state',
    arguments: CPDFArgumentKind.map,
    required: <String>[
      CPDFChannelKeys.pageIndex,
      CPDFChannelKeys.uuid,
      CPDFChannelKeys.reviewState
    ],
    optional: <String>[
      CPDFChannelKeys.nativeId,
      CPDFChannelKeys.replyKey,
      CPDFChannelKeys.parentUuid
    ],
  );

  static const CPDFMethodSpec getAnnotationReviewState = CPDFMethodSpec(
    'get_annotation_review_state',
    arguments: CPDFArgumentKind.map,
    required: <String>[CPDFChannelKeys.pageIndex, CPDFChannelKeys.uuid],
    optional: <String>[
      CPDFChannelKeys.nativeId,
      CPDFChannelKeys.replyKey,
      CPDFChannelKeys.parentUuid
    ],
  );

  static const CPDFMethodSpec getOutlineRoot = CPDFMethodSpec(
    'get_outline_root',
    arguments: CPDFArgumentKind.none,
  );

  static const CPDFMethodSpec newOutlineRoot = CPDFMethodSpec(
    'new_outline_root',
    arguments: CPDFArgumentKind.none,
  );

  static const CPDFMethodSpec addOutline = CPDFMethodSpec(
    'add_outline',
    arguments: CPDFArgumentKind.map,
    required: <String>[
      CPDFChannelKeys.parentUuid,
      CPDFChannelKeys.insertIndex,
      CPDFChannelKeys.title,
      CPDFChannelKeys.pageIndex
    ],
  );

  static const CPDFMethodSpec removeOutline = CPDFMethodSpec(
    'remove_outline',
    arguments: CPDFArgumentKind.value,
  );

  static const CPDFMethodSpec updateOutline = CPDFMethodSpec(
    'update_outline',
    arguments: CPDFArgumentKind.map,
    required: <String>[
      CPDFChannelKeys.uuid,
      CPDFChannelKeys.title,
      CPDFChannelKeys.pageIndex
    ],
  );

  static const CPDFMethodSpec moveToOutline = CPDFMethodSpec(
    'move_to_outline',
    arguments: CPDFArgumentKind.map,
    required: <String>[
      CPDFChannelKeys.newParentUuid,
      CPDFChannelKeys.uuid,
      CPDFChannelKeys.insertIndex
    ],
  );

  static const CPDFMethodSpec getBookmarks = CPDFMethodSpec(
    'get_bookmarks',
    arguments: CPDFArgumentKind.none,
  );

  static const CPDFMethodSpec removeBookmark = CPDFMethodSpec(
    'remove_bookmark',
    arguments: CPDFArgumentKind.value,
  );

  static const CPDFMethodSpec hasBookmark = CPDFMethodSpec(
    'has_bookmark',
    arguments: CPDFArgumentKind.value,
  );

  static const CPDFMethodSpec addBookmark = CPDFMethodSpec(
    'add_bookmark',
    arguments: CPDFArgumentKind.map,
    required: <String>[CPDFChannelKeys.title, CPDFChannelKeys.pageIndex],
  );

  static const CPDFMethodSpec updateBookmark = CPDFMethodSpec(
    'update_bookmark',
    arguments: CPDFArgumentKind.json,
    required: <String>[CPDFChannelKeys.title, CPDFChannelKeys.uuid],
  );

  static const CPDFMethodSpec removePages = CPDFMethodSpec(
    'remove_pages',
    arguments: CPDFArgumentKind.value,
  );

  static const CPDFMethodSpec movePage = CPDFMethodSpec(
    'move_page',
    arguments: CPDFArgumentKind.map,
    required: <String>[CPDFChannelKeys.fromIndex, CPDFChannelKeys.toIndex],
  );

  static const CPDFMethodSpec getPageRotation = CPDFMethodSpec(
    'get_page_rotation',
    arguments: CPDFArgumentKind.value,
  );

  static const CPDFMethodSpec setPageRotation = CPDFMethodSpec(
    'set_page_rotation',
    arguments: CPDFArgumentKind.map,
    required: <String>[CPDFChannelKeys.pageIndex, CPDFChannelKeys.rotation],
  );

  static const CPDFMethodSpec getDocumentInfo = CPDFMethodSpec(
    'get_document_info',
    arguments: CPDFArgumentKind.none,
  );

  static const CPDFMethodSpec getMajorVersion = CPDFMethodSpec(
    'get_major_version',
    arguments: CPDFArgumentKind.none,
  );

  static const CPDFMethodSpec getMinorVersion = CPDFMethodSpec(
    'get_minor_version',
    arguments: CPDFArgumentKind.none,
  );

  static const CPDFMethodSpec getPermissionsInfo = CPDFMethodSpec(
    'get_permissions_info',
    arguments: CPDFArgumentKind.none,
  );

  static const CPDFMethodSpec isLocked = CPDFMethodSpec(
    'is_locked',
    arguments: CPDFArgumentKind.none,
  );

  static const CPDFMethodSpec renderPage = CPDFMethodSpec(
    'render_page',
    arguments: CPDFArgumentKind.map,
    required: <String>[
      CPDFChannelKeys.pageIndex,
      CPDFChannelKeys.width,
      CPDFChannelKeys.height,
      CPDFChannelKeys.backgroundColor,
      CPDFChannelKeys.drawAnnot,
      CPDFChannelKeys.drawForm,
      CPDFChannelKeys.compression
    ],
    optional: <String>[CPDFChannelKeys.jpegQuality],
  );

  static const CPDFMethodSpec renderAnnotationAppearance = CPDFMethodSpec(
    'render_annotation_appearance',
    arguments: CPDFArgumentKind.map,
    required: <String>[
      CPDFChannelKeys.pageIndex,
      CPDFChannelKeys.uuid,
      CPDFChannelKeys.options
    ],
  );

  static const CPDFMethodSpec getPageSize = CPDFMethodSpec(
    'get_page_size',
    arguments: CPDFArgumentKind.map,
    required: <String>[CPDFChannelKeys.pageIndex],
  );

  static const CPDFMethodSpec getPageCoordinateSpace = CPDFMethodSpec(
    'get_page_coordinate_space',
    arguments: CPDFArgumentKind.value,
  );

  static const CPDFMethodSpec updateAnnotation = CPDFMethodSpec(
    'update_annotation',
    arguments: CPDFArgumentKind.map,
    required: <String>[
      CPDFChannelKeys.pageIndex,
      CPDFChannelKeys.uuid,
      CPDFChannelKeys.data
    ],
    optional: <String>[CPDFChannelKeys.contentsOnly],
  );

  static const CPDFMethodSpec applyRedaction = CPDFMethodSpec(
    'apply_redaction',
    arguments: CPDFArgumentKind.map,
    required: <String>[CPDFChannelKeys.pageIndex, CPDFChannelKeys.uuid],
  );

  static const CPDFMethodSpec applyRedactions = CPDFMethodSpec(
    'apply_redactions',
    arguments: CPDFArgumentKind.none,
  );

  static const CPDFMethodSpec getDigitalSignatures = CPDFMethodSpec(
    'get_digital_signatures',
    arguments: CPDFArgumentKind.none,
  );

  static const CPDFMethodSpec verifyDigitalSignature = CPDFMethodSpec(
    'verify_digital_signature',
    arguments: CPDFArgumentKind.map,
    required: <String>[CPDFChannelKeys.signatureIndex],
  );

  static const CPDFMethodSpec writeSignature = CPDFMethodSpec(
    'write_signature',
    arguments: CPDFArgumentKind.map,
    required: <String>[
      CPDFChannelKeys.pageIndex,
      CPDFChannelKeys.uuid,
      CPDFChannelKeys.outputPath,
      CPDFChannelKeys.config
    ],
  );

  static const CPDFMethodSpec getLtvReadiness = CPDFMethodSpec(
    'get_ltv_readiness',
    arguments: CPDFArgumentKind.none,
  );

  static const CPDFMethodSpec addSignatureLtv = CPDFMethodSpec(
    'add_signature_ltv',
    arguments: CPDFArgumentKind.map,
    required: <String>[CPDFChannelKeys.outputPath, CPDFChannelKeys.options],
  );

  static const CPDFMethodSpec updateWidget = CPDFMethodSpec(
    'update_widget',
    arguments: CPDFArgumentKind.map,
    required: <String>[
      CPDFChannelKeys.pageIndex,
      CPDFChannelKeys.uuid,
      CPDFChannelKeys.data
    ],
    optional: <String>[CPDFChannelKeys.valueOnly],
  );

  static const CPDFMethodSpec addWidgetImageSignature = CPDFMethodSpec(
    'add_widget_image_signature',
    arguments: CPDFArgumentKind.map,
    required: <String>[
      CPDFChannelKeys.pageIndex,
      CPDFChannelKeys.uuid,
      CPDFChannelKeys.imagePath
    ],
  );

  static const CPDFMethodSpec removeEditArea = CPDFMethodSpec(
    'remove_edit_area',
    arguments: CPDFArgumentKind.map,
    required: <String>[
      CPDFChannelKeys.pageIndex,
      CPDFChannelKeys.uuid,
      CPDFChannelKeys.type
    ],
  );

  static const CPDFMethodSpec addAnnotations = CPDFMethodSpec(
    'add_annotations',
    arguments: CPDFArgumentKind.map,
    required: <String>[CPDFChannelKeys.annotations],
  );

  static const CPDFMethodSpec addWidgets = CPDFMethodSpec(
    'add_widgets',
    arguments: CPDFArgumentKind.map,
    required: <String>[CPDFChannelKeys.widgets],
  );

  static const CPDFMethodSpec createNewTextArea = CPDFMethodSpec(
    'create_new_text_area',
    arguments: CPDFArgumentKind.map,
    required: <String>[
      CPDFChannelKeys.pageIndex,
      CPDFChannelKeys.content,
      CPDFChannelKeys.x,
      CPDFChannelKeys.y,
      CPDFChannelKeys.maxWidth,
      CPDFChannelKeys.attr
    ],
    platforms: <CPDFChannelPlatform>[CPDFChannelPlatform.android],
  );

  static const CPDFMethodSpec createNewImageArea = CPDFMethodSpec(
    'create_new_image_area',
    arguments: CPDFArgumentKind.map,
    required: <String>[
      CPDFChannelKeys.pageIndex,
      CPDFChannelKeys.imageData,
      CPDFChannelKeys.x,
      CPDFChannelKeys.y,
      CPDFChannelKeys.width
    ],
    platforms: <CPDFChannelPlatform>[CPDFChannelPlatform.android],
  );

  static const CPDFMethodSpec searchText = CPDFMethodSpec(
    'search_text',
    arguments: CPDFArgumentKind.map,
    required: <String>[CPDFChannelKeys.keywords, CPDFChannelKeys.searchOptions],
  );

  static const CPDFMethodSpec searchTextSelection = CPDFMethodSpec(
    'search_text_selection',
    arguments: CPDFArgumentKind.json,
    required: <String>[
      CPDFChannelKeys.pageIndex,
      CPDFChannelKeys.location,
      CPDFChannelKeys.length,
      CPDFChannelKeys.textRangeIndex
    ],
  );

  static const CPDFMethodSpec searchTextClear = CPDFMethodSpec(
    'search_text_clear',
    arguments: CPDFArgumentKind.none,
  );

  static const CPDFMethodSpec getSearchText = CPDFMethodSpec(
    'get_search_text',
    arguments: CPDFArgumentKind.map,
    required: <String>[
      CPDFChannelKeys.pageIndex,
      CPDFChannelKeys.location,
      CPDFChannelKeys.length
    ],
  );

  static const CPDFMethodSpec getPageText = CPDFMethodSpec(
    'get_page_text',
    arguments: CPDFArgumentKind.map,
    required: <String>[CPDFChannelKeys.pageIndex],
  );

  static const CPDFMethodSpec getPageTextInRect = CPDFMethodSpec(
    'get_page_text_in_rect',
    arguments: CPDFArgumentKind.map,
    required: <String>[CPDFChannelKeys.pageIndex, CPDFChannelKeys.rect],
  );

  static const CPDFMethodSpec getPageTextLines = CPDFMethodSpec(
    'get_page_text_lines',
    arguments: CPDFArgumentKind.map,
    required: <String>[CPDFChannelKeys.pageIndex],
  );

  static const List<CPDFMethodSpec> all = <CPDFMethodSpec>[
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
  ];
}

/// Methods of the `com.compdfkit.flutter.ui.pdfviewer.<viewId>` channel.
class CPDFViewerMethods {
  CPDFViewerMethods._();

  static const CPDFMethodSpec setScale = CPDFMethodSpec(
    'set_scale',
    arguments: CPDFArgumentKind.value,
  );

  static const CPDFMethodSpec getScale = CPDFMethodSpec(
    'get_scale',
    arguments: CPDFArgumentKind.none,
  );

  static const CPDFMethodSpec setCanScale = CPDFMethodSpec(
    'set_can_scale',
    arguments: CPDFArgumentKind.value,
    platforms: <CPDFChannelPlatform>[CPDFChannelPlatform.android],
  );

  static const CPDFMethodSpec setReadBackgroundColor = CPDFMethodSpec(
    'set_read_background_color',
    arguments: CPDFArgumentKind.map,
    required: <String>[CPDFChannelKeys.displayMode, CPDFChannelKeys.color],
  );

  static const CPDFMethodSpec setWidgetBackgroundColor = CPDFMethodSpec(
    'set_widget_background_color',
    arguments: CPDFArgumentKind.value,
  );

  static const CPDFMethodSpec getReadBackgroundColor = CPDFMethodSpec(
    'get_read_background_color',
    arguments: CPDFArgumentKind.none,
  );

  static const CPDFMethodSpec setFormFieldHighlight = CPDFMethodSpec(
    'set_form_field_highlight',
    arguments: CPDFArgumentKind.value,
  );

  static const CPDFMethodSpec isFormFieldHighlight = CPDFMethodSpec(
    'is_form_field_highlight',
    arguments: CPDFArgumentKind.none,
  );

  static const CPDFMethodSpec setLinkHighlight = CPDFMethodSpec(
    'set_link_highlight',
    arguments: CPDFArgumentKind.value,
  );

  static const CPDFMethodSpec isLinkHighlight = CPDFMethodSpec(
    'is_link_highlight',
    arguments: CPDFArgumentKind.none,
  );

  static const CPDFMethodSpec setVerticalMode = CPDFMethodSpec(
    'set_vertical_mode',
    arguments: CPDFArgumentKind.value,
  );

  static const CPDFMethodSpec isVerticalMode = CPDFMethodSpec(
    'is_vertical_mode',
    arguments: CPDFArgumentKind.none,
  );

  static const CPDFMethodSpec setMargin = CPDFMethodSpec(
    'set_margin',
    arguments: CPDFArgumentKind.json,
    required: <String>[
      CPDFChannelKeys.left,
      CPDFChannelKeys.top,
      CPDFChannelKeys.right,
      CPDFChannelKeys.bottom
    ],
  );

  static const CPDFMethodSpec setPageSpacing = CPDFMethodSpec(
    'set_page_spacing',
    arguments: CPDFArgumentKind.value,
  );

  static const CPDFMethodSpec setContinueMode = CPDFMethodSpec(
    'set_continue_mode',
    arguments: CPDFArgumentKind.value,
  );

  static const CPDFMethodSpec isContinueMode = CPDFMethodSpec(
    'is_continue_mode',
    arguments: CPDFArgumentKind.none,
  );

  static const CPDFMethodSpec setDoublePageMode = CPDFMethodSpec(
    'set_double_page_mode',
    arguments: CPDFArgumentKind.value,
  );

  static const CPDFMethodSpec isDoublePageMode = CPDFMethodSpec(
    'is_double_page_mode',
    arguments: CPDFArgumentKind.none,
  );

  static const CPDFMethodSpec setCoverPageMode = CPDFMethodSpec(
    'set_cover_page_mode',
    arguments: CPDFArgumentKind.value,
  );

  static const CPDFMethodSpec isCoverPageMode = CPDFMethodSpec(
    'is_cover_page_mode',
    arguments: CPDFArgumentKind.none,
  );

  static const CPDFMethodSpec setCropMode = CPDFMethodSpec(
    'set_crop_mode',
    arguments: CPDFArgumentKind.value,
  );

  static const CPDFMethodSpec isCropMode = CPDFMethodSpec(
    'is_crop_mode',
    arguments: CPDFArgumentKind.none,
  );

  static const CPDFMethodSpec setDisplayPageIndex = CPDFMethodSpec(
    'set_display_page_index',
    arguments: CPDFArgumentKind.map,
    required: <String>[
      CPDFChannelKeys.viewerPageIndex,
      CPDFChannelKeys.animated,
      CPDFChannelKeys.rectList
    ],
  );

  static const CPDFMethodSpec getCurrentPageIndex = CPDFMethodSpec(
    'get_current_page_index',
    arguments: CPDFArgumentKind.none,
  );

  static const CPDFMethodSpec setPageSameWidth = CPDFMethodSpec(
    'set_page_same_width',
    arguments: CPDFArgumentKind.value,
    platforms: <CPDFChannelPlatform>[CPDFChannelPlatform.android],
  );

  static const CPDFMethodSpec isPageInScreen = CPDFMethodSpec(
    'is_page_in_screen',
    arguments: CPDFArgumentKind.value,
    platforms: <CPDFChannelPlatform>[CPDFChannelPlatform.android],
  );

  static const CPDFMethodSpec setFixedScroll = CPDFMethodSpec(
    'set_fixed_scroll',
    arguments: CPDFArgumentKind.value,
    platforms: <CPDFChannelPlatform>[CPDFChannelPlatform.android],
  );

  static const CPDFMethodSpec getPageSize = CPDFMethodSpec(
    'get_page_size',
    arguments: CPDFArgumentKind.map,
    optional: <String>[CPDFChannelKeys.noZoom, CPDFChannelKeys.viewerPageIndex],
    platforms: <CPDFChannelPlatform>[CPDFChannelPlatform.android],
  );

  static const CPDFMethodSpec setPreviewMode = CPDFMethodSpec(
    'set_preview_mode',
    arguments: CPDFArgumentKind.value,
  );

  static const CPDFMethodSpec getPreviewMode = CPDFMethodSpec(
    'get_preview_mode',
    arguments: CPDFArgumentKind.none,
  );

  static const CPDFMethodSpec showThumbnailView = CPDFMethodSpec(
    'show_thumbnail_view',
    arguments: CPDFArgumentKind.value,
  );

  static const CPDFMethodSpec showBotaView = CPDFMethodSpec(
    'show_bota_view',
    arguments: CPDFArgumentKind.none,
  );

  static const CPDFMethodSpec showAddWatermarkView = CPDFMethodSpec(
    'show_add_watermark_view',
    arguments: CPDFArgumentKind.value,
  );

  static const CPDFMethodSpec showSecurityView = CPDFMethodSpec(
    'show_security_view',
    arguments: CPDFArgumentKind.none,
  );

  static const CPDFMethodSpec showDisplaySettingsView = CPDFMethodSpec(
    'show_display_settings_view',
    arguments: CPDFArgumentKind.none,
  );

  static const CPDFMethodSpec showDocumentInfoView = CPDFMethodSpec(
    'show_document_info_view',
    arguments: CPDFArgumentKind.none,
  );

  static const CPDFMethodSpec enterSnipMode = CPDFMethodSpec(
    'enter_snip_mode',
    arguments: CPDFArgumentKind.none,
  );

  static const CPDFMethodSpec exitSnipMode = CPDFMethodSpec(
    'exit_snip_mode',
    arguments: CPDFArgumentKind.none,
  );

  static const CPDFMethodSpec reloadPages = CPDFMethodSpec(
    'reload_pages',
    arguments: CPDFArgumentKind.none,
  );

  static const CPDFMethodSpec reloadPages2 = CPDFMethodSpec(
    'reload_pages_2',
    arguments: CPDFArgumentKind.none,
    platforms: <CPDFChannelPlatform>[CPDFChannelPlatform.android],
  );

  static const CPDFMethodSpec setAnnotationMode = CPDFMethodSpec(
    'set_annotation_mode',
    arguments: CPDFArgumentKind.value,
  );

  static const CPDFMethodSpec getAnnotationMode = CPDFMethodSpec(
    'get_annotation_mode',
    arguments: CPDFArgumentKind.none,
  );

  static const CPDFMethodSpec setFormCreationMode = CPDFMethodSpec(
    'set_form_creation_mode',
    arguments: CPDFArgumentKind.value,
  );

  static const CPDFMethodSpec getFormCreationMode = CPDFMethodSpec(
    'get_form_creation_mode',
    arguments: CPDFArgumentKind.none,
  );

  static const CPDFMethodSpec verifyDigitalSignatureStatus = CPDFMethodSpec(
    'verify_digital_signature_status',
    arguments: CPDFArgumentKind.none,
  );

  static const CPDFMethodSpec hideDigitalSignStatusView = CPDFMethodSpec(
    'hide_digital_sign_status_view',
    arguments: CPDFArgumentKind.none,
  );

  static const CPDFMethodSpec clearDisplayRect = CPDFMethodSpec(
    'clear_display_rect',
    arguments: CPDFArgumentKind.none,
  );

  static const CPDFMethodSpec dismissContextMenu = CPDFMethodSpec(
    'dismiss_context_menu',
    arguments: CPDFArgumentKind.none,
  );

  static const CPDFMethodSpec showTextSearchView = CPDFMethodSpec(
    'show_text_search_view',
    arguments: CPDFArgumentKind.none,
  );

  static const CPDFMethodSpec hideTextSearchView = CPDFMethodSpec(
    'hide_text_search_view',
    arguments: CPDFArgumentKind.none,
  );

  static const CPDFMethodSpec saveCurrentInk = CPDFMethodSpec(
    'save_current_ink',
    arguments: CPDFArgumentKind.none,
  );

  static const CPDFMethodSpec saveCurrentPencil = CPDFMethodSpec(
    'save_current_pencil',
    arguments: CPDFArgumentKind.none,
    platforms: <CPDFChannelPlatform>[CPDFChannelPlatform.ios],
  );

  static const CPDFMethodSpec showDefaultAnnotationPropertiesView =
      CPDFMethodSpec(
    'show_default_annotation_properties_view',
    arguments: CPDFArgumentKind.value,
  );

  static const CPDFMethodSpec showAnnotationPropertiesView = CPDFMethodSpec(
    'show_annotation_properties_view',
    arguments: CPDFArgumentKind.json,
    required: <String>[CPDFChannelKeys.page, CPDFChannelKeys.uuid],
  );

  static const CPDFMethodSpec showWidgetPropertiesView = CPDFMethodSpec(
    'show_widget_properties_view',
    arguments: CPDFArgumentKind.json,
    required: <String>[CPDFChannelKeys.page, CPDFChannelKeys.uuid],
  );

  static const CPDFMethodSpec showEditAreaPropertiesView = CPDFMethodSpec(
    'show_edit_area_properties_view',
    arguments: CPDFArgumentKind.json,
    required: <String>[
      CPDFChannelKeys.page,
      CPDFChannelKeys.uuid,
      CPDFChannelKeys.type
    ],
  );

  static const CPDFMethodSpec updateEventSubscription = CPDFMethodSpec(
    'update_event_subscription',
    arguments: CPDFArgumentKind.map,
    required: <String>[CPDFChannelKeys.event, CPDFChannelKeys.subscribe],
  );

  static const CPDFMethodSpec annotationsVisible = CPDFMethodSpec(
    'annotations_visible',
    arguments: CPDFArgumentKind.value,
  );

  static const CPDFMethodSpec isAnnotationsVisible = CPDFMethodSpec(
    'is_annotations_visible',
    arguments: CPDFArgumentKind.none,
  );

  static const CPDFMethodSpec prepareNextSignature = CPDFMethodSpec(
    'prepare_next_signature',
    arguments: CPDFArgumentKind.value,
  );

  static const CPDFMethodSpec prepareNextStamp = CPDFMethodSpec(
    'prepare_next_stamp',
    arguments: CPDFArgumentKind.map,
    required: <String>[CPDFChannelKeys.type],
    optional: <String>[
      CPDFChannelKeys.stampImagePath,
      CPDFChannelKeys.standardStamp,
      CPDFChannelKeys.content,
      CPDFChannelKeys.date,
      CPDFChannelKeys.shape,
      CPDFChannelKeys.color
    ],
  );

  static const CPDFMethodSpec prepareNextImage = CPDFMethodSpec(
    'prepare_next_image',
    arguments: CPDFArgumentKind.value,
  );

  static const CPDFMethodSpec prepareNextLink = CPDFMethodSpec(
    'prepare_next_link',
    arguments: CPDFArgumentKind.json,
    required: <String>[CPDFChannelKeys.page, CPDFChannelKeys.uuid],
    platforms: <CPDFChannelPlatform>[CPDFChannelPlatform.android],
  );

  static const CPDFMethodSpec getDefaultAnnotationAttr = CPDFMethodSpec(
    'get_default_annotation_attr',
    arguments: CPDFArgumentKind.none,
  );

  static const CPDFMethodSpec setDefaultAnnotationAttr = CPDFMethodSpec(
    'set_default_annotation_attr',
    arguments: CPDFArgumentKind.map,
    required: <String>[CPDFChannelKeys.type, CPDFChannelKeys.attr],
  );

  static const CPDFMethodSpec getDefaultWidgetAttr = CPDFMethodSpec(
    'get_default_widget_attr',
    arguments: CPDFArgumentKind.none,
  );

  static const CPDFMethodSpec setDefaultWidgetAttr = CPDFMethodSpec(
    'set_default_widget_attr',
    arguments: CPDFArgumentKind.map,
    required: <String>[CPDFChannelKeys.type, CPDFChannelKeys.attr],
  );

  static const CPDFMethodSpec annotationCanUndo = CPDFMethodSpec(
    'annotation_can_undo',
    arguments: CPDFArgumentKind.none,
  );

  static const CPDFMethodSpec annotationCanRedo = CPDFMethodSpec(
    'annotation_can_redo',
    arguments: CPDFArgumentKind.none,
  );

  static const CPDFMethodSpec annotationUndo = CPDFMethodSpec(
    'annotation_undo',
    arguments: CPDFArgumentKind.none,
  );

  static const CPDFMethodSpec annotationRedo = CPDFMethodSpec(
    'annotation_redo',
    arguments: CPDFArgumentKind.none,
  );

  static const CPDFMethodSpec changeEditType = CPDFMethodSpec(
    'change_edit_type',
    arguments: CPDFArgumentKind.value,
  );

  static const CPDFMethodSpec contentEditorCanUndo = CPDFMethodSpec(
    'content_editor_can_undo',
    arguments: CPDFArgumentKind.none,
  );

  static const CPDFMethodSpec contentEditorCanRedo = CPDFMethodSpec(
    'content_editor_can_redo',
    arguments: CPDFArgumentKind.none,
  );

  static const CPDFMethodSpec contentEditorUndo = CPDFMethodSpec(
    'content_editor_undo',
    arguments: CPDFArgumentKind.none,
  );

  static const CPDFMethodSpec contentEditorRedo = CPDFMethodSpec(
    'content_editor_redo',
    arguments: CPDFArgumentKind.none,
  );

  static const List<CPDFMethodSpec> all = <CPDFMethodSpec>[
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
  ];
}
