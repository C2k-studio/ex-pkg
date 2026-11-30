"""A small reader of ONNX (protobuf) files, enough for the graph and its weights. No packages."""
import struct, sys, collections
def varint(b, i):
    n = s = 0
    while True:
        c = b[i]; i += 1; n |= (c & 127) << s; s += 7
        if c < 128: return n, i
def fields(b):
    i = 0
    while i < len(b):
        k, i = varint(b, i); f, w = k >> 3, k & 7
        if w == 0: v, i = varint(b, i)
        elif w == 2: n, i = varint(b, i); v = b[i:i + n]; i += n
        elif w == 5: v = b[i:i + 4]; i += 4
        elif w == 1: v = b[i:i + 8]; i += 8
        else: raise ValueError('wire type %d' % w)
        yield f, w, v
def packed(w, v):
    if w == 0: return [v]
    out, i = [], 0
    while i < len(v): n, i = varint(v, i); out.append(n)
    return out
def signed(n): return n - (1 << 64) if n >= 1 << 63 else n
def tensor(b):
    dims, kind, name, raw, floats, ints = [], 0, '', b'', [], []
    for f, w, v in fields(b):
        if f == 1: dims += packed(w, v)
        elif f == 2: kind = v
        elif f == 4: floats += list(struct.unpack('<%df' % (len(v) // 4), v))
        elif f == 7: ints += [signed(x) for x in packed(w, v)]
        elif f == 8: name = v.decode()
        elif f == 9: raw = v
    if kind == 1: data = list(struct.unpack('<%df' % (len(raw) // 4), raw)) if raw else floats
    elif kind == 7: data = [signed(int.from_bytes(raw[i:i + 8], 'little')) for i in range(0, len(raw), 8)] if raw else ints
    else: data = raw
    return name, dims, kind, data
def attribute(b):
    name, val, ints = '', None, []
    for f, w, v in fields(b):
        if f == 1: name = v.decode()
        elif f == 2: val = struct.unpack('<f', v)[0]
        elif f == 3: val = signed(v)
        elif f == 4: val = v.decode(errors='replace')
        elif f == 8: ints += [signed(x) for x in packed(w, v)]
    return name, ints if ints else val
def load(path):
    model = open(path, 'rb').read()
    graph = next(v for f, w, v in fields(model) if f == 7)
    nodes, weights, inputs, outputs = [], {}, [], []
    def value_name(b): return next(v.decode() for f, w, v in fields(b) if f == 1)
    for f, w, v in fields(graph):
        if f == 1:
            n = {'in': [], 'out': [], 'op': '', 'attr': {}}
            for g, ww, x in fields(v):
                if g == 1: n['in'].append(x.decode())
                elif g == 2: n['out'].append(x.decode())
                elif g == 4: n['op'] = x.decode()
                elif g == 5: k, a = attribute(x); n['attr'][k] = a
            nodes.append(n)
        elif f == 5: t = tensor(v); weights[t[0]] = t
        elif f == 11: inputs.append(value_name(v))
        elif f == 12: outputs.append(value_name(v))
    return nodes, weights, [i for i in inputs if i not in weights], outputs
if __name__ == '__main__':
    nodes, weights, inputs, outputs = load(sys.argv[1])
    print('inputs', inputs, 'outputs', outputs)
    print(len(nodes), 'nodes', collections.Counter(n['op'] for n in nodes))
    print('numbers in the weights:', sum(len(t[3]) for t in weights.values() if t[2] == 1))
    shapes = collections.Counter()
    for n in nodes:
        a = n['attr']
        if n['op'] == 'Conv': shapes[('Conv', tuple(a.get('kernel_shape', [])), tuple(a.get('strides', [])), tuple(a.get('pads', [])), 'depthwise' if a.get('group', 1) > 1 else 'full')] += 1
        elif n['op'] in ('MaxPool', 'Resize', 'Concat', 'Reshape', 'Transpose'): shapes[(n['op'], str({k: v for k, v in a.items()}))] += 1
    for k, c in shapes.items(): print(c, 'x', k)
    for n in nodes[:8] + nodes[-14:]: print(n['op'], n['in'][:3], '->', n['out'][:1])
