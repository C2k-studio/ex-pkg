"""convert.py model.onnx model.exm : the YuNet graph and weights in the small format of exai.
   convert.py model.onnx model.exm ref SIDE : also writes ref_in.bin / ref_out.bin (the same network computed with numpy) next to the model."""
import sys, struct, os
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import numpy as np, onnx_read
nodes, weights, inputs, outputs = onnx_read.load(sys.argv[1])
def arr(name):
    n, dims, kind, data = weights[name]
    return np.array(data, dtype=np.float32 if kind == 1 else np.int64).reshape(dims)
CONV, DEPTH, POOL, UP, ADD, RELU, SIG = 1, 2, 3, 4, 5, 6, 7
tensor = {inputs[0]: 0}
channels = [3]
layers, floats = [], []
count = 0
def new(name, ch):
    tensor[name] = len(channels); channels.append(ch)
def add_floats(a):
    global count
    at = count; floats.append(np.ascontiguousarray(a, dtype='<f4').reshape(-1)); count += a.size; return at
for n in nodes:
    op, i, o = n['op'], n['in'], n['out'][0]
    if op == 'Conv':
        w, b = arr(i[1]), arr(i[2]); group = n['attr'].get('group', 1); k = n['attr']['kernel_shape'][0]; step = n['attr']['strides'][0]; pad = n['attr']['pads'][0]
        assert len(set(n['attr']['pads'])) == 1 and k == n['attr']['kernel_shape'][1]
        a = tensor[i[0]]
        if group == 1:
            nhwc = w.transpose(0, 2, 3, 1); kind, oc = CONV, w.shape[0]
        else:
            assert group == channels[a] == w.shape[0] and w.shape[1] == 1
            nhwc = w.transpose(1, 2, 3, 0); kind, oc = DEPTH, group
        at = add_floats(nhwc); add_floats(b)
        layers.append((kind, a, 0, oc, k, step, pad, at)); new(o, oc)
    elif op in ('Relu', 'Sigmoid', 'MaxPool', 'Resize'):
        a = tensor[i[0]]; kind = {'Relu': RELU, 'Sigmoid': SIG, 'MaxPool': POOL, 'Resize': UP}[op]
        layers.append((kind, a, 0, 0, 0, 0, 0, 0)); new(o, channels[a])
    elif op == 'Add':
        a, b = tensor[i[0]], tensor[i[1]]; layers.append((ADD, a, b, 0, 0, 0, 0, 0)); new(o, channels[a])
    elif op in ('Transpose', 'Reshape'):
        tensor[o] = tensor[i[0]]            # the pictures are already point by point, channel fastest: the numbers do not move
    else:
        raise SystemExit('unknown operation ' + op)
outs = [tensor[o] for o in outputs]
data = np.concatenate(floats)
with open(sys.argv[2], 'wb') as f:
    f.write(b'EXM1' + struct.pack('<4i', 3, len(layers), len(outs), data.size))
    for l in layers: f.write(struct.pack('<8i', *l))
    f.write(struct.pack('<%di' % len(outs), *outs)); f.write(data.tobytes())
print('layers', len(layers), 'results', len(outs), 'numbers', data.size, 'bytes', os.path.getsize(sys.argv[2]))
print('results in order:', outputs)
if len(sys.argv) > 3:
    side = int(sys.argv[4]); rng = np.random.default_rng(5)
    x = rng.integers(0, 256, (1, 3, side, side)).astype(np.float32)
    val = {inputs[0]: x}
    for n in nodes:
        op, i, o, a = n['op'], n['in'], n['out'][0], n['attr']
        if op == 'Conv':
            v, w, b = val[i[0]], arr(i[1]), arr(i[2]); k, s, p, g = a['kernel_shape'][0], a['strides'][0], a['pads'][0], a.get('group', 1)
            v = np.pad(v, ((0, 0), (0, 0), (p, p), (p, p)))
            win = np.lib.stride_tricks.sliding_window_view(v, (k, k), axis=(2, 3))[:, :, ::s, ::s]
            if g == 1: r = np.einsum('nchwij,ocij->nohw', win, w, optimize=True)
            else: r = np.einsum('nchwij,cij->nchw', win, w[:, 0], optimize=True)
            val[o] = (r + b.reshape(1, -1, 1, 1)).astype(np.float32)
        elif op == 'Relu': val[o] = np.maximum(val[i[0]], 0)
        elif op == 'Sigmoid': val[o] = 1 / (1 + np.exp(-val[i[0]]))
        elif op == 'MaxPool':
            v = val[i[0]]; n_, c, h, w_ = v.shape; val[o] = v[:, :, :h // 2 * 2, :w_ // 2 * 2].reshape(n_, c, h // 2, 2, w_ // 2, 2).max(axis=(3, 5))
        elif op == 'Resize': val[o] = val[i[0]].repeat(2, axis=2).repeat(2, axis=3)
        elif op == 'Add': val[o] = val[i[0]] + val[i[1]]
        elif op == 'Transpose': val[o] = val[i[0]].transpose(a['perm'])
        elif op == 'Reshape':
            shape = [int(s) for s in arr(i[1])]; v = val[i[0]]; val[o] = v.reshape(1, -1, v.shape[-1])
    base = os.path.dirname(os.path.abspath(sys.argv[2]))
    x[0].transpose(1, 2, 0).astype('<f4').tofile(base + '/ref_in.bin')
    np.concatenate([val[o].reshape(-1) for o in outputs]).astype('<f4').tofile(base + '/ref_out.bin')
    for o in outputs: print(o, val[o].shape, float(val[o].min()).__round__(3), float(val[o].max()).__round__(3))
