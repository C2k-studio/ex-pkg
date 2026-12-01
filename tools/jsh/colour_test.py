# the colours of the paths that are typed after cp, cat, cd ...: asked on a pseudo terminal
import os, pty, select, sys, tempfile, time
sh = os.path.abspath(sys.argv[1])
home = tempfile.mkdtemp()
os.makedirs(home + '/dir'); open(home + '/a.txt', 'w').write('x')
FILE, FOLDER, MISSING = b'\x1b[1;38;2;150;235;150m', b'\x1b[1;38;2;100;165;255m', b'\x1b[1;38;2;255;130;130m'
def typed(line):
    pid, fd = pty.fork()
    if pid == 0:
        os.environ['HOME'] = home; os.environ['TERM'] = 'xterm'; os.chdir(home); os.execv(sh, [sh])
    out = b''
    def pump(t):
        nonlocal out
        end = time.time() + t
        while time.time() < end:
            r, _, _ = select.select([fd], [], [], 0.05)
            if r:
                try: out += os.read(fd, 4096)
                except OSError: return
    pump(2.5); out = b''
    for ch in line:                                  # a person types one letter at a time (a burst is a paste)
        os.write(fd, ch.encode()); pump(0.08)
    pump(1.5)
    os.write(fd, b'\x03'); os.write(fd, b'exit\r'); pump(0.3)
    try: os.kill(pid, 9)
    except OSError: pass
    return out
def check(name, ok, out):
    if not ok: print('FAIL', name, out[-400:]); sys.exit(1)
o = typed('cat a.txt ')
check('a file that is there is light green', FILE + b'a.txt' in o, o)
o = typed('cat dir ')
check('a folder is blue', FOLDER + b'dir' in o, o)
o = typed('cat nothing ')
check('what is not there is light red', MISSING + b'nothing' in o, o)
check('and the strong red is not used for it', b'\x1b[1;38;2;255;85;85mnothing' not in o, o)
o = typed('cp a.txt newname')
check('the file is green, the new name plain', FILE + b'a.txt' in o and FILE + b'newname' not in o and MISSING + b'newname' not in o, o)
print('colours ok')
