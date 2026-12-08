/**
 * Copyright © 2014-2026 PDF Technologies, Inc. All Rights Reserved.
 *
 * THIS SOURCE CODE AND ANY ACCOMPANYING DOCUMENTATION ARE PROTECTED BY INTERNATIONAL COPYRIGHT LAW
 * AND MAY NOT BE RESOLD OR REDISTRIBUTED. USAGE IS BOUND TO THE ComPDFKit LICENSE AGREEMENT.
 * UNAUTHORIZED REPRODUCTION OR DISTRIBUTION IS SUBJECT TO CIVIL AND CRIMINAL PENALTIES.
 * This notice may not be removed from this file.
 *
 */

package com.compdfkit.flutter.compdfkit_flutter.document.ops;

import androidx.annotation.NonNull;
import com.compdfkit.core.common.CPDFDocumentException;
import com.compdfkit.core.document.CPDFDocument;
import com.compdfkit.core.document.CPDFDocument.PDFDocumentSaveType;
import com.compdfkit.flutter.compdfkit_flutter.document.CPDFDocumentContext;
import com.compdfkit.flutter.compdfkit_flutter.document.resolver.CPDFDocumentSourceResolver;
import com.compdfkit.tools.common.views.pdfview.CPDFViewCtrl;
import io.flutter.plugin.common.MethodChannel;
import java.io.File;
import java.io.IOException;

public final class DocumentSaveOps {

    private DocumentSaveOps() {
    }

    public static void save(@NonNull CPDFDocumentContext context, boolean saveIncremental,
            boolean fontSubSet, @NonNull MethodChannel.Result result) {
        CPDFDocument document = context.requireDocument();
        CPDFViewCtrl pdfView = context.getPdfView();
        if (pdfView != null) {
            pdfView.savePDF(saveIncremental, fontSubSet, (s, uri) -> result.success(true),
                    e -> result.success(false));
            return;
        }
        try {
            if (!document.hasChanges()) {
                result.success(true);
                return;
            }
            boolean save = document.save(
                    saveIncremental ? PDFDocumentSaveType.PDFDocumentSaveIncremental
                            : PDFDocumentSaveType.PDFDocumentSaveNoIncremental,
                    fontSubSet);
            if (document.shouleReloadDocument()) {
                document.reload();
            }
            result.success(save);
        } catch (CPDFDocumentException e) {
            result.success(false);
        }
    }

    // Path-based saving leaves the SDK document open, unlike full FD saving.
    // Keep the dirty marker because this copy does not persist to the source.
    public static boolean saveCopy(@NonNull CPDFDocumentContext context,
            @NonNull String savePath) throws CPDFDocumentException, IOException {
        CPDFDocument document = context.requireDocument();
        File destination = new File(savePath);
        String source = document.getAbsolutePath();
        if (!destination.isAbsolute()
                || CPDFDocumentSourceResolver.isContentSource(savePath)
                || (source != null && destination.getCanonicalFile().equals(
                        new File(source).getCanonicalFile()))) {
            return false;
        }
        boolean modified = document.hasChanges();
        try {
            return document.saveAs(savePath, false, true, false);
        } finally {
            if (modified) {
                document.markChanged();
            }
        }
    }

    public static boolean saveAs(@NonNull CPDFDocumentContext context, @NonNull String savePath,
            boolean removeSecurity, boolean fontSubSet) throws CPDFDocumentException {
        CPDFDocument document = context.requireDocument();
        CPDFViewCtrl pdfView = context.getPdfView();
        if (pdfView != null) {
            pdfView.exitEditMode();
        }
        boolean saveResult;
        if (CPDFDocumentSourceResolver.isContentSource(savePath)) {
            saveResult = document.saveAs(CPDFDocumentSourceResolver.parseUri(savePath),
                    removeSecurity, fontSubSet);
        } else {
            saveResult = document.saveAs(savePath, removeSecurity, false, fontSubSet);
        }
        return saveResult;
    }
}
