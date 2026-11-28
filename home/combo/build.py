"""Every full build (five pieces of one set, a keystone, an exotic) and what has been flown or shown of it."""
import csv, glob, json, os, re, collections, hashlib
csv.field_size_limit(10**9)
ROOT = "/home/claude/mmm2"
C = json.load(open("/tmp/combo/combo.json"))
SETS, KEYS, EXOS, FUELS = C["sets"], C["keystones"], C["exotics"], C["fuels"]
WORD2FUEL = {v[0]: k for k, v in C["fuel_words"].items()}
KEEP = C["keep_rank"]
KEYNAME2ID = {v["name"].lower(): k for k, v in KEYS.items()}
SHORT = {f: FUELS[f] for f in FUELS}

def cur_exo(x):
    m = re.fullmatch(r"exo_([a-z]+)_([a-z]+)_(\d)", x or "")
    if not m or m.group(1) not in WORD2FUEL or m.group(2) not in KEEP:
        return ""
    e = "exo_%s_%s_%d" % (m.group(1), m.group(2), int(KEEP[m.group(2)]))
    return e if e in EXOS else ""

def fuels_of(txt):
    out = []
    for w in re.findall(r"[a-z]+", (txt or "").lower()):
        f = WORD2FUEL.get(w) or ("fuel_" + w if "fuel_" + w in FUELS else None)
        if f and f not in out:
            out.append(f)
    return out

# ---------------------------------------------------------------- the ads, by version
def ad_tables():
    t = {}
    sd = os.path.join(ROOT, "tools/showroom")
    for f in sorted(glob.glob(sd + "/builds09*.json")):
        v = int(re.search(r"builds09(\d\d)", f).group(1))
        t[v] = {a["id"]: {"set": a.get("set", ""), "key": (a.get("key") or ["", ""])[1], "exo": cur_exo((a.get("exo") or [""])[0]), "fuels": a.get("fuels", [])} for a in json.load(open(f))}
    pool = json.load(open(sd + "/pool_v089.json"))
    exo24 = json.load(open(sd + "/ad_exo_e0924.json"))
    st34 = json.load(open(sd + "/ads0934_state.json"))["builds"]
    t[24] = {k: {"set": a.get("set", ""), "key": (a.get("key") or ["", ""])[1], "exo": cur_exo(exo24.get(k, {}).get("exotic", "")), "fuels": a.get("fuels", [])} for k, a in pool.items()}
    t[34] = {k: {"set": a.get("set", ""), "key": (a.get("key") or ["", ""])[1], "exo": cur_exo(exo24.get(k, {}).get("exotic", "")), "fuels": a.get("fuels", [])} for k, a in st34.items()}
    return t
ADT = ad_tables()
ALL_AD_IDS = sorted({k for v in ADT.values() for k in v}, key=len, reverse=True)

def ad_at(ad, ver):
    vs = sorted(v for v in ADT if ad in ADT[v])
    if not vs:
        return None
    best = [v for v in vs if ver is not None and v <= ver]
    return ADT[best[-1] if best else vs[0]][ad]

# ---------------------------------------------------------------- the current ads
cur_ads = {}
for a in json.load(open("/tmp/combo/ads.json"))["ads"]:
    x = cur_exo((a.get("upgrade") or {}).get("exotic", ""))
    cur_ads[(a["set"], a["key"][1], x)] = cur_ads.get((a["set"], a["key"][1], x), []) + [(a["product"], a["id"], a["fuels"])]
past_ads = collections.defaultdict(set)
for v, tab in ADT.items():
    for k, a in tab.items():
        if a["set"] in SETS and a["key"] in KEYS and a["exo"]:
            past_ads[(a["set"], a["key"], a["exo"])].add("v0.9.%02d" % v if v >= 10 else "v0.9.%d" % v)

# ---------------------------------------------------------------- lab flights
def version_of(fname):
    b = os.path.basename(fname)
    m = re.search(r"(?:^|_)[a-z]*09(\d\d)", b)
    if m:
        return int(m.group(1))
    if re.search(r"(?:^|_)[a-z]08\d", b):
        return 0
    return None

