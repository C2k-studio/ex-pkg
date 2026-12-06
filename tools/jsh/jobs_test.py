# job control at the prompt (a real terminal): Ctrl-Z stops the job in front, jobs lists it, bg lets it run, fg brings it back, Ctrl-C ends the job and not the shell
import os,pty,time,select,sys,fcntl,termios,struct
JSH=os.path.abspath(sys.argv[1])
pid,fd=pty.fork()
if pid==0:
    fcntl.ioctl(0,termios.TIOCSWINSZ,struct.pack('HHHH',12,100,0,0))
    os.chdir(os.environ['TMPDIR'])
    os.environ['TERM']='xterm'; os.environ['HOME']=os.environ['TMPDIR']; os.environ['PATH']='/data/data/com.termux/files/usr/bin'
    os.execv(JSH,['jsh'])
def rd(t=0.6):
    out=b''; end=time.time()+t
    while time.time()<end:
        if select.select([fd],[],[],0.1)[0]:
            try: out+=os.read(fd,4096)
            except OSError: break
    return out
def run(line,t=0.8):
    os.write(fd,b'\x15'); rd(0.2); os.write(fd,line.encode()+b'\r'); return rd(t)
rd(1.5)
bad=[]
# Ctrl-Z stops a program in front: the prompt comes back and says Stopped
os.write(fd,b'sleep 30\r'); rd(0.5); os.write(fd,b'\x1a'); o=rd(1.0)
if b'Stopped' not in o: bad.append('ctrl-z: no Stopped: %r' % o)
o=run('jobs')
if b'Stopped' not in o or b'sleep 30' not in o: bad.append('jobs after ctrl-z: %r' % o)
# the shell is still alive and runs commands
o=run('echo alive_1')
if b'alive_1' not in o: bad.append('shell dead after ctrl-z: %r' % o)
# bg: the job runs again
o=run('bg')
if b'sleep 30' not in o: bad.append('bg: %r' % o)
o=run('jobs')
if b'Running' not in o: bad.append('jobs after bg: %r' % o)
# fg brings it to the front; Ctrl-C ends it and the shell stays
os.write(fd,b'\x15fg\r'); rd(0.5); os.write(fd,b'\x03'); rd(0.8)
o=run('echo alive_2')
if b'alive_2' not in o: bad.append('shell dead after ctrl-c of fg: %r' % o)
o=run('jobs')
if b'sleep' in o: bad.append('the job is still listed after ctrl-c: %r' % o)
# a background job with &: listed, then killed with kill %1
run('sleep 40 &')
o=run('jobs')
if b'Running' not in o: bad.append('jobs of & job: %r' % o)
run('kill %1'); time.sleep(0.5)
o=run('jobs')
if b'sleep 40' in o and b'Running' in o: bad.append('kill %%1 did not end it: %r' % o)
# a stopped job is ended by kill %N too
os.write(fd,b'sleep 50\r'); rd(0.5); os.write(fd,b'\x1a'); rd(0.8)
run('kill %1'); time.sleep(0.6)
o=run('jobs')
if b'sleep 50' in o and (b'Stopped' in o or b'Running' in o): bad.append('kill of a stopped job: %r' % o)
# a pipeline: Ctrl-Z stops all of it
os.write(fd,b'sleep 60 | cat\r'); rd(0.5); os.write(fd,b'\x1a'); o=rd(1.0)
if b'Stopped' not in o: bad.append('pipeline ctrl-z: %r' % o)
run('kill %1'); time.sleep(0.6)
# exit
os.write(fd,b'\x15exit\r'); rd(0.8)
try:
    os.kill(pid,0); r=os.waitpid(pid,os.WNOHANG)
except OSError: r=(pid,0)
if bad:
    print('jobs test: FAIL'); [print(' ',b) for b in bad]; sys.exit(1)
print('jobs test: ok')
