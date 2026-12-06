# on a terminal view gives a picture to the tool image
import os,pty,sys,time
P,T,pic=sys.argv[1:4]
pid,fd=pty.fork()
if pid==0:
    os.execv(P,['view',pic])
time.sleep(1.0)
try: os.waitpid(pid,0)
except OSError: pass
got=open(T+'/got').read().strip() if os.path.exists(T+'/got') else ''
if got!='image got: view '+pic: print('view test: image was given %r' % got); sys.exit(1)
