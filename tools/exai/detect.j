// This Source Code Form is subject to the terms of the Mozilla Public License, v. 2.0. If a copy of the MPL was not
// distributed with this file, You can obtain one at https://mozilla.org/MPL/2.0/.
// exai: from the numbers of the face network to faces, and a picture to the input of the network.

struct Face {
    double score;
    double x;
    double y;
    double w;
    double h;
    double eye_x1; double eye_y1;
    double eye_x2; double eye_y2;
}

double unit(float v) { if v < 0.0 { return 0.0; } if v > 1.0 { return 1.0; } return (double)v; }

// the faces in the results y of the network (12 results: how sure for the cell sizes 8, 16, 32; the same again; the boxes; five points)
Face[] faces_of(NpuNet^ net, float^ y, i64 side, double least) {
    Face[] found = arr(16);
    for level in 0..3 {
        i64 step = 8 << level;
        i64 g = side / step;
        i64 cls = net[0].out_at(level);
        i64 obj = net[0].out_at(3 + level);
        i64 box = net[0].out_at(6 + level);
        i64 pts = net[0].out_at(9 + level);
        for i in 0..g * g {
            double score = Math::sqrt(unit(y[cls + i]) * unit(y[obj + i]));
            if score < least { continue; }
            double col = (double)(i % g);
            double row = (double)(i / g);
            double s = (double)step;
            double cx = (col + (double)y[box + 4 * i]) * s;
            double cy = (row + (double)y[box + 4 * i + 1]) * s;
            double bw = Math::exp((double)y[box + 4 * i + 2]) * s;
            double bh = Math::exp((double)y[box + 4 * i + 3]) * s;
            Face f;
            f.score = score;
            f.x = cx - bw / 2.0; f.y = cy - bh / 2.0; f.w = bw; f.h = bh;
            f.eye_x1 = (col + (double)y[pts + 10 * i]) * s;     f.eye_y1 = (row + (double)y[pts + 10 * i + 1]) * s;
            f.eye_x2 = (col + (double)y[pts + 10 * i + 2]) * s; f.eye_y2 = (row + (double)y[pts + 10 * i + 3]) * s;
            found.push(f);
        }
    }
    return found;
}

double overlap(Face a, Face b) {
    double x1 = a.x; if b.x > x1 { x1 = b.x; }
    double y1 = a.y; if b.y > y1 { y1 = b.y; }
    double x2 = a.x + a.w; if b.x + b.w < x2 { x2 = b.x + b.w; }
    double y2 = a.y + a.h; if b.y + b.h < y2 { y2 = b.y + b.h; }
    if x2 <= x1 || y2 <= y1 { return 0.0; }
    double both = (x2 - x1) * (y2 - y1);
    return both / (a.w * a.h + b.w * b.h - both);
}

// the surest first; a box that lies largely on a surer one is dropped
Face[] best_faces(Face[] all) {
    Face[] kept = arr(all.len + 1);
    bool[] used = arr(all.len + 1);
    for i in 0..all.len { used.push(false); }
    while true {
        i64 top = -1;
        for i in 0..all.len { if !used[i] && (top < 0 || all[i].score > all[top].score) { top = i; } }
        if top < 0 { break; }
        used[top] = true;
        kept.push(all[top]);
        for i in 0..all.len { if !used[i] && overlap(all[top], all[i]) > 0.3 { used[i] = true; } }
    }
    return kept;
}

// the picture made smaller (or kept) to fit side x side, in the top left corner, as the network wants it: blue, green, red from 0 to 255; zeros around.
// gives the factor from the picture to the input
double picture_input(Image im, i64 side, float^ x) {
    double scale = (double)side / (double)im.w;
    if (double)side / (double)im.h < scale { scale = (double)side / (double)im.h; }
    if scale > 1.0 { scale = 1.0; }
    for i in 0..side * side * 3 { x[i] = 0.0; }
    i64 nw = (i64)((double)im.w * scale);
    i64 nh = (i64)((double)im.h * scale);
    for ty in 0..nh {
        i64 y0 = (i64)((double)ty / scale);
        i64 y1 = (i64)((double)(ty + 1) / scale);
        if y1 <= y0 { y1 = y0 + 1; }
        if y1 > im.h { y1 = im.h; }
        for tx in 0..nw {
            i64 x0 = (i64)((double)tx / scale);
            i64 x1 = (i64)((double)(tx + 1) / scale);
            if x1 <= x0 { x1 = x0 + 1; }
            if x1 > im.w { x1 = im.w; }
            i64 r = 0; i64 g = 0; i64 b = 0; i64 n = 0;
            for sy in y0..y1 { for sx in x0..x1 {                  // the average of the dots that become this one
                i64 p = (sy * im.w + sx) * 4;
                r += im.px[p] & 255; g += im.px[p + 1] & 255; b += im.px[p + 2] & 255; n += 1;
            } }
            if n == 0 { continue; }
            i64 at = (ty * side + tx) * 3;
            x[at] = (float)((double)b / (double)n);
            x[at + 1] = (float)((double)g / (double)n);
            x[at + 2] = (float)((double)r / (double)n);
        }
    }
    return scale;
}
