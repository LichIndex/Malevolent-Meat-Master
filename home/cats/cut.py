from PIL import Image
import numpy as np, sys
from scipy import ndimage as ndi
CUTS={'sit':{'h':[(0.0,1.0,0.6475)],'v':[(0.64,1.0,0.4915),(0.64,1.0,0.7365)]},
      'five':{'h':[(0.0,1.0,0.652)],'v':[(0.64,1.0,0.487),(0.64,1.0,0.735)]}}
def cut(f, n, show=False):
    a=np.array(Image.open(f).convert('RGB')).astype(float); H,W=a.shape[:2]
    bg=np.median(np.concatenate([a[:30,:30].reshape(-1,3),a[:30,-30:].reshape(-1,3)]),axis=0)
    s=a.sum(2)+1e-6; k=s/bg.sum(); chroma=np.abs(a/s[...,None]-bg/bg.sum()).sum(2)
    bgish=(chroma<0.035)&(k>0.50)&(k<1.12)
    lab,_=ndi.label(bgish); edge=set(np.unique(np.concatenate([lab[0],lab[-1],lab[:,0],lab[:,-1]])))-{0}
    fg=~np.isin(lab,list(edge))
    for (x0,x1,y) in CUTS[n]['h']:
        fg[int(y*H)-1:int(y*H)+1,int(x0*W):int(x1*W)]=False
    for (y0,y1,x) in CUTS[n]['v']:
        fg[int(y0*H):int(y1*H),int(x*W)-1:int(x*W)+1]=False
    fg=ndi.binary_opening(fg,iterations=1)
    lab,kk=ndi.label(fg); sizes=ndi.sum(fg,lab,range(1,kk+1)); objs=ndi.find_objects(lab)
    top=[i for i in np.argsort(sizes)[::-1][:12]]
    print(n,[int(sizes[i]) for i in top])
    top.sort(key=lambda i:(int(((objs[i][0].start+objs[i][0].stop)/2)/(H/3)), objs[i][1].start+objs[i][1].stop))
    for j,i in enumerate(top):
        sl=objs[i]; m=(lab[sl]==i+1)
        if j==10:   # the flame cat: background caught inside the smoke
            sm=(chroma[sl]<0.045)&(k[sl]>0.35)&(k[sl]<1.12)
            l2,_=ndi.label(sm); sz=ndi.sum(sm,l2,range(1,l2.max()+1))
            for q,z in enumerate(sz):
                if z>60: m&=~(l2==q+1)
            l3,_=ndi.label(m); z3=ndi.sum(m,l3,range(1,l3.max()+1)); m=l3==(np.argmax(z3)+1)
        m=ndi.binary_fill_holes(m) if j!=10 else m
        rgba=np.dstack([a[sl],m*255]).astype(np.uint8)
        Image.fromarray(rgba).save(f'{n}_{j:02d}.png')
for f,n in [('/mnt/user-data/uploads/484086cd-image.png','sit'),('/mnt/user-data/uploads/bff8d9b3-image.png','five')]:
    cut(f,n)
