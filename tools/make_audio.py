import wave, struct, math, random, os
random.seed(7)
out=os.path.join(os.path.dirname(os.path.dirname(os.path.abspath(__file__))),"audio")
os.makedirs(out,exist_ok=True)
SR=22050
def save(name,samples):
    w=wave.open(os.path.join(out,name+".wav"),"wb"); w.setnchannels(1); w.setsampwidth(2); w.setframerate(SR)
    frames=b"".join(struct.pack("<h",max(-32767,min(32767,int(s*32767)))) for s in samples)
    w.writeframes(frames); w.close(); print(name,len(samples)/SR)
def tone(freq,dur,vol=0.5,decay=3.0,shape="sin"):
    n=int(SR*dur); r=[]
    for i in range(n):
        t=i/SR; env=math.exp(-decay*t)
        v=math.sin(2*math.pi*freq*t)
        if shape=="tri": v=2*abs(2*((freq*t)%1)-1)-1
        r.append(v*vol*env)
    return r
def mix(*tracks):
    n=max(len(t) for t in tracks); r=[0.0]*n
    for t in tracks:
        for i,v in enumerate(t): r[i]+=v
    m=max(1.0,max(abs(x) for x in r)); return [x/m*0.9 for x in r]
def delay(track,sec):
    return [0.0]*int(SR*sec)+track
save("click",tone(880,0.08,0.35,18))
save("cash",mix(tone(1568,0.35,0.4,7),delay(tone(2093,0.45,0.4,6),0.09),delay(tone(2637,0.5,0.3,5),0.18)))
save("success",mix(tone(523,0.7,0.35,3),delay(tone(659,0.7,0.35,3),0.13),delay(tone(784,0.9,0.4,2.5),0.26)))
save("error",tone(196,0.35,0.45,5,"tri"))
save("door",mix(tone(140,0.5,0.5,6,"tri"),delay(tone(90,0.3,0.5,9),0.22)))
# footstep: filtered noise thump
n=int(SR*0.14); prev=0; steps=[]
for i in range(n):
    x=random.uniform(-1,1); prev=prev*0.72+x*0.28
    steps.append(prev*0.8*math.exp(-22*i/SR))
save("footstep",steps)
# music: gentle highlife-inspired chord loop (original, synthesized) 16s
chords=[[261.6,329.6,392.0],[220.0,261.6,329.6],[174.6,220.0,261.6],[196.0,246.9,293.7]]
music=[]
for rep in range(2):
    for ch in chords:
        seg=[0.0]*int(SR*2)
        for f in ch:
            for i in range(len(seg)):
                t=i/SR; seg[i]+=math.sin(2*math.pi*f*t)*0.11*(0.7+0.3*math.sin(2*math.pi*0.5*t))
        # pluck melody
        for k,f in enumerate([ch[2]*2,ch[1]*2,ch[2]*2,ch[0]*2]):
            start=int(k*0.5*SR)
            for i in range(int(SR*0.45)):
                if start+i<len(seg):
                    t=i/SR; seg[start+i]+=math.sin(2*math.pi*f*t)*0.13*math.exp(-5*t)
        music+=seg
save("music",music)
# ambience: soft city noise + distant birds/traffic hum 12s
amb=[]; prev=0
for i in range(SR*12):
    t=i/SR; x=random.uniform(-1,1); prev=prev*0.94+x*0.06
    amb.append(prev*0.55+math.sin(2*math.pi*55*t)*0.03+ (math.sin(2*math.pi*(2400+600*math.sin(2*math.pi*3*t))*t)*0.015 if (t%3)<0.4 else 0))
save("ambience",amb)
