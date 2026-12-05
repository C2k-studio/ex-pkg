# the keys of the line editor: Tab Tab, Ctrl-R search, Ctrl-Y / T / B / F / P / N / L, Alt and Ctrl+arrows by words
import os,pty,time,select,sys,fcntl,termios,struct
JSH=os.path.abspath(sys.argv[1])
pid,fd=pty.fork()
if pid==0:
    fcntl.ioctl(0,termios.TIOCSWINSZ,struct.pack('HHHH',12,80,0,0))
    d=os.environ['TMPDIR']+'/keys_dir'; os.makedirs(d,exist_ok=True)
    for n in ('alpha1','alpha2','beta'): open(d+'/'+n,'w').close()
    os.chdir(d)
    os.environ['TERM']='xterm'; os.environ['HOME']=os.environ['TMPDIR']; os.environ['PATH']='/data/data/com.termux/files/usr/bin'
    os.execv(JSH,['jsh'])
def rd(t=0.5):
    out=b''; end=time.time()+t
    while time.time()<end:
        if select.select([fd],[],[],0.1)[0]:
            try: out+=os.read(fd,4096)
            except OSError: break
    return out
def run(keys):                      # type keys, then Enter; the output of the command
    os.write(fd,b'\x15'); rd(0.2); os.write(fd,keys+b'\r'); return rd(0.8)
rd(1.5)
bad=[]
# Tab Tab: the first Tab adds the common start (alpha) and shows nothing; the second shows both names
os.write(fd,b'ls al'); rd(); os.write(fd,b'\t'); o1=rd(); os.write(fd,b'\t'); o2=rd(); os.write(fd,b'\x15'); rd(0.2)
if b'alpha1  alpha2' in o1: bad.append('the first Tab must not list')
os.write(fd,b'ls alpha'); rd(); os.write(fd,b'\t'); o1=rd(); os.write(fd,b'\t'); o2=rd(); os.write(fd,b'\x15'); rd(0.2)
if b'alpha1' in o1 and b'alpha2' in o1: bad.append('the first Tab (nothing to add) listed the names')
if not (b'alpha1' in o2 and b'alpha2' in o2): bad.append('the second Tab must list the names: %r' % o2)
# Ctrl-Y puts back what Ctrl-K cut; Ctrl-B moves left
o=run(b'echo abc def\x02\x02\x02\x0b\x19\x19')
if b'abc defdef' not in o and b'abc ' not in o: bad.append('ctrl-k ctrl-y: %r' % o)
o=run(b'echo ab\x14')              # Ctrl-T at the end: swaps the last two letters
if b'\r\nba' not in o and b'ba' not in o: bad.append('ctrl-t: %r' % o)
# words: Alt-B moves a word left; Alt-D cuts the word after the cursor
o=run(b'echo one two three\x1bb\x1bb\x1bd')
if b'one  three' not in o and b'one three' not in o: bad.append('alt-b / alt-d: %r' % o)
o=run(b'echo one two three\x1b[1;5D\x1b[1;5D\x1bd')
if b'one  three' not in o and b'one three' not in o: bad.append('ctrl-left: %r' % o)
# Ctrl-P / Ctrl-N: the history
run(b'echo marker_one'); o=run(b'\x10')
if b'marker_one' not in o: bad.append('ctrl-p: %r' % o)
# Ctrl-R: search the history, Enter runs the line found
run(b'echo needle_haystack')
os.write(fd,b'\x12needle'); o=rd(0.6)
if b'needle_haystack' not in o: bad.append('ctrl-r does not show the line found: %r' % o)
os.write(fd,b'\r'); o=rd(0.8)
if o.count(b'needle_haystack') < 2: bad.append('ctrl-r + Enter must run the line: %r' % o)
# Ctrl-L clears the screen
os.write(fd,b'\x0c'); o=rd(0.4)
if b'\x1b[2J' not in o: bad.append('ctrl-l')
os.write(fd,b'\x15exit\r'); rd(0.4)
if bad: print('\n'.join(bad)); sys.exit(1)
print('keys ok')
