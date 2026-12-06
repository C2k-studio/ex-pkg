import os,pty,time,select,sys,fcntl,termios,struct
F=os.path.abspath('_out/fcode'); T='/data/data/com.termux/files/usr/tmp'
path=sys.argv[1]
pid,fd=pty.fork()
if pid==0:
    fcntl.ioctl(0,termios.TIOCSWINSZ,struct.pack('HHHH',24,60,0,0))
    os.environ['TERM']='xterm'; import tempfile; os.environ['HOME']=tempfile.mkdtemp()
    os.execv(F,['fcode',path])
t0=time.time(); got=0
while time.time()-t0<float(sys.argv[2]):
    if select.select([fd],[],[],0.1)[0]:
        try: got+=len(os.read(fd,262144))
        except OSError: break
        if got>200: break
print(path.split('/')[-1],'first screen after %.1fs'%(time.time()-t0) if got>200 else 'NO SCREEN in %ss'%sys.argv[2])
os.kill(pid,9)
