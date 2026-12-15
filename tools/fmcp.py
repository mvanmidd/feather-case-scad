"""Minimal client for the Fusion 360 MCP server at 127.0.0.1:27182 (streamable HTTP).
usage: python3 fmcp.py tools/list   |   python3 fmcp.py tool NAME JSON_ARGS_or_@file
"""
import json, sys, urllib.request, os
URL="http://127.0.0.1:27182/mcp"
import tempfile
SF=os.path.join(tempfile.gettempdir(),"fusion_mcp_session")
def post(body, sid=None):
    h={"Host":"127.0.0.1:27182","Content-Type":"application/json","Accept":"application/json, text/event-stream"}
    if sid: h["Mcp-Session-Id"]=sid
    r=urllib.request.urlopen(urllib.request.Request(URL,data=json.dumps(body).encode(),headers=h),timeout=300)
    return r.headers.get("Mcp-Session-Id"), r.read().decode()
def session():
    if os.path.exists(SF): return open(SF).read().strip()
    sid,_=post({"jsonrpc":"2.0","id":1,"method":"initialize","params":{"protocolVersion":"2025-03-26","capabilities":{},"clientInfo":{"name":"cli","version":"1"}}})
    post({"jsonrpc":"2.0","method":"notifications/initialized"},sid)
    open(SF,"w").write(sid); return sid
def call(method, params):
    _,b=post({"jsonrpc":"2.0","id":2,"method":method,"params":params},session())
    return json.loads(b)
if __name__=="__main__":
    m=sys.argv[1]; p=json.loads(sys.argv[2]) if len(sys.argv)>2 else {}
    if m=="tool":  # tool NAME ARGSJSON  (args may be @file)
        a=sys.argv[3] if len(sys.argv)>3 else "{}"
        if a.startswith("@"): a=open(a[1:]).read()
        d=call("tools/call",{"name":sys.argv[2],"arguments":json.loads(a)})
        if "result" in d:
            for c in d["result"].get("content",[]):
                print(c.get("text",c))
        else: print(json.dumps(d))
    else:
        print(json.dumps(call(m,p)))
