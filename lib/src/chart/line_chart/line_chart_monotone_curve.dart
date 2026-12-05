// Licensed to the Apache Software Foundation (ASF) under one
// or more contributor license agreements.  See the NOTICE file
// distributed with this work for additional information
// regarding copyright ownership.  The ASF licenses this file
// to you under the Apache License, Version 2.0 (the
// "License"); you may not use this file except in compliance
// with the License.  You may obtain a copy of the License at
//
//   http://www.apache.org/licenses/LICENSE-2.0
//
// Unless required by applicable law or agreed to in writing,
// software distributed under the License is distributed on an
// "AS IS" BASIS, WITHOUT WARRANTIES OR CONDITIONS OF ANY
// KIND, either express or implied.  See the License for the
// specific language governing permissions and limitations
// under the License.
//
// Apache ECharts
// Copyright 2017-2025 The Apache Software Foundation
//
// This product includes software developed at
// The Apache Software Foundation (https://www.apache.org/).
//
// Ported from the function drawSegment of
// https://github.com/apache/echarts/blob/513918064ac2a0866433d434dc969220f12b9c1a/src/chart/line/poly.ts
//
// Changes from drawSegment:
// - Rewritten from TypeScript to Dart, drawing into a Flutter Path
//   (cubicTo / lineTo) instead of a zrender PathProxy (bezierCurveTo / lineTo).
// - Takes a list of Offset instead of the flat points array with start,
//   segLen, allLen and dir; always walks once forward from the first to the
//   last point with a single index, and returns nothing instead of k.
// - Keeps only the branch where smoothMonotone is 'none'; the 'x' and 'y'
//   branches and the smoothMonotone parameter are removed. The first value of
//   cp1 in that branch, which is overwritten before it is used, is dropped.
// - Removes connectNulls and the NaN handling of isPointNull; fl_chart splits
//   the spots at the null spots before calling it.
// - The first point (ctx[dir > 0 ? 'moveTo' : 'lineTo']) is drawn by the
//   caller, which uses lineTo when it appends to an existing path, and moveTo
//   followed by lineTo for a single spot.
// - The duplicate point loop stops at nextIdx < n. The original reads past
//   the end of the array when the last points are duplicates, where JS gets
//   undefined and the loop ends; with the bound the result is the same: the
//   cp1 of the last segment is the last point.

import 'dart:math';
import 'dart:ui';

void appendMonotoneCurve(Path path, List<Offset> points, double smooth) {
  final n = points.length;
  var prev = points.first;
  var cp0 = points.first;
  for (var i = 1; i < n; i++) {
    final current = points[i];
    if ((current - prev).distanceSquared < 0.5) {
      continue;
    }

    if (smooth > 0) {
      var nextIdx = i + 1;
      while (nextIdx < n && points[nextIdx] == current) {
        nextIdx++;
      }
      i = nextIdx - 1;

      var cp1 = current;
      var nextCp0 = current;
      if (nextIdx < n) {
        final next = points[nextIdx];
        final lenPrevSeg = (current - prev).distance;
        final lenNextSeg = (next - current).distance;
        final ratioNextSeg = lenNextSeg / (lenNextSeg + lenPrevSeg);

        nextCp0 = _clampToBox(
          current + (next - prev) * smooth * ratioNextSeg,
          next,
          current,
        );
        cp1 = _clampToBox(
          current - (nextCp0 - current) * lenPrevSeg / lenNextSeg,
          prev,
          current,
        );
        nextCp0 = current + (current - cp1) * lenNextSeg / lenPrevSeg;
      }

      path.cubicTo(cp0.dx, cp0.dy, cp1.dx, cp1.dy, current.dx, current.dy);
      cp0 = nextCp0;
    } else {
      path.lineTo(current.dx, current.dy);
    }

    prev = current;
  }
}

Offset _clampToBox(Offset point, Offset a, Offset b) => Offset(
      max(min(point.dx, max(a.dx, b.dx)), min(a.dx, b.dx)),
      max(min(point.dy, max(a.dy, b.dy)), min(a.dy, b.dy)),
    );
