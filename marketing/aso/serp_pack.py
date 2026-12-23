"""Join SERP top-10 into each locale's pack: pack2/<locale>.json. Rows get weak4 (top-4 apps with <100 ratings),
kinwii_pos, and serp (top 10 as compact strings) for phrases that were searched (relevance>=4, pop>=10)."""
import json,glob,os,sys
sys.path.insert(0,'.')
S=json.load(open('serp/all.json'))
KID='6762843003'
def summ(lst):
    if not isinstance(lst,list): return None
    top=[f"{a['ranking']}. {a['name']} | {a.get('subtitle') or ''} | {a['ratingCount']} ratings | {a['genre']}" for a in lst[:10]]
    weak4=sum(1 for a in lst[:4] if (a['ratingCount'] or 0)<100 and a['appStoreId']!=KID)
    pos=next((a['ranking'] for a in lst if a['appStoreId']==KID),None)
    return {"weak4":weak4,"kinwii_pos":pos,"min4":min([(a['ratingCount'] or 0) for a in lst[:4]] or [0]),"serp":top}
os.makedirs('pack2',exist_ok=True)
for f in glob.glob('pack/*.json'):
    p=json.load(open(f))
    for r in p['rows']:
        s=summ(S.get(f"{p['store']}|{r['keyword']}"))
        if s: r.update(s)
    json.dump(p,open('pack2/'+os.path.basename(f),'w'),ensure_ascii=False,indent=1)
print("ok")
