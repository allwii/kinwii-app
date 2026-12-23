import json,glob,sys,os,time,threading
from concurrent.futures import ThreadPoolExecutor
sys.path.insert(0,'.')
import astro_lib, urllib.request
from us_eval import d,R
jobs=[]
for k,v in d.items():
    if (R.get(k) or 0)>=4 and v['popularity']>=10: jobs.append(('us',k))
for f in glob.glob('pack/*.json'):
    p=json.load(open(f))
    for r in p['rows']:
        if (r.get('relevance') or 0)>=4 and r['pop']>=10: jobs.append((p['store'],r['keyword']))
jobs=sorted(set(jobs))
OUT='serp/all.json'
out=json.load(open(OUT)) if os.path.exists(OUT) else {}
todo=[j for j in jobs if not out.get(f"{j[0]}|{j[1]}")]
print(len(jobs),"todo",len(todo),flush=True)
lock=threading.Lock()
def new():
    while True:
        try: return astro_lib.Astro()
        except Exception as e: print("init fail",e,flush=True); time.sleep(5)
def work(chunk):
    a=new()
    for i,(st,k) in enumerate(chunk):
        key=f"{st}|{k}"; val=None
        for t in range(3):
            try:
                r=json.loads(a.call('search_app_store',{'keyword':k,'store':st}))
                val=[{x:ap.get(x) for x in ('ranking','name','subtitle','ratingCount','averageRating','genre','appStoreId')} for ap in r.get('apps',[])[:10]]
                time.sleep(1.5)
                if val: break
                time.sleep(10)
            except Exception as e:
                val=f"ERR {e}"; time.sleep(3); a=new()
        with lock:
            out[key]=val
            if len(out)%20==0:
                json.dump(out,open(OUT,'w'),ensure_ascii=False); print("saved",len(out),flush=True)
chunks=[todo]
with ThreadPoolExecutor(1) as ex: list(ex.map(work,chunks))
json.dump(out,open(OUT,'w'),ensure_ascii=False)
print("done",len(out),sum(1 for v in out.values() if isinstance(v,str)),flush=True)
