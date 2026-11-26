import sys, json; sys.path.insert(0,'/home/claude/mmm_lab/tools/balance')
import score0986 as S
import pandas as pd
SIX=(601,602,603,604,605,606)
S.run("t4lab", [S.job("t4", a, s, tier=4) for a in S.ads().values() for s in SIX])
d=S.load("t4lab"); t4=d.groupby("ad")["threat"].mean()
b=pd.concat([S.load("base"),S.load("base2")],ignore_index=True).groupby("ad")["threat"].mean()
out={a:{"lab":round(float(t4[a]),1),"lab5":round(float(b[a]),1),"was":[S.ads()[a].get("lab"),S.ads()[a].get("lab5")]} for a in b.index}
json.dump(out,open('/tmp/lab_figs.json','w'),indent=1)
print("T4 mean %.1f T5 mean %.1f"%(t4.mean(),b.mean()))
