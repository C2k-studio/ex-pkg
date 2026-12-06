# watch on a terminal: the screen of its own, the title line, the output, q leaves and the screen comes back
import os,pty,time,select,sys
W=os.path.abspath(sys.argv[1])
pid,fd=pty.fork()
if pid==0:
    os.environ['TERM']='xterm'; os.environ['PATH']='/data/data/com.termux/files/usr/bin'
    os.execv(W,['watch','-n','0.2','echo','tick_ok'])
def rd(t):
    out=b''; end=time.time()+t
    while time.time()<end:
        if select.select([fd],[],[],0.1)[0]:
            try: out+=os.read(fd,4096)
            except OSError: break
    return out
o=rd(1.0); bad=[]
if b'\x1b[?1049h' not in o: bad.append('no screen of its own')
if b'Every 0.2s: echo tick_ok' not in o: bad.append('no title: %r' % o[:200])
if b'tick_ok' not in o: bad.append('no output')
os.write(fd,b'q'); o2=rd(1.0)
if b'\x1b[?1049l' not in o2: bad.append('the screen did not come back: %r' % o2)
try: _,st=os.waitpid(pid,0)
except OSError: st=0
if st!=0: bad.append('exit status %r' % st)
if bad: print('watch screen test: FAIL'); [print(' ',b) for b in bad]; sys.exit(1)
print('watch screen test: ok')
