// This Source Code Form is subject to the terms of the Mozilla Public License, v. 2.0. If a copy of the MPL was not
// distributed with this file, You can obtain one at https://mozilla.org/MPL/2.0/.
// exai: writing a PNG (the writer of imgj) and drawing the boxes of the faces.

void put_be32(String s, i64 v) {
    s.push((char)((v >> 24) & 255)); s.push((char)((v >> 16) & 255)); s.push((char)((v >> 8) & 255)); s.push((char)(v & 255));
}

void put_chunk(String out, String type, String body) {
    put_be32(out, body.len);
    String tb = type + body;
    out.append(tb);
    put_be32(out, Crc32::of(tb));
}

bool save_png(String path, Image im) {
    String raw = "";
    for y in 0..im.h {
        raw.push((char)0);
        for x in 0..(im.w * 4) { raw.push(im.px[y * im.w * 4 + x]); }
    }
    String z = "";
    z.push((char)120); z.push((char)1);
    z.append(Deflate::compress(raw));
    i64 a = 1; i64 b = 0;
    for i in 0..raw.len { a = (a + (raw[i] & 255)) % 65521; b = (b + a) % 65521; }
    put_be32(z, (b << 16) | a);
    String out = "";
    i64 sig[8];
    sig[0] = 137; sig[1] = 80; sig[2] = 78; sig[3] = 71; sig[4] = 13; sig[5] = 10; sig[6] = 26; sig[7] = 10;
    for i in 0..8 { out.push((char)sig[i]); }
    String ih = "";
    put_be32(ih, im.w); put_be32(ih, im.h);
    ih.push((char)8); ih.push((char)6); ih.push((char)0); ih.push((char)0); ih.push((char)0);
    put_chunk(out, "IHDR", ih);
    put_chunk(out, "IDAT", z);
    put_chunk(out, "IEND", "");
    Result<i64, Error> r = Fs::write_text(path, out);
    if r.is_err() { jerr << "exai: cannot write " << path << "\n"; return false; }
    return true;
}


void dot(Image im, i64 x, i64 y) {
    if x < 0 || y < 0 || x >= im.w || y >= im.h { return; }
    i64 p = (y * im.w + x) * 4;
    im.px[p] = (char)0; im.px[p + 1] = (char)255; im.px[p + 2] = (char)80; im.px[p + 3] = (char)255;
}

void draw_face(Image im, Face f, double scale) {
    i64 x1 = whole(f.x / scale); i64 y1 = whole(f.y / scale);
    i64 x2 = whole((f.x + f.w) / scale); i64 y2 = whole((f.y + f.h) / scale);
    i64 thick = (im.w + im.h) / 600 + 1;
    for t in 0..thick {
        for x in x1..x2 + 1 { dot(im, x, y1 + t); dot(im, x, y2 - t); }
        for y in y1..y2 + 1 { dot(im, x1 + t, y); dot(im, x2 - t, y); }
    }
    for dy in 0 - thick..thick + 1 { for dx in 0 - thick..thick + 1 {
        dot(im, whole(f.eye_x1 / scale) + dx, whole(f.eye_y1 / scale) + dy);
        dot(im, whole(f.eye_x2 / scale) + dx, whole(f.eye_y2 / scale) + dy);
    } }
}
