# Smoke and dust for the hit: eight clouds as solid noise, light taken from six sides each. No photo, no bought sheet.
# python3 smoke.py ../tex       -> smoke_a.png: light from the right, from above, from the front, and how thick it is; smoke_b.png: light from the left, from below, from behind
import sys,numpy as np
from scipy.ndimage import zoom,gaussian_filter
from PIL import Image
N=150; r=np.random.default_rng(21); g=np.linspace(-1,1,N,dtype='f4'); X,Y,Z=np.meshgrid(g,g,g,indexing='ij')      # x right, y up, z to the eye
def noise(oct=5,base=3):
    a=0.; k=1.; s=0
    for o in range(oct):
        n=base*2**o+1
        if n>N: break
        q=zoom(r.random((n,n,n),dtype='f4'),(N+8)/n,order=2 if n<60 else 1)[:N,:N,:N]; a=a+q*k; s+=k; k*=.56
    return a/s
A=np.zeros((2*N,4*N,4),'f4'); B=np.zeros((2*N,4*N,3),'f4')
for c in range(8):
    n=noise(); w=noise(2,2)-.5; ax=r.uniform(.62,.82,3); R=np.sqrt((X/ax[0]+w*.9)**2+(Y/ax[1]+(noise(2,2)-.5)*.9)**2+(Z/ax[2])**2)
    b=1.-np.abs(2*n-1)*2.2                                  # billows: round heads with creases between them
    d=np.clip((.80-R)*1.7+(b-.35)*1.15,0,1)*np.clip((1.0-np.maximum(np.maximum(np.abs(X),np.abs(Y)),np.abs(Z)))/.12,0,1); d=np.clip(d-.10,0,1)**1.25; k=2/N*7.5
    tr=lambda ax_,rev:np.exp(-(np.flip(np.cumsum(np.flip(d,ax_),ax_),ax_) if rev else np.cumsum(d,ax_))*k*.62)     # what is left of the light on its way in
    view=np.flip(np.cumsum(np.flip(d,2),2),2)-d; T=np.exp(-view*k*1.35); a=1-np.exp(-d*k*1.35); al=(T*a).sum(2)      # seen from the front
    lit=lambda L:np.clip((T*a*(L*.86+.14*gaussian_filter(L,7))).sum(2)/np.maximum(al,1e-3),0,1)
    im=[lit(tr(0,True)),lit(tr(1,True)),lit(tr(2,True)),np.clip(al*1.02,0,1),lit(tr(0,False)),lit(tr(1,False)),lit(tr(2,False))]; o=(slice((c//4)*N,(c//4+1)*N),slice((c%4)*N,(c%4+1)*N))
    for i in range(4): A[o+(i,)]=im[i].T[::-1]
    for i in range(3): B[o+(i,)]=im[4+i].T[::-1]
    print(c,al.max(),im[0].mean(),flush=True)
out=sys.argv[1]; s=lambda v:(np.clip(v,0,1)*255+.5).astype('u1'); z=(1024,512); Image.fromarray(s(A)).resize(z,Image.LANCZOS).save(out+'/smoke_a.png'); Image.fromarray(s(B)).resize(z,Image.LANCZOS).save(out+'/smoke_b.png')
