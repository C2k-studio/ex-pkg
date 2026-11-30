# a pretend app for the tests of exai scan: runs `exai scan ARGS` on a pseudo terminal and answers ESC ] 7777 ; camera ; ... BEL like the app
# usage: fake_app.py MODE EXAI WORK ARGS...    MODE: face (a face from the 3rd picture) | turned | nobody | quit | refused
import os, pty, sys, time, select, re, signal
mode, prog, work, args = sys.argv[1], sys.argv[2], sys.argv[3], sys.argv[4:]
pid, fd = pty.fork()
if pid == 0:
    os.environ['TMPDIR'] = work; os.environ['HOME'] = work
    os.execv(prog, [prog] + args)
def say(m): os.write(fd, b'\x1b]7777;' + m.encode() + b'\x07')
buf = b''; shots = 0; said = []; t0 = time.time()
def pictures(n): return os.path.join(work, {'face': 'face.jpg' if n >= 3 else 'empty.jpg', 'turned': 'turned.jpg', 'nobody': 'empty.jpg', 'quit': 'face.jpg', 'broken': 'broken.jpg'}.get(mode, 'empty.jpg'))
while time.time() - t0 < 40:
    r, _, _ = select.select([fd], [], [], 0.1)
    if r:
        try: d = os.read(fd, 4096)
        except OSError: break
        if not d: break
        buf += d
        while True:
            m = re.search(rb'\x1b\]7777;camera;([^\x07]*)\x07', buf)
            if not m: break
            cmd = m.group(1).decode(); buf = buf[:m.start()] + buf[m.end():]; said.append(cmd)
            if cmd.startswith('open'): say('camera-error;the camera was not allowed' if mode == 'refused' else 'camera-ready;front;1280;960')
            elif cmd.startswith('shot;'):
                shots += 1; path = cmd[5:]; open(path, 'wb').write(open(pictures(shots), 'rb').read()); say('camera-shot;%s;%d' % (path, 1))
                if mode == 'quit' and shots >= 3: time.sleep(0.5); os.write(fd, b'q')
p, st = os.waitpid(pid, os.WNOHANG)
if p == 0:
    p, st = os.waitpid(pid, 0) if time.time() - t0 < 40 else (os.kill(pid, 9), os.waitpid(pid, 0)[1])
open(os.path.join(work, 'said.txt'), 'w').write('\n'.join(said) + '\n')
sys.stdout.write(re.sub(rb'\x1b\][^\x07]*\x07', b'', buf).decode(errors='replace').replace('\r', ''))
sys.exit(os.waitstatus_to_exitcode(st))
