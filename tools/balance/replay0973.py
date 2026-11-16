"""LAB (v0.9.73): the Shoggoth's truck calls, replayed. tools/balance/pilot0973.py truth flies every kit with no truck and
records the run twice a second (hearts, the pile at the truck, the boss); this file replays a rule for starting the truck
over those runs: a rule that says "go" at second t gets home if the pig was still alive 30 s later.
    python3 tools/balance/replay0973.py        # the rules that were compared, one line each
"""
from pathlib import Path
import sys, math
import pandas as pd, numpy as np
D=pd.read_csv(Path(__file__).resolve().parent / 'results' / 'pilot0973_series_runs.csv.gz')
BITE=1.5; TRUCK=30.0
RUNS=[]
for _,r in D.iterrows():
    kit=r['id'].split('__')[1]
    ser=np.array([[float(x) for x in s.split(':')] for s in str(r['boss_series']).split(';') if ':' in s])
    start=0.0 if kit.startswith('M') else 16.0
    RUNS.append(dict(dps=float(r['peak_dps']),kit=kit,bench=kit.split('_')[0],death=float(r['threat']),t_death=float(r['time']),ser=ser,start=start,seed=r['id'].split('__')[2],auto=float(r['auto_at']),model=float(r['model_hold'])))
def loot(th,start): return max(0.0,th-start)**1.3
# columns: 0 t, 1 threat, 2 boss left (-1 none), 3 eta, 4 hp, 5 armor, 6 pile
def simulate(rule, runs=None):
    out=[]
    for r in (runs or RUNS):
        st={'run':r}; res=None; ser=r['ser']
        for row in ser:
            why=rule(st,row)
            if why:
                t=row[0]; alive=ser[-1][0]>=t+TRUCK-0.01 and True
                # alive at t+30: the run's last sample is its death
                alive = (ser[-1][0] - t) >= TRUCK
                res=(alive, row[1]+(1.0 if alive else (ser[-1][0]-t)/30.0), why); break
        if res is None: res=(False,r['death'],'never')
        home,th,why=res
        out.append(dict(kit=r['kit'],seed=r['seed'],bench=r['bench'],home=home,th=th,death=r['death'],gap=r['death']-th,why=why,
                        got=loot(th,r['start'])*(1.0 if home else 0.25),ideal=loot(r['death']-0.2,r['start'])))
    return pd.DataFrame(out)
def report(name,o,full=False):
    g=o.groupby('bench').agg(home=('home','mean'),early=('gap',lambda x:(x>2.5).mean()),got=('got','sum'),ideal=('ideal','sum'))
    print(f"{name:40} home {o.home.mean():.2f} early {(o.gap>2.5).mean():.2f} eff {o.got.sum()/o.ideal.sum():.3f} | "+"  ".join(f"{b}: h{row.home:.2f} e{row.early:.2f} f{row.got/row.ideal:.2f}" for b,row in g.iterrows()))
    if full: print(o.groupby(['why','home']).size().unstack(fill_value=0).to_string())
    return o.got.sum()/o.ideal.sum()
def any_of(*rules):
    def rule(st,row):
        for r in rules:
            w=r(st,row)
            if w: return w
        return None
    return rule
def hurt(k=5):
    return lambda st,row: 'hurt' if row[4]<10 and row[4]<=k else None
def threat_at(margin=2.0, floor=True):
    def rule(st,row):
        r=st['run']; at=max(2.0,r['model']-margin)
        if r['start']>0: at=max(at,r['start']+2.0)
        return 'threat' if row[1]>=at else None
    return rule
def boss_shipped(margin=16.0, safety=1.0, smooth=0.35):
    def rule(st,row):
        t,th,left,eta,hp,ar,pile=row[:7]
        if left<0: st.pop('b',None); return None
        b=st.setdefault('b',dict(pl=left,pt=t,rate=0.0,new=True))
        if b['new']: b['new']=False; return None
        if t-b['pt']>=1.0:
            lost=max(0.0,b['pl']-left)/(t-b['pt'])
            b['rate']=lost if b['rate']<=0 else b['rate']+(lost-b['rate'])*smooth
            b['pl']=left; b['pt']=t
        if b['rate']<=0: return None
        pig=eta+math.ceil(hp+ar)*BITE
        return 'boss' if (left/b['rate']>pig*safety and pig<=TRUCK+margin) else None
    return rule

