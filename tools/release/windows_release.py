#!/usr/bin/env python3
"""Build the Windows release of this version and (with --publish) put it on GitHub.

    python tools/release/windows_release.py                     # build build/MalevolentMeatMaster_vX_windows.zip
    python tools/release/windows_release.py --fetch-template    # auto-download Godot 4.7.2 Windows template if missing, then build
    python tools/release/windows_release.py --publish           # ...and make the GitHub release vX with it
    python tools/release/windows_release.py --notes build/notes.md
    ... --public-readme build/README_public.md
    ... --wiki build/WIKI.md

The GitHub releases are also built and published by .github/workflows/windows-release.yml
whenever a versions/v* branch is pushed: both to the source repo and to the public releases
repo (LichIndex/MMM-Malevolent-Meat-Master) with README.md and WIKI.md.
"""
import json
import os
import re
import subprocess
import sys
import tempfile
import zipfile

GODOT_VERSION = "4.7.2"
ROOT = os.path.abspath(os.path.join(os.path.dirname(__file__), "..", ".."))


def _default_godot():
    if os.environ.get("GODOT"):
        return os.environ["GODOT"]
    if os.name == "nt":
        for name in (
            f"Godot_v{GODOT_VERSION}-stable_win64_console.exe",
            f"Godot_v{GODOT_VERSION}-stable_win64.exe",
        ):
            cand = os.path.join(r"C:\Game Dev\Godot", name)
            if os.path.exists(cand):
                return cand
    return f"/opt/godot/Godot_v{GODOT_VERSION}-stable_linux.x86_64"


def _default_template_dir():
    if os.name == "nt":
        appdata = os.environ.get("APPDATA") or os.path.expanduser(r"~\AppData\Roaming")
        return os.path.join(appdata, "Godot", "export_templates", f"{GODOT_VERSION}.stable")
    return os.path.expanduser(f"~/.local/share/godot/export_templates/{GODOT_VERSION}.stable")


GODOT = _default_godot()
REPO = os.environ.get("GITHUB_REPO", "LichIndex/Malevolent-Meat-Master")
TEMPLATE_DIR = _default_template_dir()
TEMPLATE = os.path.join(TEMPLATE_DIR, "windows_debug_x86_64.exe")

README_FIRST = """MALEVOLENT MEAT MASTER v{v}  (Windows test build)
==================================================

PLAYING IT
1. Unzip this anywhere (the Desktop is fine).
2. Double-click MalevolentMeatMaster_v{v}.exe. Nothing else to install.
3. Windows may say "Windows protected your PC": the game isn't code-signed.
   Click "More info", then "Run anyway". It only asks the first time.

CONTROLS
  Aim: mouse        Burn: hold left mouse (or Space)       Swap tanks: Q, mouse wheel, 1-4
  Call the truck (extract): E      Pause / menu: Esc      Flamethrower sheet: Tab
  Guide (the in-game wiki): F1     Magic 8-Ball: B        Shoggoth Remote Control: R
  Fullscreen: F11 or Alt+Enter     Window size and FIRE EFFECTS: Settings

IF IT RUNS SLOWLY
  Settings > FIRE EFFECTS > LIVE HIGH, LIVE LOW or CLASSIC (it starts on LIVE ULTRA).
  The game also steps down by itself
  if the fire can't keep up. To see your real frame rate, turn VSYNC off in Settings
  (with it on, the FPS counter stops at your screen's refresh rate). This is a debug build, so it can record every error in its
  log; that costs about 10% more processor time, which can slow a weaker computer a little.

DEBUG LOGS
  Each session writes a log to the "logs" folder next to the .exe (Settings > OPEN LOG
  FOLDER). After a run, COPY RUN LOG on the result screen copies that run to paste in a
  message. Settings > DUMP CAREER writes your whole career so far to the same folder.
  Send the newest files to whoever asked. Settings > DEBUG LOG turns logging off.

IF IT WON'T START (black window, or it closes at once)
  Update your graphics driver. It needs 64-bit Windows 10 or 11 and a graphics card with
  OpenGL 3.3, which is almost any from the last ten years.

YOUR SAVE
  %APPDATA%\\{udir}\\   (paste that into the Explorer address bar)
  Each version keeps its own save. When you get a newer version, press its main menu's
  IMPORT button before you start, to bring your progress along.
  NEW GAME on the main menu wipes the save (after asking).

This is a test build: numbers, art and sounds are placeholders and will change.
"""


def run(cmd, **kw):
    print("$", " ".join(cmd))
    return subprocess.run(cmd, check=True, **kw)


