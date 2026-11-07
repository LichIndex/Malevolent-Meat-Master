#!/usr/bin/env python3
"""Build the Windows release of this version and (with --publish) put it on GitHub.

    python3 tools/release/windows_release.py            # build build/MalevolentMeatMaster_vX_windows.zip
    python3 tools/release/windows_release.py --publish  # ...and make the GitHub release vX with it
    python3 tools/release/windows_release.py --notes build/notes.md   # build, and write the release notes
    ... --public-readme build/README_public.md   # and the public releases repo's landing page
    ... --wiki build/WIKI.md                     # and the wiki (the in-game guide as Markdown)

The GitHub releases themselves are made by .github/workflows/windows-release.yml (GitHub
Actions), which runs this script whenever a versions/v* branch is pushed: one in this (private)
repo, and one in the public releases repo (RELEASES_REPO) that testers download from. (--publish does the
same from a machine whose gh may create releases; Claude's sessions may not.)

What it does:
  1. reads the version from project.godot (config/name "... vX.Y.Z");
  2. exports the "Windows Desktop" preset (export_presets.cfg): one .exe with the game packed
     inside, no Godot needed to play; tests/, dev/ and tools/ are left out;
  3. boots the packed game headless for a few seconds to prove the pack is complete;
  4. zips the .exe with README_FIRST.txt (how to run it, SmartScreen, where saves go);
  5. --publish: creates the release "vX.Y.Z" on GitHub at the current commit (which must be
     pushed), with the README's "What's new in vX.Y.Z" section as its notes, and uploads the zip.
     Uses the gh CLI's REST calls (gh api), so it needs gh signed in to the repo.

It needs Godot 4.7.2's Windows export template in
~/.local/share/godot/export_templates/4.7.2.stable/windows_release_x86_64.exe (Editor > Manage
Export Templates installs it; the release notes in README.md say how this was done headless).
"""
import json
import os
import re
import subprocess
import sys
import tempfile
import zipfile

ROOT = os.path.abspath(os.path.join(os.path.dirname(__file__), "..", ".."))
GODOT = os.environ.get("GODOT", "/opt/godot/Godot_v4.7.2-stable_linux.x86_64")
REPO = os.environ.get("GITHUB_REPO", "LichIndex/Malevolent-Meat-Master")
# v0.7.2: the download is a debug build, so the debug log catches every script error (Godot's
# release builds leave plain script errors out). It costs about 10% more processor time.
TEMPLATE = os.path.expanduser("~/.local/share/godot/export_templates/4.7.2.stable/windows_debug_x86_64.exe")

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
  Shoggoth Remote Control (it plays for you, eats 1 cut of meat in 5): R
  Magic 8-Ball (Shoggoth runs back to back, once hired on the Map tab): B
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


def build(v, udir):
    if not os.path.exists(TEMPLATE):
        sys.exit("missing the Windows export template: " + TEMPLATE)
    out_dir = os.path.join(ROOT, "build", "windows")
    os.makedirs(out_dir, exist_ok=True)
    exe = os.path.join(out_dir, "MalevolentMeatMaster_v%s.exe" % v)
    if os.path.exists(exe):
        os.remove(exe)
    run([GODOT, "--headless", "--path", ROOT, "--import"], stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)
    r = subprocess.run([GODOT, "--headless", "--path", ROOT, "--export-debug", "Windows Desktop", exe],
                       capture_output=True, text=True)
    bad = [l for l in (r.stdout + r.stderr).splitlines() if "ERROR" in l or "SCRIPT ERROR" in l]
    if r.returncode != 0 or not os.path.exists(exe) or bad:
        print(r.stdout[-3000:], r.stderr[-3000:])
        sys.exit("export failed")
    # the packed game must boot on its own (every resource it needs is in the pack)
    with tempfile.TemporaryDirectory() as tmp:
        r = subprocess.run([GODOT, "--headless", "--main-pack", exe, "--quit-after", "240"],
                           capture_output=True, text=True, cwd=tmp, timeout=300)
    bad = [l for l in (r.stdout + r.stderr).splitlines() if "ERROR" in l]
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
    path = os.path.abspath(path)
    r = subprocess.run([GODOT, "--headless", "--path", ROOT, "--", "--write-wiki=" + path], capture_output=True, text=True, timeout=300)
    bad = [l for l in (r.stdout + r.stderr).splitlines() if "ERROR" in l]
    if r.returncode != 0 or bad or not os.path.exists(path) or "## Start here" not in open(path, encoding="utf-8").read():
        print(r.stdout[-2000:], r.stderr[-2000:])
        sys.exit("the wiki didn't build")
    print("wiki", path, "%d KB" % (os.path.getsize(path) // 1024))


def gh(args, **kw):
    r = subprocess.run(["gh", "api"] + args, capture_output=True, text=True, **kw)
    if r.returncode != 0:
        sys.exit("gh api %s failed: %s %s" % (args[:3], r.stdout[-2000:], r.stderr[-2000:]))
    return json.loads(r.stdout) if r.stdout.strip() else {}


def publish(v, z):
    sha = subprocess.run(["git", "-C", ROOT, "rev-parse", "HEAD"], capture_output=True, text=True, check=True).stdout.strip()
    remote = subprocess.run(["git", "-C", ROOT, "ls-remote", "origin", "refs/heads/main"], capture_output=True, text=True).stdout
    if sha not in remote:
        print("note: HEAD %s isn't origin/main; the release will point at it anyway (push it first)" % sha[:7])
    tag = "v" + v
    with tempfile.NamedTemporaryFile("w", suffix=".md", delete=False, encoding="utf-8") as f:
        f.write(notes(v))
        notes_path = f.name
    existing = subprocess.run(["gh", "api", "repos/%s/releases/tags/%s" % (REPO, tag)], capture_output=True, text=True)
    if existing.returncode == 0:
        rel = json.loads(existing.stdout)
        print("release %s already exists (id %s); replacing its zip and notes" % (tag, rel["id"]))
        gh(["-X", "PATCH", "repos/%s/releases/%s" % (REPO, rel["id"]), "-F", "body=@" + notes_path])
        for a in rel.get("assets", []):
            if a["name"] == os.path.basename(z):
                gh(["-X", "DELETE", "repos/%s/releases/assets/%s" % (REPO, a["id"])])
    else:
        rel = gh(["-X", "POST", "repos/%s/releases" % REPO, "-f", "tag_name=" + tag, "-f", "target_commitish=" + sha,
                  "-f", "name=Malevolent Meat Master " + tag, "-F", "body=@" + notes_path,
                  "-F", "draft=false", "-F", "prerelease=false", "-f", "make_latest=true"])
    up = "https://uploads.github.com/repos/%s/releases/%s/assets?name=%s" % (REPO, rel["id"], os.path.basename(z))
    asset = gh(["-X", "POST", up, "-H", "Content-Type: application/zip", "--input", z])
    os.unlink(notes_path)
    print("published", rel.get("html_url"), "->", asset.get("browser_download_url"))


if __name__ == "__main__":
    v, udir = version_and_udir()
    z = build(v, udir)
    if "--notes" in sys.argv:
        path = sys.argv[sys.argv.index("--notes") + 1]
        with open(path, "w", encoding="utf-8") as f:
            f.write(notes(v))
        print("notes", path)
    if "--public-readme" in sys.argv:
        # the landing page of the public releases repo (tools/release/public_readme.md)
        path = sys.argv[sys.argv.index("--public-readme") + 1]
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
