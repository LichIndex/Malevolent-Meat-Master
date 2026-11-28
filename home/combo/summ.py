import csv, collections, json
R=list(csv.DictReader(open('/tmp/combo/combos.csv')))
C=json.load(open('/tmp/combo/combo.json'))
sets=sorted({r['Set'] for r in R}); keys=sorted({r['Keystone'] for r in R})
T=lambda r: r['Status'].startswith('Tested')
NOW=lambda r: r['Status']=="Tested on today's rules"
# set x keystone: exotics tested (any version) / 42, and today's
m=[["Set \\ Keystone"]+keys+["Total tested (of 294)"]]
for s in sets:
    row=[s]; tot=0
    for k in keys:
        rs=[r for r in R if r['Set']==s and r['Keystone']==k]
        n=sum(T(r) for r in rs); nn=sum(NOW(r) for r in rs); tot+=n
        flown=any(r['Set + keystone flown (any exotic)'] for r in rs)
        row.append(f"{n} ({nn} today)" if n else ("set+key only" if flown else "-"))
    row.append(tot); m.append(row)
csv.writer(open('/tmp/combo/set_key.csv','w',newline='')).writerows(m)
# by exotic
e=[["Exotic","Rule","Fuel","Slot","Combos tested (of 108)","On today's rules","In a current ad","Sets it has flown with"]]
ex=sorted({(r['Exotic'],r['Exotic rule'],r['Exotic fuel'],r['Exotic slot']) for r in R}, key=lambda t:(t[2],t[3]))
for x in ex:
    rs=[r for r in R if r['Exotic']==x[0]]
    e.append(list(x)+[sum(T(r) for r in rs), sum(NOW(r) for r in rs), "; ".join(sorted({r['In a current ad'] for r in rs if r['In a current ad']})), ", ".join(sorted({r['Set'] for r in rs if T(r)}))])
csv.writer(open('/tmp/combo/by_exotic.csv','w',newline='')).writerows(e)
# set x exotic fuel: fuels used in tests
f=[["Set","Fuels its tests loaded","Exotic fuels tested with it","Exotic fuels never tested with it","Keystones never tested with it"]]
fuels=sorted(C['fuels'].values())
for s in sets:
    rs=[r for r in R if r['Set']==s and T(r)]
    used=collections.Counter(fu for r in rs for fu in r['Fuels used'].split(', ') if fu)
    exf=sorted({r['Exotic fuel'] for r in rs})
    kn=sorted(set(keys)-{r['Keystone'] for r in rs})
    f.append([s, ", ".join(u for u,_ in used.most_common()), ", ".join(exf), ", ".join(sorted(set(fuels)-set(exf))) or "none", ", ".join(kn) or "none"])
csv.writer(open('/tmp/combo/by_set.csv','w',newline='')).writerows(f)
print(len(m),len(e),len(f))
n_ex_never=sum(1 for row in e[1:] if row[4]==0); n_ex_now=sum(1 for row in e[1:] if row[5]==0)
print("exotics never in any tested combo:",n_ex_never,"never on today's rules:",n_ex_now)
print("set x key cells untested:",sum(1 for row in m[1:] for c in row[1:-1] if c=='-'), "of", len(sets)*len(keys))
print("sets x keys with something today:",sum(1 for row in m[1:] for c in row[1:-1] if 'today)' in str(c) and not '(0 today)' in str(c)))
for row in f[1:]: print(row[0],'|',row[3],'|',row[4])
