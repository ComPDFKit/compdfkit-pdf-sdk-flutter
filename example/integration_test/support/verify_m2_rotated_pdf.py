# Copyright © 2014-2026 PDF Technologies, Inc. All Rights Reserved.
#
# THIS SOURCE CODE AND ANY ACCOMPANYING DOCUMENTATION ARE PROTECTED BY INTERNATIONAL COPYRIGHT LAW
# AND MAY NOT BE RESOLD OR REDISTRIBUTED. USAGE IS BOUND TO THE ComPDFKit LICENSE AGREEMENT.
# UNAUTHORIZED REPRODUCTION OR DISTRIBUTION IS SUBJECT TO CIVIL AND CRIMINAL PENALTIES.
# This notice may not be removed from this file.

"""Compare a rotated-creation browser report with its PDF using pypdf.

This verifier intentionally exits 1 for SDK snapshot/PDF coordinate differences.
It supports only the documented four-page M2 crop/rotation fixture, requires
pypdf, and never edits the report, PDF, SDK state or comparison tolerance.
"""

from __future__ import annotations

import argparse
import json
import math
from pathlib import Path
from typing import Any  # SDK report JSON and heterogeneous PDF dictionaries.

from pypdf import PdfReader


def verify(pdf_path: Path, report_path: Path) -> dict[str, Any]:
    """Return strict coordinate results for all objects declared in the report."""
    report = json.loads(report_path.read_text(encoding="utf-8"))
    reader = PdfReader(pdf_path)
    if len(reader.pages) != 4:
        raise ValueError("Expected the four-page rotated crop fixture.")
    for index, page in enumerate(reader.pages):
        if page.rotation != index * 90 or list(page.cropbox) != [20, 100, 500, 800]:
            raise ValueError("Unexpected rotation or CropBox; use the M2 fixture.")
    objects = report["objects"]
    failures: list[dict[str, Any]] = []
    records: list[dict[str, Any]] = []
    counts = dict.fromkeys(["rect", "quadPoints", "inkPath", "vertices", "points"], 0)
    if report["created"] != report["expected"] or len(objects) != report["expected"]:
        failures.append({"field": "objectCount", "actual": len(objects),
                         "expected": report["expected"]})
    if report["failures"]:
        failures.append({"field": "adapter", "failures": report["failures"]})

    def compare(name: str, field: str, actual: list[float],
                expected: list[float]) -> None:
        counts[field] += 1
        if len(actual) != len(expected) or any(
            not math.isfinite(a) or not math.isfinite(b) or abs(a - b) > 0.001
            for a, b in zip(actual, expected)
        ):
            failures.append({"name": name, "field": field,
                             "actual": actual, "expected": expected})

    for name, obj in objects.items():
        page_index = obj["page"]
        if page_index not in range(4):
            raise ValueError("Invalid report page index.")
        page = reader.pages[page_index]
        matches = [ref.get_object() for ref in page.get("/Annots", [])
                   if ref.get_object().get("/NM") == name]
        if len(matches) != 1:
            failures.append({"name": name, "field": "identity",
                             "matches": len(matches)})
            continue
        annotation = matches[0]

        def to_pdf(x: float, y: float) -> tuple[float, float]:
            return ((20 + x, 800 - y), (20 + y, 100 + x),
                    (500 - x, 100 + y), (500 - y, 800 - x))[page_index]

        def points(value: list[list[float]]) -> list[float]:
            return [coordinate for point in value for coordinate in to_pdf(*point)]

        rect = obj["rect"]
        corners = [to_pdf(rect[x], rect[y])
                   for x, y in [("left", "top"), ("right", "bottom")]]
        expected_rect = [min(p[0] for p in corners), min(p[1] for p in corners),
                         max(p[0] for p in corners), max(p[1] for p in corners)]
        actual_rect = list(map(float, annotation["/Rect"]))
        compare(name, "rect", actual_rect, expected_rect)
        record = {"name": name, "rotation": page.rotation,
                  "type": obj["type"], "rect": actual_rect}
        for field, pdf_field in [("quadPoints", "/QuadPoints"),
                                 ("vertices", "/Vertices"), ("points", "/L")]:
            if field in obj:
                actual = list(map(float, annotation.get(pdf_field, [])))
                compare(name, field, actual, points(obj[field]))
                record[field] = actual
        if "inkPath" in obj:
            strokes = [list(map(float, stroke))
                       for stroke in annotation.get("/InkList", [])]
            requested = obj["inkPath"]
            if len(strokes) != len(requested):
                failures.append({"name": name, "field": "strokeCount",
                                 "actual": len(strokes), "expected": len(requested)})
            for actual, expected in zip(strokes, requested):
                compare(name, "inkPath", actual, points(expected))
            record["inkPath"] = strokes
        records.append(record)
    return {"checked": len(records), "counts": counts,
            "failures": failures, "records": records}


def main() -> int:
    """Write a structured result and return nonzero whenever a comparison fails."""
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("pdf", type=Path)
    parser.add_argument("report", type=Path)
    parser.add_argument("output", type=Path)
    args = parser.parse_args()
    result = verify(args.pdf, args.report)
    args.output.write_text(json.dumps(result, indent=2) + "\n", encoding="utf-8")
    return 1 if result["failures"] else 0


if __name__ == "__main__":
    raise SystemExit(main())
