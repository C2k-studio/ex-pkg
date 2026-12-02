# a message of the app (ESC ] 7777 ; ... BEL) that arrives at the prompt is dropped: it is not typed, so no command is made of it
import os, pty, select, sys, tempfile, time
sh = os.path.abspath(sys.argv[1])
home = tempfile.mkdtemp()
pid, fd = pty.fork()
if pid == 0:
    os.environ['HOME'] = home; os.environ['TERM'] = 'xterm'; os.chdir(home); os.execv(sh, [sh])
out = b''
def pump(t):
    global out
    end = time.time() + t
    while time.time() < end:
        r, _, _ = select.select([fd], [], [], 0.05)
        if r:
            try: out += os.read(fd, 4096)
            except OSError: return
pump(2.5); out = b''
os.write(fd, b'\x1b]7777;web-error;no web window is open\x07'); pump(0.8)
os.write(fd, b'\x1b]7777;web-load;aHR0cA==;VGl0bGU=\x1b\\'); pump(0.8)          # the other end mark (ESC \)
for ch in 'echo fine':
    os.write(fd, ch.encode()); pump(0.05)
os.write(fd, b'\r'); pump(1.2)
os.write(fd, b'exit\r'); pump(0.3)
try: os.kill(pid, 9)
except OSError: pass
text = out.decode(errors='replace')
if 'command not found' in text or 'web-error' in text.replace('\x1b', '') and 'echo web' in text:
    print('FAIL: the message was typed:', text[-400:]); sys.exit(1)
if 'fine' not in text:
    print('FAIL: the line after the message did not run:', text[-300:]); sys.exit(1)
print('osc ok')