def crowd(W=10.0, margin=8.0, min_loss=2.0, boss_too=True):
    def rule(st,row):
        t,th,left,eta,hp,ar,pile=row[:7]
        h=st.setdefault('h',[])
        h.append((t,hp+ar))
        while h and h[0][0]<t-W: h.pop(0)
        if left>=0 and not boss_too: return None
        lost=h[0][1]-(hp+ar)
        if lost<min_loss: return None
        rate=lost/max(0.5,t-h[0][0])
        return 'crowd' if (hp+ar)/rate<=TRUCK+margin else None
    return rule
def boss2(margin=8.0, safety=1.0, est='ema', smooth=0.35, win=6.0, occ=False, min_burn=0.0, prior=0.0):
    def rule(st,row):
        t,th,left,eta,hp,ar,pile=row[:7]
        if left<0:
            if 'b' in st:
                b=st.pop('b')
                if b.get('t_hit') is not None and b['last_left']<=0.02: st['R_prev']=1.0/max(1.0,b['last_t']-b['t_hit'])   # share of a boss a second, as the last one went
            return None
        b=st.setdefault('b',dict(pl=left,pt=t,rate=0.0,new=True,t_hit=None,hist=[],last_left=left,last_t=t))
        b['last_left']=left; b['last_t']=t
        if b['new']: b['new']=False; return None
        if b['t_hit'] is None and left<0.9995: b['t_hit']=t
        b['hist'].append((t,left))
        while b['hist'] and b['hist'][0][0]<t-win: b['hist'].pop(0)
        if t-b['pt']>=1.0:
            lost=max(0.0,b['pl']-left)/(t-b['pt'])
            b['rate']=lost if b['rate']<=0 else b['rate']+(lost-b['rate'])*smooth
            b['pl']=left; b['pt']=t
        hearts=math.ceil(hp+ar)
        pig=eta+hearts*BITE
        if occ and pile>0: pig=min(pig, hearts*BITE+eta*0.5)
        if pig>TRUCK+margin: return None
        if est=='ema': rate=b['rate']
        elif est=='avg': rate=(1-left)/max(1.0,t-b['t_hit']) if b['t_hit'] is not None else 0.0
        elif est=='win': rate=max(0.0,b['hist'][0][1]-left)/max(1.0,t-b['hist'][0][0])
        elif est=='max': rate=max(b['rate'],(1-left)/max(1.0,t-b['t_hit']) if b['t_hit'] is not None else 0.0, max(0.0,b['hist'][0][1]-left)/max(1.0,t-b['hist'][0][0]))
        if rate<=0:
            if prior>0 and 'R_prev' in st: rate=st['R_prev']*prior
            elif min_burn<0: return 'boss'          # at the deadline with nothing burned off it: go
            else: return None
        return 'boss' if left/rate>pig*safety else None
    return rule

def hearts_at(H, only_noboss=False):
    def rule(st,row):
        t,th,left,eta,hp,ar,pile=row[:7]
        m=st.setdefault('mx',hp+ar); st['mx']=max(m,hp+ar)
        if only_noboss and left>=0: return None
        return 'hearts' if hp+ar<=st['mx']-H else None
    return rule
def fight_outcomes(r):
    """for each sample index in a boss fight: does the pig outlive this boss? (the boss's share goes back to -1 while the run goes on)"""
    s=r['ser']; n=len(s); out=np.zeros(n,bool); i=n-1; alive_after=False
    # walk back: a fight is a maximal stretch of left>=0
    k=n-1
    while k>=0:
        if s[k][2]>=0:
            e=k
            while k>=0 and s[k][2]>=0: k-=1
            won = e<n-1          # the run went on after it
            out[k+1:e+1]=won
        else: k-=1
    return out
