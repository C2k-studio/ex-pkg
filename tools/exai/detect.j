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

// a face found in the input of the network, in dots of the picture (scale: the factor from the picture to the input)
Face in_dots(Face f, double scale) {
    Face o;
    o.score = f.score;
    o.x = f.x / scale; o.y = f.y / scale; o.w = f.w / scale; o.h = f.h / scale;
    o.eye_x1 = f.eye_x1 / scale; o.eye_y1 = f.eye_y1 / scale; o.eye_x2 = f.eye_x2 / scale; o.eye_y2 = f.eye_y2 / scale;
    return o;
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
// turn: how the camera says the picture must be turned (the EXIF orientation 1, 3, 6 or 8); the boxes are in the upright picture
double picture_input(Image im, i64 turn, i64 side, float^ x) {
    i64 wide = im.w; i64 high = im.h;
    i64 start = 0; i64 across = 1; i64 down = im.w;               // the dot (col, row) of the upright picture is start + col * across + row * down
    if turn == 3 { start = im.w * im.h - 1; across = -1; down = 0 - im.w; }
    if turn == 6 { wide = im.h; high = im.w; start = (im.h - 1) * im.w; across = 0 - im.w; down = 1; }
    if turn == 8 { wide = im.h; high = im.w; start = im.w - 1; across = im.w; down = -1; }
    double scale = (double)side / (double)wide;
    if (double)side / (double)high < scale { scale = (double)side / (double)high; }
    if scale > 1.0 { scale = 1.0; }
    for i in 0..side * side * 3 { x[i] = 0.0; }
    char^ px = im.px.c();                                   // the bytes themselves: asking the String for each one is slow
    i64 nw = (i64)((double)wide * scale);
    i64 nh = (i64)((double)high * scale);
    for ty in 0..nh {
        i64 y0 = (i64)((double)ty / scale);
        i64 y1 = (i64)((double)(ty + 1) / scale);
        if y1 <= y0 { y1 = y0 + 1; }
        if y1 > high { y1 = high; }
        for tx in 0..nw {
            i64 x0 = (i64)((double)tx / scale);
            i64 x1 = (i64)((double)(tx + 1) / scale);
            if x1 <= x0 { x1 = x0 + 1; }
            if x1 > wide { x1 = wide; }
            i64 r = 0; i64 g = 0; i64 b = 0; i64 n = 0;
            for sy in y0..y1 { for sx in x0..x1 {                  // the average of the dots that become this one
                i64 p = (start + sx * across + sy * down) * 4;
                r += px[p] & 255; g += px[p + 1] & 255; b += px[p + 2] & 255; n += 1;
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
