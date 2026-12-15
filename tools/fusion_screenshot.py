# usage: python3 tools/fusion_screenshot.py out.png [direction] [w] [h]
# direction: current|front|back|top|bottom|left|right|iso-top-right|... (changes Fusion camera)
import json, sys, os, base64
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import fmcp
a={"queryType":"screenshot","direction":sys.argv[2] if len(sys.argv)>2 else "current","width":int(sys.argv[3]) if len(sys.argv)>3 else 1200,"height":int(sys.argv[4]) if len(sys.argv)>4 else 900,"transparentBackground":False}
d=fmcp.call("tools/call",{"name":"fusion_mcp_read","arguments":a})
for c in d.get("result",{}).get("content",[]):
    if c.get("type")=="image":
        open(sys.argv[1],"wb").write(base64.b64decode(c["data"])); print("saved")
    else:
        t=c.get("text","")
        try:
            j=json.loads(t)
            if "base64Data" in j: open(sys.argv[1],"wb").write(base64.b64decode(j["base64Data"])); print("saved"); continue
        except Exception: pass
        print(t[:500])
if "error" in d: print(d)