def ensure_template(auto_fetch=False):
    if os.path.exists(TEMPLATE):
        return
    if not auto_fetch:
        sys.exit("missing the Windows export template: " + TEMPLATE + " (pass --fetch-template to download it)")
    os.makedirs(TEMPLATE_DIR, exist_ok=True)
    url = f"https://github.com/godotengine/godot/releases/download/{GODOT_VERSION}-stable/Godot_v{GODOT_VERSION}-stable_export_templates.tpz"
    fetcher = os.path.join(ROOT, "tools", "release", "fetch_from_zip.py")
    print(f"Downloading Godot {GODOT_VERSION} Windows debug export template to {TEMPLATE_DIR}...")
    run([sys.executable, fetcher, url, TEMPLATE_DIR, "version.txt", "windows_debug_x86_64.exe"])
    if not os.path.exists(TEMPLATE):
        sys.exit("failed to fetch Windows export template: " + TEMPLATE)


def version_and_udir():
    txt = open(os.path.join(ROOT, "project.godot"), encoding="utf-8").read()
    m = re.search(r'config/name="[^"]*v(\d+\.\d+(?:\.\d+)?)"', txt)
    u = re.search(r'config/custom_user_dir_name="([^"]+)"', txt)
    if not m or not u:
        sys.exit("can't read the version or save folder from project.godot")
    return m.group(1), u.group(1)


def notes(v):
    readme = open(os.path.join(ROOT, "README.md"), encoding="utf-8").read()
    m = re.search(r"^## What's new in v%s\b.*?$(.*?)^## " % re.escape(v), readme, re.S | re.M)
    new = m.group(1).strip() if m else "See README.md."
    return ("**Windows:** download `MalevolentMeatMaster_v%s_windows.zip` below, unzip it and run the .exe "
            "(no Godot needed). If Windows says *Windows protected your PC*, click *More info* > *Run anyway* "
            "(the build isn't code-signed). README_FIRST.txt in the zip has the controls and where saves go.\n\n"
            "## What's new in v%s\n\n%s\n" % (v, v, new))


def build(v, udir, auto_fetch=False):
    ensure_template(auto_fetch=auto_fetch)
    out_dir = os.path.join(ROOT, "build", "windows")
    os.makedirs(out_dir, exist_ok=True)
    exe = os.path.join(out_dir, "MalevolentMeatMaster_v%s.exe" % v)
    if os.path.exists(exe):
        os.remove(exe)
    run([GODOT, "--headless", "--path", ROOT, "--import"], stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)
    r = subprocess.run([GODOT, "--headless", "--path", ROOT, "--export-debug", "Windows Desktop", exe],
                       capture_output=True, text=True, encoding="utf-8", errors="replace")
    bad = [l for l in (r.stdout + r.stderr).splitlines() if "SCRIPT ERROR" in l or "Cannot export project" in l]
    if r.returncode != 0 or not os.path.exists(exe) or bad:
        print(r.stdout[-3000:], r.stderr[-3000:])
        sys.exit("export failed")
    # the packed game must boot on its own (every resource it needs is in the pack)
    with tempfile.TemporaryDirectory() as tmp:
        env = os.environ.copy()
        if os.name == "nt":
            env["APPDATA"] = tmp
        r = subprocess.run([GODOT, "--headless", "--main-pack", exe, "--quit-after", "180"],
                           capture_output=True, text=True, encoding="utf-8", errors="replace", cwd=tmp, env=env, timeout=300)
    bad = [l for l in (r.stdout + r.stderr).splitlines() if "SCRIPT ERROR" in l or ("ERROR:" in l and "editor_settings" not in l)]
    if r.returncode != 0 or bad:
        print("\n".join(bad[:20]))
        sys.exit("the packed game didn't boot cleanly")
    z = os.path.join(ROOT, "build", "MalevolentMeatMaster_v%s_windows.zip" % v)
    with zipfile.ZipFile(z, "w", zipfile.ZIP_DEFLATED, compresslevel=9) as zf:
        zf.write(exe, "MalevolentMeatMaster_v%s/MalevolentMeatMaster_v%s.exe" % (v, v))
        zf.writestr("MalevolentMeatMaster_v%s/README_FIRST.txt" % v,
                    README_FIRST.format(v=v, udir=udir).replace("\n", "\r\n"))
    print("built", z, "%.1f MB" % (os.path.getsize(z) / 1e6))
    return z


