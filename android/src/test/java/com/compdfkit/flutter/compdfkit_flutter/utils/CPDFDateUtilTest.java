/*
 * Copyright © 2014-2026 PDF Technologies, Inc. All Rights Reserved.
 *
 * THIS SOURCE CODE AND ANY ACCOMPANYING DOCUMENTATION ARE PROTECTED BY INTERNATIONAL COPYRIGHT LAW
 * AND MAY NOT BE RESOLD OR REDISTRIBUTED. USAGE IS BOUND TO THE ComPDFKit LICENSE AGREEMENT.
 * UNAUTHORIZED REPRODUCTION OR DISTRIBUTION IS SUBJECT TO CIVIL AND CRIMINAL PENALTIES.
 * This notice may not be removed from this file.
 *
 */

package com.compdfkit.flutter.compdfkit_flutter.utils;

import static org.junit.Assert.assertEquals;
import static org.junit.Assert.assertNull;

import com.compdfkit.core.common.CPDFDate;
import java.util.TimeZone;
import org.junit.Test;

public class CPDFDateUtilTest {
    @Test
    public void explicitOffsetsAreIndependentOfDeviceZone() {
        TimeZone previous = TimeZone.getDefault();
        try {
            TimeZone.setDefault(TimeZone.getTimeZone("GMT+08:00"));
            Long expected = 1577934245000L;
            assertEquals(expected, CPDFDateUtil.toTimestamp(new CPDFDate(2020, 1, 2, 3, 4, 5, 0, 0)));
            assertEquals(expected, CPDFDateUtil.toTimestamp(new CPDFDate(2020, 1, 2, 8, 34, 5, 5, 30)));
            assertEquals(expected, CPDFDateUtil.toTimestamp(new CPDFDate(2020, 1, 1, 23, 34, 5, -3, -30)));
        } finally {
            TimeZone.setDefault(previous);
        }
    }

    @Test
    public void unavailableCalendarMetadataDoesNotBecomeEpochZero() {
        assertNull(CPDFDateUtil.toTimestamp(null));
        assertNull(CPDFDateUtil.toTimestamp(new CPDFDate(2020, 13, 1, 0, 0, 0, 0, 0)));
        assertNull(CPDFDateUtil.toTimestamp(new CPDFDate(2020, 1, 1, 0, 0, 0, 99, 0)));
    }
}
