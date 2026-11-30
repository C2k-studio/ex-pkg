// This Source Code Form is subject to the terms of the Mozilla Public License, v. 2.0. If a copy of the MPL was not
// distributed with this file, You can obtain one at https://mozilla.org/MPL/2.0/.
// exai: the model file (.exm) and the network it makes on the NPU. The format: model/convert.py writes it.

i64 le32(String s, i64 at) {
    i64 v = (s[at] & 255) | ((s[at + 1] & 255) << 8) | ((s[at + 2] & 255) << 16) | ((s[at + 3] & 255) << 24);
    if v >= 2147483648 { v -= 4294967296; }
    return v;
}

// how many numbers the weights of the model file are; 0 when it is not a model file
i64 model_numbers(String file) {
    if file.len < 20 || file[0] != 'E' || file[1] != 'X' || file[2] != 'M' || file[3] != '1' { return 0; }
    i64 layers = le32(file, 8);
    i64 outs = le32(file, 12);
    i64 count = le32(file, 16);
    if layers < 1 || layers > 10000 || outs < 1 || outs > 64 || count < 1 || count > 50000000 { return 0; }
    if file.len != 20 + layers * 32 + outs * 4 + count * 4 { return 0; }
    return count;
}

// builds the network of the file for a picture of side x side; w must hold model_numbers(file) numbers and stay while the network is used.
// "" when it worked, else why not.
String model_build(String file, i64 side, float^ w, NpuNet^ net) {
    i64 layers = le32(file, 8);
    i64 outs = le32(file, 12);
    i64 count = le32(file, 16);
    i64 first = 20 + layers * 32 + outs * 4;
    char^ bytes = (char^)w;
    for i in 0..count * 4 { bytes[i] = file[first + i]; }
    jerr << "exai: asking the NPU ...\n";                     // a step that ends the program in silence is then known
    net[0] = NpuNet::make(side, side, le32(file, 4));
    if net[0].code != 0 { return "the NPU cannot be used (" + stg(net[0].code) + ")"; }
    i64[] id = arr(layers + 2);                              // the tensor of the net for each tensor of the file
    id.push(0);
    for n in 0..layers {
        i64 at = 20 + n * 32;
        i64 kind = le32(file, at);
        i64 a = le32(file, at + 4);
        i64 b = le32(file, at + 8);
        i64 oc = le32(file, at + 12);
        i64 k = le32(file, at + 16);
        i64 step = le32(file, at + 20);
        i64 pad = le32(file, at + 24);
        i64 off = le32(file, at + 28);
        if a < 0 || a >= id.len || b < 0 || b >= id.len { return "the model file is broken"; }
        i64 x = id[a];
        i64 r = -1;
        if kind == 1 || kind == 2 {
            if net[0].code != 0 { break; }
            i64 numbers = k * k * oc;
            if kind == 1 { numbers = k * k * oc * net[0].t_c[x]; }
            if off < 0 || off + numbers + oc > count { return "the model file is broken"; }
            float^ f = (float^)((i64)w + off * 4);
            float^ bias = (float^)((i64)w + (off + numbers) * 4);
            if kind == 1 { r = net[0].conv(x, f, bias, oc, k, step, pad); }
            else { r = net[0].depthwise(x, f, bias, k, step, pad); }
        }
        else if kind == 3 { r = net[0].pool2(x); }
        else if kind == 4 { r = net[0].upsample2(x); }
        else if kind == 5 { r = net[0].add(x, id[b]); }
        else if kind == 6 { r = net[0].relu(x); }
        else if kind == 7 { r = net[0].sigmoid(x); }
        else { return "the model file has a layer of an unknown kind"; }
        if r < 0 { break; }
        id.push(r);
    }
    if net[0].code == 0 {
        i64 list = 20 + layers * 32;
        for i in 0..outs { i64 t = le32(file, list + 4 * i); if t < 0 || t >= id.len { return "the model file is broken"; } net[0].output(id[t]); }
    }
    jerr << "exai: building the network ...\n";
    if !net[0].finish() { return "the NPU refused the model (" + stg(net[0].code) + ")"; }
    return "";
}