def write_wiki(path):
    """The in-game guide as Markdown, written by the game itself (Wiki.markdown()), for the public repo."""
    os.makedirs(os.path.dirname(os.path.abspath(path)), exist_ok=True)
    path = os.path.abspath(path)
    r = subprocess.run([GODOT, "--headless", "--path", ROOT, "--", "--write-wiki=" + path],
                       capture_output=True, text=True, encoding="utf-8", errors="replace", timeout=300)
    bad = [l for l in (r.stdout + r.stderr).splitlines() if "SCRIPT ERROR" in l]
    if r.returncode != 0 or bad or not os.path.exists(path) or "## Start here" not in open(path, encoding="utf-8").read():
        print(r.stdout[-2000:], r.stderr[-2000:])
        sys.exit("the wiki didn't build")
    print("wiki", path, "%d KB" % (os.path.getsize(path) // 1024))


def gh(args, **kw):
    r = subprocess.run(["gh", "api"] + args, capture_output=True, text=True, encoding="utf-8", errors="replace", **kw)
    if r.returncode != 0:
        sys.exit("gh api %s failed: %s %s" % (args[:3], r.stdout[-2000:], r.stderr[-2000:]))
    return json.loads(r.stdout) if r.stdout.strip() else {}


def publish(v, z, target_repo=None):
    repo = target_repo or REPO
    sha = subprocess.run(["git", "-C", ROOT, "rev-parse", "HEAD"], capture_output=True, text=True, check=True).stdout.strip()
    tag = "v" + v
    with tempfile.NamedTemporaryFile("w", suffix=".md", delete=False, encoding="utf-8") as f:
        f.write(notes(v))
        notes_path = f.name
    existing = subprocess.run(["gh", "api", "repos/%s/releases/tags/%s" % (repo, tag)], capture_output=True, text=True)
    if existing.returncode == 0:
        rel = json.loads(existing.stdout)
        print("release %s already exists on %s (id %s); replacing its zip and notes" % (tag, repo, rel["id"]))
        gh(["-X", "PATCH", "repos/%s/releases/%s" % (repo, rel["id"]), "-F", "body=@" + notes_path])
        for a in rel.get("assets", []):
            if a["name"] == os.path.basename(z):
                gh(["-X", "DELETE", "repos/%s/releases/assets/%s" % (repo, a["id"])])
    else:
        body_args = ["-X", "POST", "repos/%s/releases" % repo, "-f", "tag_name=" + tag,
                     "-f", "name=Malevolent Meat Master " + tag, "-F", "body=@" + notes_path,
                     "-F", "draft=false", "-F", "prerelease=false", "-f", "make_latest=true"]
        if repo == REPO:
            body_args += ["-f", "target_commitish=" + sha]
        rel = gh(body_args)
    up = "https://uploads.github.com/repos/%s/releases/%s/assets?name=%s" % (repo, rel["id"], os.path.basename(z))
    asset = gh(["-X", "POST", up, "-H", "Content-Type: application/zip", "--input", z])
    os.unlink(notes_path)
    print("published", rel.get("html_url"), "->", asset.get("browser_download_url"))


if __name__ == "__main__":
    v, udir = version_and_udir()
    z = build(v, udir, auto_fetch=("--fetch-template" in sys.argv))
    if "--notes" in sys.argv:
        path = sys.argv[sys.argv.index("--notes") + 1]
        os.makedirs(os.path.dirname(os.path.abspath(path)), exist_ok=True)
        with open(path, "w", encoding="utf-8") as f:
            f.write(notes(v))
        print("notes", path)
    if "--public-readme" in sys.argv:
        path = sys.argv[sys.argv.index("--public-readme") + 1]
        os.makedirs(os.path.dirname(os.path.abspath(path)), exist_ok=True)
        repo = os.environ.get("RELEASES_REPO", "LichIndex/MMM-Malevolent-Meat-Master")
        tpl = open(os.path.join(ROOT, "tools", "release", "public_readme.md"), encoding="utf-8").read()
        with open(path, "w", encoding="utf-8") as f:
            f.write(tpl.replace("{v}", v).replace("{repo}", repo).replace("{udir}", udir)
                    .replace("{mb}", "%.0f" % (os.path.getsize(z) / 1e6)))
        print("public readme", path)
    if "--wiki" in sys.argv:
        write_wiki(sys.argv[sys.argv.index("--wiki") + 1])
    if os.environ.get("GITHUB_OUTPUT"):
        with open(os.environ["GITHUB_OUTPUT"], "a", encoding="utf-8") as f:
            f.write("version=%s\nzip=%s\n" % (v, z))
    if "--publish" in sys.argv:
        publish(v, z)
    if "--publish-public" in sys.argv:
        publish(v, z, os.environ.get("RELEASES_REPO", "LichIndex/MMM-Malevolent-Meat-Master"))
