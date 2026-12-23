import json,sys,itertools; sys.path.insert(0,'.')
from us_eval import d,R
from analyze import covered, optimize, words, stem
S=json.load(open('serp/all.json')); KID='6762843003'
G="good";M="mixed";W="wrong"
J={ # intent from the US top 10 (2026-12-21)
'journal':G,'planner':G,'focus':W,'diary':G,'daily planner':G,'goal tracker':M,'vision board':M,'goals':G,'goal':W,
'life reset':M,'plan':W,'reflect':W,'weekly planner':G,'planning':W,'self improvement':M,'daily journal':G,
'discipline':M,'milestone tracker':W,'journal prompts':G,'stay focused':W,'accountability':M,'startup':W,
'ai coach':W,'reflection app':G,'reflection':G,'mindset':M,'day planner':G,'diary with lock':G,'private journal':G,
'life planner':G,'progress tracker':M,'kaizen':W,'diary planner':G,'life organizer':M,'personal coach':W,
'writing prompts':M,'2027 planner':G,'stoicism':M,'ai planner':G,'ai journal':G,'accountability partner':W,
'journal planner':G,'life tracker':M,'entrepreneur':W,'life coach':M,'daily log':M,'writing journal':M,
'goal setting':G,'business planner':W,'consistency tracker':M,'lessons':W,'secret diary':M,'goal planner':G,
'daily tasks':M,'check in app':W,'productivity planner':G,'self growth':G,'diary with password':M,
'resolution tracker':G,'daily habits':W,'planning app':G,'dear diary':M,'yearly planner':G,'intentions':G,
'self reflection':G,'daily questions':G,'goals tracker':G,'journal app':G,'accountability app':M,'diary app':G,
'week planner':G,'okr':M,'life goals':G,'stoic journal':G,'12 week year':G,'achievement tracker':G,
'day organizer':M,'guided journal':G,'growth tracker':W,'thought journal':M,'morning pages':M,'smart planner':M,
'deep focus':W,'writing tracker':W,'planner and journal':G,'weekly goals':G,'personal growth':G,'deep work':W,
'simple planner':G,'weekly schedule':W,'ai life coach':G,'weekly to do list':M,'daily organizer':M,'daily review':G,
'daily check in':M,'work journal':G,'simple journal':G,'to do planner':M,'focus mode':W,'smart goals':G,
'daily to do':M,'daily progress':G,'notebook planner':M,'personal planner':G,'planner 2027':G,'self discipline':M,
'planner notebook':M,'new me':W,
}
def info(k):
    s=S.get(f"us|{k}") or []
    w4=sum(1 for a in s[:4] if (a['ratingCount'] or 0)<100 and a['appStoreId']!=KID)
    w10=sum(1 for a in s[:10] if (a['ratingCount'] or 0)<100 and a['appStoreId']!=KID)
    kp=next((a['ranking'] for a in s if a['appStoreId']==KID),None)
    return w4,w10,kp
ROWS={}
for k,v in d.items():
    if k not in J: continue
    w4,w10,kp=info(k); intent=J[k]; rel=R.get(k) or 0
    t4 = rel>=4 and (intent==G or (intent==M and w4>=2)) and (w4>=1 or (kp and kp<=4))
    t10= (not t4) and rel>=4 and intent in (G,M) and w10>=2
    chance=1 if w4>=2 else 0.7 if w4==1 else 0.3 if t10 else 0
    val=v['popularity']*{G:1,M:.5,W:0}[intent]*chance
    ROWS[k]=dict(pop=v['popularity'],diff=v['difficulty'],rel=rel,intent=intent,weak4=w4,weak10=w10,kin=kp,
                 target='top 4' if t4 else 'top 10' if t10 else '',value=round(val,1))
json.dump(ROWS,open('us_v2_rows.json','w'),indent=1)
FW={'name':1.0,'subtitle':0.85,'keywords':0.6}
def value(f):
    tot=0;hit4=[];hit10=[]
    for k,r in ROWS.items():
        if not r['target']: continue
        c=covered(k,f)
        if not c or c.startswith('partly'): continue
        best=max(FW[x] for x in FW if x in c) if '+' not in c else min(FW[x] for x in c.split('+'))
        # keyword-only coverage weak where top 4 is not very weak
        m=best if r['weak4']>=2 else best*0.8
        tot+=r['value']*m; (hit4 if r['target']=='top 4' else hit10).append(k)
    return tot,hit4,hit10
if __name__=="__main__":
    t=[(k,r) for k,r in ROWS.items() if r['target']]
    t.sort(key=lambda x:-x[1]['value'])
    for k,r in t: print(f"{k:24} {r['target']:6} v{r['value']:5} p{r['pop']} w4={r['weak4']} {r['intent']}")
    print(len([1 for k,r in t if r['target']=='top 4']),"top-4 targets")
