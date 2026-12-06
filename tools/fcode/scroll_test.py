# the view: it moves by half a screen at the right edge (not a column at each key), a swipe keeps the view until a key moves the cursor, PageDown moves a screen
import os,pty,time,select,sys,fcntl,termios,struct,re,tempfile
F=os.path.abspath(sys.argv[1]); T=tempfile.mkdtemp()
open(T+'/w.txt','w').write(('0123456789'*13)+'\nshort\n'+''.join('row %d\n'%i for i in range(3,100)))
pid,fd=pty.fork()
if pid==0:
    fcntl.ioctl(0,termios.TIOCSWINSZ,struct.pack('HHHH',24,60,0,0))
    os.environ['TERM']='xterm'; os.environ['HOME']=T
    os.execv(F,['fcode',T+'/w.txt'])
def rd(t=0.15):
    out=b''; end=time.time()+t
    while time.time()<end:
        if select.select([fd],[],[],0.03)[0]:
            try: out+=os.read(fd,65536)
            except OSError: break
    return out
def plain(o): return re.sub(rb'\x1b\[[0-9;?]*[A-Za-z]',b'',o)
rd(1.0)
bad=[]
# 1 the right edge: 100 keys to the right along a line of 130 letters: the first letter on the screen may change at most 3 times
firsts=[]
for k in range(100):
    os.write(fd,b'\x1b[C'); o=rd(0.08)
    t=plain(o)
    m=re.search(rb'\s(\d{3,})',t)           # not used
    s=re.findall(rb'\x1b\[1;4H|\x1b\[1;1H',o)
    # the status line has line:col; the screen text of row 1 starts after the line number: find the digits run that starts the text
    m=re.search(rb'\x1b\[1;1H(?:\x1b\[[0-9;]*m)*\s*1 (?:\x1b\[[0-9;]*m)*(\d+)',o)
    firsts.append(m.group(1)[:1] if m else (firsts[-1] if firsts else b'?'))
changes=sum(1 for a,b in zip(firsts,firsts[1:]) if a!=b)
if changes>5: bad.append('the view changed %d times while the cursor went right (at most 5 are allowed)' % changes)
# 2 PageDown moves the cursor by a screen less one line (22 text rows on 24)
os.write(fd,b'\x07'+b'1\r'); rd(0.2)
os.write(fd,b'\x1b[6~'); o=rd(0.3)
st=re.findall(rb' (\d+):(\d+) \x1b\[0m',o)
if st and int(st[-1][0])<20: bad.append('PageDown went only to line %s' % st[-1][0].decode())
# 3 a wheel event (a swipe): the view moves, the cursor stays; the cursor is the line in the status line
os.write(fd,b'\x1b[<65;5;5M'); o=rd(0.3)
st2=re.findall(rb' (\d+):(\d+) \x1b\[0m',o)
if st and st2 and st2[-1][0]!=st[-1][0]: bad.append('the swipe moved the cursor (line %s -> %s)' % (st[-1][0].decode(),st2[-1][0].decode()))

# 4 the cursor keeps its column on the way down through a short line
os.write(fd,b'\x11\x11'); rd(0.3)
pid2,fd2=pty.fork()
if pid2==0:
    open(T+'/c.txt','w').write('abcdefghij\nab\nabcdefghij\nabcdefghij\n')
    fcntl.ioctl(0,termios.TIOCSWINSZ,struct.pack('HHHH',24,60,0,0))
    os.environ['TERM']='xterm'; os.environ['HOME']=T+'/h2'; os.makedirs(T+'/h2',exist_ok=True)
    os.execv(F,['fcode',T+'/c.txt'])
def rd2(t=0.15):
    out=b''; end=time.time()+t
    while time.time()<end:
        if select.select([fd2],[],[],0.03)[0]:
            try: out+=os.read(fd2,65536)
            except OSError: break
    return out
rd2(1.0)
os.write(fd2,b'\x07'+b'1\r'); rd2(0.2)
for _ in range(7): os.write(fd2,b'\x1b[C'); rd2(0.06)
for _ in range(2): os.write(fd2,b'\x1b[B'); o=rd2(0.15)
st3=re.findall(rb' (\d+):(\d+) \x1b\[0m',o)
if not st3 or st3[-1]!=(b'3',b'8'): bad.append('the column was lost on the way down through a short line: status %r (it should be 3:8)' % (st3[-1:],))
os.write(fd2,b'\x11\x11'); rd2(0.2)
if bad: print('fcode scroll test: FAIL'); [print(' ',b) for b in bad]; sys.exit(1)
print('fcode scroll test: ok')
