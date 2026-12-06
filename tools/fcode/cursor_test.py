# the cursor stands where the text ends, in columns of the screen: Latin 1, Thai marks 0, wide letters (Japanese, emoji) 2, a tab to the next multiple of 4
import os,pty,time,select,sys,fcntl,termios,struct,re,unicodedata,tempfile
F=os.path.abspath(sys.argv[1]); T=tempfile.mkdtemp()
lines=['hello world','สวัสดีครับ ผมชื่อ','ภาษาไทย ก่อน กับ ก้อง','日本語のテキスト','😀😀 abc','\ttab then x','ab日本cd','한국어 text']
open(T+'/t.txt','w').write('\n'.join(lines)+'\n')
def width(s):
    w=0
    for ch in s:
        if ch=='\t': w=(w//4+1)*4; continue
        if unicodedata.category(ch) in ('Mn','Me'): continue
        if unicodedata.east_asian_width(ch) in 'WF' or ord(ch)>=0x1F300: w+=2
        else: w+=1
    return w
pid,fd=pty.fork()
if pid==0:
    fcntl.ioctl(0,termios.TIOCSWINSZ,struct.pack('HHHH',24,60,0,0))
    os.environ['TERM']='xterm'; os.environ['HOME']=T
    os.execv(F,['fcode',T+'/t.txt'])
def rd(t=0.5):
    out=b''; end=time.time()+t
    while time.time()<end:
        if select.select([fd],[],[],0.05)[0]:
            try: out+=os.read(fd,65536)
            except OSError: break
    return out
rd(1.0)
def keys(b):
    for k in re.findall(rb'\x1b\[[A-Z0-9]*~?|.',b): os.write(fd,k); rd(0.06)
bad=[]
gut=None
for i,l in enumerate(lines):
    keys(b'\x07'+str(i+1).encode()+b'\r'+b'\x1b[F'); o=rd(0.4)
    m=re.findall(rb'\x1b\[(\d+);(\d+)H\x1b\[\?25h',o)
    if not m: bad.append('no cursor position for line %d' % i); continue
    row,col=map(int,m[-1]); None
    if gut is None:
        gut=col-1-width(lines[0])          # the first line is plain Latin: this gives the width of the line numbers
    want=gut+1+width(l)
    if col!=want: bad.append('line %d %r: the cursor is at column %d, it should be %d' % (i,l[:12],col,want))
# the cursor in the middle: one wide letter to the right moves it by two columns
keys(b'\x07'+b'4\r'+b'\x1b[H'); o1=rd(0.3); os.write(fd,b'\x1b[C'); o2=rd(0.3)
c1=re.findall(rb'\x1b\[(\d+);(\d+)H\x1b\[\?25h',o1); c2=re.findall(rb'\x1b\[(\d+);(\d+)H\x1b\[\?25h',o2)
if c1 and c2 and int(c2[-1][1])-int(c1[-1][1])!=2: bad.append('Right over a wide letter moves the cursor by %d columns, not 2' % (int(c2[-1][1])-int(c1[-1][1])))
os.write(fd,b'\x11\x11'); rd(0.3)
if bad: print('fcode cursor test: FAIL'); [print(' ',b) for b in bad]; sys.exit(1)
print('fcode cursor test: ok')
