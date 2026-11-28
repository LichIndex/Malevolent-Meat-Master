import glob, os, numpy as np
from PIL import Image
out=[]
for d in sorted(glob.glob('frames/*')):
    fs=[np.asarray(Image.open(f'{d}/{i}.png').convert('RGBA')).astype(float) for i in range(9)]
    area=(fs[0][:,:,3]>0).sum()
    mv=[(np.abs(fs[i][:,:,:3]*(fs[i][:,:,3:]/255)-fs[i+1][:,:,:3]*(fs[i+1][:,:,3:]/255)).max(2)>40).sum()/area for i in range(1,8)]
    loop=(np.abs(fs[8][:,:,:3]*(fs[8][:,:,3:]/255)-fs[1][:,:,:3]*(fs[1][:,:,3:]/255)).max(2)>40).sum()/area
    a=[(f[:,:,3]>0).sum()/area for f in fs]
    out.append((os.path.basename(d), round(float(np.mean(mv)),3), round(float(loop),3), round(min(a),2), round(max(a),2)))
for o in out: print(*o)
