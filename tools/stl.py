import numpy as np, struct, sys
def load(fn, scale=1.0):
    b=open(fn,'rb').read()
    if b[:5]==b'solid' and b.find(b'facet')>0 and b.find(b'facet')<300:
        v=[list(map(float,l.split()[1:4])) for l in b.decode(errors='ignore').splitlines() if l.strip().startswith('vertex')]
        return np.array(v).reshape(-1,3,3)*scale
    n=struct.unpack('<I',b[80:84])[0]
    a=np.frombuffer(b[84:84+n*50],dtype=np.dtype([('n','<f4',3),('v','<f4',(3,3)),('a','<u2')]))
    return a['v'].astype(float)*scale
def section_z(tris,z):
    """return list of segments (2x2) at plane z"""
    segs=[]
    for t in tris:
        d=t[:,2]-z
        s=np.sign(d)
        if s.min()>=0 and s.max()>0 and (d==0).sum()<2 and s.min()==0: pass
        pts=[]
        for i in range(3):
            a,b=t[i],t[(i+1)%3]
            da,db=a[2]-z,b[2]-z
            if (da<0)!=(db<0) and da!=db:
                u=da/(da-db); pts.append(a+(b-a)*u)
        if len(pts)==2: segs.append([pts[0][:2],pts[1][:2]])
    return np.array(segs)
def section(tris,axis,val):
    # generic: permute so that axis becomes z
    perm={0:[1,2,0],1:[0,2,1],2:[0,1,2]}[axis]
    return section_z(tris[:,:,perm],val)
