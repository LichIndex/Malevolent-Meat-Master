#!/usr/bin/env python3
"""trucks.py <outdir> name...: a New Truck career, truck by truck."""
import json, csv, sys
out=sys.argv[1]
for n in sys.argv[2:]:
    L=[json.loads(l) for l in open(f'/tmp/car/{out}/{n}.jsonl')]
    R=list(csv.DictReader(open(f'/tmp/car/{out}/{n}.csv')))
    tr=[e for e in L if e['ev']=='truck']; em=[e for e in L if e['ev']=='emporium']
    t0=0; print('==',n,'total hours %.1f'%(int(R[-1]['t'])/3600))
    bounds=[e['t'] for e in tr]
    if not bounds or bounds[-1]<int(R[-1]['t'])-60: bounds.append(int(R[-1]['t']))
    for i,t1 in enumerate(bounds):
        rows=[r for r in R if t0<int(r['t'])<=t1]
        def first(f):
            for r in rows:
                if f(r): return '%.1f'%((int(r['t'])-t0)/3600)
            return '-'
        fin=[e for e in L if e['ev']=='finished' and t0<e['t']<=t1]
        e=tr[i] if i<len(tr) else None
        print('  truck %d: %.1f h, %d runs, best %s, berries %s%s, tier %s | first boss %s, 5 pieces %s, T5 open %s, exotic %s, finished %s | emporium lines %s'%(
            i+1,(t1-t0)/3600,len(rows),rows[-1]['best'] if rows else '-', e['berries'] if e else '(not sold)', ' early' if e and e.get('early') else '', e['tier'] if e else '-',
            first(lambda r:int(r['bosses'])>0), first(lambda r:int(r['set_worn'])>=5), first(lambda r:int(r['best'])>=22), first(lambda r:int(r['exotic'] or 0)>0 if r['exotic'].isdigit() else r['exotic'] not in ('','0','False','false')),
            '%.1f'%((fin[0]['t']-t0)/3600) if fin else '-', em[i-1]['bought'] if i>0 and i-1<len(em) else 0))
        t0=t1
