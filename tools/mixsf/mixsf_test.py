# mixsf: the sounds are made here (sine waves), mixed by mixsf, and measured (the loudness of each tone in a part of the result)
import wave,math,struct,subprocess,sys,os,tempfile
P=os.path.abspath(sys.argv[1]); T=tempfile.mkdtemp()
bad=[]
def make(name,rate,secs,fn,ch=1):
    f=wave.open(T+'/'+name,'wb'); f.setnchannels(ch); f.setsampwidth(2); f.setframerate(rate)
    n=int(rate*secs); b=b''
    for i in range(n):
        v=int(max(-1,min(1,fn(i/rate)))*32767)
        b+=struct.pack('<h',v)*ch
    f.writeframes(b); f.close(); return T+'/'+name
def read(path):
    f=wave.open(path,'rb'); ch=f.getnchannels(); rate=f.getframerate(); n=f.getnframes(); raw=f.readframes(n); f.close()
    s=struct.unpack('<%dh'%(n*ch),raw)
    return rate,ch,[x/32768 for x in s[0::ch]]
def amp(x,rate,hz,a,b):          # the loudness of the tone hz between the seconds a and b
    seg=x[int(a*rate):int(b*rate)]; n=len(seg)
    if n==0: return 0
    c=2*math.cos(2*math.pi*hz/rate); s1=s2=0
    for v in seg: s1,s2=v+c*s1-s2,s1
    p=s1*s1+s2*s2-c*s1*s2
    return 2*math.sqrt(max(p,0))/n
def run(args):
    r=subprocess.run([P]+args,capture_output=True,text=True); return r
def near(name,got,want,tol):
    if abs(got-want)>tol: bad.append('%s: got %.3f wanted %.3f' % (name,got,want))
voice=make('voice.wav',16000,2.0,lambda t: 0.5*math.sin(2*math.pi*440*t) if t<1.0 else 0.0)
music=make('music.wav',22050,3.0,lambda t: 0.4*math.sin(2*math.pi*880*t))
out=T+'/o.wav'
# 1 a plain mix: the rate of the first file, the length of the longest, both tones there
r=run(['-o',out,voice,music]); 
if r.returncode!=0: bad.append('plain mix failed: '+r.stderr)
rate,ch,x=read(out)
if rate!=16000 or ch!=1: bad.append('rate/channels %d %d' % (rate,ch))
if abs(len(x)/rate-3.0)>0.01: bad.append('length %.3f' % (len(x)/rate))
near('plain: voice tone',amp(x,rate,440,0.2,0.8),0.5,0.03)
near('plain: music tone',amp(x,rate,880,0.2,0.8),0.4,0.03)
near('plain: music after the voice',amp(x,rate,880,2.0,2.8),0.4,0.03)
# 2 volumes
run(['-o',out,voice,music,'-v','1,0.5']); rate,ch,x=read(out)
near('volume: music half',amp(x,rate,880,0.2,0.8),0.2,0.02)
near('volume: voice same',amp(x,rate,440,0.2,0.8),0.5,0.03)
# 3 a start: the music begins at 1.5 s
run(['-o',out,voice,music,'-s','0,1.5']); rate,ch,x=read(out)
if abs(len(x)/rate-4.5)>0.01: bad.append('start: length %.3f' % (len(x)/rate))
near('start: music not yet there',amp(x,rate,880,0.2,1.3),0.0,0.02)
near('start: music there',amp(x,rate,880,2.0,2.8),0.4,0.03)
# 4 ducking: the music is quieter while the voice speaks, back to full after it
r=run(['-o',out,voice,music,'--duck']); rate,ch,x=read(out)
near('duck: music under the voice',amp(x,rate,880,0.4,0.9),0.12,0.04)       # 0.4 * 0.3
near('duck: voice untouched',amp(x,rate,440,0.4,0.9),0.5,0.03)
near('duck: music back',amp(x,rate,880,2.0,2.8),0.4,0.03)
r=run(['-o',out,voice,music,'--duck','0.1']); rate,ch,x=read(out)
near('duck 0.1: music under the voice',amp(x,rate,880,0.4,0.9),0.04,0.03)
# 5 fades
run(['-o',out,voice,music,'--fade-in','1','--fade-out','1']); rate,ch,x=read(out)
near('fade-in: first tenth of a second',max(abs(v) for v in x[:int(0.1*rate)]),0.0,0.15)
near('fade-out: last tenth',max(abs(v) for v in x[-int(0.1*rate):]),0.0,0.15)
# 6 norm
run(['-o',out,voice,music,'-v','0.2,0.2','--norm']); rate,ch,x=read(out)
near('norm: the peak',max(abs(v) for v in x),0.89,0.02)
# 7 too loud: made quieter, said so, not cut
r=run(['-o',out,voice,music,'-v','2,2']); rate,ch,x=read(out)
if 'too loud' not in r.stderr: bad.append('no too-loud message')
if max(abs(v) for v in x)>0.995: bad.append('the mix was cut')
# 8 a stereo file makes a stereo mix
st=make('st.wav',16000,1.0,lambda t: 0.3*math.sin(2*math.pi*300*t),ch=2)
run(['-o',out,voice,st]); rate,ch,x=read(out)
if ch!=2: bad.append('stereo: channels %d' % ch)
# 9 info, and the errors
r=run(['--info',voice]); 
if '16000 Hz, 1 channel(s), 2.00 s' not in r.stdout: bad.append('info: '+r.stdout)
if run(['-o',out,T+'/none.wav']).returncode!=1: bad.append('a missing file must give 1')
open(T+'/text.wav','w').write('not a sound')
r=run(['-o',out,T+'/text.wav'])
if r.returncode!=1 or 'not a WAV' not in r.stderr: bad.append('a text file: '+r.stderr)
if run(['-o',out,voice,music,'-v','1']).returncode!=2: bad.append('-v with the wrong count must give 2')
if run([voice]).returncode!=2: bad.append('no -o must give 2')
if run(['-o',out,voice,'--duck']).returncode!=2: bad.append('--duck with one file must give 2')
if run(['-q']).returncode!=2: bad.append('an unknown option must give 2')
if bad: print('mixsf test: FAIL'); [print(' ',b) for b in bad]; sys.exit(1)
print('mixsf test: ok')