lab = collections.defaultdict(lambda: {"n": 0, "vers": set(), "fuels": collections.Counter(), "files": set(), "inferred": 0})
lab_sk = collections.defaultdict(lambda: {"n": 0, "vers": set()})    # set+key with exotic unknown
seen_files = set()
skipped = collections.Counter()
for f in sorted(glob.glob(ROOT + "/tools/balance/results/*.csv") + glob.glob(ROOT + "/tools/balance/results/archive/*.csv")):
    h = hashlib.md5(open(f, "rb").read()).hexdigest()
    if h in seen_files:
        continue
    seen_files.add(h)
    ver = version_of(f)
    with open(f) as fh:
        r = csv.DictReader(fh)
        if not r.fieldnames or not {"sets", "lanes", "fuels"} <= set(r.fieldnames):
            continue
        for x in r:
            sets = {}
            for s in re.findall(r"([a-z_]+):(\d+)", x.get("sets") or ""):
                sets[s[0]] = int(s[1])
            full = [s for s, n in sets.items() if n >= 5 and s in SETS]
            if not full:
                skipped["no five-piece set"] += 1
                continue
            keys = [KEYNAME2ID[l.strip().lower()] for l in (x.get("lanes") or "").split("|") if l.strip().lower() in KEYNAME2ID]
            if not keys:
                skipped["no keystone"] += 1
                continue
            rid = x.get("id", "")
            label = rid.split("|")[0].lower() if "|" in rid else rid.lower()
            exo, inferred = "", False
            m = re.findall(r"exo_[a-z]+_[a-z]+_\d", rid + " " + str(x.get("exo", "")) + " " + str(x.get("exotic", "")))
            if m:
                exo = cur_exo(m[-1] if "new-" in rid else m[0])
                if "new-" in rid:
                    exo = cur_exo(re.search(r"new-(exo_[a-z]+_[a-z]+_\d)", rid).group(1)) if re.search(r"new-(exo_[a-z]+_[a-z]+_\d)", rid) else exo
            elif not any(t in label for t in ("noexo", "no_exotic", "no exo")):
                ad = next((a for a in ALL_AD_IDS if a in rid), None)
                a = ad_at(ad, ver) if ad else None
                if a and a["exo"]:
                    exo, inferred = a["exo"], True
            fu = fuels_of(x.get("fuels"))
            vs = "v0.8" if ver == 0 else ("v0.9.%02d" % ver if ver is not None else "?")
            for s in full:
                for k in keys:
                    if not exo:
                        lab_sk[(s, k)]["n"] += 1
                        lab_sk[(s, k)]["vers"].add(vs)
                        skipped["exotic unknown"] += 1
                        continue
                    d = lab[(s, k, exo)]
                    d["n"] += 1
                    d["vers"].add(vs)
                    d["fuels"].update(fu)
                    d["files"].add(os.path.basename(f))
                    d["inferred"] += int(inferred)

# ---------------------------------------------------------------- career flights (the career lab)
car = collections.defaultdict(lambda: {"n": 0, "fin": 0, "fuels": set()})
seen = set()
for f in glob.glob("/tmp/car/**/*.csv", recursive=True) + glob.glob("/home/claude/notes/**/*.csv", recursive=True):
    try:
        rows = list(csv.DictReader(open(f)))
    except Exception:
        continue
    if not rows or "build" not in rows[0] or "set_worn" not in rows[0]:
        continue
    h = hashlib.md5(open(f, "rb").read()).hexdigest()
    if h in seen:
        continue
    seen.add(h)
    ad = rows[0]["build"]
    a = ad_at(ad, 96)
    if not a or not a["exo"]:
        continue
    last = rows[-1]
    fin = int(float(last.get("set_worn") or 0)) >= 5 and str(last.get("key", "0")) not in ("", "0") and str(last.get("exotic", "0")) not in ("", "0")
    d = car[(a["set"], a["key"], a["exo"])]
    d["n"] += 1
    d["fin"] += int(fin)
    d["fuels"].update(a["fuels"])

# ---------------------------------------------------------------- your own play (the career logs' last kit)
EXONAME = {}
for e, v in EXOS.items():
    EXONAME[v["name"].lower()] = e