def boss_oracle(margin=16.0):
    def rule(st,row):
        t,th,left,eta,hp,ar,pile=row[:7]
        r=st['run']
        if 'won' not in st: st['won']=fight_outcomes(r); st['i']=-1
        st['i']+=1
        if left<0: return None
        pig=eta+math.ceil(hp+ar)*BITE
        return 'boss' if (pig<=TRUCK+margin and not st['won'][st['i']]) else None
    return rule

def fights_of(r):
    """[(i0, i1, won)] sample ranges of each boss fight"""
    s=r['ser']; out=[]; k=0; n=len(s)
    while k<n:
        if s[k][2]>=0:
            a=k
            while k<n and s[k][2]>=0: k+=1
            out.append((a,k-1,k<n))
        else: k+=1
    return out
POOLS={}
for _,rr in D.iterrows():
    POOLS[rr['id'].split('__')[1]+'|'+rr['id'].split('__')[2]]=[(float(f.split(':')[1]),float(f.split(':')[8])) for f in str(rr['boss_fights']).split('|') if ':' in f]
def dataset(margin):
    rows=[]
    for r in RUNS:
        s=r['ser']; prev=None; pl=POOLS[r['kit']+'|'+r['seed']]
        for fi,(a,b,won) in enumerate(fights_of(r)):
            pools,eff=pl[fi] if fi<len(pl) else (np.nan,np.nan)
            t_hit=None; dec=None
            for k in range(a,b+1):
                t,th,left,eta,hp,ar,pile=s[k][:7]
                if t_hit is None and left<0.9995: t_hit=t
                if eta+math.ceil(hp+ar)*BITE<=TRUCK+margin: dec=k; break
            dur=s[b][0]-(t_hit if t_hit is not None else s[b][0])
            if dec is not None:
                t,th,left,eta,hp,ar,pile=s[dec][:7]; effl=s[dec][7]
                burn=(t-t_hit) if t_hit is not None else 0.0
                w=s[max(a,dec-10):dec+1]       # the last 5 s
                rate5=max(0.0,w[0][2]-left)/max(0.5,t-w[0][0])
                rows.append(dict(eff=eff,effl=effl,dps=r['dps'],prev_eff=(prev['eff']/max(1.0,prev['dur'])) if prev else np.nan,kit=r['kit'],bench=r['bench'],fi=fi,won=int(won),left=left,eta=eta,hearts=hp+ar,hp=hp,pile=pile,burn=burn,avg=(1-left)/max(1.0,burn) if burn>0 else 0.0,rate5=rate5,
                                 pools=pools,prev_rate=(prev['pools']/max(1.0,prev['dur'])) if prev else np.nan,prev_won=prev['won'] if prev else np.nan,
                                 pig=eta+math.ceil(hp+ar)*BITE,threat=th,hearts_end=s[b][4]+s[b][5]))
            if t_hit is not None and won: prev=dict(pools=pools,dur=dur,won=1,eff=eff)
    return pd.DataFrame(rows)

# per run: its fights as (eff, hit, end, won, left_end) from the boss_fights column
FLOG={}
for _,rr in D.iterrows():
    k=rr['id'].split('__')[1]+'|'+rr['id'].split('__')[2]
    FLOG[k]=[dict(eff=float(f.split(':')[8]),hit=float(f.split(':')[2]),end=float(f.split(':')[4]),won=int(f.split(':')[5]),left=float(f.split(':')[6])) for f in str(rr['boss_fights']).split('|') if ':' in f]
def fight_rate(f, r_end_effl=None):
    if f['hit']<0: return None
    dur=f['end']-f['hit']
    if dur<3.0: return None
    return f['eff']*(1.0-(0.0 if f['won'] else f['left']))/dur      # (lost fights: by the share of pools, near enough)
def memory_for(kit, seed, wins_only=True):
    v=[]
    for k,fl in FLOG.items():
        kk,ss=k.split('|')
        if kk!=kit or ss==seed: continue
        for f in fl:
            if wins_only and not f['won']: continue
            x=fight_rate(f)
            if x: v.append(x)
    return float(np.median(v)) if v else None
