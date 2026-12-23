import json, urllib.request
URL="http://127.0.0.1:8089/mcp"
H={"Content-Type":"application/json","Accept":"application/json, text/event-stream","MCP-Protocol-Version":"2025-06-18"}
class Astro:
    def __init__(s):
        s.sid=None; s.sid,_=s._post({"jsonrpc":"2.0","id":1,"method":"initialize","params":{"protocolVersion":"2025-06-18","capabilities":{},"clientInfo":{"name":"kinwii-aso","version":"1"}}})
        s._post({"jsonrpc":"2.0","method":"notifications/initialized"}); s.n=2
    def _post(s,b):
        h=dict(H)
        if s.sid: h["Mcp-Session-Id"]=s.sid
        r=urllib.request.urlopen(urllib.request.Request(URL,data=json.dumps(b).encode(),headers=h,method="POST"),timeout=90)
        raw=r.read().decode(); return r.headers.get("Mcp-Session-Id") or s.sid,(json.loads(raw) if raw.strip() else None)
    def call(s,name,args):
        s.n+=1; _,r=s._post({"jsonrpc":"2.0","id":s.n,"method":"tools/call","params":{"name":name,"arguments":args}})
        if "error" in r: raise RuntimeError(r["error"])
        return "".join(c.get("text","") for c in r["result"]["content"])
