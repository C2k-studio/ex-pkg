# denoise: a voice-like tone is mixed with wind rumble (40 Hz), mains hum (50 Hz) and hiss (random noise); the tool must take them out and keep the tone
import wave,math,struct,subprocess,sys,os,tempfile,random,time
P=os.path.abspath(sys.argv[1]); T=tempfile.mkdtemp()
bad=[]
random.seed(7)
RATE=16000
def write(path,x,ch=1):
    f=wave.open(path,'wb'); f.setnchannels(ch); f.setsampwidth(2); f.setframerate(RATE)
    f.writeframes(b''.join(struct.pack('<h',int(max(-1,min(1,v))*32767)) for v in x)); f.close()
def read(path):
    f=wave.open(path,'rb'); n=f.getnframes(); raw=f.readframes(n); f.close()
    return [v/32768 for v in struct.unpack('<%dh'%n,raw)]
def amp(x,hz,a,b):
    seg=x[int(a*RATE):int(b*RATE)]; n=len(seg)
    c=2*math.cos(2*math.pi*hz/RATE); s1=s2=0
    for v in seg: s1,s2=v+c*s1-s2,s1
    p=s1*s1+s2*s2-c*s1*s2
    return 2*math.sqrt(max(p,0))/n
def hiss(x,a,b):                 # the average size of tones that are not in the signal (a band of the noise)
    fs=[2500+100*k for k in range(16)]
    return sum(amp(x,f,a,b) for f in fs)/len(fs)
def run(args):
    return subprocess.run([P]+args,capture_output=True,text=True)
def db(a,b): return 20*math.log10(max(a,1e-9)/max(b,1e-9))
# a sound of 3 s: the tone 1000 Hz from 1 s to 2.5 s (0.3), rumble 40 Hz (0.5), hum 50 Hz (0.2), hiss (0.03) all the time
n=3*RATE
x=[ (0.3*math.sin(2*math.pi*1000*t/RATE) if 1.0<=t/RATE<2.5 else 0)
    +0.5*math.sin(2*math.pi*40*t/RATE)+0.2*math.sin(2*math.pi*50*t/RATE)+random.gauss(0,0.03) for t in range(n)]
inp=T+'/in.wav'; write(inp,x); out=T+'/out.wav'
# 1 wind: the rumble goes, the tone stays (no noise reduction here: only the filter)
r=run([inp,'-o',out,'--reduce','0'])
if r.returncode!=0: bad.append('wind run failed: '+r.stderr)
y=read(out)
if db(amp(x,40,0.2,2.8),amp(y,40,0.2,2.8))<25: bad.append('wind: the 40 Hz rumble is not 25 dB down (%.1f dB)' % db(amp(x,40,0.2,2.8),amp(y,40,0.2,2.8)))
if abs(amp(y,1000,1.2,2.4)-0.3)>0.02: bad.append('wind: the 1000 Hz tone changed: %.3f' % amp(y,1000,1.2,2.4))
# 2 hum
r=run([inp,'-o',out,'--wind','0','--hum','50','--reduce','0']); y=read(out)
if db(amp(x,50,0.2,2.8),amp(y,50,0.2,2.8))<25: bad.append('hum: the 50 Hz hum is not 25 dB down')
if abs(amp(y,1000,1.2,2.4)-0.3)>0.02: bad.append('hum: the tone changed')
if abs(amp(y,40,0.2,2.8)-0.5)>0.05: bad.append('hum: the 40 Hz tone must stay when only the hum is cut (%.3f)' % amp(y,40,0.2,2.8))
# 3 steady noise: the hiss is learned from the quietest tenth, the tone stays
r=run([inp,'-o',out,'--wind','150','--reduce','12']); y=read(out)
if r.returncode!=0: bad.append('reduce run failed: '+r.stderr)
h0=hiss(x,0.3,0.9); h1=hiss(y,0.3,0.9)
if db(h0,h1)<6: bad.append('reduce: the hiss is only %.1f dB down' % db(h0,h1))
if abs(amp(y,1000,1.2,2.4)-0.3)>0.045: bad.append('reduce: the tone changed: %.3f' % amp(y,1000,1.2,2.4))
# 4 a named part of noise
r=run([inp,'-o',out,'--wind','150','--reduce','12','--profile','0,0.8']); y=read(out)
if db(hiss(x,0.3,0.9),hiss(y,0.3,0.9))<6: bad.append('profile: the hiss is not down')
if abs(amp(y,1000,1.2,2.4)-0.3)>0.045: bad.append('profile: the tone changed')
# 5 stereo keeps two channels and the length
st=T+'/st.wav'
f=wave.open(st,'wb'); f.setnchannels(2); f.setsampwidth(2); f.setframerate(RATE)
f.writeframes(b''.join(struct.pack('<hh',int(v*20000),int(v*20000)) for v in x[:RATE*2])); f.close()
r=run([st,'-o',out]); f=wave.open(out,'rb'); ok=(f.getnchannels()==2 and abs(f.getnframes()-RATE*2)<2); f.close()
if not ok: bad.append('stereo: channels or length changed: '+r.stderr)
# 6 errors
if run([]).returncode!=2: bad.append('no file must give 2')
if run([inp]).returncode!=2: bad.append('no -o must give 2')
if run([T+'/none.wav','-o',out]).returncode!=1: bad.append('a missing file must give 1')
if run([inp,'-o',out,'--hum','55']).returncode!=2: bad.append('--hum 55 must give 2')
if run([inp,'-o',out,'--reduce','90']).returncode!=2: bad.append('--reduce 90 must give 2')
if run([inp,'-o',out,'--profile','9']).returncode!=2: bad.append('--profile 9 must give 2')
if run(['-q']).returncode!=2: bad.append('an unknown option must give 2')
write(T+'/tiny.wav',[0.1]*500)
if run([T+'/tiny.wav','-o',out]).returncode!=1: bad.append('a too short sound must give 1')
if bad: print('denoise test: FAIL'); [print(' ',b) for b in bad]; sys.exit(1)
print('denoise test: ok')
