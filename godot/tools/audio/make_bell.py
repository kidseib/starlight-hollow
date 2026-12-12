import math, wave, struct, random

SR = 48000
DUR = 1.30
N = int(SR*DUR)
random.seed(7)
f0 = 1046.5  # C6

parts = [
    (f0*0.50, 0.30, 0.85),
    (f0*1.00, 0.55, 0.62),
    (f0*2.00, 0.28, 0.42),
    (f0*2.74, 0.22, 0.30),
    (f0*4.07, 0.12, 0.19),
    (f0*5.43, 0.08, 0.12),
    (f0*7.10, 0.05, 0.07),
]
sig = [0.0]*N
for (f, amp, tau) in parts:
    w = 2.0*math.pi*f/SR
    env = amp
    k = math.exp(-1.0/(tau*SR))
    for i in range(N):
        sig[i] += env*math.sin(w*i)
        env *= k

strike_len = int(0.012*SR)
acc = 0.0
for i in range(strike_len):
    a = 1.0 - i/strike_len
    acc = 0.72*acc + 0.28*random.uniform(-1.0, 1.0)
    sig[i] += 0.55*acc*a*a

atk = int(0.003*SR); rel = int(0.060*SR)
for i in range(atk):
    sig[i] *= i/atk
for i in range(rel):
    sig[N-1-i] *= i/rel

def biquad(x, b, a):
    y = [0.0]*len(x)
    x1=x2=y1=y2=0.0
    b0,b1,b2 = b; a1,a2 = a[1], a[2]
    for i, xi in enumerate(x):
        yi = b0*xi + b1*x1 + b2*x2 - a1*y1 - a2*y2
        x2,x1 = x1,xi
        y2,y1 = y1,yi
        y[i] = yi
    return y

B1=[1.53512485958697,-2.69169618940638,1.19839281085285]; A1=[1.0,-1.69065929318241,0.73248077421585]
B2=[1.0,-2.0,1.0]; A2=[1.0,-1.99004745483398,0.99007225036621]

def loud(l):
    return -0.691 + 10*math.log10(l) if l > 0 else -999.0

def lufs(x):
    kw = biquad(biquad(x, B1, A1), B2, A2)
    blk = int(0.400*SR); hop = int(0.100*SR)
    ms = []
    i = 0
    while i + blk <= len(kw):
        s = 0.0
        for v in kw[i:i+blk]:
            s += v*v
        ms.append(s/blk)
        i += hop
    abs_gated = [l for l in ms if loud(l) > -70.0]
    if not abs_gated:
        return -999.0
    rel = loud(sum(abs_gated)/len(abs_gated)) - 10.0
    keep = [l for l in abs_gated if loud(l) > rel]
    return loud(sum(keep)/len(keep))

peak_in = max(abs(v) for v in sig)
print('pre_lufs=%.2f pre_peak_dbfs=%.2f' % (lufs(sig), 20*math.log10(peak_in)))
gain = 10**((-16.0 - lufs(sig))/20.0)
peak = peak_in*gain
clip = False
if peak > 0.891:
    gain *= 0.891/peak
    clip = True
out = [max(-1.0, min(1.0, v*gain)) for v in sig]
final = lufs(out)
pk = 20*math.log10(max(abs(v) for v in out))

with wave.open('bell_market.wav','wb') as w:
    w.setnchannels(1); w.setsampwidth(2); w.setframerate(SR)
    w.writeframes(b''.join(struct.pack('<h', max(-32767, min(32767, int(v*32767.0)))) for v in out))

print('gain=%.4f ceiling_limited=%s final_lufs=%.2f peak_dbfs=%.2f samples=%d' % (gain, clip, final, pk, N))
