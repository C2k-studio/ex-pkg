import os,pty,time,select,sys,fcntl,termios,struct
F=os.path.abspath('_out/fcode'); T='/data/data/com.termux/files/usr/tmp'
path=sys.argv[1]; keys=sys.argv[2].encode().decode('unicode_escape').encode('latin1'); n=int(sys.argv[3])
pid,fd=pty.fork()
if pid==0:
    fcntl.ioctl(0,termios.TIOCSWINSZ,struct.pack('HHHH',24,60,0,0))
    os.environ['TERM']='xterm'; import tempfile; os.environ['HOME']=tempfile.mkdtemp()
    os.execv(F,['fcode',path])
def drain(t):
    got=0; end=time.time()+t
    while time.time()<end:
        if select.select([fd],[],[],0.01)[0]:
            try: got+=len(os.read(fd,262144))
            except OSError: break
    return got
drain(1.5)
for i in range(n):
    t=time.time(); os.write(fd,keys)
    # wait for output then quiet
    got=0
    while time.time()-t<20:
        d=drain(0.05)
        got+=d
        if got>0 and d==0: break
    print('key %d: %.0f ms (%d bytes)'%(i+1,(time.time()-t-0.05)*1000,got)); sys.stdout.flush()
os.kill(pid,9)
