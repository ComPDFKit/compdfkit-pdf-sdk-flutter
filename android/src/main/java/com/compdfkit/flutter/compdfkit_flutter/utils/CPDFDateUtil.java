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

import androidx.annotation.Nullable;
import com.compdfkit.core.common.CPDFDate;
import java.util.Calendar;
import java.util.TimeZone;

/** Converts SDK PDF dates using their explicit offset, independent of device time zone. */
public final class CPDFDateUtil {
    private CPDFDateUtil() {}

    /** Returns epoch milliseconds, or null for absent/incomplete calendar metadata. */
    @Nullable
    public static Long toTimestamp(@Nullable CPDFDate date) {
        if (date == null) {
            return null;
        }
        if (Math.abs((long) date.getTimezone()) > 23
                || Math.abs((long) date.getTimezoneMinute()) > 59) {
            return null;
        }
        Calendar calendar = Calendar.getInstance(TimeZone.getTimeZone("GMT"));
        calendar.clear();
        calendar.setLenient(false);
        calendar.set(date.getYear(), date.getMonth() - 1, date.getDay(),
                date.getHour(), date.getMinute(), date.getSeconds());
        try {
            long offsetMinutes = date.getTimezone() * 60L + date.getTimezoneMinute();
            return calendar.getTimeInMillis() - offsetMinutes * 60_000L;
        } catch (IllegalArgumentException invalidDate) {
            return null;
        }
    }
}
