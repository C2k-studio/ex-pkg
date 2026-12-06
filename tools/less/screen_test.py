# less on a terminal: a file, a pipe, the keys (page, line, search, numbers, end), q leaves and the screen comes back
import os,pty,time,select,sys,fcntl,termios,struct
L=os.path.abspath(sys.argv[1]); T=os.environ.get('TMPDIR','/tmp')
f=T+'/less_test.txt'
open(f,'w').write(''.join('line %d%s\n' % (i,' needle' if i==60 else '') for i in range(1,101)))
def start(args,pipe=False):
    pid,fd=pty.fork()
    if pid==0:
        fcntl.ioctl(0,termios.TIOCSWINSZ,struct.pack('HHHH',10,60,0,0))
        os.environ['TERM']='xterm'; os.environ['PATH']='/data/data/com.termux/files/usr/bin'
        if pipe: os.execv('/data/data/com.termux/files/usr/bin/sh',['sh','-c','cat %s | %s' % (f,L)]) if os.path.exists('/data/data/com.termux/files/usr/bin/sh') else os.execv(L,['less',f])
        os.execv(L,['less']+args)
    return pid,fd
def rd(fd,t=0.6):
    out=b''; end=time.time()+t
    while time.time()<end:
        if select.select([fd],[],[],0.1)[0]:
            try: out+=os.read(fd,8192)
            except OSError: break
    return out
bad=[]
pid,fd=start([f])
o=rd(fd,1.0)
if b'\x1b[?1049h' not in o or b'line 1' not in o or b'line 9' not in o: bad.append('first page: %r' % o[:200])
if b'line 10\r' in o: bad.append('the first page shows too many lines')
os.write(fd,b' '); o=rd(fd)
if b'line 10' not in o: bad.append('space: next page: %r' % o[:200])
os.write(fd,b'j'); o=rd(fd)
if b'lines' not in o: bad.append('j: status line')
os.write(fd,b'/needle\r'); o=rd(fd)
if b'line 60 \x1b[7mneedle' not in o and b'\x1b[7mneedle' not in o: bad.append('search: %r' % o[-300:])
os.write(fd,b'G'); o=rd(fd)
if b'(END)' not in o or b'line 100' not in o: bad.append('G: the end: %r' % o[-300:])
os.write(fd,b'g#'); o=rd(fd)
if b'1 line 1' not in o and b'  1' not in o: bad.append('numbers: %r' % o[:200])
os.write(fd,b'q'); o=rd(fd)
if b'\x1b[?1049l' not in o: bad.append('the screen did not come back')
try: os.waitpid(pid,0)
except OSError: pass
# a pipe (when sh is there)
pid,fd=start([],pipe=True)
o=rd(fd,1.0)
if b'line 1' not in o: bad.append('pipe: %r' % o[:200])
os.write(fd,b'q'); rd(fd,0.5)
try: os.waitpid(pid,0)
except OSError: pass
if bad: print('less screen test: FAIL'); [print(' ',b) for b in bad]; sys.exit(1)
print('less screen test: ok')
