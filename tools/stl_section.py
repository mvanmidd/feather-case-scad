# usage: python3 tools/stl_section.py model.stl out.png z=1 x=0 y=28.8
# Plots planar cross-sections of an STL (needs numpy + matplotlib).
from stl import *
import numpy as np, sys
import matplotlib
matplotlib.use('Agg'); import matplotlib.pyplot as plt
fn=sys.argv[1]; out=sys.argv[2]
t=load(fn)
specs=sys.argv[3:]  # e.g. z=3 x=0
fig,axs=plt.subplots(1,len(specs),figsize=(7*len(specs),7))
if len(specs)==1: axs=[axs]
for ax,s in zip(axs,specs):
    a,v=s.split('='); axis='xyz'.index(a); v=float(v)
    S=section(t,axis,v)
    for sg in S: ax.plot(sg[:,0],sg[:,1],'k-',lw=0.8)
    ax.set_aspect('equal'); ax.grid(True,lw=0.3); ax.set_title(s+'  (axes: '+{0:'y,z',1:'x,z',2:'x,y'}[axis]+')')
    ax.minorticks_on(); ax.grid(True,which='minor',lw=0.1)
plt.tight_layout(); plt.savefig(out,dpi=80)
