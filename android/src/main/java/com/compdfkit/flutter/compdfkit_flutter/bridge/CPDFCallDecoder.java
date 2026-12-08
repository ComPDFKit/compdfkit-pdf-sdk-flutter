/*
 * Copyright © 2014-2026 PDF Technologies, Inc. All Rights Reserved.
 *
 * THIS SOURCE CODE AND ANY ACCOMPANYING DOCUMENTATION ARE PROTECTED BY INTERNATIONAL COPYRIGHT LAW
 * AND MAY NOT BE RESOLD OR REDISTRIBUTED. USAGE IS BOUND TO THE ComPDFKit LICENSE AGREEMENT.
 * UNAUTHORIZED REPRODUCTION OR DISTRIBUTION IS SUBJECT TO CIVIL AND CRIMINAL PENALTIES.
 * This notice may not be removed from this file.
 *
 */

package com.compdfkit.flutter.compdfkit_flutter.bridge;

import androidx.annotation.NonNull;
import androidx.annotation.Nullable;
import io.flutter.plugin.common.MethodCall;
import io.flutter.plugin.common.MethodChannel;
import java.util.Map;

/** Decodes MethodChannel arguments against their {@link CPDFMethodSpec}. */
public final class CPDFCallDecoder {

    private CPDFCallDecoder() {
    }

    /**
     * Decodes {@code call} against {@code spec}. Throws {@link IllegalStateException} when the
     * spec belongs to a different method, which indicates a routing bug rather than bad input.
     */
    public static CPDFCallArgs decode(@NonNull MethodCall call, @NonNull CPDFMethodSpec spec) {
        if (!spec.getName().equals(call.method)) {
            throw new IllegalStateException(
                    "Spec " + spec.getName() + " used for method " + call.method);
        }
        return decode(spec, call.arguments);
    }

    /**
     * Decodes raw arguments. Fails with {@link CPDFArgumentException} when a MAP or JSON call is
     * not a map or misses a required key. Required keys may carry a null value.
     */
    public static CPDFCallArgs decode(@NonNull CPDFMethodSpec spec, @Nullable Object arguments) {
        switch (spec.getKind()) {
            case MAP:
            case JSON:
                if (!(arguments instanceof Map)) {
                    throw new CPDFArgumentException(spec.getName(),
                            "Method " + spec.getName() + " expects a map argument.");
                }
                Map<?, ?> map = (Map<?, ?>) arguments;
                for (String key : spec.getRequired()) {
                    if (!map.containsKey(key)) {
                        throw new CPDFArgumentException(spec.getName(), "Method "
                                + spec.getName() + " is missing required key '" + key + "'.");
                    }
                }
                break;
            case NONE:
            case VALUE:
            default:
                break;
        }
        return new CPDFCallArgs(spec, arguments);
    }

    /** Reports a decoding failure to Dart with the shared error code. */
    public static void reportError(@NonNull MethodChannel.Result result,
            @NonNull CPDFArgumentException e) {
        result.error(e.getCode(), e.getMessage(), e.getMethod());
    }
}
