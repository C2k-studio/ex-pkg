# a pretend exshell for the tests of web: runs `web ARGS` on a pseudo terminal and answers ESC ] 7777 ; web ; ... BEL like the app does
import base64, os, pty, re, select, sys, time
web, work, mode, args = sys.argv[1], sys.argv[2], sys.argv[3], sys.argv[4:]
pid, fd = pty.fork()
if pid == 0:
    os.environ['EXSHELL'] = '1'; os.execv(web, [web] + args)
b64 = lambda t: base64.b64encode(t.encode()).decode()
def say(m): os.write(fd, b'\x1b]7777;' + m.encode() + b'\x07')
buf, text, log = b'', b'', []
plan = {'q': ['q'], 'keys': ['r', 'b', 'f', 's', 'q'], 'closed': ['X'], 'esc': ['\x1b'], 'none': []}[mode]
t0, sent = time.time(), False
while time.time() - t0 < 30:
    r, _, _ = select.select([fd], [], [], 0.1)
    if fd in r:
        try: d = os.read(fd, 65536)
        except OSError: d = b''
        buf += d
        while True:
            m = re.search(rb'\x1b\]7777;web;([^\x07]*)\x07', buf)
            if not m: break
            text += buf[:m.start()]; buf = buf[m.end():]
            c = m.group(1).decode(); log.append(c)
            if c.startswith('open;'):
                time.sleep(0.2)
                if mode == 'closed' or 'bad' in c:
                    pass
                say('web-load;%s;%s' % (b64(c[5:]), b64('My page')))
                say('web-console;log;%s;%s' % (b64('hello from the page'), b64('app.js:3')))
                say('web-console;error;%s;%s' % (b64('bad \x1b[31mred\x1b[0m; and\x07 more'), b64('app.js:9')))
                say('web-error;%s;%s' % (b64('net::ERR_CONNECTION_REFUSED'), b64('http://localhost:9/')))
                say('web-blocked;%s' % b64('tel:123'))
                time.sleep(0.3)
                if plan:
                    k = plan.pop(0)
                    if k == 'X': say('web-closed')
                    else: os.write(fd, k.encode())
            elif c == 'clear': say('web-cleared')
            elif c in ('reload', 'stop', 'back', 'forward') and plan:
                time.sleep(0.1); k = plan.pop(0); os.write(fd, k.encode())
    p, status = os.waitpid(pid, os.WNOHANG)
    if p:
        try:
            while select.select([fd], [], [], 0.2)[0]:
                d = os.read(fd, 65536)
                if not d: break
                buf += d
        except OSError: pass
        text += buf
        print('\n'.join(log)); print('TEXT ' + text.decode(errors='replace').replace('\r', '').replace('\n', ' | ').replace('\x1b', '<ESC>').replace('\x07', '<BEL>'))
        sys.exit(os.waitstatus_to_exitcode(status))
os.kill(pid, 9); print('\n'.join(log)); print('TIMEOUT'); sys.exit(99)
