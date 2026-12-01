# a pretend exshell for the tests of view: runs `view ARGS` on a pseudo terminal and answers ESC ] 7777 ; gfx ; ... BEL like the app does
import os, pty, sys, time, select, re
view, work, mode, args = sys.argv[1], sys.argv[2], sys.argv[3], sys.argv[4:]
pid, fd = pty.fork()
if pid == 0:
    os.environ['TMPDIR'] = work
    os.environ['EXSHELL'] = '1'
    os.execv(view, [view] + args)
buf, text, log, opened, shown, steps = b'', b'', [], None, 0, None
def say(m): os.write(fd, b'\x1b]7777;' + m.encode() + b'\x07')
# what the person does after each picture that appears
plans = {'one': ['q'], 'walk': ['n', '\x1b[C', 'p', ('touch;U;1;1;0',), ('touch;U;%(right)d;1;0',), 'q'], 'cross': [('gfx-closed',)], 'esc': ['\x1b']}
plan = list(plans[mode])
t0 = time.time()
while time.time() - t0 < 40:
    r, _, _ = select.select([fd], [], [], 0.1)
    if fd in r:
        try: d = os.read(fd, 65536)
        except OSError: d = b''
        buf += d
        while True:
            m = re.search(rb'\x1b\]7777;gfx;([^\x07]*)\x07', buf)
            if not m: break
            text += buf[:m.start()]; buf = buf[m.end():]
            c = m.group(1).decode()
            if c.startswith('open;'):
                if opened: say('gfx-closed')
                _, w, h, path = c.split(';', 3)
                opened = (int(w), int(h), path); log.append('open %s %s' % (w, h))
            elif c == 'present':
                w, h, path = opened
                data = open(path, 'rb').read()
                log.append('present %d %s' % (len(data) == w * h * 4, ','.join(str(x) for x in data[:4])))
                shown += 1
                if plan:
                    step = plan.pop(0)
                    time.sleep(0.15)
                    if isinstance(step, tuple): say(step[0] % {'right': w - 1})
                    else: os.write(fd, step.encode())
            elif c == 'close':
                opened = None; log.append('close')
    p, status = os.waitpid(pid, os.WNOHANG)
    if p:
        try:
            while select.select([fd], [], [], 0.2)[0]:
                d = os.read(fd, 65536)
                if not d: break
                buf += d
        except OSError: pass
        for c in re.findall(rb'\x1b\]7777;gfx;([^\x07]*)\x07', buf): log.append(c.decode())
        text += re.sub(rb'\x1b\][^\x07]*\x07', b'', buf)
        print('\n'.join(log))
        print('TEXT ' + text.decode(errors='replace').replace('\r', '').replace('\n', ' | '))
        print('LEFT %d' % len([f for f in os.listdir(work) if f.startswith('view-fb-')]))
        sys.exit(os.waitstatus_to_exitcode(status))
os.kill(pid, 9); print('\n'.join(log)); print('TIMEOUT'); sys.exit(99)