def boss3(margin=16.0, safety=0.6, use_mem=True, use_prev=True, lost_too=False, fallback=True, agg='last', fb_margin=16.0):
    fb=boss_shipped(fb_margin)
    def rule(st,row):
        t,th,left,eta,hp,ar,pile=row[:7]; effl=row[7]
        r=st['run']
        if 'fi' not in st:
            st['fi']=-1; st['in']=False; st['rates']=[]; st['mem']=memory_for(r['kit'],r['seed']) if use_mem else None; st['fl']=FLOG[r['kit']+'|'+r['seed']]
        if left<0:
            if st['in']:
                st['in']=False
                f=st['fl'][st['fi']] if st['fi']<len(st['fl']) else None
                if f and (f['won'] or lost_too):
                    x=fight_rate(f)
                    if x: st['rates'].append(x)
            fb(st,row); return None
        if not st['in']: st['in']=True; st['fi']+=1
        R=None
        if use_prev and st['rates']: R=st['rates'][-1] if agg=='last' else (max(st['rates']) if agg=='max' else float(np.mean(st['rates'])))
        if R is None and st['mem']: R=st['mem']
        if R is None:
            return fb(st,row) if fallback else None
        fb(st,row)
        pig=eta+math.ceil(hp+ar)*BITE
        if pig>TRUCK+margin: return None
        f=st['fl'][st['fi']] if st['fi']<len(st['fl']) else None
        if f is None: return None
        need=f['eff']*effl/R
        return 'boss' if need>pig*safety else None
    return rule

def hp_lost(k=1, only_noboss=True):
    def rule(st,row):
        t,th,left,eta,hp,ar,pile=row[:7]
        m=st.setdefault('hpmx',hp); st['hpmx']=max(m,hp)
        if only_noboss and left>=0: return None
        return 'hp' if hp<=st['hpmx']-k else None
    return rule
def crowd2(W=10.0, margin=8.0, min_loss=2.0):
    """no boss on the field: hearts lost over the last W s give a rate; go when what is left lasts no longer than the truck takes plus margin"""
    def rule(st,row):
        t,th,left,eta,hp,ar,pile=row[:7]
        h=st.setdefault('h2',[])
        if left>=0: h.clear(); return None
        # hearts lost in the window, counting every loss (armor grows back in between)
        prev=st.get('ph',hp+ar); st['ph']=hp+ar
        if hp+ar<prev: h.append((t,prev-(hp+ar)))
        while h and h[0][0]<t-W: h.pop(0)
        lost=sum(x[1] for x in h)
        if lost<min_loss: return None
        return 'crowd' if (hp+ar)/(lost/W)<=TRUCK+margin else None
    return rule


if __name__ == "__main__":
    H = hearts_at(3, True)
    report('never leave', simulate(lambda st, row: None))
    report('v0.9.72: 5 HP + boss (16 s) + AUTO', simulate(any_of(hurt(5), boss_shipped(16), threat_at(2))))
    report('v0.9.72 without AUTO\'s threat', simulate(any_of(hurt(5), boss_shipped(16))))
    report('boss (16 s) + 3 hearts down', simulate(any_of(boss_shipped(16), H)))
    report('boss that knows the outcome + 3 down', simulate(any_of(boss_oracle(16), H)))
    report('v0.9.73 cold (no memory)', simulate(any_of(boss3(14, 0.6, use_mem=False, fb_margin=14), H)))
    report('v0.9.73 warm (remembers the build)', simulate(any_of(boss3(14, 0.6, fb_margin=14), H)))
    for hh in (2, 4, 6):
        report(f'warm, {hh} hearts down', simulate(any_of(boss3(14, 0.6, fb_margin=14), hearts_at(hh, True))))
    for sf in (0.45, 0.8, 1.0):
        report(f'warm, {int(sf * 100)}% of the pig\'s time', simulate(any_of(boss3(14, sf, fb_margin=14), H)))
    report('leave 31 s before it dies (the best there is)', simulate(lambda st, row: 'oracle' if st['run']['ser'][-1][0] - row[0] <= TRUCK + 1.0 else None))
