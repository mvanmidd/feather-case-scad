# Run with: python3 tools/fusion_script.py tools/example_fusion_dump_faces.py
# Dumps every B-Rep face (type, bbox in mm, normal / radius) of the named bodies.
import adsk.core, adsk.fusion
def f(v): return round(v*10,3)
def run(_context: str):
    d = adsk.fusion.Design.cast(adsk.core.Application.get().activeProduct)
    bodies={}
    for o in d.rootComponent.occurrences:
        for b in o.component.bRepBodies: bodies[b.name]=b
    for name in ("case","top (full)"):
        b=bodies[name]
        print("=====",name, "faces", b.faces.count, "vol cm3", round(b.volume,4))
        for fc in b.faces:
            g=fc.geometry; bb=fc.boundingBox
            box=[f(bb.minPoint.x),f(bb.minPoint.y),f(bb.minPoint.z),f(bb.maxPoint.x),f(bb.maxPoint.y),f(bb.maxPoint.z)]
            t=g.objectType.split('::')[-1]
            extra=""
            if t=="Plane": n=g.normal; extra="n=(%.2f,%.2f,%.2f)"%(n.x,n.y,n.z)
            elif t in("Cylinder",): extra="r=%.3f ax=(%.2f,%.2f,%.2f) o=(%.2f,%.2f,%.2f)"%(g.radius*10,g.axis.x,g.axis.y,g.axis.z,f(g.origin.x),f(g.origin.y),f(g.origin.z))
            elif t=="Torus": extra="R=%.3f r=%.3f"%(g.majorRadius*10,g.minorRadius*10)
            elif t=="Cone": extra="r=%.3f ang=%.2f"%(g.radius*10,g.halfAngle*57.2958)
            print(t, box, "A=%.2f"%(fc.area*100), extra)
