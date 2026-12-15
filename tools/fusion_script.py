# usage: python3 tools/fusion_script.py script.py  -> runs a READ-ONLY Python script inside Fusion
# (script must define run(_context: str); print() output is returned)
import json, sys, os
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import fmcp
src=open(sys.argv[1]).read()
d=fmcp.call("tools/call",{"name":"fusion_mcp_execute","arguments":{"featureType":"script","object":{"readOnly":True,"script":src}}})
if "result" in d:
    for c in d["result"].get("content",[]): print(c.get("text",c))
else: print(json.dumps(d))
