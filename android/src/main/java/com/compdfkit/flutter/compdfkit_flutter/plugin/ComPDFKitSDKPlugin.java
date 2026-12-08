/**
 * Copyright © 2014-2026 PDF Technologies, Inc. All Rights Reserved.
 * <p>
 * THIS SOURCE CODE AND ANY ACCOMPANYING DOCUMENTATION ARE PROTECTED BY INTERNATIONAL COPYRIGHT LAW
 * AND MAY NOT BE RESOLD OR REDISTRIBUTED. USAGE IS BOUND TO THE ComPDFKit LICENSE AGREEMENT.
 * UNAUTHORIZED REPRODUCTION OR DISTRIBUTION IS SUBJECT TO CIVIL AND CRIMINAL PENALTIES.
 * This notice may not be removed from this file.
 */

package com.compdfkit.flutter.compdfkit_flutter.plugin;

import com.compdfkit.flutter.compdfkit_flutter.constants.CPDFChannelContract.Keys;
import com.compdfkit.flutter.compdfkit_flutter.bridge.CPDFArgumentException;
import com.compdfkit.flutter.compdfkit_flutter.bridge.CPDFCallDecoder;
import com.compdfkit.flutter.compdfkit_flutter.bridge.CPDFMethodSpec;
import com.compdfkit.flutter.compdfkit_flutter.constants.CPDFChannelContract.SdkSpecs;
import static com.compdfkit.flutter.compdfkit_flutter.constants.CPDFConstants.ChannelMethod.CREATE_DOCUMENT;
import static com.compdfkit.flutter.compdfkit_flutter.constants.CPDFConstants.ChannelMethod.CREATE_DOCUMENT_PLUGIN;
import static com.compdfkit.flutter.compdfkit_flutter.constants.CPDFConstants.ChannelMethod.CREATE_URI;
import static com.compdfkit.flutter.compdfkit_flutter.constants.CPDFConstants.ChannelMethod.GET_FONTS;
import static com.compdfkit.flutter.compdfkit_flutter.constants.CPDFConstants.ChannelMethod.GENERATE_PKCS12_CERTIFICATE;
import static com.compdfkit.flutter.compdfkit_flutter.constants.CPDFConstants.ChannelMethod.CHECK_PKCS12_CERTIFICATE_PASSWORD;
import static com.compdfkit.flutter.compdfkit_flutter.constants.CPDFConstants.ChannelMethod.LOAD_PKCS12_CERTIFICATE;
import static com.compdfkit.flutter.compdfkit_flutter.constants.CPDFConstants.ChannelMethod.CONFIGURE_TRUSTED_CERTIFICATE_DIRECTORIES;
import static com.compdfkit.flutter.compdfkit_flutter.constants.CPDFConstants.ChannelMethod.ADD_TRUSTED_CERTIFICATE;
import static com.compdfkit.flutter.compdfkit_flutter.constants.CPDFConstants.ChannelMethod.GET_TEMP_DIRECTORY;
import static com.compdfkit.flutter.compdfkit_flutter.constants.CPDFConstants.ChannelMethod.INIT_SDK;
import static com.compdfkit.flutter.compdfkit_flutter.constants.CPDFConstants.ChannelMethod.INIT_SDK_KEYS;
import static com.compdfkit.flutter.compdfkit_flutter.constants.CPDFConstants.ChannelMethod.INIT_SDK_WITH_PATH;
import static com.compdfkit.flutter.compdfkit_flutter.constants.CPDFConstants.ChannelMethod.OPEN_DOCUMENT;
import static com.compdfkit.flutter.compdfkit_flutter.constants.CPDFConstants.ChannelMethod.PICK_FILE;
import static com.compdfkit.flutter.compdfkit_flutter.constants.CPDFConstants.ChannelMethod.REMOVE_SIGN_FILE_LIST;
import static com.compdfkit.flutter.compdfkit_flutter.constants.CPDFConstants.ChannelMethod.SDK_BUILD_TAG;
import static com.compdfkit.flutter.compdfkit_flutter.constants.CPDFConstants.ChannelMethod.SDK_VERSION_CODE;
import static com.compdfkit.flutter.compdfkit_flutter.constants.CPDFConstants.ChannelMethod.SET_IMPORT_FONT_DIRECTORY;
import static com.compdfkit.flutter.compdfkit_flutter.constants.CPDFConstants.ChannelMethod.UPDATE_IMPORT_FONT_DIRECTORY;

import android.app.Activity;
import android.content.Context;
import android.content.Intent;
import androidx.annotation.NonNull;
import androidx.annotation.Nullable;
import com.compdfkit.flutter.compdfkit_flutter.bridge.BaseMethodChannelPlugin;
import com.compdfkit.flutter.compdfkit_flutter.bridge.ChannelResult;
import com.compdfkit.flutter.compdfkit_flutter.sdk.SdkActivityDelegate;
import com.compdfkit.flutter.compdfkit_flutter.sdk.SdkCoreOps;
import com.compdfkit.flutter.compdfkit_flutter.sdk.SdkCertificateOps;
import com.compdfkit.flutter.compdfkit_flutter.sdk.SdkDocumentOps;
import com.compdfkit.flutter.compdfkit_flutter.sdk.SdkFontOps;
import com.compdfkit.flutter.compdfkit_flutter.sdk.SdkPluginRegistry;
import io.flutter.plugin.common.BinaryMessenger;
import io.flutter.plugin.common.MethodCall;
import io.flutter.plugin.common.MethodChannel;
import io.flutter.plugin.common.PluginRegistry;

