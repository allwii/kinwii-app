import json,sys; sys.path.insert(0,'.')
from analyze import covered
S=json.load(open('serp/all.json')); KID='6762843003'
def weak(st,k):
    s=S.get(f"{st}|{k}") or []
    return (sum(1 for a in s[:4] if (a['ratingCount'] or 0)<100 and a['appStoreId']!=KID),
            sum(1 for a in s[:10] if (a['ratingCount'] or 0)<100 and a['appStoreId']!=KID))
def targets(loc):
    pk=json.load(open(f'pack2/{loc}.json')); p=json.load(open(f'prop2/{loc}.json')); J=p.get('judgments',{})
    out=[]
    for r in pk['rows']:
        j=J.get(r['keyword']); 
        if not j or r['relevance']<4: continue
        w4,w10=weak(pk['store'],r['keyword']); it=j['intent']
        t4=(it=='good' or (it=='mixed' and w4>=2)) and (w4>=1 or (r.get('kinwii_pos') or 99)<=4)
        t10=(not t4) and it in('good','mixed') and w10>=2
        ch=1 if w4>=2 else .7 if w4==1 else .3 if t10 else 0
        v=r['pop']*ch*{'good':1,'mixed':.5}.get(it,0)
        if v>0: out.append((r['keyword'],v))
    return out
def val(T,f): return sum(v for k,v in T if (c:=covered(k,f)) and not c.startswith('partly'))
B=lambda s: len(s.encode())
for loc in sys.argv[1:]:
    p=json.load(open(f'prop2/{loc}.json')); P=dict(p['proposal']); T=targets(loc)
    terms=P['keywords'].split(','); v0=val(T,P); dropped=[]
    while B(','.join(terms))>100:
        best=None
        for t in terms:
            rest=[x for x in terms if x!=t]; f=dict(P,keywords=','.join(rest))
            loss=v0-val(T,f) if not dropped else val(T,dict(P,keywords=','.join(terms)))-val(T,f)
            r=(loss/B(t), -B(t))
            if best is None or r<best[0]: best=(r,t)
        terms.remove(best[1]); dropped.append(best[1])
    P['keywords']=','.join(terms)
    print(f"{loc}: {B(P['keywords'])}B value {v0:.0f}→{val(T,P):.0f} dropped {dropped}")
    p['proposal']=P; p.setdefault('dropped',[]).extend({"word":w,"why":"keyword field is 100 bytes; least value per byte"} for w in dropped)
    json.dump(p,open(f'prop2/{loc}.json','w'),ensure_ascii=False,indent=1)
