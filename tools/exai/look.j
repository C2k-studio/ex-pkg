// look: the colours and the light of a picture, in plain code (no model, no NPU): which colours, how much of each, and whether the light is dark,
// bright or from behind. Used by `exai look PHOTO`; the same counts help the camera to say what is wrong with a picture.

String look_err;

// the dots of a JPEG or PNG; w = 0 when it cannot be read (look_err says why)
Image look_load(String path) {
    Image im;
    im.w = 0; im.h = 0; im.px = "";
    look_err = "";
    Result<String, Error> pr = Fs::read_bytes(path);
    if pr.is_err() { look_err = "cannot read " + path; return im; }
    String data = pr.take();
    bool fine = false;
    if data.len > 4 && (data[0] & 255) == 255 && (data[1] & 255) == 216 {
        im = Jpeg::decode(data, @fine);
        if !fine { look_err = path + ": " + Jpeg::error(); im.w = 0; }
    } else if data.len > 8 && (data[0] & 255) == 137 && data[1] == 'P' {
        im = Png::decode(data, @fine);
        if !fine { look_err = path + ": this PNG cannot be read (interlaced?)"; im.w = 0; }
    } else { look_err = path + " is not a JPG or PNG picture"; }
    return im;
}

// the name of a colour from red, green, blue (0..255)
String colour_name(i64 r, i64 g, i64 b) {
    i64 mx = r;
    if g > mx { mx = g; }
    if b > mx { mx = b; }
    i64 mn = r;
    if g < mn { mn = g; }
    if b < mn { mn = b; }
    if mx < 46 { return "black"; }
    i64 span = mx - mn;
    if span * 100 < mx * 18 {                                  // hardly any colour: white, grey
        if mx > 200 { return "white"; }
        return "grey";
    }
    i64 h = 0;                                                 // the hue in degrees
    if mx == r { h = 60 * (g - b) / span; if h < 0 { h += 360; } }
    else if mx == g { h = 120 + 60 * (b - r) / span; }
    else { h = 240 + 60 * (r - g) / span; }
    h = h % 360;
    if h < 15 || h >= 340 { if mx < 140 { return "brown"; } return "red"; }
    if h < 45 { if mx < 170 { return "brown"; } return "orange"; }
    if h < 70 { return "yellow"; }
    if h < 165 { return "green"; }
    if h < 200 { return "cyan"; }
    if h < 255 { return "blue"; }
    if h < 290 { return "purple"; }
    return "pink";
}

String look_names() { return "red orange yellow green cyan blue purple pink brown white grey black"; }

// exai look PHOTO [--json]
i64 cmd_look(String picture, bool as_json) {
    Image im = look_load(picture);
    if im.w < 1 || im.h < 1 { jerr << "exai: " << look_err << "\n"; return 1; }
    // at most about 20 000 dots are looked at: every step-th dot of every step-th row
    i64 step = 1;
    while (im.w / step) * (im.h / step) > 20000 { step += 1; }
    String[] names = look_names().split(" ");
    i64[] count = arr(16);
    for k in 0..names.len { count.push(0); }
    i64 total = 0;
    i64 sum = 0;
    i64 hi = 0;
    i64 lo = 0;
    i64 inner = 0;
    i64 inner_sum = 0;
    i64 outer = 0;
    i64 outer_sum = 0;
    i64 y = 0;
    while y < im.h {
        i64 x = 0;
        while x < im.w {
            i64 at = (y * im.w + x) * 4;
            i64 r = im.px[at] & 255;
            i64 g = im.px[at + 1] & 255;
            i64 b = im.px[at + 2] & 255;
            i64 luma = (299 * r + 587 * g + 114 * b) / 1000;
            total += 1;
            sum += luma;
            if luma >= 250 { hi += 1; }
            if luma <= 8 { lo += 1; }
            bool middle = x * 4 >= im.w && x * 4 < im.w * 3 && y * 4 >= im.h && y * 4 < im.h * 3;
            if middle { inner += 1; inner_sum += luma; } else { outer += 1; outer_sum += luma; }
            String cn = colour_name(r, g, b);
            for k in 0..names.len { if names[k] == cn { count[k] += 1; } }
            x += step;
        }
        y += step;
    }
    i64 mean = sum / total;
    i64 blown = hi * 100 / total;
    i64 black = lo * 100 / total;
    i64 mid_mean = mean;
    i64 edge_mean = mean;
    if inner > 0 { mid_mean = inner_sum / inner; }
    if outer > 0 { edge_mean = outer_sum / outer; }
    String light = "normal";
    if mean < 55 { light = "dark"; }
    else if mean > 195 { light = "bright"; }
    if edge_mean - mid_mean > 80 && edge_mean > 150 && light == "normal" { light = "backlit"; }
    // the colours, the biggest first (a colour under 3 % is left out)
    i64[] order = arr(16);
    for k in 0..names.len { order.push(k); }
    for i in 0..order.len {
        for j in i + 1..order.len { if count[order[j]] > count[order[i]] { i64 t = order[i]; order[i] = order[j]; order[j] = t; } }
    }
    if as_json {
        jout << "{\"light\":\"" << light << "\",\"mean\":" << mean << ",\"blown_out\":" << blown << ",\"black\":" << black << ",\"colours\":[";
        bool first = true;
        for q in 0..order.len {
            i64 pct = count[order[q]] * 100 / total;
            if pct < 3 { continue; }
            if !first { jout << ","; }
            first = false;
            jout << "{\"name\":\"" << names[order[q]] << "\",\"percent\":" << pct << "}";
        }
        jout << "]}\n";
        return 0;
    }
    jout << "light: " << light << "  (average " << mean << " of 255; " << blown << "% blown out, " << black << "% black)\n";
    if light == "dark" { jout << "  too dark: more light, or a longer look, will show more\n"; }
    if light == "bright" { jout << "  too bright: less light, or shade it, keeps the details\n"; }
    if light == "backlit" { jout << "  the light is behind: the middle is darker than the edges\n"; }
    jout << "colours:\n";
    for q in 0..order.len {
        i64 pct = count[order[q]] * 100 / total;
        if pct < 3 { continue; }
        String nm = names[order[q]] + "";
        while nm.len < 8 { nm = nm + " "; }
        jout << "  " << nm << pct << "%\n";
    }
    return 0;
}
