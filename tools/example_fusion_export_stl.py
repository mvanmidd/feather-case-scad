# Run with: python3 tools/fusion_script.py tools/example_fusion_export_stl.py
# NOTE: only VISIBLE bodies export; hidden ones are skipped silently.
import adsk.core, adsk.fusion
def run(_context: str):
    app = adsk.core.Application.get()
    d = adsk.fusion.Design.cast(app.activeProduct)
    em = d.exportManager
    out="/tmp/"  # Fusion runs outside any sandbox; pick a writable folder
    for o in d.rootComponent.occurrences:
        for b in o.component.bRepBodies:
            bb=b.boundingBox
            print(o.name, b.name, [round(v*10,3) for v in (bb.minPoint.x,bb.minPoint.y,bb.minPoint.z,bb.maxPoint.x,bb.maxPoint.y,bb.maxPoint.z)], "tf", [round(x,3) for x in o.transform2.asArray()][3::4])
            if o.name in ("Case:1","Topper:1"):
                fn=out+(o.name.split(':')[0]+"__"+b.name).replace(' ','_').replace('[','').replace(']','').replace('(','').replace(')','').replace('+','')+".stl"
                opt=em.createSTLExportOptions(b, fn)
                opt.meshRefinement=adsk.fusion.MeshRefinementSettings.MeshRefinementHigh
                em.execute(opt)
                print("  exported", fn)
