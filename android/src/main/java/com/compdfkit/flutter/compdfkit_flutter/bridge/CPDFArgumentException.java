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

import com.compdfkit.flutter.compdfkit_flutter.constants.CPDFChannelContract;

/** Raised when MethodChannel arguments do not match their {@link CPDFMethodSpec}. */
public class CPDFArgumentException extends IllegalArgumentException {

    private final String method;

    /**
     * @param method  the MethodChannel method whose arguments were rejected
     * @param message a description of the mismatch, forwarded to Dart as the error message
     */
    public CPDFArgumentException(String method, String message) {
        super(message);
        this.method = method;
    }

    /** Error code reported to Dart, shared by both platforms. */
    public String getCode() {
        return CPDFChannelContract.Errors.INVALID_ARGUMENT;
    }

    /** Name of the method whose arguments were rejected; sent to Dart as error details. */
    public String getMethod() {
        return method;
    }
}