public class ComPDFKitSDKPlugin extends BaseMethodChannelPlugin implements PluginRegistry.ActivityResultListener {
    private static final int REQUEST_CODE = (ComPDFKitSDKPlugin.class.hashCode() + 43) & 0x0000ffff;

    private final SdkActivityDelegate activityDelegate;

    public ComPDFKitSDKPlugin(Context context, BinaryMessenger binaryMessenger) {
        super(context, binaryMessenger);
        this.activityDelegate = new SdkActivityDelegate(context);
    }

    public void attachActivity(@Nullable Activity activity) {
        activityDelegate.attachActivity(activity);
    }

    public void detachActivity() {
        activityDelegate.detachActivity();
    }

    @Override
    public void unregister() {
        detachActivity();
        SdkPluginRegistry.unregisterAll();
        super.unregister();
    }

    @Override
    public String methodName() {
        return "com.compdfkit.flutter.plugin";
    }

    @Override
    public void onMethodCall(@NonNull MethodCall call, @NonNull MethodChannel.Result result) {
        CPDFMethodSpec spec = SdkSpecs.find(call.method);
        if (spec == null) {
            result.notImplemented();
            return;
        }
        try {
            CPDFCallDecoder.decode(call, spec);
        } catch (CPDFArgumentException e) {
            CPDFCallDecoder.reportError(result, e);
            return;
        }
        switch (call.method) {
            case INIT_SDK:
                String key = call.argument(Keys.KEY);
                SdkCoreOps.initSdk(context, key, result);
                break;
            case INIT_SDK_KEYS:
                String androidLicenseKey = call.argument(Keys.ANDROID_ONLINE_LICENSE);
                SdkCoreOps.initSdkKeys(context, androidLicenseKey, result);
                break;
            case INIT_SDK_WITH_PATH:
                String xmlPath = call.arguments();
                SdkCoreOps.initSdkWithPath(context, xmlPath, result);
                break;
            case SDK_VERSION_CODE:
                result.success(com.compdfkit.core.document.CPDFSdk.getSDKVersion());
                break;
            case SDK_BUILD_TAG:
                result.success(com.compdfkit.core.document.CPDFSdk.getSDKBuildTag());
                break;
            case OPEN_DOCUMENT:
                String filePath = call.argument(Keys.DOCUMENT);
                String password = call.argument(Keys.PASSWORD);
                String configurationJson = call.argument(Keys.CONFIGURATION);
                SdkDocumentOps.openDocument(context, filePath, password, configurationJson);
                result.success(null);
                break;
            case GET_TEMP_DIRECTORY:
                result.success(SdkCoreOps.getTempDirectory(context));
                break;
            case REMOVE_SIGN_FILE_LIST:
                result.success(SdkDocumentOps.removeSignFileList(context));
                break;
            case PICK_FILE:
                if (!activityDelegate.pickFile(result, REQUEST_CODE)) {
                    ChannelResult.error(result, "PICK_FILE_FAIL", "Activity is null", "");
                }
                break;
            case CREATE_URI:
                String fileName = call.argument(Keys.FILE_NAME);
                String mimeType = call.argument(Keys.MIME_TYPE);
                String childDirectoryName = call.argument(Keys.CHILD_DIRECTORY_NAME);
                SdkCoreOps.createUri(context, fileName, mimeType, childDirectoryName, result);
                break;
            case SET_IMPORT_FONT_DIRECTORY:
                String importFontDir = call.argument(Keys.DIR_PATH);
                boolean addSysFont = call.argument(Keys.ADD_SYS_FONT);
                SdkFontOps.setImportFontDirectory(importFontDir, addSysFont);
                result.success(true);
                break;
            case UPDATE_IMPORT_FONT_DIRECTORY:
                String updateFontDir = call.argument(Keys.DIR_PATH);
                boolean addSysFont1 = call.argument(Keys.ADD_SYS_FONT);
                SdkFontOps.updateImportFontDirectory(updateFontDir, addSysFont1, result);
                break;
            case CREATE_DOCUMENT_PLUGIN: {
                String id = call.arguments();
                SdkDocumentOps.createDocumentPlugin(context, binaryMessenger, id);
                result.success(true);
                break;
            }
            case CREATE_DOCUMENT: {
                String id = call.arguments();
                result.success(SdkDocumentOps.createDocument(context, binaryMessenger, id));
                break;
            }
            case GET_FONTS:
                SdkFontOps.getFonts(result);
                break;
            case GENERATE_PKCS12_CERTIFICATE:
                SdkCertificateOps.generate(call, result);
                break;
            case CHECK_PKCS12_CERTIFICATE_PASSWORD:
                SdkCertificateOps.check(call, result);
                break;
            case LOAD_PKCS12_CERTIFICATE:
                SdkCertificateOps.load(context, call, result);
                break;
            case CONFIGURE_TRUSTED_CERTIFICATE_DIRECTORIES:
                SdkCertificateOps.configure(call, result);
                break;
            case ADD_TRUSTED_CERTIFICATE:
                SdkCertificateOps.addTrusted(context, call, result);
                break;
            default:
                break;
        }
    }

    @Override
    public boolean onActivityResult(int requestCode, int resultCode, @Nullable Intent data) {
        return activityDelegate.onActivityResult(requestCode, resultCode, data, REQUEST_CODE);
    }
}
