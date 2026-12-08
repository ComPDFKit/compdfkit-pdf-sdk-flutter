/**
 * Copyright © 2014-2026 PDF Technologies, Inc. All Rights Reserved.
 * <p>
 * THIS SOURCE CODE AND ANY ACCOMPANYING DOCUMENTATION ARE PROTECTED BY INTERNATIONAL COPYRIGHT LAW
 * AND MAY NOT BE RESOLD OR REDISTRIBUTED. USAGE IS BOUND TO THE ComPDFKit LICENSE AGREEMENT.
 * UNAUTHORIZED REPRODUCTION OR DISTRIBUTION IS SUBJECT TO CIVIL AND CRIMINAL PENALTIES. This notice
 * may not be removed from this file.
 */
package com.compdfkit.flutter.compdfkit_flutter.utils.annotation.forms;

import android.graphics.Color;
import android.graphics.RectF;
import android.text.TextUtils;
import com.compdfkit.core.annotation.form.CPDFWidgetItem;
import com.compdfkit.core.annotation.CPDFAnnotation;
import com.compdfkit.core.annotation.form.CPDFWidget;
import com.compdfkit.core.annotation.form.CPDFWidget.WidgetType;
import com.compdfkit.core.common.CPDFDate;
import com.compdfkit.core.document.CPDFDocument;
import com.compdfkit.flutter.compdfkit_flutter.utils.CAppUtils;
import com.compdfkit.flutter.compdfkit_flutter.utils.CPDFDateUtil;
import java.util.HashMap;
import java.util.Map;

public abstract class FlutterCPDFBaseWidget implements FlutterCPDFWidget {

  /**
   * PDF field flag bit 2 (Ff), "Required". See ISO 32000-1 Table 221.
   *
   * <p>{@code isRequired} is read-only: it is reported from the field flags and never read from a
   * write payload. The Dart side leaves it out of {@code update_widget} / {@code add_widgets}.
   */
  private static final int FIELD_FLAG_REQUIRED = 1 << 1;

  @Override
  public HashMap<String, Object> getWidget(CPDFAnnotation annotation) {
    HashMap<String, Object> map = new HashMap<>();
    CPDFWidget widget = (CPDFWidget) annotation;
    map.put("type", CPDFFormTypes.toName(widgetType()));
    map.put("page", widget.pdfPage.getPageNum());
    map.put("title", widget.getFieldName());
    map.put("isReadOnly", widget.isReadOnly());
    map.put("uuid", widget.getAnnotPtr() + "");
    map.put("isRequired", (widget.getFieldFlag() & FIELD_FLAG_REQUIRED) != 0);

    RectF rect = annotation.getRect();
    Map<String, Float> rectMap = new HashMap<>();
    rectMap.put("left", CAppUtils.roundTo2f(rect.left));
    rectMap.put("top", CAppUtils.roundTo2f(rect.top));
    rectMap.put("right", CAppUtils.roundTo2f(rect.right));
    rectMap.put("bottom", CAppUtils.roundTo2f(rect.bottom));
    map.put("rect", rectMap);

    CPDFDate modifyDate = annotation.getRecentlyModifyDate();
    CPDFDate createDate = annotation.getCreationDate();
    if (modifyDate != null) {
      map.put("modifyDate", CPDFDateUtil.toTimestamp(modifyDate));
    }
    if (createDate != null) {
      map.put("createDate", CPDFDateUtil.toTimestamp(createDate));
    }

    map.put("borderColor", CAppUtils.toHexColor(widget.getBorderColor()));
    map.put("borderWidth", widget.getBorderWidth());
    map.put("fillColor", CAppUtils.toHexColor(widget.getFillColor()));

    covert(widget, map);
    return map;
  }

  // Value-only updates must retain the SDK's existing option objects.
  protected boolean sameOptions(CPDFWidgetItem[] current, CPDFWidgetItem[] proposed) {
    if (current == null || proposed == null) {
      return current == proposed;
    }
    if (current.length != proposed.length) {
      return false;
    }
    for (int i = 0; i < current.length; i++) {
      if (!TextUtils.equals(current[i].text, proposed[i].text)
          || !TextUtils.equals(current[i].value, proposed[i].value)) {
        return false;
      }
    }
    return true;
  }

  /**
   * The native type this implementation handles. Its Dart name comes from {@link CPDFFormTypes},
   * the single form type table.
   */
  protected abstract WidgetType widgetType();

  public abstract void covert(CPDFWidget widget, HashMap<String, Object> map);

  @Override
  public void updateWidget(CPDFAnnotation annotation, HashMap<String, Object> annotMap) {
    CPDFWidget widget = (CPDFWidget) annotation;
    String title = annotMap.get("title").toString();
    String fillColor = annotMap.get("fillColor").toString();
    String borderColor = annotMap.get("borderColor").toString();
    double borderWidth = (double) annotMap.get("borderWidth");
    widget.setFieldName(title);
    widget.setFillColor(Color.parseColor(fillColor));
    widget.setBorderColor(Color.parseColor(borderColor));
    widget.setBorderWidth((float) borderWidth);
  }

  @Override
  public CPDFWidget addWidget(CPDFDocument document, HashMap<String, Object> widgetMap) {
    return null;
  }
}
