import os,pty,time,select,sys,fcntl,termios,struct,re,unicodedata
F=sys.argv[1]; T='/data/data/com.termux/files/usr/tmp'
lines=['hello world','สวัสดีครับ ผมชื่อ','ภาษาไทย ก่อน กับ ก้อง','日本語のテキスト','😀😀 abc','\ttab then x','x'*130+' END']
open(T+'/fcp.txt','w').write('\n'.join(lines)+'\n')
def width(s):
    w=0
    for ch in s:
        if unicodedata.combining(ch) or unicodedata.category(ch)=='Mn': continue
        if unicodedata.east_asian_width(ch) in 'WF': w+=2
        elif ord(ch)>=0x1F300: w+=2
        else: w+=1
    return w
pid,fd=pty.fork()
if pid==0:
    fcntl.ioctl(0,termios.TIOCSWINSZ,struct.pack('HHHH',24,60,0,0))
    os.environ['TERM']='xterm'; os.environ['HOME']=T+'/fchome'; os.makedirs(T+'/fchome',exist_ok=True)
    os.execv(F,['fcode',T+'/fcp.txt'])
def rd(t=0.5):
    out=b''; end=time.time()+t
    while time.time()<end:
        if select.select([fd],[],[],0.1)[0]:
            try: out+=os.read(fd,65536)
            except OSError: break
    return out
rd(1.2)
def cursor(o):
    m=re.findall(rb'\x1b\[(\d+);(\d+)H',o)
    return tuple(map(int,m[-1])) if m else None
for i,l in enumerate(lines):
    os.write(fd,b'\x1b[H'); rd(0.15)       # Home... then go to line i
    os.write(fd,b'\x1b[1;5H'); rd(0.1)
    # go to line i from the top with Down keys, then End
    os.write(fd,(b'\x1b[B'*i)+b'\x1b[F'); o=rd(0.5)
    c=cursor(o)
    gut=None
    print(i,repr(l[:20]),'cursor(row,col)=',c,'expected text width',width(l))
os.write(fd,b'\x11\x11'); rd(0.3)
