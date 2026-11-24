#!/usr/bin/env python3
"""size.py <outdir> name...: what release 2's numbers are sized from.
B6: commons in over the first hours; D2: the home's material and trophies held when a tier opened;
D3: favor held and what it would buy; D1: Sprinkles spent on tempers by hour; the kit's steps."""
import json, csv, sys, os
out = sys.argv[1]; names = sys.argv[2:]
def load(n):
    L = [json.loads(l) for l in open(f'/tmp/car/{out}/{n}.jsonl')]
    R = list(csv.DictReader(open(f'/tmp/car/{out}/{n}.csv')))
    return L, R
def first_t(R, f):
    for r in R:
        if f(r): return int(r['t'])/3600
    return None
for n in names:
    L, R = load(n)
    led = [e for e in L if e['ev'] == 'ledger']
    print('=====', n, 'runs', len(R), 'hours %.1f' % (int(R[-1]['t'])/3600))
    # B6
    for e in led[1:4]:
        s = ' '.join('%s in %d out %d capped %d' % (k, sum(e[k]['in'].values()), sum(e[k]['out'].values()), e[k]['capped']) for k in ['scrap','bits','chem'])
        print('  commons by %.1f h: %s' % (e['t']/3600, s))
    # chem held min over hours 1-4
    ch = [int(r['chem']) for r in R if 3600 <= int(r['t']) <= 4*3600]
    bi = [int(r['bits']) for r in R if 3600 <= int(r['t']) <= 4*3600]
    if ch: print('  hours 1-4: chem held min %d median %d; bits min %d median %d' % (min(ch), sorted(ch)[len(ch)//2], min(bi), sorted(bi)[len(bi)//2]))
    # tiers
    t = {}
    for g in (6, 12, 16, 22, 24):
        t[g] = first_t(R, lambda r: int(r['best']) >= g)
    print('  best threat reached:', ' '.join('%d at %s' % (g, ('%.1f' % v) if v is not None else '-') for g, v in t.items()))
    for e in L:
        if e['ev'] in ('tier', 'keystone', 'exotic', 'finished'):
            print('   %s %s at %.1f h (best %d)' % (e['ev'], e.get('every slot at', ''), e['t']/3600, e['best']))
    # tempers / cash out by 2h
    prev = {}
    print('  cash out by ledger (k): hour: temper | forge up | set+craft | stills | buildings | exotic')
    for e in led[1:]:
        o = e['cash']['out']
        def g(pfx): return sum(v for k, v in o.items() if k.startswith(pfx))
        row = [g('tempering'), g('refine: forge'), g('crafting'), g('stills'), g('building'), g('exotic')]
        print('   %5.1f: %s | cash in %d' % (e['t']/3600, ' | '.join('%7d' % (x/1) for x in row), sum(e['cash']['in'].values())))
    # named held of place/trophy at ledgers
    for e in led[1:]:
        h = e['named_held']
        pl = {k[4:]: v for k, v in h.items() if k.startswith('plc_')}
        tr = {k[4:]: v for k, v in h.items() if k.startswith('tro_')}
        top = sorted(pl, key=lambda k: -pl[k])[:3]
        print('   %5.1f h best %2d: %s' % (e['t']/3600, e['best'], '; '.join('%s plc %d tro %d' % (k, pl[k], tr.get(k, 0)) for k in top)))
    # favor at saves
    for sfx in ('.h8.json', '.h16.json', ''):
        p = f'/tmp/car/{out}/{n}.json{sfx}'
        if os.path.exists(p):
            d = json.load(open(p))
            fv = {k: round(v) for k, v in d.get('favor', {}).items() if v >= 1}
            print('   favor', sfx or 'end', dict(sorted(fv.items(), key=lambda kv: -kv[1])[:5]))
    # longest gap with no kit change (tier_mean, q_mean, set_worn, key, exotic, klevel if there)
    last = None; lt = 0; gaps = []
    for r in R:
        sig = (r['tier_mean'], r['q_mean'], r['set_worn'], r['key'], r['exotic'], r.get('klevel', ''))
        tt = int(r['t'])/3600
        if sig != last:
            if last is not None: gaps.append((tt - lt, lt, tt))
            last = sig; lt = tt
    gaps.append((int(R[-1]['t'])/3600 - lt, lt, int(R[-1]['t'])/3600))
    gaps.sort(reverse=True)
    print('  longest stretches with no change to the kit:', '; '.join('%.1f h (%.1f to %.1f)' % g for g in gaps[:4]))