you = collections.defaultdict(lambda: {"logs": set(), "fuels": set()})
you_all = []
you_sk = set()
for f in sorted(glob.glob("/mnt/user-data/uploads/Logs for my homedogs/career_*.log")):
    ver = os.path.basename(f).split("_v")[-1].replace(".log", "")
    txt = open(f, errors="replace").read()
    i = txt.find("THE SAVE NOW")
    if i < 0:
        continue
    block = txt[i:i + 6000]
    sets = collections.Counter(re.findall(r"set:([a-z_]+)", block))
    key = ""
    exo = ""
    for line in re.findall(r"^\s+(?:line|nozzle|chassis|pump|igniter|filter|shroud):\s+(.*)$", block, re.M):
        nm = re.sub(r"\s+(\+\d+\s+)?T\d\b.*$", "", line)
        nm = re.sub(r"^(Malevolent|Mutated|Tuned|Infested|Scavenged|Plain|Rusty|Worn)\s+", "", nm).strip().lower()
        for kn, kid in KEYNAME2ID.items():
            if nm == kn:
                key = kid
        if nm in EXONAME:
            exo = EXONAME[nm]
    FN = {v.lower(): k for k, v in FUELS.items()}
    fu = [FN[t.strip().lower()] for t in re.findall(r"tank \d+:\s+([A-Za-z ]+?)\s*\(", block) if t.strip().lower() in FN]
    full = [s for s, n in sets.items() if n >= 5]
    you_all.append((ver, dict(sets), key, exo, fu))
    for s in full:
        if key and exo:
            you[(s, key, exo)]["logs"].add("v" + ver)
            you[(s, key, exo)]["fuels"].update(fu)
        if key:
            you_sk.add((s, key))

json.dump({"skipped": skipped, "you_all": you_all}, open("/tmp/combo/debug.json", "w"), indent=1, default=list)

# ---------------------------------------------------------------- the table
SLOTS = ["line", "nozzle", "chassis", "pump", "igniter", "filter", "shroud"]
SLOTN = {"line": "Fuel line", "nozzle": "Nozzle", "chassis": "Tank chassis", "pump": "Pump", "igniter": "Igniter", "filter": "Filter", "shroud": "Shroud & grip"}
def vsort(vs):
    return sorted(vs, key=lambda v: (v == "?", v))
rows = []
for s in sorted(SETS, key=lambda s: SETS[s]["name"]):
    for k in sorted(KEYS, key=lambda k: KEYS[k]["name"]):
        for e in sorted(EXOS, key=lambda e: (FUELS[EXOS[e]["fuel"]], SLOTS.index(EXOS[e]["slot"]))):
            if EXOS[e]["slot"] == KEYS[k]["slot"]:
                continue
            key = (s, k, e)
            ca = cur_ads.get(key, [])
            pa = sorted(past_ads.get(key, set()))
            L = lab.get(key)
            CR = car.get(key)
            Y = you.get(key)
            sk = lab_sk.get((s, k))
            fu = collections.Counter()
            if L: fu.update(L["fuels"])
            if CR: fu.update({f: 1 for f in CR["fuels"]})
            if Y: fu.update({f: 1 for f in Y["fuels"]})
            for _, _, af in ca: fu.update({f: 1 for f in af})
            tested = bool(L) or bool(CR) or bool(Y)
            recent = bool(L) and any(v >= "v0.9.86" and v != "?" for v in L["vers"]) or bool(CR) or bool(Y and any(v >= "v0.9.86" for v in Y["logs"]))
            status = ("Tested on today's rules" if recent else "Tested, older rules only") if tested else ("In an ad, not flown" if ca else "Not tested")
            rows.append({
                "Set": SETS[s]["name"], "Keystone": KEYS[k]["name"], "Keystone slot": SLOTN[KEYS[k]["slot"]],
                "Exotic": EXOS[e]["name"], "Exotic rule": EXOS[e]["rule"], "Exotic slot": SLOTN[EXOS[e]["slot"]], "Exotic fuel": FUELS[EXOS[e]["fuel"]],
                "Status": status,
                "In a current ad": "; ".join(p for p, _, _ in ca),
                "In a past ad": ", ".join(pa) if pa and not ca else ("yes" if pa else ""),
                "Lab flights": L["n"] if L else 0,
                "Lab versions": ", ".join(vsort(L["vers"])) if L else "",
                "Career flights (finished)": ("%d (%d)" % (CR["n"], CR["fin"])) if CR else "",
                "Your playtests": ", ".join(sorted(Y["logs"])) if Y else "",
                "Fuels used": ", ".join(FUELS[f] for f, _ in fu.most_common()),
                "Set + keystone flown (any exotic)": "yes" if any(lab.get((s, k, x)) or car.get((s, k, x)) or you.get((s, k, x)) for x in EXOS) or sk or (s, k) in you_sk else "",
            })
cols = list(rows[0].keys())
with open("/tmp/combo/combos.csv", "w", newline="") as fh:
    w = csv.DictWriter(fh, fieldnames=cols)
    w.writeheader()
    w.writerows(rows)
print(len(rows), "rows;", collections.Counter(r["Status"] for r in rows))
print("skipped", dict(skipped))
print("you", you_all)
print("lab combos", len(lab), "career combos", len(car), "cur ads", len(cur_ads))
